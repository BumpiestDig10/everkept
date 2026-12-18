/// Why a PDF could not be made (`04_ARCHITECTURE.md` §8, E-PDF-5xx). No PDF
/// file exists after any of these.
enum PdfExportErrorKind {
  /// The app ran out of memory (E-PDF-501).
  outOfMemory,

  /// A text unit could not be drawn as an image (E-PDF-502).
  textImageFailed,

  /// Text that is not PDF-safe reached the PDF builder, which refused to make
  /// a file (E-PDF-503).
  unsafeTextInPdf,

  /// The phone's storage is full while the temp file is written (E-PDF-504).
  storageFull,

  /// Any other failure (E-PDF-505).
  other,
}

/// A failed PDF export. It never holds user content.
final class PdfExportError implements Exception {
  /// Creates an error of [kind].
  const PdfExportError(this.kind);

  /// What failed.
  final PdfExportErrorKind kind;

  /// The code, for example `E-PDF-502`.
  String get code => switch (kind) {
    PdfExportErrorKind.outOfMemory => 'E-PDF-501',
    PdfExportErrorKind.textImageFailed => 'E-PDF-502',
    PdfExportErrorKind.unsafeTextInPdf => 'E-PDF-503',
    PdfExportErrorKind.storageFull => 'E-PDF-504',
    PdfExportErrorKind.other => 'E-PDF-505',
  };

  @override
  String toString() => 'PdfExportError($code)';
}
