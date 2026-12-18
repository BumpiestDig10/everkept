import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/data/export_rasterizer.dart';
import 'package:health_journal/features/attachments/domain/stored_attachment.dart';
import 'package:health_journal/features/export_pdf/data/attachment_appendix_loader.dart';
import 'package:health_journal/features/export_pdf/data/report_builder.dart';
import 'package:health_journal/features/export_pdf/data/report_fonts.dart';
import 'package:health_journal/features/export_pdf/data/text_unit_rasterizer.dart';
import 'package:health_journal/features/export_pdf/domain/report_appendix.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';

import '../domain/english_report_texts.dart';

const _texts = EnglishReportTexts();
const _protected =
    'Password-protected PDF, not included. View it in the Everkept app.';
const _unreadable = "Attachment could not be included (file can't be read)";

/// What the fake renderer does with a "PDF": its text says how many pages it
/// has ("pages:3"); anything else fails, as a damaged or protected file does.
class _FakeRasterizer implements ExportRasterizer {
  final List<double> dpis = [];

  @override
  Stream<PageBitmap> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) async* {
    dpis.add(dpi);
    final count = RegExp(r'pages:(\d+)').firstMatch(latin1.decode(pdf));
    if (count == null) throw StateError('cannot read');
    final all = int.parse(count[1]!);
    for (final i in pages ?? [for (var i = 0; i < all; i++) i]) {
      if (i >= all) throw StateError('no page $i');
      yield PageBitmap(30, 40, Uint8List(30 * 40 * 4));
    }
  }
}

Uint8List _bytes(String text) => Uint8List.fromList(latin1.encode(text));

ReportAttachmentSlot _slot(
  String id, {
  String name = 'a.jpg',
  bool pdf = false,
  bool dataMissing = false,
}) => ReportAttachmentSlot(
  attachmentId: id,
  fileName: name,
  mimeType: pdf ? 'application/pdf' : 'image/png',
  sizeBytes: 100,
  dataMissing: dataMissing,
  caption: TextUnit(
    id: 'cap-$id',
    text: '$name · Photo · Food: tea · 1 Nov 2026',
    style: ReportTextStyle.muted,
    widthPt: ReportPage.contentWidthPt,
  ),
);

/// A report of one text page and then the appendix of [slots].
ReportPlan _planOf(List<ReportAttachmentSlot> slots) => ReportPlan(
  footerPattern: 'Page {page} of {pages}',
  elements: [
    const ReportText(
      unit: TextUnit(
        id: 't',
        text: 'Body',
        style: ReportTextStyle.body,
        widthPt: ReportPage.contentWidthPt,
      ),
    ),
    const ReportPageBreak(),
    const ReportHeading(
      section: ReportSection.appendix,
      level: 1,
      unit: TextUnit(
        id: 'h',
        text: 'Attachments',
        style: ReportTextStyle.heading,
        widthPt: ReportPage.contentWidthPt,
      ),
    ),
    ...slots,
  ],
);

/// A [width] × [height] PNG.
Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF3366AA), ui.BlendMode.src);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

int _pageCount(Uint8List pdf) =>
    RegExp(r'/Type\s*/Page(?![a-zA-Z])').allMatches(latin1.decode(pdf)).length;

