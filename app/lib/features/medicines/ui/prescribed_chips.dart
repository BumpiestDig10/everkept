import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// The "Prescribed by a doctor?" choice of the medicine form: Yes, No, or not
/// set (tapping the chosen one again clears it). Split from the form in
/// P10-T1c, behaviour unchanged.
class PrescribedChips extends StatelessWidget {
  /// Creates the chips for the chosen [value] (null = not set).
  const PrescribedChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// True for Yes, false for No, null for not set.
  final bool? value;

  /// Called with the new value.
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.medicineForm_prescribedLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(texts.medicineForm_yes),
              selected: value == true,
              onSelected: (on) => onChanged(on ? true : null),
            ),
            ChoiceChip(
              label: Text(texts.medicineForm_no),
              selected: value == false,
              onSelected: (on) => onChanged(on ? false : null),
            ),
          ],
        ),
      ],
    );
  }
}
