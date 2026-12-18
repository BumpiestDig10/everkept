import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../activities/domain/activity.dart';
import '../../activities/domain/activity_conflicts.dart';

String _name(AppLocalizations texts, ActivityType? type, String? custom) =>
    switch (type) {
      null => texts.activity_notSpecified,
      ActivityType.other => custom ?? texts.activity_otherNoName,
      ActivityType.wakeUp => texts.activity_typeWakeUp,
      ActivityType.sleep => texts.activity_typeSleep,
      ActivityType.walk => texts.activity_typeWalk,
      ActivityType.run => texts.activity_typeRun,
      ActivityType.exercise => texts.activity_typeExercise,
      ActivityType.yoga => texts.activity_typeYoga,
      ActivityType.sitting => texts.activity_typeSitting,
      ActivityType.bathroom => texts.activity_typeBathroom,
    };

/// Says why a binned activity was not restored (`02_FEATURES.md` §8, owner
/// Q-50): "A Run timer is already running." with [Open it] (opens the
/// running one) and [OK], or "A Run with the same start and end is already
/// saved." with [OK]. The record stays in Recently deleted.
Future<void> showBinConflict(BuildContext context, Exception conflict) async {
  final texts = AppLocalizations.of(context);
  final router = GoRouter.of(context);
  final running = conflict is ActivityAlreadyRunning ? conflict : null;
  final duplicate = conflict is DuplicateActivity ? conflict : null;
  if (running == null && duplicate == null) return;
  final name = running != null
      ? _name(texts, running.type, running.customName)
      : _name(texts, duplicate!.type, duplicate.customName);
  final open = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(
        running != null
            ? texts.activity_alreadyRunning(name)
            : texts.activity_duplicate(name),
      ),
      actions: [
        if (running != null)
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
  if (open == true && running != null) {
    await router.push('/records/activities/${running.runningId}');
  }
}