/// The width and height, in points, of every picture drawn on the pages, in
/// order: the size in the matrix in front of each image's `Do`.
List<(double, double)> _drawnImages(Uint8List pdf) {
  final raw = latin1.decode(pdf);
  final sizes = <(double, double)>[];
  for (final match in RegExp(r'stream\r?\n').allMatches(raw)) {
    if (raw.substring(0, match.start).endsWith('end')) continue;
    final end = raw.indexOf('endstream', match.end);
    var content = raw.substring(match.end, end);
    try {
      content = latin1.decode(zlib.decode(pdf.sublist(match.end, end)));
    } on FormatException {
      // A short stream is stored uncompressed.
    }
    for (final drawn in RegExp(
      r'([\d.]+) 0 0 ([\d.]+) -?[\d.]+ -?[\d.]+ cm\s+/I\d+ Do',
    ).allMatches(content)) {
      sizes.add((double.parse(drawn[1]!), double.parse(drawn[2]!)));
    }
  }
  return sizes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ReportFonts fonts;
  late Uint8List tall;
  late Uint8List wide;
  setUpAll(() async {
    fonts = await ReportFonts.load(rootBundle);
    tall = await _png(300, 3000);
    wide = await _png(3000, 200);
  });

  /// Loads [slots] from [files]: a missing id has no stored attachment; a
  /// value that is not bytes is thrown.
  Future<ReportAppendix> load(
    List<ReportAttachmentSlot> slots,
    Map<String, Object> files, [
    ExportRasterizer? rasterizer,
  ]) => AttachmentAppendixLoader(
    rasterizer: rasterizer ?? _FakeRasterizer(),
    load: (id) async {
      final file = files[id];
      if (file == null) return null;
      if (file is! Uint8List) throw file;
      return StoredAttachment(id: id, fileName: id, mimeType: 'x', bytes: file);
    },
  ).load(_planOf(slots), _texts);

  Future<Uint8List> build(
    List<ReportAttachmentSlot> slots,
    ReportAppendix appendix,
  ) async {
    final plan = _planOf(slots);
    final slices = await const TextUnitRasterizer().rasterize(
      reportUnits(plan, appendix),
    );
    return const ReportBuilder().build(
      plan: plan,
      slices: slices,
      fonts: fonts,
      appendix: appendix,
    );
  }

  test('UT-PDF-04 the appendix has one page per image and PDF page', () async {
    final slots = [
      _slot('i1'),
      _slot('d', name: 'report.pdf', pdf: true),
      _slot('i2'),
    ];
    final rasterizer = _FakeRasterizer();
    final appendix = await load(slots, {
      'i1': tall,
      'd': _bytes('pages:3'),
      'i2': wide,
    }, rasterizer);

    // The pages are counted first (Q-64), then rendered for the report.
    expect(rasterizer.dpis, [4, 150]);
    // One page of text, then 1 + 3 + 1 appendix pages.
    final pdf = await build(slots, appendix);
    expect(_pageCount(pdf), 1 + 5);

    // Every picture is really drawn, scaled to its page with its own shape.
    final sizes = _drawnImages(pdf);
    expect(sizes, hasLength(5));
    for (final (width, height) in sizes) {
      expect(width, inInclusiveRange(40, ReportPage.contentWidthPt + 0.01));
      expect(height, inInclusiveRange(30, ReportPage.heightPt - 80));
    }
    expect(sizes.first.$2 / sizes.first.$1, closeTo(10, 0.01));
    expect(sizes.last.$1 / sizes.last.$2, closeTo(15, 0.01));
    expect(sizes.first.$2, greaterThan(600));
    expect(sizes.last.$1, closeTo(ReportPage.contentWidthPt, 0.01));
  });

  test('UT-PDF-04 every page of an attached PDF has the caption with its page '
      'number; an image has the caption alone', () async {
    final slots = [_slot('i'), _slot('d', name: 'report.pdf', pdf: true)];
    final appendix = await load(slots, {'i': tall, 'd': _bytes('pages:3')});

    expect(appendix['i']!.map((p) => p.caption.text), [slots[0].caption.text]);
    final base = slots[1].caption.text;
    expect(appendix['d']!.map((p) => p.caption.text), [
      '$base · Page 1 of 3',
      '$base · Page 2 of 3',
      '$base · Page 3 of 3',
    ]);
    expect(
      [...appendix['i']!, ...appendix['d']!].map((p) => p.note),
      everyElement(isNull),
    );
    final ids = reportUnits(_planOf(slots), appendix).map((u) => u.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids, containsAll(['t', 'h', 'cap-i', 'cap-d-p1', 'cap-d-p3']));
    expect(ids, isNot(contains('cap-d')));
  });

  test(
    'UT-PDF-07 a protected PDF gets a caption-only page, no crash',
    () async {
      final slots = [_slot('d', name: 'locked.pdf', pdf: true), _slot('i')];
      final appendix = await load(slots, {
        'd': _bytes('%PDF-1.7 trailer << /Root 1 0 R /Encrypt 12 0 R >>'),
        'i': tall,
      });

      final page = appendix['d']!.single;
      expect(page.image, isNull);
      expect(page.note!.text, _protected);
      expect(page.caption.text, slots[0].caption.text);
      expect(_pageCount(await build(slots, appendix)), 3);
    },
  );

  test('UT-PDF-07 a missing or damaged file says it cannot be read, and the '
      'rest of the PDF is made', () async {
    final slots = [
      _slot('flagged', dataMissing: true),
      _slot('gone'),
      _slot('fails'),
      _slot('badImage'),
      _slot('badPdf', pdf: true),
      _slot('noPages', pdf: true),
      _slot('empty'),
      _slot('good'),
    ];
    final appendix = await load(slots, {
      'flagged': tall,
      'fails': Exception('cannot decrypt'),
      'badImage': _bytes('not an image'),
      'badPdf': _bytes('%PDF-1.7 damaged'),
      'noPages': _bytes('pages:0'),
      'empty': Uint8List(0),
      'good': tall,
    });

    for (final slot in slots.take(slots.length - 1)) {
      final page = appendix[slot.attachmentId]!.single;
      expect(page.note?.text, _unreadable, reason: slot.attachmentId);
      expect(page.image, isNull, reason: slot.attachmentId);
    }
    expect(appendix['good']!.single.image, tall);
    expect(_pageCount(await build(slots, appendix)), 1 + slots.length);
  });

  test('UT-PDF-07 running out of memory is not hidden as a bad file', () async {
    await expectLater(
      load([_slot('i')], {'i': const OutOfMemoryError()}),
      throwsA(isA<OutOfMemoryError>()),
    );
  });

  test('a Hindi file name makes the caption an image, and a long caption '
      'still leaves one page per picture', () async {
    final slots = [
      _slot('h', name: 'रिपोर्ट.jpg'),
      _slot('long', name: List.filled(150, 'long caption').join(' ')),
    ];
    final appendix = await load(slots, {'h': tall, 'long': wide});

    expect(_pageCount(await build(slots, appendix)), 3);
  });
}
