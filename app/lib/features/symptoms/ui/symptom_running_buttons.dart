import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// [It went away now] and [Restart NAME] on the edit page of a running
/// symptom (`02_FEATURES.md` §9, Q-49, Q-51). They change only the form; Save
/// applies them.
class SymptomRunningButtons extends StatelessWidget {
  /// Creates the buttons for the symptom called [name].
  const SymptomRunningButtons({
    super.key,
    required this.name,
    required this.onStop,
    required this.onRestart,
  });

  /// The symptom's shown name (its description, or "Symptom").
  final String name;

  /// Called by [It went away now].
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
        FilledButton(onPressed: onStop, child: Text(texts.timer_wentAway)),
        OutlinedButton(
          onPressed: onRestart,
          child: Text(texts.timer_restartNamed(name)),
        ),
      ],
    );
  }
}
