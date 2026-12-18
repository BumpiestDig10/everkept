import '../../../core/db/app_database.dart' show ReminderRow;
import '../../../core/time/time_bucket.dart';

/// The kinds of reminder (`05` §2.10, F-24..F-26).
enum ReminderType {
  /// A medicine's schedule time (F-24).
  medicine('medicine'),

  /// Water every N minutes between two times (F-25).
  water('water'),

  /// A meal time (F-25).
  food('food'),

  /// Bedtime (F-26).
  sleep('sleep'),

  /// Exercise time (F-26).
  exercise('exercise');

  const ReminderType(this.key);

  /// The value stored in `reminders.reminder_type`.
  final String key;

  /// The type stored as [key].
  static ReminderType? fromKey(String key) {
    for (final type in values) {
      if (type.key == key) return type;
    }
    return null;
  }
}

/// Weekday masks: bit 0 = Monday … bit 6 = Sunday, 127 = every day.
abstract final class Weekdays {
  /// Every day.
  static const int every = 127;

  /// True when [mask] includes the weekday [dateTimeWeekday] (1 = Monday …
  /// 7 = Sunday, as `DateTime.weekday`).
  static bool includes(int mask, int dateTimeWeekday) =>
      mask & (1 << (dateTimeWeekday - 1)) != 0;
}

/// What a reminder is saved with.
final class ReminderInput {
  /// Creates the input. The fields a type does not use stay `null`.
  const ReminderInput({
    required this.profileId,
    required this.type,
    this.label,
    this.scheduleTimeId,
    this.medicineIds = const [],
    this.minute,
    this.bucket,
    this.windowStartMinute,
    this.windowEndMinute,
    this.intervalMinutes,
    this.weekdaysMask = Weekdays.every,
    this.enabled = true,
  });

  /// The profile the reminder belongs to.
  final String profileId;

  /// The kind of reminder.
  final ReminderType type;

  /// An optional name.
  final String? label;

  /// The medicine schedule time (medicine only).
  final String? scheduleTimeId;

  /// A list medicine reminder (made in Reminders, owner Q-86): the medicines
  /// it is for, in order. Empty for every other reminder.
  final List<String> medicineIds;

  /// The clock time as a minute of the day (food, sleep, exercise and a list
  /// medicine reminder).
  final int? minute;

  /// The time of day instead of a clock time (food, sleep, exercise): the
  /// reminder fires at its start (owner Q-86). Exactly one of [minute] and
  /// [bucket] is set for those types.
  final TimeBucket? bucket;

  /// Water: first slot of the day, minute of the day.
  final int? windowStartMinute;

  /// Water: last possible slot of the day, minute of the day.
  final int? windowEndMinute;

  /// Water: minutes between two slots (15–120, PD-25).
  final int? intervalMinutes;

  /// The weekdays it is on, see [Weekdays].
  final int weekdaysMask;

  /// Whether it is switched on.
  final bool enabled;
}

/// Why a reminder can't be saved.
enum ReminderProblem {
  /// A medicine reminder needs a schedule time with a clock time (UT-REM-02).
  medicineNeedsClockTime,

  /// A list medicine reminder needs at least one medicine (owner Q-86).
  noMedicine,

  /// A fixed-time reminder needs a minute of the day (0–1439).
  minuteMissing,

  /// The water window start or end is missing or not in 0–1439, or the end is
  /// not after the start.
  windowInvalid,

  /// The water interval is not 15–120 minutes (UT-REM-14).
  intervalOutOfRange,

  /// No weekday is chosen.
  noWeekdays,

  /// More than six food reminders for one person (F-25).
  tooManyFood,

  /// The alarms would not fit even with the shortest water window
  /// (UT-REM-13); [ReminderRefused.count] says how many.
  tooManyAlarms,
}

/// Thrown when a reminder is refused.
final class ReminderRefused implements Exception {
  /// Creates the exception.
  const ReminderRefused(this.problem, {this.count});

  /// The reason.
  final ReminderProblem problem;

  /// For [ReminderProblem.tooManyAlarms]: the number of alarms it would need.
  final int? count;

  @override
  String toString() => 'ReminderRefused($problem, $count)';
}

/// The rules every reminder is saved by.
abstract final class ReminderRules {
  /// The shortest water interval in minutes (PD-25).
  static const int minIntervalMinutes = 15;

  /// The longest water interval in minutes (PD-25).
  static const int maxIntervalMinutes = 120;

  /// Most food reminders of one profile (F-25: up to 6 meal times).
  static const int maxFoodReminders = 6;

  /// The first problem of [input], or `null`. [scheduleHasClockTime] says
  /// whether the medicine schedule time of [input] has a clock time.
  static ReminderProblem? check(
    ReminderInput input, {
    bool scheduleHasClockTime = true,
  }) {
    if (input.weekdaysMask < 1 || input.weekdaysMask > Weekdays.every) {
      return ReminderProblem.noWeekdays;
    }
    switch (input.type) {
      case ReminderType.medicine:
        if (input.scheduleTimeId != null) {
          if (!scheduleHasClockTime) {
            return ReminderProblem.medicineNeedsClockTime;
          }
        } else if (input.medicineIds.isEmpty) {
          return ReminderProblem.noMedicine;
        } else {
          return _timeProblem(input);
        }
      case ReminderType.water:
        final start = input.windowStartMinute;
        final end = input.windowEndMinute;
        if (start == null ||
            end == null ||
            start < 0 ||
            end > 1439 ||
            end <= start) {
          return ReminderProblem.windowInvalid;
        }
        final interval = input.intervalMinutes;
        if (interval == null ||
            interval < minIntervalMinutes ||
            interval > maxIntervalMinutes) {
          return ReminderProblem.intervalOutOfRange;
        }
      case ReminderType.food:
      case ReminderType.sleep:
      case ReminderType.exercise:
        return _timeProblem(input);
    }
    return null;
  }

  /// Exactly one of the clock time and the time of day, the clock time in
  /// 0–1439.
  static ReminderProblem? _timeProblem(ReminderInput input) {
    final minute = input.minute;
    if ((minute == null) == (input.bucket == null)) {
      return ReminderProblem.minuteMissing;
    }
    if (minute != null && (minute < 0 || minute > 1439)) {
      return ReminderProblem.minuteMissing;
    }
    return null;
  }
}

/// A reminder as the Reminders list shows it: the stored row, and for a
/// medicine reminder the medicine and the clock time of its schedule row.
final class ReminderListItem {
  /// Creates an item.
  const ReminderListItem(this.row, {this.medicineName, this.medicineMinute});

  /// The stored reminder.
  final ReminderRow row;

  /// A medicine reminder's medicine name.
  final String? medicineName;

  /// A medicine reminder's clock time (minute of the day).
  final int? medicineMinute;

  /// The kind of reminder.
  ReminderType get type =>
      ReminderType.fromKey(row.reminderType) ?? ReminderType.sleep;

  /// True for a medicine reminder made by "Remind me" in a medicine's
  /// schedule (it is changed in the medicine's form, not here).
  bool get isScheduleReminder =>
      type == ReminderType.medicine && row.scheduleTimeId != null;
}
