import 'dart:typed_data';

/// A saved attachment as the viewer needs it: its name, type and bytes.
final class StoredAttachment {
  /// Creates the value. [bytes] is `null` when the data is missing (a backup
  /// restored without attachments, `05` §2.9 `data_missing`).
  const StoredAttachment({
    required this.id,
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  /// The attachment's id.
  final String id;

  /// The file name shown to the user.
  final String fileName;

  /// `image/jpeg`, `image/png` or `application/pdf`.
  final String mimeType;

  /// The file bytes, or `null` when the data is missing.
  final Uint8List? bytes;

  /// True for a PDF.
  bool get isPdf => mimeType == 'application/pdf';
}
