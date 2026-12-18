import '../../../core/domain/record_rules.dart';
import '../../../core/time/local_date.dart';
import 'medicine.dart';

/// The result of checking the medicine form.
typedef MedicineCheck = RecordCheck<MedicineField, MedicineInput>;

/// The validation of a medicine course (`02_FEATURES.md` §5, PD-06, D-40).
///
/// Nothing is required: even a medicine with nothing filled in is valid. Only
/// values that were entered can be refused. Course dates may be in the past or
/// the future (`02` §3), but the end may not be before the start.
abstract final class MedicineRules {
  /// The longest medicine name label, in characters.
  static const int maxNameLength = 120;

  /// The longest strength text, in characters.
  static const int maxStrengthLength = 40;

  /// The longest amount per dose text, in characters.
  static const int maxDoseAmountLength = 40;

  /// The longest amount override of a schedule time, in characters.
  static const int maxAmountOverrideLength = 40;

  /// The most daily dose times one medicine may have (`02` §5).
  static const int maxScheduleTimes = 8;

  /// Checks [input] with [attachmentCount] attachments in the form.
  ///
  /// A valid result holds the cleaned input: texts trimmed, texts of only
  /// spaces saved as empty, blank schedule rows dropped (EC-ENTRY-09), and the
  /// prescribing visit kept only when the medicine is marked as prescribed
  /// (PD-29). The schedule limit counts the rows that are kept.
  static MedicineCheck check(MedicineInput input, {int attachmentCount = 0}) {
    final schedule = RecordRules.dropBlankRows([
      for (final row in input.schedule) _cleanRow(row),
    ], (row) => row.isBlank);
    final cleaned = MedicineInput(
      name: RecordRules.cleanText(input.name),
      strength: RecordRules.cleanText(input.strength),
      form: input.form,
      doseAmount: RecordRules.cleanText(input.doseAmount),
      isPrescribed: input.isPrescribed,
      prescribedVisitId: input.isPrescribed == true
          ? RecordRules.cleanText(input.prescribedVisitId)
          : null,
      courseStartDate: RecordRules.cleanText(input.courseStartDate),
      courseEndDate: RecordRules.cleanText(input.courseEndDate),
      status: input.status,
      schedule: schedule,
      notes: RecordRules.cleanText(input.notes),
    );
    final issues = [
      ...RecordRules.textIssues(
        MedicineField.name,
        cleaned.name,
        maxNameLength,
      ),
      ...RecordRules.textIssues(
        MedicineField.strength,
        cleaned.strength,
        maxStrengthLength,
      ),
      ...RecordRules.textIssues(
        MedicineField.doseAmount,
        cleaned.doseAmount,
        maxDoseAmountLength,
      ),
      ..._courseIssues(cleaned.courseStartDate, cleaned.courseEndDate),
      ..._scheduleIssues(schedule),
      ...RecordRules.commonIssues(
        notesField: MedicineField.notes,
        attachmentsField: MedicineField.attachments,
        notes: cleaned.notes,
        attachmentCount: attachmentCount,
      ),
    ];
    return issues.isEmpty
        ? MedicineCheck.valid(cleaned)
        : MedicineCheck.invalid(issues);
  }

  static ScheduleTimeInput _cleanRow(ScheduleTimeInput row) =>
      ScheduleTimeInput(
        id: row.id,
        remind: row.remind,
        minute: row.minute,
        bucket: row.bucket,
        foodRelation: row.foodRelation,
        amountOverride: RecordRules.cleanText(row.amountOverride),
      );

  /// A date that is not a real `YYYY-MM-DD` date is invalid; an end before
  /// the start is refused. Future dates are fine for a course.
  static List<RecordIssue<MedicineField>> _courseIssues(
    String? start,
    String? end,
  ) {
    final startOk = start == null || LocalDate.isValid(start);
    final endOk = end == null || LocalDate.isValid(end);
    return [
      if (!startOk)
        const RecordIssue(MedicineField.courseStart, RecordIssueKind.invalid),
      if (!endOk)
        const RecordIssue(MedicineField.courseEnd, RecordIssueKind.invalid),
      if (startOk &&
          endOk &&
          start != null &&
          end != null &&
          LocalDate.compare(end, start) < 0)
        const RecordIssue(
          MedicineField.courseEnd,
          RecordIssueKind.endNotAfterStart,
        ),
    ];
  }

  static List<RecordIssue<MedicineField>> _scheduleIssues(
    List<ScheduleTimeInput> schedule,
  ) {
    final issues = <RecordIssue<MedicineField>>[];
    if (schedule.length > maxScheduleTimes) {
      issues.add(
        const RecordIssue(MedicineField.schedule, RecordIssueKind.tooMany),
      );
    }
    final badTime = schedule.any(
      (row) =>
          (row.minute != null && (row.minute! < 0 || row.minute! > 1439)) ||
          (row.minute != null && row.bucket != null) ||
          // Remind me needs a clock time or a time of day (F-24, Q-79, Q-83).
          (row.remind && !row.canRemind),
    );
    if (badTime) {
      issues.add(
        const RecordIssue(MedicineField.schedule, RecordIssueKind.invalid),
      );
    }
    if (schedule.any(
      (row) =>
          !RecordRules.fitsLength(row.amountOverride, maxAmountOverrideLength),
    )) {
      issues.add(
        const RecordIssue(
          MedicineField.scheduleAmount,
          RecordIssueKind.tooLong,
        ),
      );
    }
    return issues;
  }
}
