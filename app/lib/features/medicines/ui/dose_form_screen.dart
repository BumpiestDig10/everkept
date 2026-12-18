import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/event_time_field.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../attachments/ui/attachments_editor_controller.dart';
import '../../attachments/ui/record_attachments_editor.dart';
import '../../profiles/providers.dart';
import '../domain/dose.dart';
import '../domain/dose_rules.dart';
import '../domain/medicine.dart';
import '../providers.dart';
import 'dose_item_editor.dart';
import 'new_medicine_dialog.dart';

/// `/records/doses/new` and `/records/doses/:id/edit`: the dose form
/// (`02_FEATURES.md` §6). No field is required (D-40). With [medicineId] (and
/// [now]) the form opens with that medicine taken and the time set to the
/// current minute ("Log a dose now").
class DoseFormScreen extends ConsumerWidget {
  /// Creates the form; [doseId] is set when a dose is edited.
  const DoseFormScreen({
    super.key,
    this.doseId,
    this.medicineId,
    this.medicineIds = const [],
    this.now = false,
  });

  /// The dose being edited, or `null` for a new one.
  final String? doseId;

  /// The medicine to pre-fill on a new dose, or `null`.
  final String? medicineId;

  /// Several medicines to pre-fill on a new dose, one item each (the tap of a
  /// medicine reminder made in Reminders, owner Q-86).
  final List<String> medicineIds;

  /// True to start with the time set to the current minute.
  final bool now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = doseId;
    if (id == null) {
      return _DoseForm(medicineIds: [?medicineId, ...medicineIds], now: now);
    }
    final dose = ref.watch(doseByIdProvider(id));
    final files = ref.watch(doseAttachmentsProvider(id));
    final texts = AppLocalizations.of(context);
    final loaded = dose.value;
    if (dose.hasValue && loaded == null) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.doseForm_titleEdit)),
        body: Center(child: Text(texts.doseDetail_missing)),
      );
    }
    if (loaded == null || !files.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.doseForm_titleEdit)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _DoseForm(
      key: ValueKey(id),
      initial: loaded,
      savedAttachments: files.requireValue,
    );
  }
}

class _DoseForm extends ConsumerStatefulWidget {
  const _DoseForm({
    super.key,
    this.initial,
    this.savedAttachments = const [],
    this.medicineIds = const [],
    this.now = false,
  });

  final Dose? initial;
  final List<RecordAttachment> savedAttachments;
  final List<String> medicineIds;
  final bool now;

  @override
  ConsumerState<_DoseForm> createState() => _DoseFormState();
}

