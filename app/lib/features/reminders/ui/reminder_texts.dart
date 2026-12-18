import '../../../core/time/time_bucket.dart';
import '../../../core/time/time_format.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder_models.dart';

/// The name of a reminder type.
String reminderTypeName(AppLocalizations texts, ReminderType type) =>
    switch (type) {
      ReminderType.medicine => texts.reminders_typeMedicine,
      ReminderType.water => texts.reminders_typeWater,
      ReminderType.food => texts.reminders_typeFood,
      ReminderType.sleep => texts.reminders_typeSleep,
      ReminderType.exercise => texts.reminders_typeExercise,
    };

/// A clock time of every day, in the 12 or 24-hour style of Settings.
String reminderClockText(
  AppLocalizations texts,
  int minute, {
  required bool use24Hour,
}) => TimeFormat(
  texts: ArbTimeLabelTexts(texts),
  use24Hour: use24Hour,
).clockText(minute);

/// The name of a time of day as a title: "Morning".
String reminderBucketName(AppLocalizations texts, TimeBucket bucket) {
  final name = ArbTimeLabelTexts(texts).bucketName(bucket);
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

/// The weekdays of [mask], for example "Every day" or "Mon, Wed, Fri".
String weekdaysText(AppLocalizations texts, int mask) {
  if (mask == Weekdays.every) return texts.reminders_everyDay;
  final names = [
    texts.reminders_day0,
    texts.reminders_day1,
    texts.reminders_day2,
    texts.reminders_day3,
    texts.reminders_day4,
    texts.reminders_day5,
    texts.reminders_day6,
  ];
  return [
    for (var i = 0; i < 7; i++)
      if (mask & (1 << i) != 0) names[i],
  ].join(', ');
}

/// The first line of a list row: the label, or the medicine, or the type.
String reminderTitle(AppLocalizations texts, ReminderListItem item) {
  final label = item.row.label;
  if (label != null && label.isNotEmpty) return label;
  if (item.type == ReminderType.medicine) {
    return item.medicineName ?? texts.reminders_typeMedicine;
  }
  return reminderTypeName(texts, item.type);
}

/// The second line of a list row: the time or window, and the weekdays.
String reminderSubtitle(
  AppLocalizations texts,
  ReminderListItem item, {
  required bool use24Hour,
}) {
  String clock(int? minute) => minute == null
      ? ''
      : reminderClockText(texts, minute, use24Hour: use24Hour);
  final row = item.row;
  final bucket = TimeBucket.fromKey(row.bucket ?? '');
  final when = switch (item.type) {
    ReminderType.water => texts.reminders_waterSummary(
      row.intervalMinutes ?? 0,
      clock(row.windowStartMinute),
      clock(row.windowEndMinute),
    ),
    ReminderType.medicine when item.isScheduleReminder => clock(
      item.medicineMinute,
    ),
    _ => bucket == null ? clock(row.minute) : reminderBucketName(texts, bucket),
  };
  return [
    when,
    weekdaysText(texts, row.weekdaysMask),
  ].where((part) => part.isNotEmpty).join(' · ');
}
