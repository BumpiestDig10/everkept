import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/ui/attachment_label_texts.dart';
import 'package:health_journal/features/export_pdf/data/export_rasterizer.dart';
import 'package:health_journal/features/export_pdf/data/export_request.dart';
import 'package:health_journal/features/export_pdf/data/export_temp_store.dart';
import 'package:health_journal/features/export_pdf/data/pdf_export_service.dart';
import 'package:health_journal/features/export_pdf/data/pdf_output.dart';
import 'package:health_journal/features/export_pdf/domain/rasterized_slice.dart';
import 'package:health_journal/features/export_pdf/domain/report_appendix.dart';
import 'package:health_journal/features/export_pdf/domain/report_input.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';
import 'package:health_journal/features/export_pdf/providers.dart';
import 'package:health_journal/features/export_pdf/ui/export_screen.dart';
import 'package:health_journal/features/export_pdf/ui/export_wording.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/ui/medicine_texts.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';
import 'package:health_journal/features/timeline/ui/arb_timeline_texts.dart';
import 'package:health_journal/features/timeline/ui/timeline_controls.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../timeline/domain/timeline_test_data.dart';

const _wording = ExportWording(
  controls: TimelineControls.new,
  timelineTexts: ArbTimelineTexts.new,
  attachmentLabel: attachmentLabelText,
  visitText: visitChoiceText,
);

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ist;
}

/// Temp files in memory.
class MemoryTempStore implements ExportTempStore {
  /// The paths that exist now.
  final Set<String> files = {};

  /// How many files were ever written.
  int writes = 0;

  /// When set, [write] throws it and leaves nothing.
  Object? writeError;

  @override
  Future<String> write(Uint8List bytes) async {
    final error = writeError;
    if (error != null) throw error;
    final path = 'tmp/${++writes}.pdf';
    files.add(path);
    return path;
  }

  @override
  Future<void> delete(String path) async => files.remove(path);
}

/// A save dialog and share sheet that return at once, or fail.
class FakeOutput implements PdfOutput {
  /// Every call: "save tmp/1.pdf name.pdf".
  final List<String> calls = [];

  /// When set, the calls throw it.
  Object? error;

  /// What [save] returns: false is a cancelled dialog.
  bool saved = false;

  Future<void> _call(String what, String path, String name) async {
    calls.add('$what $path $name');
    final failure = error;
    if (failure != null) throw failure;
  }

  @override
  Future<bool> save(String path, String fileName) async {
    await _call('save', path, fileName);
    return saved;
  }

  @override
  Future<void> share(String path, String fileName) =>
      _call('share', path, fileName);
}

class _NoPreview implements ExportRasterizer {
  @override
  Stream<PageBitmap> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) => const Stream.empty();
}

/// The export screen over a real [PdfExportService] whose steps are fakes.
class ExportHarness {
  /// The temp files.
  final MemoryTempStore store = MemoryTempStore();

  /// The dialog and sheet.
  final FakeOutput output = FakeOutput();

  /// What each request asked for.
  final List<ExportRequest> requests = [];

  /// What the last build got.
  ({ReportPlan plan, ReportAppendix appendix})? built;

  /// The steps that ran, in order.
  final List<String> steps = [];

  /// A step named here waits for the completer before it goes on.
  final Map<String, Completer<void>> hold = {};

  /// A step named here throws the value.
  final Map<String, Object> fail = {};

  /// The size in bytes of one image attached to the day's food record; 0 for
  /// none.
  int attachmentBytes = 0;

  /// The size of an attachment of a record that is not in the report.
  int unrelatedBytes = 0;

  Future<void> _step(String name) async {
    steps.add(name);
    await hold[name]?.future;
    final error = fail[name];
    if (error != null) throw error;
  }

  ReportData _data(ExportRequest request) {
    final records = TimelineRecords(
      food: [
        foodRecord(
          'f1',
          FoodEntryInput(description: 'Tea', start: at('2026-11-17', 8, 0)),
        ),
      ],
    );
    ReportAttachment attachment(String id, int size) => ReportAttachment(
      id: id,
      fileName: '$id.jpg',
      label: AttachmentLabel.photo,
      mimeType: 'image/jpeg',
      sizeBytes: size,
    );
    return ReportData(
      ReportInput(
        profile: const Profile(id: 'p1', name: 'Test Person'),
        timeline: buildTimeline(
          records,
          start: request.startDate,
          length: request.lengthDays,
          categories: request.categories,
        ),
        records: records,
        medicines: const [],
        categories: request.categories,
        includeAttachments: request.includeAttachments,
        includeTimeline: request.includeTimeline,
        zone: request.zone,
        generatedAtUtcMs: request.generatedAtUtcMs,
        texts: request.texts,
        attachmentsByRecord: {
          if (attachmentBytes > 0) 'f1': [attachment('a1', attachmentBytes)],
          if (unrelatedBytes > 0)
            'elsewhere': [attachment('a2', unrelatedBytes)],
        },
      ),
    );
  }

  PdfExportService _service() => PdfExportService(
    loadData: (request) async {
      requests.add(request);
      await _step('planning');
      return _data(request);
    },
    loadAppendix: (plan, texts, pageCounts) async {
      await _step('attachments');
      return {
        for (final slot in plan.slots)
          slot.attachmentId: <AppendixPage>[
            AppendixPage(caption: slot.caption),
          ],
      };
    },
    rasterize: (units) async {
      await _step('textImages');
      return const <RasterizedSlice>[];
    },
    build: (plan, slices, appendix) async {
      built = (plan: plan, appendix: appendix);
      await _step('building');
      return Uint8List.fromList([1, 2, 3]);
    },
    store: store,
  );

  /// Shows the screen. "Now" is 17 Nov 2026, 10:00 in India.
  Future<void> pump(WidgetTester tester, {Widget? screen}) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            FakeClock(DateTime.utc(2026, 11, 17, 4, 30)),
          ),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
          activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
          pdfExportServiceProvider.overrideWithValue(_service()),
          pdfOutputProvider.overrideWithValue(output),
          exportRasterizerProvider.overrideWithValue(_NoPreview()),
        ],
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen ?? const ExportScreen(wording: _wording),
        ),
      ),
    );
    await settle(tester);
  }

  /// Lets futures, dialogs and snack bars move on. A spinner never settles,
  /// so this pumps a fixed number of frames of fake time; nothing real is
  /// waited for.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Taps [text] and lets the screen change.
  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settle(tester);
  }
}
