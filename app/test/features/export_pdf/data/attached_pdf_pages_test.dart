import 'dart:convert';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/attachments/domain/stored_attachment.dart';
import 'package:health_journal/features/export_pdf/data/attachment_appendix_loader.dart';
import 'package:health_journal/features/export_pdf/data/export_failure.dart';
import 'package:health_journal/features/export_pdf/data/export_rasterizer.dart';
import 'package:health_journal/features/export_pdf/data/report_builder.dart';
import 'package:health_journal/features/export_pdf/data/report_fonts.dart';
import 'package:health_journal/features/export_pdf/domain/attached_page_limit.dart';
import 'package:health_journal/features/export_pdf/domain/report_appendix.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/english_report_texts.dart';

/// A PDF of [pages] pages, made here.
Future<Uint8List> _pdf(int pages) {
  final document = pw.Document();
  for (var i = 0; i < pages; i++) {
    document.addPage(pw.Page(build: (_) => pw.Text('Page ${i + 1}')));
  }
  return document.save();
}

int _pagesOf(Uint8List pdf) =>
    RegExp(r'/Type\s*/Page(?![a-zA-Z])').allMatches(latin1.decode(pdf)).length;

/// One call of the renderer.
typedef _Call = ({double dpi, List<int>? pages});

/// Renders as many see-through pages as the PDF has, and notes every call.
class _Renderer implements ExportRasterizer {
  final List<_Call> calls = [];

  /// The calls that make pages for the report.
  Iterable<_Call> get full =>
      calls.where((c) => c.dpi == AttachmentAppendixLoader.dpi);

  @override
  Stream<PageBitmap> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) async* {
    calls.add((dpi: dpi, pages: pages));
    final all = _pagesOf(pdf);
    for (final _ in pages ?? List.generate(all, (i) => i)) {
      yield PageBitmap(30, 40, Uint8List(30 * 40 * 4));
    }
  }
}

ReportAttachmentSlot _slot(String id, {bool pdf = true}) =>
    ReportAttachmentSlot(
      attachmentId: id,
      fileName: id,
      mimeType: pdf ? 'application/pdf' : 'image/png',
      sizeBytes: 100,
      dataMissing: false,
      caption: TextUnit(
        id: 'cap-$id',
        text: id,
        style: ReportTextStyle.muted,
        widthPt: ReportPage.contentWidthPt,
      ),
    );

ReportPlan _plan(List<ReportAttachmentSlot> slots) =>
    ReportPlan(footerPattern: 'Page {page} of {pages}', elements: slots);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ReportAppendix> load(
    List<ReportAttachmentSlot> slots,
    Map<String, Uint8List> files,
    _Renderer renderer, [
    Map<String, int?> stored = const {},
  ]) => AttachmentAppendixLoader(
    rasterizer: renderer,
    load: (id) async =>
        StoredAttachment(id: id, fileName: id, mimeType: 'x', bytes: files[id]),
  ).load(_plan(slots), const EnglishReportTexts(), stored);

  test('REG-MT-PDF-02-1 the pages of an attached PDF reach the report as JPEG, '
      'on white, so none is unpacked to raw pixels', () async {
    final slots = [_slot('d')];
    final appendix = await load(slots, {'d': await _pdf(30)}, _Renderer());

    final images = [for (final page in appendix['d']!) page.image!];
    expect(images, hasLength(30));
    for (final image in images) {
      expect(image.sublist(0, 2), [0xFF, 0xD8]);
    }
    // A see-through pixel comes out white.
    final codec = await ui.instantiateImageCodec(images.first);
    final decoded = (await codec.getNextFrame()).image;
    final pixels = (await decoded.toByteData())!;
    expect(pixels.getUint8(0), greaterThan(250));
    expect(pixels.getUint8(1), greaterThan(250));
    expect(pixels.getUint8(2), greaterThan(250));
    decoded.dispose();
    codec.dispose();

    final report = latin1.decode(
      await const ReportBuilder().build(
        plan: _plan(slots),
        slices: const [],
        fonts: await ReportFonts.load(rootBundle),
        appendix: appendix,
      ),
    );
    expect('/DCTDecode'.allMatches(report), hasLength(30));
    expect(report, isNot(contains('/SMask')));
  });

  test('REG-MT-PDF-02-2 pages are asked from the renderer a few at a time, '
      'each page once and in order', () async {
    final renderer = _Renderer();
    await load([_slot('d')], {'d': await _pdf(10)}, renderer);

    expect(renderer.full.map((c) => c.pages), [
      [0, 1, 2, 3],
      [4, 5, 6, 7],
      [8, 9],
    ]);
  });

  test('UT-PDF-18 exactly 100 attached PDF pages are all included; photos do '
      'not count', () async {
    final photo = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
      'hgGAWjR9awAAAABJRU5ErkJggg==',
    );
    final appendix = await load(
      [_slot('a'), _slot('b'), _slot('p', pdf: false)],
      {'a': await _pdf(60), 'b': await _pdf(40), 'p': photo},
      _Renderer(),
    );

    expect(appendix['a'], hasLength(60));
    expect(appendix['b'], hasLength(40));
    expect(appendix['p']!.single.image, photo);
  });

  test('UT-PDF-18 101 pages in two PDFs: the warning comes before any page of '
      'the report is made', () async {
    final renderer = _Renderer();
    await expectLater(
      load(
        [_slot('a'), _slot('b')],
        {'a': await _pdf(60), 'b': await _pdf(41)},
        renderer,
      ),
      throwsA(isA<TooManyAttachedPages>()),
    );

    // Only the tiny counting pass ran, so no rendered page is kept.
    expect(renderer.full, isEmpty);
    expect(renderer.calls.map((c) => c.dpi), [4, 4]);
  });

  test('UT-PDF-18 stored page counts are used: above 100 nothing is read, and '
      'they add to the counted ones', () async {
    final renderer = _Renderer();
    await expectLater(
      load([_slot('scan')], {}, renderer, {'scan': 101}),
      throwsA(isA<TooManyAttachedPages>()),
    );
    expect(renderer.calls, isEmpty);

    await expectLater(
      load(
        [_slot('chosen'), _slot('scan')],
        {'chosen': await _pdf(41)},
        renderer,
        {'chosen': null, 'scan': 60},
      ),
      throwsA(isA<TooManyAttachedPages>()),
    );
    expect(renderer.calls.map((c) => c.dpi), [4]);

    // A stored count is not counted again.
    final second = _Renderer();
    await load([_slot('scan')], {'scan': await _pdf(2)}, second, {'scan': 2});
    expect(second.calls.map((c) => c.dpi), [150]);
  });

  test('UT-PDF-19 out of memory, also from the builder isolate, is E-PDF-501; '
      'any other isolate error is E-PDF-505', () {
    String code(Object error) => pdfExportErrorFor(error).code;

    expect(code(const OutOfMemoryError()), 'E-PDF-501');
    expect(code(RemoteError('Out of memory', '')), 'E-PDF-501');
    expect(code(RemoteError('Bad state: no element', '')), 'E-PDF-505');
  });
}
