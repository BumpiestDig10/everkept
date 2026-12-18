import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/event_time.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/symptom.dart';
import 'symptom_texts.dart';

/// What the user chose in the "Restart NAME?" dialog on the edit page.
enum SymptomRestartChoice {
  /// The start becomes now; it keeps running.
  startOver,

  /// The end becomes now; on Save a new symptom starts.
  stopAndStartNew,
}

/// "Start a timer now?" for a saved symptom that is not running: says which
/// saved times Save will replace (`02_FEATURES.md` §9, Q-47). Only the times
/// that exist are named. Returns true for [Start timer].
Future<bool> confirmStartSymptomTimer(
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

/// Asks the Restart question for [name]: [Start over from now], [Stop it and
/// start new], [Cancel] (`null`).
Future<SymptomRestartChoice?> askSymptomRestart(
  BuildContext context,
  String name,
) {
  final texts = AppLocalizations.of(context);
  return showDialog<SymptomRestartChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.timer_restartTitle(name)),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(SymptomRestartChoice.startOver),
          child: Text(texts.activityTimer_startOver),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(SymptomRestartChoice.stopAndStartNew),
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

/// Whether choosing "Starting now" on the saved, stopped symptom [initial]
/// goes ahead (Q-47). Nothing saved is replaced when it has no saved time, or
/// when the form already holds a "Starting now" start; otherwise the user is
/// asked, naming the saved times. [currentStart] is the form's start.
Future<bool> askSymptomStartNow(
  BuildContext context,
  WidgetRef ref, {
  required SymptomInput initial,
  required EventTime? currentStart,
}) async {
  final savedStart = initial.start;
  final savedEnd = initial.end;
  if ((savedStart == null && savedEnd == null) ||
      currentStart?.kind == EventTimeKind.live) {
    return true;
  }
  final texts = AppLocalizations.of(context);
  return confirmStartSymptomTimer(
    context,
    startText: savedStart == null
        ? null
        : symptomTimeText(ref, texts, savedStart),
    endText: savedEnd == null ? null : symptomTimeText(ref, texts, savedEnd),
  );
}
