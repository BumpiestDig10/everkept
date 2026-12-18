import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/activity_conflicts.dart';
import 'activity_texts.dart';

/// Tells the user why an activity was not saved (`02_FEATURES.md` §8, owner
/// Q-49): "A Run timer is already running." with [Open it] and [OK], or "A
/// Run with the same start and end is already saved." with [OK]. [Open it]
/// opens the running activity. Nothing was saved.
Future<void> showActivityConflict(
  BuildContext context,
  Exception conflict,
) async {
  final texts = AppLocalizations.of(context);
  final running = conflict is ActivityAlreadyRunning ? conflict : null;
  final content = switch (conflict) {
    ActivityAlreadyRunning() => conflict.content,
    DuplicateActivity() => conflict.content,
    _ => null,
  };
  if (content == null) return;
  final name = activityTitle(texts, content);
  final router = GoRouter.of(context);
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
