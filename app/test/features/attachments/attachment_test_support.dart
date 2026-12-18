import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';

import 'package:health_journal/features/attachments/data/attachment_picker.dart';
import 'package:image/image.dart' as img;

/// Runs the task in place, so host tests do not start an isolate.
Future<R> inlineRunner<R>(FutureOr<R> Function() task) async => task();

/// An in-memory [PickedSource] that records what the service did with it.
class FakePickedSource implements PickedSource {
  /// Creates a source with [bytes]. [reportedLength] overrides `length()`.
  FakePickedSource(this.name, this.bytes, {this.reportedLength});

  @override
  final String name;

  /// The file content.
  final Uint8List bytes;

  /// What `length()` answers when it is not the real size.
  final int? reportedLength;

  /// How often the bytes were read.
  int reads = 0;

  /// How often the cache copy was discarded.
  int discards = 0;

  @override
  Future<int> length() async => reportedLength ?? bytes.length;

  @override
  Future<Uint8List> readAsBytes() async {
    reads++;
    return bytes;
  }

  @override
  Future<void> discard() async => discards++;
}

/// A picker that hands out the prepared [next] source (or `null`, a closed
/// picker) and records which button was used.
class FakeAttachmentPicker implements AttachmentPicker {
  /// The source the next call returns.
  PickedSource? next;

  /// An error the next call throws instead.
  Object? error;

  /// A probe called inside every pick, to look at the guard.
  void Function()? onPick;

  /// The calls made, in order: `camera`, `gallery` or `file`.
  final List<String> calls = [];

  Future<PickedSource?> _pick(String call) async {
    calls.add(call);
    onPick?.call();
    final failure = error;
    if (failure != null) throw failure;
    return next;
  }

  @override
  Future<PickedSource?> takePhoto() => _pick('camera');

  @override
  Future<PickedSource?> pickImage() => _pick('gallery');

  @override
  Future<PickedSource?> pickFile() => _pick('file');

  /// The photo that `retrieveLost` returns (`null`: nothing was lost).
  PickedSource? lost;

  /// How often `retrieveLost` was called.
  int lostCalls = 0;

  @override
  Future<PickedSource?> retrieveLost() async {
    lostCalls++;
    onPick?.call();
    final failure = error;
    if (failure != null) throw failure;
    return lost;
  }
}

/// A solid-colour image of the given size.
img.Image solidImage(int width, int height, {int r = 200, int g = 80}) {
  final image = img.Image(width: width, height: height, numChannels: 3);
  img.fill(image, color: img.ColorRgb8(r, g, 40));
  return image;
}

/// A JPEG of the given size.
Uint8List jpegBytes(int width, int height, {int quality = 90}) =>
    img.encodeJpg(solidImage(width, height), quality: quality);

/// A PNG of the given size.
Uint8List pngBytes(int width, int height) =>
    img.encodePng(solidImage(width, height));

/// A (lossless) WebP of the given size.
Uint8List webpBytes(int width, int height) =>
    img.encodeWebP(solidImage(width, height));

/// A minimal PDF header followed by [total] − header bytes of padding.
Uint8List fakePdf(int total) {
  final bytes = Uint8List(total);
  const header = '%PDF-1.4\n';
  for (var i = 0; i < header.length; i++) {
    bytes[i] = header.codeUnitAt(i);
  }
  return bytes;
}

/// The first value of the first quantisation table of a JPEG, which tells the
/// quality it was written with (16 × the scale of the quality setting).
int jpegQuantizationFirstValue(Uint8List jpeg) {
  for (var i = 0; i + 4 < jpeg.length; i++) {
    if (jpeg[i] == 0xFF && jpeg[i + 1] == 0xDB) {
      // marker, 2 length bytes, 1 table-info byte, then the table
      return jpeg[i + 5];
    }
  }
  throw StateError('no quantisation table');
}

/// A JPEG whose EXIF block holds a GPS position and the given orientation.
Uint8List jpegWithExif(int width, int height, {int orientation = 1}) {
  final image = solidImage(width, height);
  image.exif.imageIfd.orientation = orientation;
  image.exif.gpsIfd.setGpsLocation(latitude: 12.97, longitude: 77.59);
  return img.encodeJpg(image, quality: 90);
}

