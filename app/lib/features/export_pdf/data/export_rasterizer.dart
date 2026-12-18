import 'dart:typed_data';

import 'package:printing/printing.dart';

/// One rendered PDF page: raw RGBA pixels.
final class PageBitmap {
  /// Creates a page of [width] x [height] pixels.
  const PageBitmap(this.width, this.height, this.rgba);

  /// Width in pixels.
  final int width;

  /// Height in pixels.
  final int height;

  /// 4 bytes per pixel, red first.
  final Uint8List rgba;
}

/// Renders PDF pages to pixels, for attached PDFs and the preview. The real
/// one is `Printing.raster`; tests replace it.
abstract interface class ExportRasterizer {
  /// Renders [pages] (0-based; all pages when `null`) of [pdf] at [dpi]. The
  /// stream ends with an error when the PDF cannot be read.
  Stream<PageBitmap> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  });
}

/// The `printing` package's renderer (`04_ARCHITECTURE.md` section 1).
class PrintingExportRasterizer implements ExportRasterizer {
  /// Creates the rasterizer.
  const PrintingExportRasterizer();

  @override
  Stream<PageBitmap> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) => Printing.raster(
    pdf,
    pages: pages,
    dpi: dpi,
  ).map((page) => PageBitmap(page.width, page.height, page.pixels));
}
