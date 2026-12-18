import 'dart:typed_data';

import '../../../core/logging/log.dart';
import '../domain/attached_page_limit.dart';
import '../domain/export_size_estimate.dart';
import '../domain/rasterized_slice.dart';
import '../domain/report_appendix.dart';
import '../domain/report_file_name.dart';
import '../domain/report_plan.dart';
import '../domain/report_planner.dart';
import '../domain/report_texts.dart';
import 'export_failure.dart';
import 'export_request.dart';
import 'export_session.dart';
import 'export_temp_store.dart';

/// The four stages of the progress screen, in order (owner, Q-61).
enum ExportStage {
  /// Reading the records and planning the report.
  planning,

  /// Making the images of the attached photos and PDF pages; only with
  /// "Include attachments".
  attachments,

  /// Drawing the texts that cannot be PDF text.
  textImages,

  /// Building the PDF and writing the temp file.
  building,
}

/// Makes the PDF: plan, then rasterize, then build (`09_PHASES.md` Phase 7).
/// The steps are handed in, so tests can replace any of them.
class PdfExportService {
  /// Creates the service from its steps.
  const PdfExportService({
    required this.loadData,
    required this.loadAppendix,
    required this.rasterize,
    required this.build,
    required this.store,
  });

  /// Reads the records.
  final Future<ReportData> Function(ExportRequest request) loadData;

  /// Makes the appendix pages of a plan's attachments; throws
  /// [TooManyAttachedPages] above the page limit.
  final Future<ReportAppendix> Function(
    ReportPlan plan,
    ReportTexts texts,
    Map<String, int?> pageCounts,
  )
  loadAppendix;

  /// Draws the units that are not PDF-safe.
  final Future<List<RasterizedSlice>> Function(Iterable<TextUnit> units)
  rasterize;

  /// Builds the PDF's bytes.
  final Future<Uint8List> Function(
    ReportPlan plan,
    List<RasterizedSlice> slices,
    ReportAppendix appendix,
  )
  build;

  /// The temp files.
  final ExportTempStore store;

  /// Makes the PDF of [request], or returns `null` when the user cancels the
  /// size warning ([confirmLarge] answers false) or the page-limit warning
  /// ([confirmWithoutAttachments]; true makes the PDF as if attachments were
  /// not included, Q-64), or leaves the screen ([isCancelled]). Every failure
  /// is a `PdfExportError`, and then no file is left.
  Future<ExportSession?> create(
    ExportRequest request, {
    required void Function(ExportStage stage) onStage,
    required Future<bool> Function(int megabytes) confirmLarge,
    required Future<bool> Function() confirmWithoutAttachments,
    required bool Function() isCancelled,
  }) async {
    try {
      onStage(ExportStage.planning);
      final data = await loadData(request);
      if (isCancelled()) return null;
      var plan = const ReportPlanner().plan(data.input);
      var appendix = const <String, List<AppendixPage>>{};
      if (request.includeAttachments) {
        final warning = largeExportWarningMegabytes(
          estimateAttachmentBytes(plan.slots, data.pageCounts),
        );
        if (warning != null && !await confirmLarge(warning)) return null;
        if (isCancelled()) return null;
        onStage(ExportStage.attachments);
        try {
          appendix = await loadAppendix(plan, request.texts, data.pageCounts);
        } on TooManyAttachedPages {
          if (isCancelled() || !await confirmWithoutAttachments()) return null;
          // The records then list their attachment names.
          plan = const ReportPlanner().plan(data.input.withoutAttachments());
        }
        if (isCancelled()) return null;
      }
      onStage(ExportStage.textImages);
      final slices = await rasterize(reportUnits(plan, appendix));
      if (isCancelled()) return null;
      onStage(ExportStage.building);
      final bytes = await build(plan, slices, appendix);
      if (isCancelled()) return null;
      final path = await store.write(bytes);
      if (isCancelled()) {
        await store.delete(path);
        return null;
      }
      final timeline = data.input.timeline;
      return ExportSession(
        bytes: bytes,
        fileName: reportFileName(
          profileName: data.input.profile.name,
          fromDate: timeline.days.first.date,
          toDate: timeline.days.last.date,
        ),
        store: store,
        firstPath: path,
      );
    } catch (error) {
      // Errors too: out of memory has its own message (E-PDF-501).
      final failure = pdfExportErrorFor(error);
      Log.e('pdf', failure.code, error);
      throw failure;
    }
  }
}
