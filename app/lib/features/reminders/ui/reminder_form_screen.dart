import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart' show ReminderRow;
import '../../../core/logging/log.dart';
import '../../../core/time/time_bucket.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/reminder_models.dart';
import '../providers.dart';
import 'reminder_medicine_picker.dart';
import 'reminder_permission.dart';
import 'reminder_refusal_text.dart';
import 'reminder_texts.dart';

/// The `/more/reminders/new` and `/more/reminders/:id/edit` form: the fields
/// of the reminder's type, its weekdays and the on/off switch. A medicine
/// reminder is not made here, it comes from the medicine's schedule
/// ("Remind me").
class ReminderFormScreen extends ConsumerStatefulWidget {
  /// Creates the form: a new reminder of [type], or the edit of [reminderId].
  const ReminderFormScreen({super.key, this.type, this.reminderId});

  /// The type of a new reminder.
  final ReminderType? type;

  /// The reminder to edit, or `null` for a new one.
  final String? reminderId;

  @override
  ConsumerState<ReminderFormScreen> createState() => _ReminderFormState();
}

class _ReminderFormState extends ConsumerState<ReminderFormScreen> {
  final _label = TextEditingController();
  final _interval = TextEditingController(text: '60');
  ReminderType _type = ReminderType.water;
  int _minute = 13 * 60;
  int _start = 8 * 60;
  int _end = 20 * 60;
  int _mask = Weekdays.every;
  bool _enabled = true;
  bool _loaded = false;
  bool _saving = false;
  bool _deleting = false;
  ReminderRow? _existing;
  // A time of day instead of a clock time (food, sleep, exercise; Q-86).
  TimeBucket? _bucket;
  // A list medicine reminder's medicines, in tick order (Q-86).
  List<String> _medicineIds = [];

  @override
  void initState() {
    super.initState();
    _type = widget.type ?? ReminderType.water;
    _minute = switch (_type) {
      ReminderType.sleep => 22 * 60,
      ReminderType.exercise => 18 * 60,
      _ => 13 * 60,
    };
    final id = widget.reminderId;
    if (id == null) {
      _loaded = true;
    } else {
      _load(id);
    }
  }

  Future<void> _load(String id) async {
    final repo = ref.read(remindersRepositoryProvider);
    final row = await repo.byId(id);
    final medicines = await repo.medicineIdsOf(id);
    if (!mounted) return;
    setState(() {
      _loaded = true;
      if (row == null) return;
      _existing = row;
      _type = ReminderType.fromKey(row.reminderType) ?? _type;
      _label.text = row.label ?? '';
      _minute = row.minute ?? _minute;
      _bucket = TimeBucket.fromKey(row.bucket ?? '');
      _medicineIds = medicines;
      _start = row.windowStartMinute ?? _start;
      _end = row.windowEndMinute ?? _end;
      _interval.text = '${row.intervalMinutes ?? 60}';
      _mask = row.weekdaysMask;
      _enabled = row.enabled;
    });
  }

  @override
  void dispose() {
    _label.dispose();
    _interval.dispose();
    super.dispose();
  }

