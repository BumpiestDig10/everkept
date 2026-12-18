import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:image/image.dart' as img;

import '../domain/attachment_error.dart';
import '../domain/attachment_rules.dart';

/// What the processor is asked to do with one picked file. Plain data, so it
/// can be sent to a background isolate (C-10).
final class ProcessRequest {
  /// Creates a request.
  const ProcessRequest({
    required this.bytes,
    required this.type,
    required this.fromCamera,
  });

  /// The picked file.
  final Uint8List bytes;

  /// The type found from the first bytes.
  final AttachmentFileType type;

  /// True for a camera photo, which is always stored as JPEG. A chosen image
  /// is cleaned too (PD-10, Q-34): see [processAttachment].
  final bool fromCamera;
}

/// A processed file, ready to become a `PendingAttachment`.
final class ProcessedAttachment {
  /// Creates the result.
  const ProcessedAttachment({
    required this.bytes,
    required this.mimeType,
    required this.sha256Hex,
    this.thumbnailJpeg,
    this.widthPx,
    this.heightPx,
  });

  /// The bytes to store.
  final Uint8List bytes;

  /// `image/jpeg`, `image/png` or `application/pdf`.
  final String mimeType;

  /// SHA-256 of [bytes], lowercase hex.
  final String sha256Hex;

  /// A JPEG thumbnail of at most 320 px; `null` for PDFs.
  final Uint8List? thumbnailJpeg;

  /// The width of an image, as stored and shown (orientation applied).
  final int? widthPx;

  /// The height of an image, as stored and shown (orientation applied).
  final int? heightPx;
}

/// The answer of [processAttachment]: the result, or why it failed. Errors
/// travel as data so they cross the isolate border safely.
final class ProcessOutcome {
  const ProcessOutcome._(this.result, this.error);

  /// A success.
  const ProcessOutcome.ok(ProcessedAttachment result) : this._(result, null);

  /// A failure of the given kind.
  const ProcessOutcome.failed(AttachmentErrorKind error) : this._(null, error);

  /// The result, `null` on a failure.
  final ProcessedAttachment? result;

  /// The reason, `null` on a success.
  final AttachmentErrorKind? error;
}

/// Converts, hashes and thumbnails one picked file. It is a top-level
/// function with no shared state, so it can run in `Isolate.run` (C-10).
///
/// - PDF: stored unchanged.
/// - Camera photo, and a chosen JPEG or WebP (PD-10, Q-34): EXIF orientation
///   applied, at most 2560 px on the long side (never enlarged), JPEG quality
///   85. No metadata (such as the GPS position) is written to the new file.
/// - A chosen PNG: re-saved as PNG with the same pixels (no resizing, no
///   rotation) and without its text and EXIF data. Its colour profile is kept
///   so the colours do not change.
/// - Every image gets a JPEG thumbnail of at most 320 px.
Future<ProcessOutcome> processAttachment(ProcessRequest request) async {
  try {
    if (request.type == AttachmentFileType.pdf) {
      return ProcessOutcome.ok(
        ProcessedAttachment(
          bytes: request.bytes,
          mimeType: AttachmentFileType.pdf.storedMimeType,
          sha256Hex: await _sha256Hex(request.bytes),
        ),
      );
    }
    return await _processImage(request);
  } on _ProcessFailure catch (failure) {
    return ProcessOutcome.failed(failure.kind);
  } on Object {
    // A corrupt image, or one that does not fit in memory. Nothing about the
    // file is kept; the user sees "Couldn't read the file".
    return const ProcessOutcome.failed(AttachmentErrorKind.readFailed);
  }
}

final class _ProcessFailure implements Exception {
  const _ProcessFailure(this.kind);
  final AttachmentErrorKind kind;
}

Future<ProcessOutcome> _processImage(ProcessRequest request) async {
  // A chosen PNG keeps its pixels; every other image becomes a clean JPEG.
  final keepsPng =
      !request.fromCamera && request.type == AttachmentFileType.png;
  final decoded = _decode(
    request.bytes,
    request.type,
    AttachmentRules.maxCameraLongSide,
  );
  var upright = keepsPng ? decoded : img.bakeOrientation(decoded);

  final Uint8List bytes;
  final String mimeType;
  if (keepsPng) {
    // Same pixels; the text and EXIF data are not written again.
    upright.textData = null;
    upright.exif = img.ExifData();
    bytes = img.encodePng(upright);
    mimeType = AttachmentFileType.png.storedMimeType;
  } else {
    upright = _fitLongSide(upright, AttachmentRules.maxCameraLongSide);
    // The rotated and resized copies still carry the EXIF data of the source
    // (GPS position and so on); none of it is written (Q-34).
    upright.exif = img.ExifData();
    bytes = img.encodeJpg(
      _opaqueRgb(upright),
      quality: AttachmentRules.jpegQuality,
    );
    mimeType = AttachmentFileType.jpeg.storedMimeType;
  }
  final widthPx = upright.width;
  final heightPx = upright.height;

  final thumbnailJpeg = _thumbnailOf(upright);
  return ProcessOutcome.ok(
    ProcessedAttachment(
      bytes: bytes,
      mimeType: mimeType,
      sha256Hex: await _sha256Hex(bytes),
      thumbnailJpeg: thumbnailJpeg,
      widthPx: widthPx,
      heightPx: heightPx,
    ),
  );
}

