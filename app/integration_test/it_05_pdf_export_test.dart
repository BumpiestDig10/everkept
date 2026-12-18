import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/stored_attachment.dart';
import 'package:health_journal/features/attachments/ui/attachment_label_texts.dart';
import 'package:health_journal/features/export_pdf/data/attachment_appendix_loader.dart';
import 'package:health_journal/features/export_pdf/data/export_request.dart';
import 'package:health_journal/features/export_pdf/data/export_session.dart';
import 'package:health_journal/features/export_pdf/data/export_temp_store.dart';
import 'package:health_journal/features/export_pdf/data/pdf_export_service.dart';
import 'package:health_journal/features/export_pdf/data/report_builder.dart';
import 'package:health_journal/features/export_pdf/data/report_fonts.dart';
import 'package:health_journal/features/export_pdf/data/text_unit_rasterizer.dart';
import 'package:health_journal/features/export_pdf/domain/report_appendix.dart';
import 'package:health_journal/features/export_pdf/domain/report_input.dart';
import 'package:health_journal/features/export_pdf/ui/arb_report_texts.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/timeline/domain/timeline_builder.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';
import 'package:health_journal/features/timeline/ui/arb_timeline_texts.dart';
import 'package:health_journal/l10n/app_localizations_en.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:timezone/data/latest.dart' as tz_data;

/// IT-05 (`10_TEST_PLAN.md`): on the phone, a PDF export with an image and a
/// PDF attachment produces a file > 0 bytes, and the temp folder is empty
/// afterwards; also with a PDF of exactly 100 pages, all of them in the
/// appendix (Q-64). It uses the real renderer, fonts, builder and temp folder;
/// the records are fake ones made here, so the journal on the phone is not
/// read or changed. The save dialog is replaced by a check of the file. Run
/// with:
/// `flutter test integration_test/it_05_pdf_export_test.dart -d DEVICE_ID`
Future<Uint8List> _png() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF3366AA), ui.BlendMode.src);
  final image = await recorder.endRecording().toImage(600, 400);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// A PDF of [pages] pages, each full of text.
Future<Uint8List> _pdf(int pages) {
  final document = pw.Document();
  for (var i = 1; i <= pages; i++) {
    document.addPage(
      pw.Page(
        build: (_) => pw.Column(
          children: [
            for (var line = 1; line <= 40; line++)
              pw.Text('Page $i, line $line: made-up text for the test.'),
          ],
        ),
      ),
    );
  }
  return document.save();
}

/// Exports one day with a photo and a PDF of [pdfPages] pages attached, and
/// checks the file and the temp folder.
Future<void> _export(int pdfPages) async {
  tz_data.initializeTimeZones();
  final zone = ZoneRef.iana('Asia/Kolkata');
  final temp = await TempFiles.create();
  await temp.sweep();
  final files = {'image': await _png(), 'document': await _pdf(pdfPages)};
  final l10n = AppLocalizationsEn();
  final texts = ArbReportTexts(
    l10n,
    base: ArbTimelineTexts(l10n),
    labelNames: {
      for (final label in AttachmentLabel.values)
        label: attachmentLabelText(l10n, label),
    },
  );
  ReportAttachment attachment(String id, String name, String mime) =>
      ReportAttachment(
        id: id,
        fileName: name,
        label: AttachmentLabel.photo,
        mimeType: mime,
        sizeBytes: files[id]!.length,
      );
  final created = DateTime.utc(2026, 11, 15).millisecondsSinceEpoch;
  final records = TimelineRecords(
    food: [
      FoodEntry(
        id: 'f1',
        profileId: 'p1',
        content: FoodEntryInput(
          description: 'दाल → rice',
          start: EventTime.approx(
            localDate: '2026-11-15',
            minute: 13 * 60,
            zone: zone,
          ),
        ),
        createdUtcMs: created,
        updatedUtcMs: created,
      ),
    ],
  );
  ReportAppendix? appendix;
  final loader = AttachmentAppendixLoader(
    load: (id) async =>
        StoredAttachment(id: id, fileName: id, mimeType: '', bytes: files[id]),
  );
  final store = AppExportTempStore(temp);
  final service = PdfExportService(
    loadData: (request) async => ReportData(
      ReportInput(
        profile: const Profile(id: 'p1', name: 'Test Person'),
        timeline: TimelineBuilder(texts: texts).build(
          records: records,
          profileId: 'p1',
          startDate: request.startDate,
          lengthDays: request.lengthDays,
          categories: request.categories,
          displayZone: zone,
        ),
        records: records,
        medicines: const [],
        categories: request.categories,
        includeAttachments: true,
        zone: zone,
        generatedAtUtcMs: request.generatedAtUtcMs,
        texts: texts,
        attachmentsByRecord: {
          'f1': [
            attachment('image', 'photo.png', 'image/png'),
            attachment('document', 'रिपोर्ट.pdf', 'application/pdf'),
          ],
        },
      ),
    ),
    loadAppendix: (plan, words, counts) async =>
        appendix = await loader.load(plan, words, counts),
    rasterize: const TextUnitRasterizer().rasterize,
    build: (plan, slices, pages) async => const ReportBuilder().build(
      plan: plan,
      slices: slices,
      fonts: await ReportFonts.load(rootBundle),
      appendix: pages,
    ),
    store: store,
  );

  final session = await service.create(
    ExportRequest(
      profileId: 'p1',
      startDate: '2026-11-15',
      lengthDays: 1,
      categories: TimelineCategory.all,
      includeTimeline: true,
      includeAttachments: true,
      zone: zone,
      generatedAtUtcMs: DateTime.utc(2026, 11, 16).millisecondsSinceEpoch,
      texts: texts,
      visitLabel: (_) => '',
    ),
    onStage: (_) {},
    confirmLarge: (_) async => true,
    confirmWithoutAttachments: () async => false,
    isCancelled: () => false,
  );

  // The image has one page, the real renderer gives the PDF all of its own.
  expect(appendix!['image']!.single.image, isNotNull);
  expect(appendix!['document'], hasLength(pdfPages));
  expect(appendix!['document']!.map((p) => p.note), everyElement(isNull));

  var length = 0;
  final result = await session!.deliver((path, fileName) async {
    length = await File(path).length();
    expect(fileName, 'Everkept_TestPerson_2026-11-15_to_2026-11-15.pdf');
  });
  expect(result, DeliverResult.done);
  expect(length, greaterThan(0));
  await session.close();
  expect(temp.root.listSync(), isEmpty);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-05 a PDF export with an image and a PDF attachment', (
    tester,
  ) async {
    await tester.runAsync(() => _export(2));
  });

  testWidgets('IT-05 a PDF export with an attached PDF of exactly 100 pages', (
    tester,
  ) async {
    await tester.runAsync(() => _export(100));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
