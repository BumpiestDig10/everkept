import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/reminder_medicines.dart';

/// The medicine checkboxes of the medicine reminder form (owner Q-86,
/// `02` §15): the saved medicines not in the bin, stopped ones marked, and the
/// empty-state text when there is none. [selected] is in tick order.
class ReminderMedicinePicker extends StatelessWidget {
  /// Creates the picker.
  const ReminderMedicinePicker({
    super.key,
    required this.medicines,
    required this.selected,
    required this.onToggle,
  });

  /// The medicines to offer.
  final List<PickableMedicine> medicines;

  /// The ticked medicines, in the order they were ticked.
  final List<String> selected;

  /// Called with a medicine and whether it is now ticked.
  final void Function(String id, bool ticked) onToggle;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.reminderForm_medicines,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (medicines.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(texts.reminderForm_noMedicines),
          ),
        for (final medicine in medicines)
          CheckboxListTile(
            key: ValueKey('medicine-${medicine.id}'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              [
                medicine.name,
                if (medicine.strength != null && medicine.strength!.isNotEmpty)
                  medicine.strength!,
              ].join(' · '),
            ),
            subtitle: medicine.stopped
                ? Text(texts.reminderForm_medicineStopped)
                : null,
            value: selected.contains(medicine.id),
            onChanged: (on) => onToggle(medicine.id, on ?? false),
          ),
      ],
    );
  }
}
