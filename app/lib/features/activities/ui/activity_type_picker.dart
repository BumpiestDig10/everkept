import 'package:material_ui/material_ui.dart';

import '../../../core/ui/label_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/activity.dart';
import '../domain/activity_rules.dart';
import 'activity_texts.dart';

/// The activity type chips of the form and, for "Other", the custom-name
/// field (a `LabelField` of the saved activity names, PD-08, PD-13).
class ActivityTypePicker extends StatelessWidget {
  /// Creates the picker. [error] is the custom-name error text, if any.
  const ActivityTypePicker({
    super.key,
    required this.type,
    required this.customName,
    required this.names,
    required this.onTypeChanged,
    required this.onNameChanged,
    this.error,
  });

  /// The chosen type, or `null`.
  final ActivityType? type;

  /// The typed custom name.
  final String customName;

  /// The saved custom names to suggest.
  final List<String> names;

  /// Called with the new type, or `null` when the chip was chosen again.
  final ValueChanged<ActivityType?> onTypeChanged;

  /// Called with the typed custom name.
  final ValueChanged<String> onNameChanged;

  /// The error under the custom-name field.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.activityForm_typeLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final t in ActivityType.values)
              ChoiceChip(
                label: Text(activityTypeText(texts, t)),
                selected: type == t,
                onSelected: (on) => onTypeChanged(on ? t : null),
              ),
          ],
        ),
        if (type == ActivityType.other) ...[
          const SizedBox(height: 16),
          LabelField(
            labels: names,
            value: customName,
            labelText: texts.activityForm_customNameLabel,
            maxLength: ActivityRules.maxCustomNameLength,
            onChanged: onNameChanged,
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ],
    );
  }
}
