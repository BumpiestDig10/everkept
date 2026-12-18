import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/time_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/dose.dart';
import '../domain/dose_rules.dart';
import '../domain/food_relation_warning.dart';
import '../domain/medicine.dart';
import 'dose_texts.dart';
import 'medicine_texts.dart';

/// One medicine of the dose form: its values and its own text controller.
class DoseItemState {
  /// Creates the state of an item from [item].
  DoseItemState(DoseItemInput item)
    : medicineId = item.medicineId,
      nameSnapshot = item.nameSnapshot,
      foodRelation = item.actualFoodRelation,
      isSubstitute = item.isSubstitute,
      replaced = [...item.replacedMedicineIds],
      erasedReplaced = [...item.erasedReplacedNames],
      amount = TextEditingController(text: item.amount ?? '');

  /// The picked medicine, or `null`.
  String? medicineId;

  /// The name saved with the item (kept while no medicine is picked).
  String? nameSnapshot;

  /// The actual food relation, never pre-filled (PD-28).
  FoodRelation? foodRelation;

  /// True when this item is a substitute ("This is a substitute").
  bool isSubstitute;

  /// The "Instead of" medicines of this item, shown while it is ticked.
  List<String> replaced;

  /// Names of erased "Instead of" medicines, kept on edit (EC-MED-02).
  List<String> erasedReplaced;

  /// The amount text.
  final TextEditingController amount;

  /// The item as the domain input.
  DoseItemInput get input => DoseItemInput(
    medicineId: medicineId,
    nameSnapshot: medicineId == null ? nameSnapshot : null,
    amount: amount.text,
    actualFoodRelation: foodRelation,
    isSubstitute: isSubstitute,
    replacedMedicineIds: isSubstitute ? replaced : const [],
    erasedReplacedNames: isSubstitute ? erasedReplaced : const [],
  );
}

/// The card of one dose item (`02_FEATURES.md` §6): the medicine picker with
/// "+ New medicine", the amount, the actual food relation, the substitute
/// checkbox with, while it is ticked, this item's own "Instead of" list
/// (owner Q-44), and, under the food relation, the warning of PD-28.
class DoseItemEditor extends ConsumerWidget {
  /// Creates the editor of [item]. [medicines] are this profile's medicines
  /// that are not in the bin.
  const DoseItemEditor({
    super.key,
    required this.item,
    required this.medicines,
    required this.replaceable,
    this.replacedError,
    required this.onChanged,
    required this.onRemove,
    required this.onNewMedicine,
  });

  /// The item.
  final DoseItemState item;

  /// The medicines that can be picked.
  final List<({String id, MedicineInput content})> medicines;

  /// The saved medicines offered in "Instead of" (prescribed first).
  final List<({String id, MedicineInput content})> replaceable;

  /// The error text of this item's "Instead of" list, or `null`.
  final String? replacedError;

  /// Called after the item changed.
  final VoidCallback onChanged;

  /// Called when the remove button is tapped.
  final VoidCallback onRemove;

  /// Called when "+ New medicine" is tapped.
  final VoidCallback onNewMedicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    final picked = medicines.where((m) => m.id == item.medicineId).firstOrNull;
    // A medicine that is not in the list is in Recently deleted: it stays
    // selected as "A medicine in Recently deleted" (Q-42, EC-MED-03).
    final inBin = item.medicineId != null && picked == null;
    final warning = picked == null
        ? null
        : FoodRelationWarning.forSchedule(
            picked.content.schedule,
            actual: item.foodRelation,
          );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey(item.medicineId),
                    initialValue: item.medicineId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: texts.doseForm_itemMedicine,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(texts.doseForm_itemNone),
                      ),
                      if (inBin)
                        DropdownMenuItem<String?>(
                          value: item.medicineId,
                          child: Text(
                            texts.link_medicineInBin,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      for (final m in medicines)
                        DropdownMenuItem<String?>(
                          value: m.id,
                          child: Text(
                            medicineTitle(texts, m.content),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      item.medicineId = v;
                      // The item's own medicine is never in its own list.
                      item.replaced.remove(v);
                      onChanged();
                    },
                  ),
                ),
                IconButton(
                  tooltip: texts.doseForm_itemRemove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onRemove,
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onNewMedicine,
                icon: const Icon(Icons.add),
                label: Text(texts.doseForm_newMedicine),
              ),
            ),
            AppTextField(
              controller: item.amount,
              labelText: texts.doseForm_itemAmount,
              onChanged: (_) => onChanged(),
            ),
            const SizedBox(height: 8),
            Text(texts.doseForm_itemFood, style: theme.textTheme.labelMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final relation in FoodRelation.values)
                  ChoiceChip(
                    label: Text(foodRelationText(texts, relation)),
                    selected: item.foodRelation == relation,
                    onSelected: (on) {
                      item.foodRelation = on ? relation : null;
                      onChanged();
                    },
                  ),
              ],
            ),
            if (warning != null)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: warning.isHighlighted
                      ? theme.colorScheme.errorContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  foodWarningText(
                    texts,
                    warning,
                    medicineName: medicineTitle(texts, picked!.content),
                    use24Hour: use24Hour,
                  ),
                  style: warning.isHighlighted
                      ? TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onErrorContainer,
                        )
                      : null,
                ),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(texts.doseForm_itemSubstitute),
              value: item.isSubstitute,
              onChanged: (on) {
                item.isSubstitute = on ?? false;
                if (!item.isSubstitute) {
                  // Unticking hides and clears the list.
                  item.replaced = [];
                  item.erasedReplaced = [];
                }
                onChanged();
              },
            ),
            if (item.isSubstitute) ...[
              Text(
                texts.doseForm_replacedHeading,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  // A medicine in Recently deleted stays selected (Q-42).
                  for (final id in item.replaced)
                    if (!replaceable.any((m) => m.id == id))
                      FilterChip(
                        label: Text(texts.link_medicineInBin),
                        selected: true,
                        onSelected: (_) {
                          item.replaced.remove(id);
                          onChanged();
                        },
                      ),
                  for (final m in replaceable)
                    if (m.id != item.medicineId)
                      FilterChip(
                        label: Text(medicineTitle(texts, m.content)),
                        selected: item.replaced.contains(m.id),
                        onSelected: (on) {
                          on
                              ? item.replaced.add(m.id)
                              : item.replaced.remove(m.id);
                          onChanged();
                        },
                      ),
                ],
              ),
              if (replacedError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    replacedError!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The text under the dose form's lists for the issue [field] of
/// [DoseRules], or `null` when there is none.
String? doseErrorText(AppLocalizations texts, DoseField field, bool tooMany) =>
    switch (field) {
      DoseField.items => texts.doseError_tooManyItems,
      DoseField.itemAmount => texts.doseError_amountTooLong,
      DoseField.replaced =>
        tooMany ? texts.doseError_tooManyReplaced : texts.doseError_selfReplace,
      DoseField.notes => texts.recordError_tooLong,
      DoseField.attachments => texts.recordError_tooMany,
      DoseField.start => texts.recordError_invalid,
    };
