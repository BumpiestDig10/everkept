import '../../../l10n/app_localizations.dart';
import '../domain/attachment_error.dart';

/// The friendly message for a failed attachment (`03_UI_SCREENS.md` §4: never
/// a raw error). Each known problem has its own text.
String attachmentErrorText(AppLocalizations texts, AttachmentError error) =>
    switch (error.kind) {
      AttachmentErrorKind.tooLarge => texts.attachError_tooLarge,
      AttachmentErrorKind.imageTooLarge => texts.attachError_imageTooLarge,
      AttachmentErrorKind.unsupportedType => texts.attachError_unsupported,
      AttachmentErrorKind.readFailed => texts.attachError_readFailed,
      AttachmentErrorKind.cameraUnavailable => texts.attachError_noCamera,
    };
