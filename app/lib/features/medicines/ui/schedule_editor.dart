import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/time_bucket.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/medicine.dart';
import '../domain/medicine_rules.dart';
import '../../reminders/ui/reminder_permission.dart';
import 'medicine_texts.dart';

/// One row of the editor: its values and its own text controller.
class ScheduleRowState {
  /// Creates a row state from [row].
  ScheduleRowState(ScheduleTimeInput row)
    : id = row.id,
      remind = row.remind,
      minute = row.minute,
      bucket = row.bucket,
      foodRelation = row.foodRelation,
      amount = TextEditingController(text: row.amountOverride ?? '');

  /// The id of the stored row, kept on an edit so the row keeps its reminder
  /// (Q-79); `null` for a new row.
  final String? id;

  /// "Remind me": only a row with a clock time can have it (F-24).
  bool remind;

  /// The clock minute, or `null`.
  int? minute;

  /// The bucket, or `null`.
  TimeBucket? bucket;

  /// The food instruction, or `null`.
  FoodRelation? foodRelation;

  /// The amount override text.
  final TextEditingController amount;

  /// The row as the domain input.
  ScheduleTimeInput get input => ScheduleTimeInput(
    id: id,
    remind: remind && (minute != null || bucket != null),
    minute: minute,
    bucket: bucket,
    foodRelation: foodRelation,
    amountOverride: amount.text,
  );
}

enum _Mode { notSet, clock, bucket }

/// The schedule editor of the medicine form (`02_FEATURES.md` §5): up to 8
/// daily dose times, each a clock time (any minute), a time of day or not set,
/// with an optional food relation and amount, and add and remove.
class ScheduleEditor extends ConsumerWidget {
  /// Creates the editor over the form's [rows].
  const ScheduleEditor({
    super.key,
    required this.rows,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  /// The rows, owned by the form.
  final List<ScheduleRowState> rows;

  /// Called after a row changed.
  final VoidCallback onChanged;

  /// Called when "Add a time" is tapped.
  final VoidCallback onAdd;

  /// Called with the row to remove.
  final ValueChanged<ScheduleRowState> onRemove;

  Future<void> _pickClock(
    BuildContext context,
    WidgetRef ref,
    ScheduleRowState row,
  ) async {
    final use24Hour = ref.read(use24HourProvider).value ?? false;
    final initial = row.minute ?? 480;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24Hour),
        child: child!,
      ),
    );
    if (picked == null) return;
    row.minute = picked.hour * 60 + picked.minute;
    row.bucket = null;
    onChanged();
  }

  /// Remind me on needs the notification permission, asked just in time
  /// (`07_PERMISSIONS.md` §5); without it the switch stays off.
  Future<void> _setRemind(
    BuildContext context,
    WidgetRef ref,
    ScheduleRowState row,
    bool on,
  ) async {
    if (on && !await askReminderPermission(context, ref)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).reminders_savedOff),
          ),
        );
      }
      return;
    }
    row.remind = on;
    onChanged();
  }

  void _setMode(ScheduleRowState row, _Mode mode) {
    switch (mode) {
      case _Mode.notSet:
        row.minute = null;
        row.bucket = null;
        row.remind = false;
      case _Mode.clock:
        row.minute ??= row.bucket?.startMinute ?? 480;
        row.bucket = null;
      case _Mode.bucket:
        row.bucket ??= TimeBucket.forMinute(row.minute ?? 480);
        row.minute = null;
        row.remind = false;
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    final bucketNames = ArbTimeLabelTexts(texts);
    final modes = [
      (_Mode.notSet, texts.timeField_modeNotSet),
      (_Mode.clock, texts.medicineForm_scheduleModeClock),
      (_Mode.bucket, texts.timeField_modeBucket),
    ];
    bool selected(ScheduleRowState row, _Mode mode) => switch (mode) {
      _Mode.notSet => row.minute == null && row.bucket == null,
      _Mode.clock => row.minute != null,
      _Mode.bucket => row.bucket != null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.medicineForm_scheduleHeading,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(texts.medicineForm_scheduleHint),
        const SizedBox(height: 8),
        for (final row in rows)
          Card(
            key: ObjectKey(row),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          children: [
                            for (final (mode, text) in modes)
                              ChoiceChip(
                                label: Text(text),
                                selected: selected(row, mode),
                                onSelected: (_) => _setMode(row, mode),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: texts.medicineForm_scheduleRemove,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => onRemove(row),
                      ),
                    ],
                  ),
                  if (row.minute != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(texts.medicineForm_scheduleClockRow),
                      subtitle: Text(
                        scheduleRowText(
                          texts,
                          ScheduleTimeInput(minute: row.minute),
                          use24Hour: use24Hour,
                        ),
                      ),
                      trailing: const Icon(Icons.access_time),
                      onTap: () => _pickClock(context, ref, row),
                    ),
                  if (row.bucket != null)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final b in TimeBucket.values)
                          ChoiceChip(
                            label: Text(bucketNames.bucketName(b)),
                            selected: row.bucket == b,
                            onSelected: (_) {
                              row.bucket = b;
                              onChanged();
                            },
                          ),
                      ],
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(texts.medicineForm_remindMe),
                    subtitle: row.minute == null && row.bucket == null
                        ? Text(texts.medicineForm_remindHint)
                        : null,
                    value:
                        row.remind &&
                        (row.minute != null || row.bucket != null),
                    onChanged: row.minute == null && row.bucket == null
                        ? null
                        : (on) => _setRemind(context, ref, row, on),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.medicineForm_scheduleFood,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final relation in FoodRelation.values)
                        ChoiceChip(
                          label: Text(foodRelationText(texts, relation)),
                          selected: row.foodRelation == relation,
                          onSelected: (on) {
                            row.foodRelation = on ? relation : null;
                            onChanged();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: row.amount,
                    labelText: texts.medicineForm_scheduleAmount,
                    onChanged: (_) => onChanged(),
                  ),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: rows.length >= MedicineRules.maxScheduleTimes
              ? null
              : onAdd,
          icon: const Icon(Icons.add),
          label: Text(texts.medicineForm_scheduleAdd),
        ),
      ],
    );
  }
}
