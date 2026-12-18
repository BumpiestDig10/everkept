import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../activities/domain/activity.dart';

String activityTypeLabel(AppLocalizations texts, ActivityType type) =>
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

/// Asks which activity to start now (`03_UI_SCREENS.md` §2, P5D-T3): a sheet
/// listing the activity types. Returns the picked type, or `null` when the
/// sheet is dismissed. The activity starts at once after the pick.
Future<ActivityType?> pickActivityToStart(BuildContext context) {
  final texts = AppLocalizations.of(context);
  return showModalBottomSheet<ActivityType>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              texts.today_startActivityTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final type in ActivityType.values)
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: Text(activityTypeLabel(texts, type)),
              onTap: () => Navigator.of(context).pop(type),
            ),
        ],
      ),
    ),
  );
}

/// The information pop-up after a timer was started from the quick-add button
/// (Q-49): says what happened, with [OK]; it changes nothing. It uses
/// [navigator], taken before the start.
Future<void> showTimerStartedPopup(NavigatorState navigator, String message) {
  return showDialog<void>(
    context: navigator.context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).timer_ok),
        ),
      ],
    ),
  );
}

/// Tells the user that a timer of this kind is already running (owner, Q-49):
/// "A Run timer is already running." with [Open it] and [OK]. [Open it] calls
/// [open]. It uses [navigator], taken before the start.
Future<void> showTimerAlreadyRunning(
  NavigatorState navigator, {
  required String name,
  required VoidCallback open,
}) async {
  final texts = AppLocalizations.of(navigator.context);
  final openIt = await showDialog<bool>(
    context: navigator.context,
    builder: (context) => AlertDialog(
      content: Text(texts.activity_alreadyRunning(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(texts.activity_openIt),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.timer_ok),
        ),
      ],
    ),
  );
  if (openIt ?? false) open();
}
