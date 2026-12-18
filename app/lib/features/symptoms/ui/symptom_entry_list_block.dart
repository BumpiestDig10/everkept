import 'package:material_ui/material_ui.dart';

import '../../../core/ui/repeatable_entry_list.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/symptom_rules.dart';

/// One list of the symptom form (Remedies taken or Relief noticed): a
/// heading, a hint and a [RepeatableEntryList] (`02_FEATURES.md` §9, PD-09).
class SymptomEntryListBlock extends StatelessWidget {
  /// Creates the block.
  const SymptomEntryListBlock({
    super.key,
    required this.heading,
    required this.hint,
    required this.initial,
    required this.onChanged,
    this.errorText,
  });

  /// The heading, for example "Remedies taken".
  final String heading;

  /// The hint under the heading.
  final String hint;

  /// The rows to start with.
  final List<RepeatableEntry> initial;

  /// Called with all rows after every change.
  final ValueChanged<List<RepeatableEntry>> onChanged;

  /// An error shown under the list.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: theme.textTheme.titleMedium),
        Text(hint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        RepeatableEntryList(
          initial: initial,
          addTooltip: texts.entryList_add,
          removeTooltip: texts.entryList_remove,
          textLabel: texts.entryList_textLabel,
          timeLabel: texts.entryList_timeLabel,
          maxEntries: SymptomRules.maxEntriesPerList,
          maxTextLength: SymptomRules.maxEntryTextLength,
          errorText: errorText,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
