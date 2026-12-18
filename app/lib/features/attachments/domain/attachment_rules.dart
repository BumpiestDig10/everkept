import 'dart:typed_data';

/// The kinds of file the app accepts (PD-10), found from the file's first
/// bytes, never from its name.
enum AttachmentFileType {
  /// A JPEG image.
  jpeg('image/jpeg', 'jpg'),

  /// A PNG image.
  png('image/png', 'png'),

  /// A WebP image; stored as JPEG (PD-10).
  webp('image/jpeg', 'jpg'),

  /// A PDF document.
  pdf('application/pdf', 'pdf');

  const AttachmentFileType(this.storedMimeType, this.storedExtension);

  /// The MIME type that is stored (`attachments.mime_type`).
  final String storedMimeType;

  /// The extension of the stored file.
  final String storedExtension;

  /// True for the three image types.
  bool get isImage => this != pdf;
}

/// The limits and file rules of PD-10 and `02_FEATURES.md` §10.
abstract final class AttachmentRules {
  /// The biggest file accepted: 50 MB (PD-10), counted as 50 × 1024 × 1024
  /// bytes.
  static const int maxFileBytes = 50 * 1024 * 1024;

  /// The most attachments one record may have (PD-10).
  static const int maxPerRecord = 20;

  /// The longest side of a stored camera photo, in pixels (PD-10).
  static const int maxCameraLongSide = 2560;

  /// The JPEG quality of camera photos and converted WebP images (PD-10).
  static const int jpegQuality = 85;

  /// The longest side of a thumbnail, in pixels (`05` §2.9).
  static const int thumbnailMaxSide = 320;

  /// The JPEG quality of thumbnails.
  static const int thumbnailQuality = 80;

  /// The longest file name, in characters (`02` §10).
  static const int maxFileNameLength = 120;

  /// The most pages of one scanned document (`02` §10: 1–20 photos).
  static const int maxScanPages = 20;

  /// The type of [bytes] from their first bytes, or `null` when it is not a
  /// JPEG, PNG, WebP or PDF (GIF, HEIC, Word files and so on, E-ATT-402).
  static AttachmentFileType? detectType(Uint8List bytes) {
    bool starts(List<int> magic, [int offset = 0]) {
      if (bytes.length < offset + magic.length) return false;
      for (var i = 0; i < magic.length; i++) {
        if (bytes[offset + i] != magic[i]) return false;
      }
      return true;
    }

    if (starts(const [0xFF, 0xD8, 0xFF])) return AttachmentFileType.jpeg;
    if (starts(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
      return AttachmentFileType.png;
    }
    // "RIFF" <size> "WEBP"
    if (starts(const [0x52, 0x49, 0x46, 0x46]) &&
        starts(const [0x57, 0x45, 0x42, 0x50], 8)) {
      return AttachmentFileType.webp;
    }
    // A PDF may have a few bytes before "%PDF-", up to 1024 (ISO 32000).
    const pdfMagic = [0x25, 0x50, 0x44, 0x46, 0x2D];
    final last = (bytes.length < 1024 ? bytes.length : 1024) - pdfMagic.length;
    for (var offset = 0; offset <= last; offset++) {
      if (starts(pdfMagic, offset)) return AttachmentFileType.pdf;
    }
    return null;
  }

  /// A safe file name from [raw] (a name the picker reported): no folders, no
  /// control characters, at most [maxFileNameLength] characters with the
  /// extension kept. An empty result becomes [fallback].
  static String cleanFileName(String raw, {required String fallback}) {
    final base = raw.split(RegExp(r'[\\/]')).last;
    final text = base.replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), '').trim();
    if (text.isEmpty) return fallback;
    final runes = text.runes.toList();
    if (runes.length <= maxFileNameLength) return text;
    final dot = text.lastIndexOf('.');
    final ext = dot > 0 ? text.substring(dot) : '';
    final extRunes = ext.runes.length;
    if (dot > 0 && extRunes <= 10) {
      final keep = maxFileNameLength - extRunes;
      return String.fromCharCodes(runes.take(keep)) + ext;
    }
    return String.fromCharCodes(runes.take(maxFileNameLength));
  }

  /// [name] with its extension replaced by [extension] (no dot), for example
  /// `photo.webp` → `photo.jpg`. A name without an extension gets one.
  static String withExtension(String name, String extension) {
    final dot = name.lastIndexOf('.');
    final base = dot > 0 && name.length - dot <= 6
        ? name.substring(0, dot)
        : name;
    return '$base.$extension';
  }
}