  Future<int?> _pick(int initial) async {
    final use24Hour = ref.read(use24HourProvider).value ?? false;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24Hour),
        child: child!,
      ),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  Future<void> _save() async {
    final texts = AppLocalizations.of(context);
    final profileId =
        _existing?.profileId ?? ref.read(activeProfileIdProvider).value;
    if (profileId == null || _saving || !mounted) return;
    setState(() => _saving = true);
    try {
      var enabled = _enabled;
      var savedOff = false;
      if (enabled && !await askReminderPermission(context, ref)) {
        // Without the permission the reminder is saved switched off.
        enabled = false;
        savedOff = true;
      }
      final label = _label.text.trim();
      final input = ReminderInput(
        profileId: profileId,
        type: _type,
        label: label.isEmpty ? null : label,
        scheduleTimeId: _existing?.scheduleTimeId,
        medicineIds: _type == ReminderType.medicine ? _medicineIds : const [],
        minute: _type == ReminderType.water || _bucket != null ? null : _minute,
        bucket: _type == ReminderType.water ? null : _bucket,
        windowStartMinute: _type == ReminderType.water ? _start : null,
        windowEndMinute: _type == ReminderType.water ? _end : null,
        intervalMinutes: _type == ReminderType.water
            ? int.tryParse(_interval.text.trim())
            : null,
        weekdaysMask: _mask,
        enabled: enabled,
      );
      final repo = ref.read(remindersRepositoryProvider);
      final id = widget.reminderId;
      if (id == null) {
        await repo.create(input);
      } else {
        await repo.update(id, input);
      }
      if (!mounted) return;
      if (savedOff) _show(texts.reminders_savedOff);
      Navigator.of(context).pop();
    } on ReminderRefused catch (refused) {
      if (mounted) _show(reminderRefusalText(texts, refused));
    } on Object catch (error) {
      Log.e('reminders', 'E-GEN-901', error);
      if (mounted) _show(texts.error_generic);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final texts = AppLocalizations.of(context);
    final id = widget.reminderId;
    if (id == null) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.reminderForm_deleteTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(texts.reminderForm_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(texts.reminderForm_deleteConfirm),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    // A modal overlay covers the form until the delete and the new plan end
    // (P9-T9, Q-86).
    setState(() => _deleting = true);
    try {
      await ref.read(remindersRepositoryProvider).delete(id);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      Log.e('reminders', 'E-GEN-901', error);
      if (mounted) {
        setState(() => _deleting = false);
        _show(texts.error_generic);
      }
    }
  }

  void _show(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    // Watched so the active profile is loaded when Save is pressed.
    ref.watch(activeProfileIdProvider);
    String clock(int minute) =>
        reminderClockText(texts, minute, use24Hour: use24Hour);
    Widget timeRow(String title, int value, ValueChanged<int> onPicked) =>
        ListTile(
          title: Text(title),
          subtitle: Text(clock(value)),
          trailing: const Icon(Icons.access_time),
          onTap: () async {
            final picked = await _pick(value);
            if (picked != null) setState(() => onPicked(picked));
          },
        );
    return PopScope(
      canPop: !_deleting,
      child: Stack(
        children: [
          _form(context, texts, timeRow),
          if (_deleting) _deletingOverlay(context, texts),
        ],
      ),
    );
  }

  Widget _medicinePicker() => ReminderMedicinePicker(
    medicines: ref.watch(pickableMedicinesProvider).value ?? const [],
    selected: _medicineIds,
    onToggle: (id, ticked) => setState(
      () => _medicineIds = ticked
          ? [..._medicineIds, id]
          : [
              for (final other in _medicineIds)
                if (other != id) other,
            ],
    ),
  );

  /// Clock time or time of day (the choice of the medicine schedule editor).
  Widget _timeChoice(AppLocalizations texts) => Wrap(
    spacing: 8,
    children: [
      ChoiceChip(
        label: Text(texts.medicineForm_scheduleModeClock),
        selected: _bucket == null,
        onSelected: (_) => setState(() {
          _minute = _bucket?.startMinute ?? _minute;
          _bucket = null;
        }),
      ),
      ChoiceChip(
        label: Text(texts.timeField_modeBucket),
        selected: _bucket != null,
        onSelected: (_) =>
            setState(() => _bucket ??= TimeBucket.forMinute(_minute)),
      ),
    ],
  );

  Widget _bucketChips(AppLocalizations texts) {
    return Wrap(
      spacing: 8,
      children: [
        for (final b in TimeBucket.values)
          ChoiceChip(
            label: Text(reminderBucketName(texts, b)),
            selected: _bucket == b,
            onSelected: (_) => setState(() => _bucket = b),
          ),
      ],
    );
  }

  Widget _deletingOverlay(BuildContext context, AppLocalizations texts) =>
      Positioned.fill(
        child: Material(
          color: Colors.black54,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  texts.reminderForm_deleting,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _form(
    BuildContext context,
    AppLocalizations texts,
    Widget Function(String, int, ValueChanged<int>) timeRow,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.reminderId == null
              ? texts.reminderForm_newTitle
              : texts.reminderForm_editTitle,
        ),
      ),
      body: !_loaded
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  reminderTypeName(texts, _type),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _label,
                  labelText: texts.reminderForm_label,
                  maxLength: 60,
                ),
                if (_type == ReminderType.water) ...[
                  timeRow(
                    texts.reminderForm_windowStart,
                    _start,
                    (v) => _start = v,
                  ),
                  timeRow(texts.reminderForm_windowEnd, _end, (v) => _end = v),
                  AppTextField(
                    controller: _interval,
                    labelText: texts.reminderForm_interval,
                    numeric: true,
                  ),
                ] else ...[
                  if (_type == ReminderType.medicine) _medicinePicker(),
                  _timeChoice(texts),
                  if (_bucket == null)
                    timeRow(
                      texts.reminderForm_time,
                      _minute,
                      (v) => _minute = v,
                    )
                  else
                    _bucketChips(texts),
                ],
                const SizedBox(height: 12),
                Text(
                  texts.reminderForm_days,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var day = 0; day < 7; day++)
                      FilterChip(
                        label: Text(weekdaysText(texts, 1 << day)),
                        selected: _mask & (1 << day) != 0,
                        onSelected: (on) => setState(
                          () => _mask = on
                              ? _mask | (1 << day)
                              : _mask & ~(1 << day),
                        ),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(texts.reminderForm_enabled),
                  value: _enabled,
                  onChanged: (on) => setState(() => _enabled = on),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving
                        ? texts.reminderForm_saving
                        : texts.reminderForm_save,
                  ),
                ),
                if (widget.reminderId != null)
                  TextButton(
                    onPressed: _delete,
                    child: Text(texts.reminderForm_delete),
                  ),
              ],
            ),
    );
  }
}
