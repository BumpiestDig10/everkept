import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/medicine.dart';
import 'medicine_texts.dart';

/// The "Status" choice of the medicine form (active or stopped). Split from
/// the form in P10-T1c, behaviour unchanged.
class MedicineStatusChips extends StatelessWidget {
  /// Creates the chips for the chosen [value].
  const MedicineStatusChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// The chosen status.
  final MedicineStatus value;

  /// Called with the tapped status.
  final ValueChanged<MedicineStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          texts.medicineForm_statusLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final s in MedicineStatus.values)
              ChoiceChip(
                label: Text(medicineStatusText(texts, s)),
                selected: value == s,
                onSelected: (_) => onChanged(s),
              ),
          ],
        ),
      ],
    );
  }
}
