import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/event_time.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/activity.dart';
import 'activity_texts.dart';

/// "Start a timer now?" for a saved activity that is not running: says which
/// saved times Save will replace (`02_FEATURES.md` §8, Q-47). Only the times
/// that exist are named. Returns true for [Start timer].
Future<bool> confirmStartTimer(
  BuildContext context, {
  String? startText,
  String? endText,
}) async {
  final texts = AppLocalizations.of(context);
  final message = startText != null && endText != null
      ? texts.activityTimer_replaceBoth(startText, endText)
      : startText != null
      ? texts.activityTimer_replaceStart(startText)
      : texts.activityTimer_replaceEnd(endText ?? '');
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.activityTimer_startTitle),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.activityTimer_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(texts.activityTimer_startButton),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// "Restart NAME?" on the edit page of a running activity: [Start over from
/// now], [Stop it and start new], [Cancel] (`02_FEATURES.md` §8, Q-49).
enum RestartPageChoice {
  /// The start becomes now; it keeps running.
  startOver,

  /// The end becomes now; on Save a new one of the same kind starts.
  stopAndStartNew,
}

/// Asks the Restart question for [name]; `null` means Cancel.
Future<RestartPageChoice?> askRestartOnPage(BuildContext context, String name) {
  final texts = AppLocalizations.of(context);
  return showDialog<RestartPageChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.timer_restartTitle(name)),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(RestartPageChoice.startOver),
          child: Text(texts.activityTimer_startOver),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(RestartPageChoice.stopAndStartNew),
          child: Text(texts.activityTimer_stopAndStartNew),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.activityTimer_cancel),
        ),
      ],
    ),
  );
}

/// Whether choosing "Starting now" on the saved, stopped activity [initial]
/// goes ahead (Q-47). Nothing saved is replaced when it has no saved time, or
/// when the form already holds a "Starting now" start; otherwise the user is
/// asked, naming the saved times. [currentStart] is the form's start.
Future<bool> askStartNow(
  BuildContext context,
  WidgetRef ref, {
  required ActivityInput initial,
  required EventTime? currentStart,
}) async {
  final savedStart = initial.start;
  final savedEnd = initial.end;
  if ((savedStart == null && savedEnd == null) ||
      currentStart?.kind == EventTimeKind.live) {
    return true;
  }
  final texts = AppLocalizations.of(context);
  return confirmStartTimer(
    context,
    startText: savedStart == null
        ? null
        : activityTimeText(ref, texts, savedStart),
    endText: savedEnd == null ? null : activityTimeText(ref, texts, savedEnd),
  );
}
