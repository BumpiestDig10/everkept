import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/display_converter.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/activity.dart';

/// The shown name of an activity type (PD-08).
String activityTypeText(AppLocalizations texts, ActivityType type) =>
    switch (type) {
      ActivityType.wakeUp => texts.activity_typeWakeUp,
      ActivityType.sleep => texts.activity_typeSleep,
      ActivityType.walk => texts.activity_typeWalk,
      ActivityType.run => texts.activity_typeRun,
      ActivityType.exercise => texts.activity_typeExercise,
      ActivityType.yoga => texts.activity_typeYoga,
      ActivityType.sitting => texts.activity_typeSitting,
      ActivityType.bathroom => texts.activity_typeBathroom,
      ActivityType.other => texts.activity_typeOther,
    };

/// The main line of an activity in lists: its type, the custom name of an
/// "Other" one, "Other activity" for "Other" without a name, and "Activity
/// (not specified)" when nothing is set (`02_FEATURES.md` §8, D-40).
String activityTitle(AppLocalizations texts, ActivityInput activity) {
  final type = activity.type;
  if (type == null) return texts.activity_notSpecified;
  if (type == ActivityType.other) {
    return activity.customName ?? texts.activity_otherNoName;
  }
  return activityTypeText(texts, type);
}

/// Today's date (`YYYY-MM-DD`) in the display zone, for the "no future dates"
/// rule. The clock comes from [clockProvider] (C-06).
String activityTodayDate(WidgetRef ref) {
  final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
  final zone = ref.read(displayZoneProvider).value;
  if (zone != null) return zone.localAt(nowMs).localDate;
  final utc = DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true);
  return LocalDate.fromUtc(utc);
}

/// [time] as text in the display zone and the 12/24-hour style of Settings
/// (PD-03), for dialog sentences; `null` before the display zone is known.
String? activityTimeText(
  WidgetRef ref,
  AppLocalizations texts,
  EventTime time,
) {
  final zone = ref.read(displayZoneProvider).value;
  if (zone == null) return null;
  final format = TimeFormat(
    texts: ArbTimeLabelTexts(texts),
    use24Hour: ref.read(use24HourProvider).value ?? false,
  );
  return format.eventTime(time, DisplayConverter(zone));
}

/// The message for the first of [issues] on [field], or `null` when there is
/// none.
String? activityIssueText(
  AppLocalizations texts,
  List<RecordIssue<ActivityField>> issues,
  ActivityField field,
) {
  for (final issue in issues) {
    if (issue.field != field) continue;
    return switch (issue.kind) {
      RecordIssueKind.tooLong => texts.recordError_tooLong,
      RecordIssueKind.tooMany => texts.recordError_tooMany,
      RecordIssueKind.futureDate => texts.timeField_futureDate,
      RecordIssueKind.endNotAfterStart => texts.timeField_endNotAfter,
      RecordIssueKind.liveNotAllowed ||
      RecordIssueKind.invalid => texts.recordError_invalid,
    };
  }
  return null;
}