class _DoseFormState extends ConsumerState<_DoseForm> {
  late final TextEditingController _notes;
  late final AttachmentsEditorController _files;
  late final List<DoseItemState> _items;
  final List<DoseItemState> _removed = [];
  final Map<String, MedicineInput> _pending = {};
  int _pendingCount = 0;
  EventTime? _start;
  List<RecordIssue<DoseField>> _issues = const [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial?.content;
    _notes = TextEditingController(text: c?.notes ?? '');
    _start = c?.start;
    _items = [for (final i in c?.items ?? const []) DoseItemState(i)];
    if (widget.initial == null) {
      for (final medicine in widget.medicineIds) {
        _items.add(DoseItemState(DoseItemInput(medicineId: medicine)));
      }
    }
    _files = AttachmentsEditorController(widget.savedAttachments)
      ..addListener(_filesChanged);
    if (widget.initial == null && widget.now) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _setNow());
    }
  }

  // "Log a dose now": approximate, the current minute (nothing rounded).
  Future<void> _setNow() async {
    final zone = await ref.read(displayZoneProvider.future);
    if (!mounted) return;
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final moment = zone.localAt(nowMs);
    setState(() {
      _start = EventTime.approx(
        localDate: moment.localDate,
        minute: moment.minute,
        zone: zone,
      );
    });
  }

  @override
  void dispose() {
    _notes.dispose();
    _files.dispose();
    for (final item in [..._items, ..._removed]) {
      item.amount.dispose();
    }
    super.dispose();
  }

  void _filesChanged() {
    if (mounted) setState(() {});
  }

  void _edit(VoidCallback change) => setState(() {
    _dirty = true;
    change();
  });

  bool get _hasChanges => !_saved && (_dirty || _files.isDirty);

  DoseInput _input() => DoseInput(
    start: _start,
    items: [for (final i in _items) i.input],
    newMedicines: {
      for (final e in _pending.entries)
        if (_items.any((i) => i.medicineId == e.key)) e.key: e.value,
    },
    notes: _notes.text,
  );

  String _today() {
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final zone = ref.read(displayZoneProvider).value;
    if (zone != null) return zone.localAt(nowMs).localDate;
    return LocalDate.fromUtc(
      DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true),
    );
  }

  // "+ New medicine": the medicine is only kept in the form. It is created
  // with the dose when Save is pressed, in the dose's transaction, and
  // "Discard changes" drops it (Q-43).
  Future<void> _newMedicine(DoseItemState item) async {
    final input = await NewMedicineDialog.show(context);
    if (input == null || !mounted) return;
    final id = 'new:${++_pendingCount}';
    _edit(() {
      _pending[id] = input;
      item.medicineId = id;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final check = DoseRules.check(
      _input(),
      today: _today(),
      attachmentCount: _files.count,
    );
    if (!check.isValid) {
      setState(() => _issues = check.issues);
      return;
    }
    final initial = widget.initial;
    setState(() {
      _saving = true;
      _issues = const [];
    });
    final profileId = await ref.read(activeProfileIdProvider.future);
    if (!mounted) return;
    if (initial == null && profileId == null) {
      setState(() => _saving = false);
      return;
    }
    final repository = ref.read(dosesRepositoryProvider);
    try {
      if (initial == null) {
        await repository.create(
          profileId!,
          check.value!,
          changes: _files.changes,
        );
      } else {
        await repository.update(
          initial.id,
          check.value!,
          changes: _files.changes,
        );
      }
    } on Object catch (error) {
      Log.e('doses', 'E-GEN-901', error);
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
    router.pop();
  }

  // The error of one item's "Instead of" list (too many, or its own medicine
  // in it, EC-MED-04). Only the checked items can have one.
  String? _replacedError(AppLocalizations texts, DoseItemState item) {
    if (!_issues.any((i) => i.field == DoseField.replaced)) return null;
    final input = item.input;
    if (input.medicineId != null &&
        input.replacedMedicineIds.contains(input.medicineId)) {
      return doseErrorText(texts, DoseField.replaced, false);
    }
    if (input.replacedMedicineIds.length + input.erasedReplacedNames.length >
        DoseRules.maxReplaced) {
      return doseErrorText(texts, DoseField.replaced, true);
    }
    return null;
  }

  Widget _error(AppLocalizations texts, DoseField field) {
    for (final issue in _issues) {
      if (issue.field != field) continue;
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          doseErrorText(texts, field, issue.kind == RecordIssueKind.tooMany)!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final editing = widget.initial != null;
    final profileId = ref.watch(activeProfileIdProvider).value;
    final saved = profileId == null
        ? const <({String id, MedicineInput content})>[]
        : [
            for (final m
                in ref.watch(medicineListProvider(profileId)).value ??
                    const <Medicine>[])
              (id: m.id, content: m.content),
          ];
    // The medicines made in this form are offered in every item (Q-43).
    final medicines = [
      ...saved,
      for (final e in _pending.entries) (id: e.key, content: e.value),
    ];
    // Prescribed medicines first (`02_FEATURES.md` §6).
    final replaceable = [
      ...saved.where((m) => m.content.isPrescribed == true),
      ...saved.where((m) => m.content.isPrescribed != true),
    ];
    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            editing ? texts.doseForm_titleEdit : texts.doseForm_titleNew,
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(texts.doseForm_save),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            EventTimeField(
              label: texts.doseForm_timeLabel,
              value: _start,
              onChanged: (v) => _edit(() => _start = v),
            ),
            _error(texts, DoseField.start),
            const SizedBox(height: 16),
            Text(
              texts.doseForm_itemsHeading,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final item in _items)
              DoseItemEditor(
                key: ObjectKey(item),
                item: item,
                medicines: medicines,
                replaceable: replaceable,
                replacedError: _replacedError(texts, item),
                onChanged: () => _edit(() {}),
                onRemove: () => _edit(() {
                  _items.remove(item);
                  // Disposed with the form: still on screen this frame.
                  _removed.add(item);
                }),
                onNewMedicine: () => _newMedicine(item),
              ),
            _error(texts, DoseField.items),
            _error(texts, DoseField.itemAmount),
            OutlinedButton.icon(
              onPressed: _items.length >= DoseRules.maxItems
                  ? null
                  : () => _edit(
                      () => _items.add(DoseItemState(const DoseItemInput())),
                    ),
              icon: const Icon(Icons.add),
              label: Text(texts.doseForm_addItem),
            ),
            const SizedBox(height: 16),
            RecordAttachmentsEditor(
              controller: _files,
              ownerType: 'medicine_dose',
              enabled: !_saving,
            ),
            _error(texts, DoseField.attachments),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              labelText: texts.doseForm_notesLabel,
              maxLines: 4,
              errorText: _issues.any((i) => i.field == DoseField.notes)
                  ? texts.recordError_tooLong
                  : null,
              onChanged: (_) => _edit(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
