import 'dart:io';
import 'dart:isolate';

import '../domain/pdf_export_error.dart';

/// The operating system's "no space left on device" (ENOSPC).
const int _noSpaceErrorCode = 28;

/// Whether [error] is an isolate that ran out of memory. When its heap is
/// exhausted the error comes back as a [RemoteError] with the text "Out of
/// memory", not as an [OutOfMemoryError] (seen on the phone, Q-64).
bool isIsolateOutOfMemory(Object error) =>
    error is RemoteError &&
    error.toString().toLowerCase().startsWith('out of memory');

/// The export error that [error] stands for (`02_FEATURES.md` §13, owner
/// Q-57): an export error stays itself; out of memory (also from the
/// builder's isolate) is E-PDF-501; storage full while writing is E-PDF-504;
/// anything else is E-PDF-505.
PdfExportError pdfExportErrorFor(Object error) {
  if (isIsolateOutOfMemory(error)) {
    return const PdfExportError(PdfExportErrorKind.outOfMemory);
  }
  return switch (error) {
    PdfExportError() => error,
    OutOfMemoryError() => const PdfExportError(PdfExportErrorKind.outOfMemory),
    FileSystemException(osError: OSError(errorCode: _noSpaceErrorCode)) =>
      const PdfExportError(PdfExportErrorKind.storageFull),
    _ => const PdfExportError(PdfExportErrorKind.other),
  };
}
