import 'package:material_ui/material_ui.dart';

import '../../../core/time/event_time.dart';
import '../../../core/ui/event_time_field.dart';
import '../../../l10n/app_localizations.dart';
import 'symptom_field_error.dart';

/// "Noticed at" and "Went away at" of the symptom form (`02_FEATURES.md` §9).
/// "Starting now" is offered for the start; while the symptom runs
/// ([ongoing]) the end field is not shown.
class SymptomTimeFields extends StatelessWidget {
  /// Creates the fields.
  const SymptomTimeFields({
    super.key,
    required this.start,
    required this.end,
    required this.ongoing,
    required this.onStartChanged,
    required this.onEndChanged,
    this.startError,
    this.endError,
  });

  /// The start, or `null` for "Not set".
  final EventTime? start;

  /// The end, or `null` for "Not set".
  final EventTime? end;

  /// True while the symptom is a running timer.
  final bool ongoing;

  /// Called with the new start.
  final ValueChanged<EventTime?> onStartChanged;

  /// Called with the new end.
  final ValueChanged<EventTime?> onEndChanged;

  /// An error shown under the start field.
  final String? startError;

  /// An error shown under the end field.
  final String? endError;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EventTimeField(
          label: texts.symptomForm_startLabel,
          value: start,
          allowStartingNow: ongoing || start?.kind != EventTimeKind.live,
          onChanged: onStartChanged,
        ),
        SymptomFieldError(startError),
        if (!ongoing) ...[
          const SizedBox(height: 8),
          EventTimeField(
            label: texts.symptomForm_endLabel,
            value: end,
            notBefore: start,
            onChanged: onEndChanged,
          ),
          Text(
            texts.symptomForm_endHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          SymptomFieldError(endError),
        ],
      ],
    );
  }
}
