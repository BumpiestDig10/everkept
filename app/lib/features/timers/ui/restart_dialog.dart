import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/timer_models.dart';

/// "Restart NAME?" with [Start over from now], [Stop it and start new] and
/// [Cancel] (`02_FEATURES.md` §8, Q-49). Returns the choice, or `null` for
/// Cancel.
Future<RestartChoice?> askRestartChoice(BuildContext context, String name) {
  final texts = AppLocalizations.of(context);
  return showDialog<RestartChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.timer_restartTitle(name)),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(RestartChoice.startOver),
          child: Text(texts.activityTimer_startOver),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(RestartChoice.stopAndStartNew),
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
