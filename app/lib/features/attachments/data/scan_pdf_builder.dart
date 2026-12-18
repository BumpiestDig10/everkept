import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/attachment_rules.dart';

/// One page for [buildScanPdf]. Plain data, so it can go to an isolate.
final class ScanPdfPage {
  /// Creates a page from [jpeg] turned clockwise by [quarterTurns] × 90°.
  const ScanPdfPage({required this.jpeg, required this.quarterTurns});

  /// The photo.
  final Uint8List jpeg;

  /// 0, 1, 2 or 3.
  final int quarterTurns;
}

/// Builds one PDF from the scanned pages, in the given order: one A4 page per
/// photo, the photo fitted inside the page and centred. A turned photo is
/// rotated in its pixels first. A top-level function with no shared state, so
/// it can run in `Isolate.run` (C-10).
Future<Uint8List> buildScanPdf(List<ScanPdfPage> pages) async {
  final document = pw.Document();
  for (final page in pages) {
    var jpeg = page.jpeg;
    if (page.quarterTurns % 4 != 0) {
      final decoded = img.decodeJpg(jpeg);
      if (decoded == null) throw const FormatException('not a JPEG');
      final turned = img.copyRotate(
        decoded,
        angle: 90 * (page.quarterTurns % 4),
      );
      jpeg = img.encodeJpg(turned, quality: AttachmentRules.jpegQuality);
    }
    final image = pw.MemoryImage(jpeg);
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) =>
            pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
      ),
    );
  }
  return document.save();
}
