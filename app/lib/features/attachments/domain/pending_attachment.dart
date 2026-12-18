import 'dart:typed_data';

import 'attachment_label.dart';

/// An attachment that is ready to be saved but is not in the database yet. The
/// form of a record holds these in memory and saves them together with the
/// record (`AttachmentsRepository.savePending`, P4-T3).
final class PendingAttachment {
  /// Creates a pending attachment. [id] is the id it will have in the
  /// database.
  const PendingAttachment({
    required this.id,
    required this.label,
    required this.fileName,
    required this.mimeType,
    required this.bytes,
    required this.sha256Hex,
    this.thumbnailJpeg,
    this.widthPx,
    this.heightPx,
    this.pageCount,
  });

  /// A new random UUID v4.
  final String id;

  /// The attachment's label (`02` §10).
  final AttachmentLabel label;

  /// The file name shown to the user, up to 120 characters.
  final String fileName;

  /// `image/jpeg`, `image/png` or `application/pdf`.
  final String mimeType;

  /// The bytes that will be stored (converted already, PD-10).
  final Uint8List bytes;

  /// SHA-256 of [bytes], lowercase hex.
  final String sha256Hex;

  /// A JPEG thumbnail of at most 320 px; `null` for PDFs.
  final Uint8List? thumbnailJpeg;

  /// The image width in pixels, `null` for PDFs.
  final int? widthPx;

  /// The image height in pixels, `null` for PDFs.
  final int? heightPx;

  /// The page count of a PDF when it is known (scanned documents).
  final int? pageCount;

  /// The size of [bytes].
  int get sizeBytes => bytes.length;

  /// True for a PDF.
  bool get isPdf => mimeType == 'application/pdf';

  /// A copy with another [label] or [fileName].
  PendingAttachment copyWith({AttachmentLabel? label, String? fileName}) =>
      PendingAttachment(
        id: id,
        label: label ?? this.label,
        fileName: fileName ?? this.fileName,
        mimeType: mimeType,
        bytes: bytes,
        sha256Hex: sha256Hex,
        thumbnailJpeg: thumbnailJpeg,
        widthPx: widthPx,
        heightPx: heightPx,
        pageCount: pageCount,
      );
}
