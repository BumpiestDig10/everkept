import '../../../core/domain/record_rules.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/medicine.dart';

/// The error text of [field] in the medicine form, from the first of [issues]
/// that names it, or null when there is none (`02_FEATURES.md` §2). Split from
/// the form in P10-T1c, behaviour unchanged.
String? medicineFieldError(
  AppLocalizations texts,
  List<RecordIssue<MedicineField>> issues,
  MedicineField field,
) {
  for (final issue in issues) {
    if (issue.field != field) continue;
    return switch (field) {
      MedicineField.schedule when issue.kind == RecordIssueKind.tooMany =>
        texts.medicineError_scheduleTooMany,
      MedicineField.courseEnd
          when issue.kind == RecordIssueKind.endNotAfterStart =>
        texts.medicineError_courseEnd,
      MedicineField.attachments => texts.recordError_tooMany,
      _ when issue.kind == RecordIssueKind.tooLong => texts.recordError_tooLong,
      _ => texts.recordError_invalid,
    };
  }
  return null;
}