/// The marker codes of the segments before the image data of a JPEG, for
/// example 0xE1 for an EXIF (APP1) block.
List<int> jpegSegmentMarkers(Uint8List jpeg) {
  final markers = <int>[];
  var i = 2;
  while (i + 4 <= jpeg.length && jpeg[i] == 0xFF) {
    final marker = jpeg[i + 1];
    if (marker == 0xDA) break;
    markers.add(marker);
    i += 2 + ((jpeg[i + 2] << 8) | jpeg[i + 3]);
  }
  return markers;
}

/// The chunk types of a PNG, in order.
List<String> pngChunkTypes(Uint8List png) {
  final types = <String>[];
  var i = 8;
  while (i + 8 <= png.length) {
    final length =
        (png[i] << 24) | (png[i + 1] << 16) | (png[i + 2] << 8) | png[i + 3];
    types.add(String.fromCharCodes(png.sublist(i + 4, i + 8)));
    i += 12 + length;
  }
  return types;
}

/// A PNG with a text chunk and an EXIF chunk (`tEXt`, `eXIf`).
Uint8List pngWithMetadata(int width, int height) {
  final image = solidImage(width, height);
  image.textData = {'Comment': 'private note'};
  final png = img.encodePng(image);
  final exif = Uint8List.fromList([...'MM'.codeUnits, 0, 42, 0, 0, 0, 8, 0, 0]);
  final chunk = _pngChunk('eXIf', exif);
  // After the signature and the 25-byte IHDR chunk.
  return Uint8List.fromList([
    ...png.sublist(0, 33),
    ...chunk,
    ...png.sublist(33),
  ]);
}

Uint8List _pngChunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  var crc = 0xFFFFFFFF;
  for (final byte in body) {
    crc ^= byte;
    for (var k = 0; k < 8; k++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  crc ^= 0xFFFFFFFF;
  int be(int v, int shift) => (v >> shift) & 0xFF;
  return Uint8List.fromList([
    be(data.length, 24),
    be(data.length, 16),
    be(data.length, 8),
    be(data.length, 0), //
    ...body,
    be(crc, 24), be(crc, 16), be(crc, 8), be(crc, 0),
  ]);
}

/// The pixel size of the image on each page of a PDF made by the scan
/// builder, in page order, read from the PDF text.
List<(int, int)> scanPdfPageImages(Uint8List pdf) {
  final text = latin1.decode(pdf);
  final sizeOfImage = <String, (int, int)>{};
  for (final m in RegExp(
    r'/Subtype/Image/Width (\d+)/Height (\d+)[^>]*?/Name/(\w+)',
  ).allMatches(text)) {
    sizeOfImage[m.group(3)!] = (int.parse(m.group(1)!), int.parse(m.group(2)!));
  }
  return [
    for (final m in RegExp(
      r'/Type/Page/Resources.*?/XObject<</(\w+) ',
    ).allMatches(text))
      sizeOfImage[m.group(1)!]!,
  ];
}

/// How many pages a PDF has (`/Type/Page` entries, not `/Type/Pages`).
int pdfPageCount(Uint8List pdf) =>
    RegExp(r'/Type/Page/').allMatches(latin1.decode(pdf)).length;

/// A [width] x [height] JPEG whose left half is red and right half blue, with
/// the EXIF orientation [orientation] (6 = turn 90 degrees clockwise to show
/// it).
Uint8List halvesJpeg(int width, int height, {int orientation = 1}) {
  final image = img.Image(width: width, height: height, numChannels: 3);
  img.fill(image, color: img.ColorRgb8(230, 20, 20));
  img.fillRect(
    image,
    x1: width ~/ 2,
    y1: 0,
    x2: width,
    y2: height,
    color: img.ColorRgb8(20, 20, 230),
  );
  image.exif.imageIfd.orientation = orientation;
  return img.encodeJpg(image, quality: 95);
}
