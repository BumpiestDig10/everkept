import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/label_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../labels/domain/label.dart';
import '../../labels/providers.dart';
import '../domain/medicine.dart';
import '../domain/medicine_rules.dart';
import 'medicine_texts.dart';

/// The quick "+ New medicine" form of the dose form (`02_FEATURES.md` §6):
/// name (a label), strength and form, all optional. It returns the entered
/// [MedicineInput], or `null` when cancelled or when a value is too long.
class NewMedicineDialog extends ConsumerStatefulWidget {
  /// Creates the dialog.
  const NewMedicineDialog({super.key});

  /// Shows the dialog.
  static Future<MedicineInput?> show(BuildContext context) =>
      showDialog<MedicineInput>(
        context: context,
        builder: (_) => const NewMedicineDialog(),
      );

  @override
  ConsumerState<NewMedicineDialog> createState() => _NewMedicineDialogState();
}

class _NewMedicineDialogState extends ConsumerState<NewMedicineDialog> {
  final TextEditingController _strength = TextEditingController();
  String _name = '';
  MedicineForm? _form;
  bool _tooLong = false;

  @override
  void dispose() {
    _strength.dispose();
    super.dispose();
  }

  void _add() {
    final check = MedicineRules.check(
      MedicineInput(name: _name, strength: _strength.text, form: _form),
    );
    if (!check.isValid) {
      setState(() => _tooLong = true);
      return;
    }
    Navigator.of(context).pop(check.value);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final names = [
      for (final l
          in ref.watch(labelsProvider(LabelType.medicineName)).asData?.value ??
              const <Label>[])
        l.value,
    ];
    return AlertDialog(
      title: Text(texts.doseForm_newMedicineTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabelField(
              labels: names,
              value: _name,
              labelText: texts.medicineForm_nameLabel,
              maxLength: MedicineRules.maxNameLength,
              onChanged: (v) => setState(() => _name = v),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _strength,
              labelText: texts.medicineForm_strengthLabel,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final f in MedicineForm.values)
                  ChoiceChip(
                    label: Text(medicineFormText(texts, f)),
                    selected: _form == f,
                    onSelected: (on) => setState(() => _form = on ? f : null),
                  ),
              ],
            ),
            if (_tooLong)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  texts.recordError_tooLong,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.doseForm_newMedicineCancel),
        ),
        FilledButton(
          onPressed: _add,
          child: Text(texts.doseForm_newMedicineAdd),
        ),
      ],
    );
  }
}
