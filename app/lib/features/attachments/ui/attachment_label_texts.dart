import '../../../l10n/app_localizations.dart';
import '../domain/attachment_label.dart';

/// The shown name of an attachment label (`02_FEATURES.md` §10).
String attachmentLabelText(AppLocalizations texts, AttachmentLabel label) =>
    switch (label) {
      AttachmentLabel.report => texts.attachLabel_report,
      AttachmentLabel.prescription => texts.attachLabel_prescription,
      AttachmentLabel.medicineStrip => texts.attachLabel_medicineStrip,
      AttachmentLabel.photo => texts.attachLabel_photo,
      AttachmentLabel.other => texts.attachLabel_other,
    };
