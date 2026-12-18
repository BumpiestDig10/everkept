import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/medicine.dart';
import 'medicine_texts.dart';

/// The "Form" choice of the medicine form (`02_FEATURES.md` §5): tablet,
/// capsule, …; tapping the chosen one again clears it. Split from the form in
/// P10-T1c, behaviour unchanged.
class MedicineFormChips extends StatelessWidget {
  /// Creates the chips for the chosen [value] (null = not set).
  const MedicineFormChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// The chosen form, or null.
  final MedicineForm? value;

  /// Called with the new form, or null when the chosen one is tapped again.
  final ValueChanged<MedicineForm?> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.medicineForm_formLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final f in MedicineForm.values)
              ChoiceChip(
                label: Text(medicineFormText(texts, f)),
                selected: value == f,
                onSelected: (on) => onChanged(on ? f : null),
              ),
          ],
        ),
      ],
    );
  }
}
