import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/display_converter.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../activities/domain/activity.dart';
import '../domain/timer_models.dart';

/// The shown name of a running record: an activity's type or custom name, a
/// symptom's description (`02_FEATURES.md` §8).
String timerTitle(AppLocalizations texts, RunningTimer timer) {
  if (timer.recordType == TimerRecordType.symptom) {
    return timer.description ?? texts.timer_symptom;
  }
  return switch (timer.activityType) {
    null => texts.activity_notSpecified,
    ActivityType.other => timer.customName ?? texts.activity_otherNoName,
    ActivityType.wakeUp => texts.activity_typeWakeUp,
    ActivityType.sleep => texts.activity_typeSleep,
    ActivityType.walk => texts.activity_typeWalk,
    ActivityType.run => texts.activity_typeRun,
    ActivityType.exercise => texts.activity_typeExercise,
    ActivityType.yoga => texts.activity_typeYoga,
    ActivityType.sitting => texts.activity_typeSitting,
    ActivityType.bathroom => texts.activity_typeBathroom,
  };
}

/// [time] as text in the display zone and the 12/24-hour style of Settings
/// (PD-03), for sentences that cannot hold a widget; `null` before the
/// display zone is known.
String? timerTimeText(WidgetRef ref, AppLocalizations texts, EventTime time) {
  final zone = ref.read(displayZoneProvider).value;
  if (zone == null) return null;
  final format = TimeFormat(
    texts: ArbTimeLabelTexts(texts),
    use24Hour: ref.read(use24HourProvider).value ?? false,
  );
  return format.eventTime(time, DisplayConverter(zone));
}

/// Elapsed [minutes] as `h:mm`, for example `0:34`.
String timerElapsedText(int minutes) =>
    '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
