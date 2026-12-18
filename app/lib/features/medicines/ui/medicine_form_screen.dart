import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/label_field.dart';
import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../reminders/providers.dart';
import '../../attachments/ui/attachments_editor_controller.dart';
import '../../attachments/ui/record_attachments_editor.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../doctor_visits/providers.dart';
import '../../labels/domain/label.dart';
import '../../labels/providers.dart';
import '../../profiles/providers.dart';
import '../domain/medicine.dart';
import '../domain/medicine_rules.dart';
import '../providers.dart';
import 'course_date_field.dart';
import 'medicine_field_error.dart';
import 'medicine_form_chips.dart';
import 'medicine_status_chips.dart';
import 'prescribed_chips.dart';
import 'prescribed_visit_picker.dart';
import 'schedule_editor.dart';

/// `/records/medicines/new` and `/records/medicines/:id/edit`: the medicine
/// form (`02_FEATURES.md` §5). No field is required (D-40). [linkVisitId] is
/// set by "+ Add medicine from this visit" (PD-29): the form then opens with
/// "prescribed" on and that visit chosen.
class MedicineFormScreen extends ConsumerWidget {
  /// Creates the form; [medicineId] is set when a medicine is edited.
  const MedicineFormScreen({super.key, this.medicineId, this.linkVisitId});

  /// The medicine being edited, or `null` for a new one.
  final String? medicineId;

  /// The visit to pre-link on a new medicine, or `null`.
  final String? linkVisitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = medicineId;
    if (id == null) return _MedicineForm(linkVisitId: linkVisitId);
    final medicine = ref.watch(medicineByIdProvider(id));
    final files = ref.watch(medicineAttachmentsProvider(id));
    final texts = AppLocalizations.of(context);
    final loaded = medicine.value;
    if (medicine.hasValue && loaded == null) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.medicineForm_titleEdit)),
        body: Center(child: Text(texts.medicineDetail_missing)),
      );
    }
    if (loaded == null || !files.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.medicineForm_titleEdit)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _MedicineForm(
      key: ValueKey(id),
      initial: loaded,
      savedAttachments: files.requireValue,
    );
  }
}

class _MedicineForm extends ConsumerStatefulWidget {
  const _MedicineForm({
    super.key,
    this.initial,
    this.savedAttachments = const [],
    this.linkVisitId,
  });

  final Medicine? initial;
  final List<RecordAttachment> savedAttachments;
  final String? linkVisitId;

  @override
  ConsumerState<_MedicineForm> createState() => _MedicineFormState();
}

