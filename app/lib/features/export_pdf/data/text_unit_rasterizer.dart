import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../core/logging/log.dart';
import '../domain/pdf_export_error.dart';
import '../domain/pdf_safe_text.dart';
import '../domain/rasterized_slice.dart';
import '../domain/report_plan.dart';

/// Turns a drawn image into PNG bytes; null means it failed.
typedef PngEncoder = Future<Uint8List?> Function(ui.Image image);

/// Step 2 of the PDF (D-39): draws every text unit that is not PDF-safe as
/// images with the phone's own text engine and system fonts
/// (`02_FEATURES.md` §13.1). `dart:ui` painting needs the UI isolate.
class TextUnitRasterizer {
  /// Creates a rasterizer. [encodePng] is replaced only by tests.
  const TextUnitRasterizer({this._encodePng = _toPng});

  /// Pixels per PDF point (about 288 dpi).
  static const double scale = 4;

  /// The most text lines in one slice, so a page can break between slices.
  static const int linesPerSlice = 10;

  final PngEncoder _encodePng;

  /// Rasterizes the unsafe units among [units], in order. [onProgress] gets
  /// the number of unsafe units done and their total, first with 0 done. Any
  /// failure throws [PdfExportError] E-PDF-502 and no slices are returned.
  Future<List<RasterizedSlice>> rasterize(
    Iterable<TextUnit> units, {
    void Function(int done, int total)? onProgress,
  }) async {
    final unsafe = [
      for (final unit in units)
        if (!isPdfSafe(unit.text)) unit,
    ];
    final slices = <RasterizedSlice>[];
    onProgress?.call(0, unsafe.length);
    for (var i = 0; i < unsafe.length; i++) {
      // Let the progress screen draw between two units.
      await Future<void>.delayed(Duration.zero);
      try {
        slices.addAll(await _rasterizeUnit(unsafe[i]));
      } catch (error) {
        // Errors too (for example out of memory): never a half-made PDF.
        Log.e('pdf', 'E-PDF-502', error);
        throw const PdfExportError(PdfExportErrorKind.textImageFailed);
      }
      onProgress?.call(i + 1, unsafe.length);
    }
    return slices;
  }

  Future<List<RasterizedSlice>> _rasterizeUnit(TextUnit unit) async {
    final paragraph = _layOut(unit);
    try {
      final lines = paragraph.computeLineMetrics();
      // The top of every slice, then the bottom of the paragraph, so the
      // slice heights add up to the paragraph height.
      final edges = <double>[
        0,
        for (var i = linesPerSlice; i < lines.length; i += linesPerSlice)
          _lineTop(lines[i]),
        paragraph.height,
      ];
      return [
        for (var i = 0; i < edges.length - 1; i++)
          RasterizedSlice(
            unitId: unit.id,
            sliceIndex: i,
            pngBytes: await _paint(
              paragraph,
              unit.widthPt,
              edges[i],
              edges[i + 1] - edges[i],
            ),
            widthPt: unit.widthPt,
            heightPt: edges[i + 1] - edges[i],
          ),
      ];
    } finally {
      paragraph.dispose();
    }
  }

  static double _lineTop(ui.LineMetrics line) => line.baseline - line.ascent;

  static ui.Paragraph _layOut(TextUnit unit) {
    final style = unit.style;
    // Left-to-right paragraphs; right-to-left runs such as Urdu are ordered
    // by the engine. No font family: the phone's system fonts.
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(textDirection: ui.TextDirection.ltr),
          )
          ..pushStyle(
            ui.TextStyle(
              color: ui.Color(style.colorArgb),
              fontSize: style.sizePt,
              fontWeight: style.bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
            ),
          )
          ..addText(unit.text);
    return builder.build()
      ..layout(ui.ParagraphConstraints(width: unit.widthPt));
  }

  Future<Uint8List> _paint(
    ui.Paragraph paragraph,
    double widthPt,
    double topPt,
    double heightPt,
  ) async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..scale(scale)
      ..clipRect(ui.Rect.fromLTWH(0, 0, widthPt, heightPt))
      ..drawParagraph(paragraph, ui.Offset(0, -topPt));
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(
        math.max(1, (widthPt * scale).round()),
        math.max(1, (heightPt * scale).round()),
      );
      try {
        final bytes = await _encodePng(image);
        if (bytes == null) throw StateError('no PNG bytes');
        return bytes;
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  static Future<Uint8List?> _toPng(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
