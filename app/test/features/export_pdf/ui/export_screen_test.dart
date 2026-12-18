import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/domain/attached_page_limit.dart';
import 'package:health_journal/features/export_pdf/domain/pdf_export_error.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import 'export_screen_harness.dart';

const _mb = 1024 * 1024;
const _warning = 'This PDF is NOT encrypted. Anyone with the file can read it.';
const _fileName = 'Everkept_TestPerson_2026-11-17_to_2026-11-17.pdf';

CheckboxListTile _checkbox(WidgetTester tester, String title) =>
    tester.widget(find.widgetWithText(CheckboxListTile, title));

bool _createEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Create PDF'))
        .onPressed !=
    null;

void main() {
  testWidgets('WT-PDF-01 the options: window, categories, Timeline ticked, '
      'attachments not, and they reach the export', (tester) async {
    final h = ExportHarness();
    await h.pump(tester);

    expect(find.text('Start date: 17 Nov 2026'), findsOneWidget);
    expect(find.byType(FilterChip), findsNWidgets(5));
    expect(_checkbox(tester, 'Timeline').value, isTrue);
    expect(_checkbox(tester, 'Include attachments').value, isFalse);
    expect(find.text('Times shown in IST'), findsOneWidget);
    // The timeline's own export button is not repeated here.
    expect(find.text('Export PDF'), findsOneWidget);

    await h.tap(tester, 'Medicines');
    await h.tap(tester, 'Include attachments');
    await h.tap(tester, 'Create PDF');

    final request = h.requests.single;
    expect(request.profileId, 'p1');
    expect(request.startDate, '2026-11-17');
    expect(request.lengthDays, 1);
    expect(
      request.categories,
      TimelineCategory.all.difference({TimelineCategory.medicines}),
    );
    expect(request.includeTimeline, isTrue);
    expect(request.includeAttachments, isTrue);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('WT-PDF-02 the unencrypted warning shows on every Save and '
      'Share; Cancel opens nothing and writes no file', (tester) async {
    final h = ExportHarness();
    await h.pump(tester);
    await h.tap(tester, 'Create PDF');
    expect(find.text(_warning), findsNothing);

    for (final button in ['Save', 'Share', 'Save']) {
      await h.tap(tester, button);
      expect(find.text(_warning), findsOneWidget, reason: button);
      await h.tap(tester, 'Cancel');
      expect(find.text(_warning), findsNothing);
    }
    expect(h.output.calls, isEmpty);
    expect(h.store.writes, 1);

    await h.tap(tester, 'Save');
    await h.tap(tester, 'Continue');
    await h.tap(tester, 'Share');
    expect(find.text(_warning), findsOneWidget);
    await h.tap(tester, 'Continue');

    expect(h.output.calls, [
      'save tmp/1.pdf $_fileName',
      'share tmp/2.pdf $_fileName',
    ]);
  });

  for (final withAttachments in [true, false]) {
    testWidgets('WT-PDF-03 the progress shows its stages in order '
        '(attachments: $withAttachments)', (tester) async {
      final h = ExportHarness();
      final names = {
        'planning': 'Planning',
        if (withAttachments) 'attachments': 'Preparing attachments',
        'textImages': 'Preparing text images',
        'building': 'Building PDF',
      };
      for (final step in names.keys) {
        h.hold[step] = Completer<void>();
      }
      await h.pump(tester);
      if (withAttachments) await h.tap(tester, 'Include attachments');
      await h.tap(tester, 'Create PDF');

      for (final entry in names.entries) {
        expect(find.text(entry.value), findsOneWidget, reason: entry.key);
        expect(find.text('Save'), findsNothing);
        h.hold[entry.key]!.complete();
        await h.settle(tester);
      }
      expect(h.steps, names.keys.toList());
      expect(find.text('Save'), findsOneWidget);
    });
  }

  const messages = {
    'E-PDF-501':
        'Too many attachments to include. Try without attachments or a '
        'shorter period.',
    'E-PDF-502':
        "Couldn't create the PDF. Please keep the app open while it is being "
        'created.',
    'E-PDF-503': "Couldn't create the PDF. Please try again.",
    'E-PDF-504': 'Out of space. Clear some storage and retry.',
    'E-PDF-505':
        "Couldn't create the PDF. A file may be damaged. Please try again a "
        'couple of times.',
  };
  const full = FileSystemException('write', 'x', OSError('full', 28));
  final failures = <String, void Function(ExportHarness)>{
    'E-PDF-501': (h) => h.fail['building'] = const OutOfMemoryError(),
    'E-PDF-502': (h) => h.fail['textImages'] = const PdfExportError(
      PdfExportErrorKind.textImageFailed,
    ),
    'E-PDF-503': (h) => h.fail['building'] = const PdfExportError(
      PdfExportErrorKind.unsafeTextInPdf,
    ),
    'E-PDF-504': (h) => h.store.writeError = full,
    'E-PDF-505': (h) => h.fail['planning'] = StateError('anything'),
  };
  for (final failure in failures.entries) {
    testWidgets('WT-PDF-04 ${failure.key} shows its message and offers no '
        'Save or Share', (tester) async {
      final h = ExportHarness();
      failure.value(h);
      await h.pump(tester);
      await h.tap(tester, 'Create PDF');

      expect(find.text(messages[failure.key]!), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      expect(find.text('Share'), findsNothing);
      expect(h.store.files, isEmpty);
      // The options are back, so the user can try again.
      expect(_createEnabled(tester), isTrue);
    });
  }

  testWidgets('WT-PDF-05 the start-date rule of the timeline', (tester) async {
    final h = ExportHarness();
    await h.pump(tester);
    expect(find.text('Start date: 17 Nov 2026'), findsOneWidget);

    await h.tap(tester, 'Start date: 17 Nov 2026');
    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.lastDate, DateTime(2026, 11, 17));
    // Pick today, then a longer length moves the start back.
    await h.tap(tester, 'OK');
    await h.tap(tester, '1 week');
    expect(find.text('Start date: 11 Nov 2026'), findsOneWidget);

    await h.tap(tester, 'Start date: 11 Nov 2026');
    expect(
      tester
          .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
          .lastDate,
      DateTime(2026, 11, 11),
    );
    await h.tap(tester, 'Cancel');
    await h.tap(tester, '1 month');
    expect(find.text('Start date: 19 Oct 2026'), findsOneWidget);
    await h.tap(tester, 'Create PDF');
    expect(h.requests.single.startDate, '2026-10-19');
    expect(h.requests.single.lengthDays, 30);
  });

  testWidgets('WT-PDF-06 unticking Timeline passes it on; with no category '
      'Create is disabled with its message', (tester) async {
    final h = ExportHarness();
    await h.pump(tester);
    const chips = [
      'Doctor visits',
      'Medicines',
      'Food & drink',
      'Activities',
      'Symptoms',
    ];
    const message = 'Choose at least one thing to export.';
    expect(find.text(message), findsNothing);

    for (final chip in chips) {
      await h.tap(tester, chip);
    }
    expect(find.text(message), findsOneWidget);
    expect(_createEnabled(tester), isFalse);

    await h.tap(tester, 'Food & drink');
    expect(find.text(message), findsNothing);
    expect(_createEnabled(tester), isTrue);

    await h.tap(tester, 'Timeline');
    expect(_checkbox(tester, 'Timeline').value, isFalse);
    await h.tap(tester, 'Create PDF');
    expect(h.requests.single.includeTimeline, isFalse);
    expect(h.requests.single.categories, {TimelineCategory.food});
  });

  testWidgets('WT-PDF-07 above 100 MB the dialog shows at the end of '
      'Planning; Cancel makes nothing', (tester) async {
    final h = ExportHarness()..attachmentBytes = 100 * _mb + 1;
    await h.pump(tester);
    await h.tap(tester, 'Include attachments');
    await h.tap(tester, 'Create PDF');

    expect(
      find.text(
        'This PDF may be about 101 MB, which can be too large for some '
        'phones.',
      ),
      findsOneWidget,
    );
    expect(h.steps, ['planning']);

    await h.tap(tester, 'Cancel');
    expect(h.steps, ['planning']);
    expect(h.store.writes, 0);
    expect(find.text('Create PDF'), findsOneWidget);
    expect(find.text('Save'), findsNothing);

    h.hold['attachments'] = Completer<void>();
    await h.tap(tester, 'Create PDF');
    await h.tap(tester, 'Create anyway');
    expect(find.text('Preparing attachments'), findsOneWidget);
    h.hold['attachments']!.complete();
    await h.settle(tester);
    expect(find.text('Save'), findsOneWidget);
  });

  for (final (name, bytes, unrelated, include) in [
    ('at 100 MB', 100 * _mb, 0, true),
    ('large files outside the report', 1, 500 * _mb, true),
    ('without Include attachments', 500 * _mb, 0, false),
  ]) {
    testWidgets('WT-PDF-07 no dialog $name', (tester) async {
      final h = ExportHarness()
        ..attachmentBytes = bytes
        ..unrelatedBytes = unrelated;
      await h.pump(tester);
      if (include) await h.tap(tester, 'Include attachments');
      await h.tap(tester, 'Create PDF');

      expect(find.textContaining('This PDF may be about'), findsNothing);
      expect(find.text('Save'), findsOneWidget);
    });
  }

  testWidgets('WT-PDF-10 more than 100 attached PDF pages: Cancel makes '
      'nothing; Create without attachments unticks the box', (tester) async {
    final h = ExportHarness()
      ..attachmentBytes = 1
      ..fail['attachments'] = const TooManyAttachedPages();
    await h.pump(tester);
    await h.tap(tester, 'Include attachments');
    await h.tap(tester, 'Create PDF');

    const message =
        'The attached PDFs have more than 100 pages, too many to include. '
        'Create the PDF without attachments?';
    expect(find.text(message), findsOneWidget);
    await h.tap(tester, 'Cancel');
    expect(h.steps, ['planning', 'attachments']);
    expect(h.store.writes, 0);
    expect(find.text('Save'), findsNothing);
    expect(find.text('Share'), findsNothing);
    expect(_checkbox(tester, 'Include attachments').value, isTrue);

    // A failing build brings the options back: the box is now unticked.
    h.fail['building'] = StateError('stop here');
    await h.tap(tester, 'Create PDF');
    await h.tap(tester, 'Create without attachments');
    expect(_checkbox(tester, 'Include attachments').value, isFalse);

    h.fail.remove('building');
    await h.tap(tester, 'Include attachments');
    await h.tap(tester, 'Create PDF');
    await h.tap(tester, 'Create without attachments');

    // No appendix, and the records list the attachment names.
    expect(h.built!.appendix, isEmpty);
    expect(h.built!.plan.slots, isEmpty);
    expect(
      h.built!.plan.units.map((u) => u.text).join('\n'),
      contains('a1.jpg'),
    );
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('WT-PDF-08 temp files with Save and Share; failures and '
      'leaving', (tester) async {
    final h = ExportHarness();
    await h.pump(tester);
    await h.tap(tester, 'Create PDF');
    expect(h.store.files, {'tmp/1.pdf'});

    Future<void> use(String button) async {
      await h.tap(tester, button);
      await h.tap(tester, 'Continue');
    }

    // A cancelled dialog just returns: the file goes, nothing is shown.
    await use('Save');
    expect(h.store.files, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
    await use('Share');
    expect(h.output.calls.last, startsWith('share tmp/2.pdf'));
    expect(h.store.files, isEmpty);

    h.output.error = StateError('no');
    await use('Save');
    expect(find.text("Couldn't save the file."), findsOneWidget);
    expect(h.store.files, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await h.settle(tester);
    await use('Share');
    expect(find.text("Couldn't share the file."), findsOneWidget);
    expect(h.store.files, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await h.settle(tester);

    // A full phone on a later Save: its own message, the PDF stays offered.
    h.output.error = null;
    h.store.writeError = const FileSystemException(
      'write',
      'x',
      OSError('full', 28),
    );
    final calls = h.output.calls.length;
    await use('Save');
    expect(
      find.text('Out of space. Clear some storage and retry.'),
      findsOneWidget,
    );
    expect(h.output.calls, hasLength(calls));
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('WT-PDF-08 leaving the screen leaves no temp file', (
    tester,
  ) async {
    final h = ExportHarness();
    await h.pump(tester);
    await h.tap(tester, 'Create PDF');
    expect(h.store.files, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await h.settle(tester);
    expect(h.store.files, isEmpty);
  });

  testWidgets('WT-PDF-08 leaving while the PDF is being made leaves no file', (
    tester,
  ) async {
    final h = ExportHarness()..hold['building'] = Completer<void>();
    await h.pump(tester);
    await h.tap(tester, 'Create PDF');

    await tester.pumpWidget(const SizedBox());
    h.hold['building']!.complete();
    await h.settle(tester);
    expect(h.store.files, isEmpty);
    expect(h.store.writes, 0);
  });

  testWidgets('WT-A11Y-PDF at 200 % text: the export options have no '
      'overflow, tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    await ExportHarness().pump(tester);
    await expectAccessible(tester);
  });
}