class _MedicineFormState extends ConsumerState<_MedicineForm> {
  late final TextEditingController _strength;
  late final TextEditingController _doseAmount;
  late final TextEditingController _notes;
  late final AttachmentsEditorController _files;
  late final List<ScheduleRowState> _rows;
  final List<ScheduleRowState> _removedRows = [];
  String _name = '';
  MedicineForm? _form;
  bool? _prescribed;
  String? _visitId;
  String? _courseStart;
  String? _courseEnd;
  MedicineStatus _status = MedicineStatus.active;
  List<RecordIssue<MedicineField>> _issues = const [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial?.content;
    _strength = TextEditingController(text: c?.strength ?? '');
    _doseAmount = TextEditingController(text: c?.doseAmount ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _name = c?.name ?? '';
    _form = c?.form;
    _prescribed = c?.isPrescribed;
    _visitId = c?.prescribedVisitId;
    _courseStart = c?.courseStartDate;
    _courseEnd = c?.courseEndDate;
    _status = c?.status ?? MedicineStatus.active;
    _rows = [for (final r in c?.schedule ?? const []) ScheduleRowState(r)];
    // Opened from a visit (PD-29): prescribed, at that visit.
    final link = widget.linkVisitId;
    if (widget.initial == null && link != null) {
      _prescribed = true;
      _visitId = link;
    }
    _files = AttachmentsEditorController(widget.savedAttachments)
      ..addListener(_filesChanged);
  }

  @override
  void dispose() {
    _strength.dispose();
    _doseAmount.dispose();
    _notes.dispose();
    _files.dispose();
    for (final row in [..._rows, ..._removedRows]) {
      row.amount.dispose();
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

  MedicineInput _input() => MedicineInput(
    name: _name,
    strength: _strength.text,
    form: _form,
    doseAmount: _doseAmount.text,
    isPrescribed: _prescribed,
    prescribedVisitId: _visitId,
    courseStartDate: _courseStart,
    courseEndDate: _courseEnd,
    status: _status,
    schedule: [for (final row in _rows) row.input],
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

  Future<void> _save() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final check = MedicineRules.check(_input(), attachmentCount: _files.count);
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
    final repository = ref.read(medicinesRepositoryProvider);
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
      Log.e('medicines', 'E-GEN-901', error);
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    // The reminders follow the saved schedule (P9-T4, Q-79).
    try {
      unawaited(ref.read(reminderSchedulerProvider).rescheduleAll());
    } on Object catch (error) {
      Log.e('reminders', 'E-NOT-705', error);
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
    router.pop();
  }

  String? _errorFor(AppLocalizations texts, MedicineField field) =>
      medicineFieldError(texts, _issues, field);

  Widget _error(AppLocalizations texts, MedicineField field) {
    final text = _errorFor(texts, field);
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final editing = widget.initial != null;
    final profile = ref.watch(activeProfileIdProvider);
    final names = [
      for (final l
          in ref.watch(labelsProvider(LabelType.medicineName)).asData?.value ??
              const <Label>[])
        l.value,
    ];
    final profileId = profile.value;
    final List<DoctorVisitInputWithId> visits = profileId == null
        ? const <DoctorVisitInputWithId>[]
        : [
            for (final v
                in ref.watch(visitListProvider(profileId)).value ?? const [])
              (id: v.id, content: v.content),
          ];
    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            editing
                ? texts.medicineForm_titleEdit
                : texts.medicineForm_titleNew,
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(texts.medicineForm_save),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LabelField(
              labels: names,
              value: _name,
              labelText: texts.medicineForm_nameLabel,
              maxLength: MedicineRules.maxNameLength,
              onChanged: (v) => _edit(() => _name = v),
            ),
            _error(texts, MedicineField.name),
            const SizedBox(height: 16),
            AppTextField(
              controller: _strength,
              labelText: texts.medicineForm_strengthLabel,
              errorText: _errorFor(texts, MedicineField.strength),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            MedicineFormChips(
              value: _form,
              onChanged: (f) => _edit(() => _form = f),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _doseAmount,
              labelText: texts.medicineForm_doseAmountLabel,
              errorText: _errorFor(texts, MedicineField.doseAmount),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            PrescribedChips(
              value: _prescribed,
              onChanged: (v) => _edit(() => _prescribed = v),
            ),
            if (_prescribed == true) ...[
              const SizedBox(height: 12),
              PrescribedVisitPicker(
                visitId: _visitId,
                visits: visits,
                onChanged: (v) => _edit(() => _visitId = v),
              ),
            ],
            const SizedBox(height: 16),
            CourseDateField(
              label: texts.medicineForm_courseStartLabel,
              value: _courseStart,
              today: _today(),
              errorText: _errorFor(texts, MedicineField.courseStart),
              onChanged: (v) => _edit(() => _courseStart = v),
            ),
            CourseDateField(
              label: texts.medicineForm_courseEndLabel,
              value: _courseEnd,
              today: _today(),
              errorText: _errorFor(texts, MedicineField.courseEnd),
              onChanged: (v) => _edit(() => _courseEnd = v),
            ),
            const SizedBox(height: 8),
            MedicineStatusChips(
              value: _status,
              onChanged: (s) => _edit(() => _status = s),
            ),
            const SizedBox(height: 16),
            ScheduleEditor(
              rows: _rows,
              onChanged: () => _edit(() {}),
              onAdd: () => _edit(
                () => _rows.add(ScheduleRowState(const ScheduleTimeInput())),
              ),
              onRemove: (row) => _edit(() {
                _rows.remove(row);
                // Disposed with the form: the row is still on screen this frame.
                _removedRows.add(row);
              }),
            ),
            _error(texts, MedicineField.schedule),
            _error(texts, MedicineField.scheduleAmount),
            const SizedBox(height: 16),
            RecordAttachmentsEditor(
              controller: _files,
              ownerType: 'medicine',
              enabled: !_saving,
              includeScanMedicine: true,
            ),
            _error(texts, MedicineField.attachments),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              labelText: texts.medicineForm_notesLabel,
              maxLines: 4,
              errorText: _errorFor(texts, MedicineField.notes),
              onChanged: (_) => _edit(() {}),
            ),
          ],
        ),
      ),
    );
  }
}

/// A visit id with its content, for the picker.
typedef DoctorVisitInputWithId = ({String id, DoctorVisitInput content});
