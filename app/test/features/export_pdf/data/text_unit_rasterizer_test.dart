import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/data/text_unit_rasterizer.dart';
import 'package:health_journal/features/export_pdf/domain/pdf_export_error.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';

TextUnit _unit(String id, String text, {double widthPt = 515}) =>
    TextUnit(id: id, text: text, style: ReportTextStyle.body, widthPt: widthPt);

/// [count] short Hindi lines.
String _lines(int count) => List.filled(count, 'दर्द').join('\n');

double _paragraphHeight(TextUnit unit) {
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(textDirection: ui.TextDirection.ltr),
        )
        ..pushStyle(ui.TextStyle(fontSize: unit.style.sizePt))
        ..addText(unit.text);
  final paragraph = builder.build()
    ..layout(ui.ParagraphConstraints(width: unit.widthPt));
  final height = paragraph.height;
  paragraph.dispose();
  return height;
}

Future<(int, int)> _pngSize(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final image = (await codec.getNextFrame()).image;
  final size = (image.width, image.height);
  image.dispose();
  codec.dispose();
  return size;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('UT-PDF-11 a 25-line unsafe unit becomes 3 slices of 10, 10 and 5 '
      'lines, 4 pixels per point', () async {
    final unit = _unit('u1', _lines(25), widthPt: 200);
    final slices = await const TextUnitRasterizer().rasterize([unit]);

    expect(slices.map((s) => s.sliceIndex), [0, 1, 2]);
    expect(slices.map((s) => s.unitId).toSet(), {'u1'});
    final total = slices.fold(0.0, (sum, s) => sum + s.heightPt);
    expect(total, closeTo(_paragraphHeight(unit), 0.001));
    // Equal lines: the heights are in the ratio 10 : 10 : 5.
    expect(slices[1].heightPt, closeTo(slices[0].heightPt, 0.001));
    expect(slices[2].heightPt, closeTo(slices[0].heightPt / 2, 0.001));
    for (final slice in slices) {
      expect(slice.widthPt, 200);
      final (width, height) = await _pngSize(slice.pngBytes);
      expect(width, 800);
      expect(height, (slice.heightPt * 4).round());
    }
  });

  test(
    'UT-PDF-11 only unsafe units are drawn, in order, with progress',
    () async {
      final progress = <(int, int)>[];
      final slices = await const TextUnitRasterizer().rasterize([
        _unit('a', 'Plain English'),
        _unit('b', 'Dolo 650 सुबह'),
        _unit('c', 'Fine'),
        _unit('d', _lines(10)),
      ], onProgress: (done, total) => progress.add((done, total)));

      expect(slices.map((s) => (s.unitId, s.sliceIndex)), [('b', 0), ('d', 0)]);
      expect(progress, [(0, 2), (1, 2), (2, 2)]);
    },
  );

  test('UT-PDF-11 nothing unsafe, nothing drawn', () async {
    final progress = <(int, int)>[];
    final slices = await const TextUnitRasterizer().rasterize([
      _unit('a', 'Plain English'),
    ], onProgress: (done, total) => progress.add((done, total)));

    expect(slices, isEmpty);
    expect(progress, [(0, 0)]);
  });

  test('UT-PDF-11 any failure is E-PDF-502 and returns no slices', () async {
    var calls = 0;
    for (final encoder in <PngEncoder>[
      (_) async => null,
      (_) async => throw StateError('boom'),
      // The first image works, the second fails.
      (_) async => ++calls == 1 ? Uint8List(1) : null,
    ]) {
      await expectLater(
        TextUnitRasterizer(encodePng: encoder)
            .rasterize([_unit('a', 'सिर'), _unit('b', 'दर्द')]),
        throwsA(
          isA<PdfExportError>().having((e) => e.code, 'code', 'E-PDF-502'),
        ),
      );
    }
  });
}
