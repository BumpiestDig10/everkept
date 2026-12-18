import '../../../l10n/app_localizations.dart';
import '../data/pdf_export_service.dart';
import '../domain/pdf_export_error.dart';

/// The name of a progress stage (Q-61).
String exportStageText(AppLocalizations texts, ExportStage stage) =>
    switch (stage) {
      ExportStage.planning => texts.export_stagePlanning,
      ExportStage.attachments => texts.export_stageAttachments,
      ExportStage.textImages => texts.export_stageTextImages,
      ExportStage.building => texts.export_stageBuilding,
    };

/// The message of a failed export (`02_FEATURES.md` §13).
String exportErrorText(AppLocalizations texts, PdfExportErrorKind kind) =>
    switch (kind) {
      PdfExportErrorKind.outOfMemory => texts.export_errorMemory,
      PdfExportErrorKind.textImageFailed => texts.export_errorTextImages,
      PdfExportErrorKind.unsafeTextInPdf => texts.export_errorUnsafeText,
      PdfExportErrorKind.storageFull => texts.export_errorStorage,
      PdfExportErrorKind.other => texts.export_errorOther,
    };
