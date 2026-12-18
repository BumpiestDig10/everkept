import 'dart:typed_data';

import 'package:printing/printing.dart';

/// One rendered PDF page: raw RGBA pixels.
final class RasterPage {
  /// Creates a page of [width] × [height] pixels.
  const RasterPage(this.width, this.height, this.rgba);

  /// Width in pixels.
  final int width;

  /// Height in pixels.
  final int height;

  /// 4 bytes per pixel, red first.
  final Uint8List rgba;
}

/// Renders PDF pages to pixels. The real one is `Printing.raster`; tests
/// replace it.
abstract interface class PdfRasterizer {
  /// Renders [pages] (0-based; all pages when `null`) of [pdf] at [dpi]. The
  /// stream ends with an error when the PDF cannot be read (damaged or
  /// password protected) or a page does not exist.
  Stream<RasterPage> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  });
}

/// The `printing` package's renderer (`04_ARCHITECTURE.md` §1: only
/// `Printing.raster`).
class PrintingPdfRasterizer implements PdfRasterizer {
  /// Creates the rasterizer.
  const PrintingPdfRasterizer();

  @override
  Stream<RasterPage> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) => Printing.raster(
    pdf,
    pages: pages,
    dpi: dpi,
  ).map((page) => RasterPage(page.width, page.height, page.pixels));
}
