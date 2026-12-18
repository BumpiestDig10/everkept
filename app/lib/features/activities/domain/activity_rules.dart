import '../../../core/domain/record_rules.dart';
import '../../../core/time/event_time.dart';
import 'activity.dart';

/// The result of checking the activity form.
typedef ActivityCheck = RecordCheck<ActivityField, ActivityInput>;

/// The validation of an activity (`02_FEATURES.md` §8, PD-08, D-40).
///
/// Nothing is required: an activity with no field filled in is valid, and
/// "Other" without a name is valid too (shown as "Other activity"). Only
/// values that were entered can be refused: a text over its limit, a date
/// after today, an end that is not after its start, and a running timer that
/// has an end or no "Starting now" start.
abstract final class ActivityRules {
  /// The longest custom name, in characters (`02` §8).
  static const int maxCustomNameLength = 60;

  /// Checks [input] on the date [today] (`YYYY-MM-DD`, the current date in
  /// the display zone) with [attachmentCount] attachments in the form.
  ///
  /// A valid result holds the cleaned input: texts trimmed, texts of only
  /// spaces saved as empty (EC-ENTRY-02), and the custom name dropped unless
  /// the type is "Other".
  static ActivityCheck check(
    ActivityInput input, {
    required String today,
    int attachmentCount = 0,
  }) {
    final isOther = input.type == ActivityType.other;
    final cleaned = ActivityInput(
      type: input.type,
      customName: isOther ? RecordRules.cleanText(input.customName) : null,
      start: input.start,
      end: input.end,
      notes: RecordRules.cleanText(input.notes),
      isOngoing: input.isOngoing,
    );
    final issues = [
      ...RecordRules.textIssues(
        ActivityField.customName,
        cleaned.customName,
        maxCustomNameLength,
      ),
      ...RecordRules.timeIssues(
        startField: ActivityField.start,
        endField: ActivityField.end,
        start: cleaned.start,
        end: cleaned.end,
        today: today,
      ),
      // A running timer has a "Starting now" start and no end (`05` §2.7).
      if (cleaned.isOngoing && cleaned.end != null)
        const RecordIssue<ActivityField>(
          ActivityField.end,
          RecordIssueKind.invalid,
        ),
      if (cleaned.isOngoing && cleaned.start?.kind != EventTimeKind.live)
        const RecordIssue<ActivityField>(
          ActivityField.start,
          RecordIssueKind.invalid,
        ),
      ...RecordRules.commonIssues(
        notesField: ActivityField.notes,
        attachmentsField: ActivityField.attachments,
        notes: cleaned.notes,
        attachmentCount: attachmentCount,
      ),
    ];
    return issues.isEmpty
        ? ActivityCheck.valid(cleaned)
        : ActivityCheck.invalid(issues);
  }
}