/// The thumbnail of the stored image [storedBytes] of type [mimeType], made
/// with the same code as [processAttachment]'s. `null` for a PDF and for an
/// image that can't be decoded. A restore uses it (owner, Q-71); call it in a
/// background isolate (C-10). From a stored JPEG it can only be nearly the
/// same as the first one, which was made before the JPEG was compressed.
Uint8List? thumbnailFor(Uint8List storedBytes, String mimeType) {
  final type = [
    AttachmentFileType.jpeg,
    AttachmentFileType.png,
  ].where((t) => t.storedMimeType == mimeType).firstOrNull;
  if (type == null) return null;
  try {
    return _thumbnailOf(
      _decode(storedBytes, type, AttachmentRules.maxCameraLongSide),
    );
  } on Object {
    return null;
  }
}

/// The JPEG thumbnail of [upright], at most 320 px on the long side.
Uint8List _thumbnailOf(img.Image upright) => img.encodeJpg(
  _opaqueRgb(_fitLongSide(upright, AttachmentRules.thumbnailMaxSide)),
  quality: AttachmentRules.thumbnailQuality,
);

/// Decodes [bytes]. A JPEG is decoded at a reduced scale (1, 2, 4 or 8) when
/// its long side would still be at least [minLongSide], which saves a lot of
/// memory for 100-megapixel photos (EC-ATT-05).
img.Image _decode(Uint8List bytes, AttachmentFileType type, int minLongSide) {
  final decoder = switch (type) {
    AttachmentFileType.jpeg => img.JpegDecoder(),
    AttachmentFileType.png => img.PngDecoder(),
    AttachmentFileType.webp => img.WebPDecoder(),
    AttachmentFileType.pdf => throw StateError('A PDF is not an image'),
  };
  final info = decoder.startDecode(bytes);
  if (info == null || info.width <= 0 || info.height <= 0) {
    throw const _ProcessFailure(AttachmentErrorKind.readFailed);
  }
  final limit = img.Decoder.defaultMaxPixels;
  if (limit > 0 && info.width * info.height > limit) {
    throw const _ProcessFailure(AttachmentErrorKind.imageTooLarge);
  }
  img.Image? image;
  if (type == AttachmentFileType.jpeg) {
    final longSide = math.max(info.width, info.height);
    var scale = 8;
    while (scale > 1 && longSide ~/ scale < minLongSide) {
      scale ~/= 2;
    }
    image = img.decodeJpg(bytes, scale: scale);
  } else if (type == AttachmentFileType.png) {
    image = img.decodePng(bytes);
  } else {
    image = img.decodeWebP(bytes);
  }
  if (image == null) {
    throw const _ProcessFailure(AttachmentErrorKind.readFailed);
  }
  return image;
}

/// [source] scaled down so that its long side is at most [maxSide]; a smaller
/// image is returned as it is (never enlarged).
img.Image _fitLongSide(img.Image source, int maxSide) {
  final longSide = math.max(source.width, source.height);
  if (longSide <= maxSide) return source;
  return source.width >= source.height
      ? img.copyResize(
          source,
          width: maxSide,
          interpolation: img.Interpolation.average,
        )
      : img.copyResize(
          source,
          height: maxSide,
          interpolation: img.Interpolation.average,
        );
}

/// [source] as an 8-bit RGB image for the JPEG encoder; transparent areas
/// become white.
img.Image _opaqueRgb(img.Image source) {
  if (source.hasAlpha) {
    final background = img.Image(
      width: source.width,
      height: source.height,
      numChannels: 3,
    );
    img.fill(background, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(background, source);
    return background;
  }
  return source.convert(format: img.Format.uint8, numChannels: 3);
}

Future<String> _sha256Hex(Uint8List bytes) async {
  final hash = await Sha256().hash(bytes);
  final out = StringBuffer();
  for (final byte in hash.bytes) {
    out.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return out.toString();
}
