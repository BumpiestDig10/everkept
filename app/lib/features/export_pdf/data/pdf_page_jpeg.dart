import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'export_rasterizer.dart';

/// The JPEG quality of the pages of attached PDFs (owner, Q-64).
const int pdfPageJpegQuality = 90;

/// A rendered PDF page, put on white, as a JPEG. The `pdf` package puts a
/// JPEG into the report as it is; a PNG it would unpack to raw pixels and keep
/// until the file is saved, which ran out of memory (Q-64). The encoding runs
/// off the UI thread (C-10).
Future<Uint8List> pdfPageJpeg(PageBitmap page) =>
    _offUiThread(page.width, page.height, page.rgba);

// A function of plain values, so the isolate's closure captures nothing else.
Future<Uint8List> _offUiThread(int width, int height, Uint8List rgba) =>
    Isolate.run(() => _encode(width, height, rgba));

Uint8List _encode(int width, int height, Uint8List rgba) {
  final rgb = Uint8List(width * height * 3);
  for (var pixel = 0; pixel < width * height; pixel++) {
    // The colours are premultiplied by alpha, so white shows through by
    // adding what the alpha leaves.
    final white = 255 - rgba[pixel * 4 + 3];
    for (var channel = 0; channel < 3; channel++) {
      final value = rgba[pixel * 4 + channel] + white;
      rgb[pixel * 3 + channel] = value > 255 ? 255 : value;
    }
  }
  return img.encodeJpg(
    img.Image.fromBytes(
      width: width,
      height: height,
      bytes: rgb.buffer,
      numChannels: 3,
    ),
    quality: pdfPageJpegQuality,
  );
}
