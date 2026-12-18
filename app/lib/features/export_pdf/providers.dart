import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../attachments/providers.dart';
import '../doctor_visits/providers.dart';
import '../medicines/providers.dart';
import '../profiles/providers.dart';
import '../symptoms/providers.dart';
import '../timeline/providers.dart';
import 'data/attachment_appendix_loader.dart';
import 'data/export_rasterizer.dart';
import 'data/export_temp_store.dart';
import 'data/pdf_export_service.dart';
import 'data/pdf_output.dart';
import 'data/report_builder.dart';
import 'data/report_data_loader.dart';
import 'data/report_fonts.dart';
import 'data/text_unit_rasterizer.dart';

/// Renders attached PDFs and the preview; tests replace it.
final exportRasterizerProvider = Provider<ExportRasterizer>(
  (ref) => const PrintingExportRasterizer(),
);

/// The save dialog and the share sheet; tests replace it.
final pdfOutputProvider = Provider<PdfOutput>(
  (ref) => PluginPdfOutput(ref.watch(externalActivityGuardProvider)),
);

/// Makes the PDF on the open database; tests replace it.
final pdfExportServiceProvider = Provider<PdfExportService>((ref) {
  final loader = ReportDataLoader(
    db: ref.watch(databaseProvider),
    query: ref.watch(timelineQueryProvider),
    profiles: ref.watch(profilesRepositoryProvider),
    medicines: ref.watch(medicinesRepositoryProvider),
    visits: ref.watch(doctorVisitsRepositoryProvider),
    symptoms: ref.watch(symptomsRepositoryProvider),
  );
  final appendix = AttachmentAppendixLoader(
    load: ref.watch(attachmentsRepositoryProvider).load,
    rasterizer: ref.watch(exportRasterizerProvider),
  );
  return PdfExportService(
    loadData: loader.load,
    loadAppendix: appendix.load,
    rasterize: const TextUnitRasterizer().rasterize,
    build: (plan, slices, pages) async => const ReportBuilder().build(
      plan: plan,
      slices: slices,
      fonts: await ReportFonts.load(rootBundle),
      appendix: pages,
    ),
    store: AppExportTempStore(ref.watch(tempFilesProvider)),
  );
});
