import '../../../core/errors/app_error.dart';
import '../../../l10n/app_localizations.dart';

/// The friendly text for an error of a lock flow (`04_ARCHITECTURE.md` §8).
String lockErrorText(AppLocalizations texts, AppError error) =>
    error.kind == AppErrorKind.keyWriteFailed
    ? texts.error_lockSettingsNotSaved
    : texts.error_generic;
