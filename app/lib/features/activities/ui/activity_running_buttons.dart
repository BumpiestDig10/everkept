import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// [Stop NAME] and [Restart NAME] on the edit page of a running activity
/// (`02_FEATURES.md` §8, Q-49). They change only the form; Save applies them.
class ActivityRunningButtons extends StatelessWidget {
  /// Creates the buttons for the activity called [name].
  const ActivityRunningButtons({
    super.key,
    required this.name,
    required this.onStop,
    required this.onRestart,
  });

  /// The activity's shown name, for example "Run".
  final String name;

  /// Called by [Stop NAME].
  final VoidCallback onStop;

  /// Called by [Restart NAME].
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton(
          onPressed: onStop,
          child: Text(texts.timer_stopNamed(name)),
        ),
        OutlinedButton(
          onPressed: onRestart,
          child: Text(texts.timer_restartNamed(name)),
        ),
      ],
    );
  }
}
