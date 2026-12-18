import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart'
    show tempFilesProvider;
import 'package:health_journal/core/time/local_date.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/ui/attachment_label_texts.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:health_journal/features/export_pdf/data/export_request.dart';
import 'package:health_journal/features/export_pdf/providers.dart';
import 'package:health_journal/features/export_pdf/ui/arb_report_texts.dart';
import 'package:health_journal/features/medicines/ui/medicine_texts.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/providers.dart';
import 'package:health_journal/features/timeline/ui/arb_timeline_texts.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// P10-T3 timings for the seed tool (debug or profile builds only, FAKE data
/// only). Runs the real services on the seeded database, the way the screens
/// call them: the timeline of 30 days (all categories), the PDF of 30 days
/// without attachments (all categories, Timeline ticked) and a backup without
/// attachments. Returns the lines to show and print.
Future<String> runBenchmark(
  AppDatabase db,
  ZoneRef zone,
  DateTime now,
  TempFiles temp,
) async {
  final texts = lookupAppLocalizations(const Locale('en'));
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      tempFilesProvider.overrideWithValue(temp),
    ],
  );
  final out = StringBuffer();
  try {
    final profileId =
        (await db
                .customSelect(
                  "SELECT id FROM profiles WHERE name = 'Test Person' LIMIT 1",
                )
                .getSingle())
            .read<String>('id');
    final today = zone.localAt(now.toUtc().millisecondsSinceEpoch).localDate;
    final start = LocalDate.addDays(today, -29);
    final timelineTexts = ArbTimelineTexts(texts);

    // Timeline of 30 days: three runs, the first one is the cold one.
    final query = container.read(timelineQueryProvider);
    final timeline = <int>[];
    for (var i = 0; i < 3; i++) {
      final watch = Stopwatch()..start();
      final result = await query.run(
        profileId: profileId,
        startDate: start,
        lengthDays: 30,
        categories: TimelineCategory.all,
        displayZone: zone,
        texts: timelineTexts,
      );
      timeline.add(watch.elapsedMilliseconds);
      if (i == 0) {
        final lines = result.days.fold<int>(0, (n, d) => n + d.items.length);
        out.writeln('Timeline 30 days: $lines lines');
      }
    }
    out.writeln('Timeline 30 days (ms, cold first): $timeline');

    // PDF of 30 days without attachments: two runs.
    final service = container.read(pdfExportServiceProvider);
    final pdf = <int>[];
    var pdfBytes = 0;
    for (var i = 0; i < 2; i++) {
      final request = ExportRequest(
        profileId: profileId,
        startDate: start,
        lengthDays: 30,
        categories: TimelineCategory.all,
        includeTimeline: true,
        includeAttachments: false,
        zone: zone,
        generatedAtUtcMs: now.toUtc().millisecondsSinceEpoch,
        texts: ArbReportTexts(
          texts,
          base: timelineTexts,
          labelNames: {
            for (final label in AttachmentLabel.values)
              label: attachmentLabelText(texts, label),
          },
        ),
        visitLabel: (visit) => visitChoiceText(texts, visit),
      );
      final watch = Stopwatch()..start();
      final session = await service.create(
        request,
        onStage: (_) {},
        confirmLarge: (_) async => true,
        confirmWithoutAttachments: () async => true,
        isCancelled: () => false,
      );
      pdf.add(watch.elapsedMilliseconds);
      pdfBytes = session?.bytes.length ?? -1;
      await session?.close();
    }
    out.writeln(
      'PDF 30 days, no attachments (ms, cold first): $pdf, '
      '$pdfBytes bytes',
    );

    // Backup without attachments: two runs.
    final backups = container.read(backupExportServiceProvider);
    final backup = <int>[];
    for (var i = 0; i < 2; i++) {
      final watch = Stopwatch()..start();
      final file = await backups.create(
        password: 'fake-benchmark-password-1',
        includeAttachments: false,
      );
      backup.add(watch.elapsedMilliseconds);
      await backups.delete(file);
    }
    out.writeln('Backup without attachments (ms, cold first): $backup');
  } finally {
    container.dispose();
  }
  return out.toString();
}

final List<double> _frameMs = [];
bool _listening = false;

/// Prints, every 10 s while the app draws frames, how many frames took more
/// than 16 ms (build or raster each) since the last print: the owner scrolls
/// a record list and reads the lines in the `flutter run` console.
void startFrameReport() {
  if (_listening) return;
  _listening = true;
  var lastPrint = DateTime.now();
  SchedulerBinding.instance.addTimingsCallback((List<FrameTiming> timings) {
    for (final t in timings) {
      final build = t.buildDuration.inMicroseconds / 1000;
      final raster = t.rasterDuration.inMicroseconds / 1000;
      _frameMs.add(build > raster ? build : raster);
    }
    final now = DateTime.now();
    if (now.difference(lastPrint).inSeconds >= 10 && _frameMs.length > 30) {
      final sorted = [..._frameMs]..sort();
      final slow = sorted.where((m) => m > 16).length;
      final worst = sorted.last;
      final p95 =
          sorted[(sorted.length * 0.95).floor().clamp(0, sorted.length - 1)];
      debugPrint(
        'FRAMES ${sorted.length}: slower than 16 ms: $slow, '
        '95th percentile ${p95.toStringAsFixed(1)} ms, '
        'worst ${worst.toStringAsFixed(1)} ms',
      );
      _frameMs.clear();
      lastPrint = now;
    }
  });
}
