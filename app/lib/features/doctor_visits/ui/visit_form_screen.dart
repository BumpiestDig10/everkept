import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/logging/log.dart';
import '../../../core/time/event_time.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/event_time_field.dart';
import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../profiles/providers.dart';
import '../domain/doctor_visit.dart';
import '../domain/visit_rules.dart';
import '../providers.dart';
import '../../attachments/ui/attachments_editor_controller.dart';
import '../../attachments/ui/record_attachments_editor.dart';
import 'visit_form_symptoms.dart';
import 'visit_place_fields.dart';
import 'visit_texts.dart';

/// `/records/visits/new` and `/records/visits/:id/edit`: the visit form
/// (`02_FEATURES.md` §4). No field is required (D-40). Save is in the app bar,
/// leaving with unsaved changes asks "Discard changes?".
class VisitFormScreen extends ConsumerWidget {
  /// Creates the form; [visitId] is set when an existing visit is edited.
  const VisitFormScreen({super.key, this.visitId});

  /// The visit being edited, or `null` for a new one.
  final String? visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = visitId;
    if (id == null) return const _VisitForm();
    final visit = ref.watch(visitByIdProvider(id));
    final files = ref.watch(visitAttachmentsProvider(id));
    final texts = AppLocalizations.of(context);
    final loaded = visit.value;
    if (visit.hasValue && loaded == null) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.visitForm_titleEdit)),
        body: Center(child: Text(texts.visitDetail_missing)),
      );
    }
    if (loaded == null || !files.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.visitForm_titleEdit)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _VisitForm(
      key: ValueKey(id),
      initial: loaded,
      savedAttachments: files.requireValue,
    );
  }
}

class _VisitForm extends ConsumerStatefulWidget {
  const _VisitForm({super.key, this.initial, this.savedAttachments = const []});

  final DoctorVisit? initial;
  final List<RecordAttachment> savedAttachments;

  @override
  ConsumerState<_VisitForm> createState() => _VisitFormState();
}

class _VisitFormState extends ConsumerState<_VisitForm> {
  late final TextEditingController _reasonText;
  late final TextEditingController _notes;
  late final AttachmentsEditorController _files;
  VisitReasonType? _reasonType;
  String _hospital = '';
  String _doctor = '';
  EventTime? _start;
  EventTime? _end;
  List<String> _linkedSymptoms = const [];
  List<RecordIssue<VisitField>> _issues = const [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial?.content;
    _reasonText = TextEditingController(text: c?.reasonText ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _reasonType = c?.reasonType;
    _hospital = c?.hospitalName ?? '';
    _doctor = c?.doctorName ?? '';
    _start = c?.start;
    _end = c?.end;
    _linkedSymptoms = c?.linkedSymptomIds ?? const [];
    _files = AttachmentsEditorController(widget.savedAttachments)
      ..addListener(_filesChanged);
  }

  @override
  void dispose() {
    _reasonText.dispose();
    _notes.dispose();
    _files.dispose();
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

  DoctorVisitInput _input() => DoctorVisitInput(
    reasonType: _reasonType,
    reasonText: _reasonText.text,
    hospitalName: _hospital,
    doctorName: _doctor,
    start: _start,
    end: _end,
    notes: _notes.text,
    linkedSymptomIds: _linkedSymptoms,
  );

  // Saves like Save. With [addMedicine] it then opens the Medicine form with
  // this visit linked; the user ends on the visit's detail either way
  // (owner Q-44).
  Future<void> _save({bool addMedicine = false}) async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final check = VisitRules.check(
      _input(),
      today: todayDate(ref),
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
    // Read (not watched) here, so wait for the first value.
    final profileId = await ref.read(activeProfileIdProvider.future);
    if (!mounted) return;
    if (initial == null && profileId == null) {
      setState(() => _saving = false);
      return;
    }
    final repository = ref.read(doctorVisitsRepositoryProvider);
    String? visitId = initial?.id;
    try {
      if (initial == null) {
        visitId = await repository.create(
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
      Log.e('visits', 'E-GEN-901', error);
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
    if (!addMedicine || visitId == null) {
      router.pop();
      return;
    }
    final next = '/records/medicines/new?visit=$visitId';
    if (initial == null) {
      // A new visit: its detail takes the form's place, so Back from the
      // Medicine form lands on it.
      unawaited(router.pushReplacement('/records/visits/$visitId'));
    } else {
      router.pop();
    }
    unawaited(router.push(next));
  }

  String? _errorFor(AppLocalizations texts, VisitField field) {
    for (final issue in _issues) {
      if (issue.field != field) continue;
      return switch (issue.kind) {
        RecordIssueKind.tooLong => texts.recordError_tooLong,
        RecordIssueKind.tooMany => texts.recordError_tooMany,
        RecordIssueKind.futureDate => texts.timeField_futureDate,
        RecordIssueKind.endNotAfterStart => texts.timeField_endNotAfter,
        RecordIssueKind.liveNotAllowed ||
        RecordIssueKind.invalid => texts.recordError_invalid,
      };
    }
    return null;
  }

  Widget _error(AppLocalizations texts, VisitField field) {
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
    // Keeps the active profile loaded, so Save can read it at once.
    ref.watch(activeProfileIdProvider);
    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            editing ? texts.visitForm_titleEdit : texts.visitForm_titleNew,
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(texts.visitForm_save),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              texts.visitForm_reasonTypeLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final type in VisitReasonType.values)
                  ChoiceChip(
                    label: Text(visitReasonText(texts, type)),
                    selected: _reasonType == type,
                    onSelected: (on) =>
                        _edit(() => _reasonType = on ? type : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _reasonText,
              labelText: texts.visitForm_reasonTextLabel,
              hintText: texts.visitForm_reasonTextHint,
              maxLines: 3,
              errorText: _errorFor(texts, VisitField.reasonText),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            VisitPlaceFields(
              hospital: _hospital,
              doctor: _doctor,
              onHospitalChanged: (v) => _edit(() => _hospital = v),
              onDoctorChanged: (v) => _edit(() => _doctor = v),
            ),
            _error(texts, VisitField.hospital),
            _error(texts, VisitField.doctor),
            const SizedBox(height: 16),
            EventTimeField(
              label: texts.visitForm_startLabel,
              value: _start,
              onChanged: (v) => _edit(() => _start = v),
            ),
            _error(texts, VisitField.start),
            const SizedBox(height: 8),
            EventTimeField(
              label: texts.visitForm_endLabel,
              value: _end,
              notBefore: _start,
              onChanged: (v) => _edit(() => _end = v),
            ),
            _error(texts, VisitField.end),
            const SizedBox(height: 16),
            VisitSymptomPicker(
              profileId:
                  widget.initial?.profileId ??
                  ref.watch(activeProfileIdProvider).value,
              selected: _linkedSymptoms,
              enabled: !_saving,
              onChanged: (ids) => _edit(() => _linkedSymptoms = ids),
            ),
            const SizedBox(height: 16),
            Text(
              texts.visitDetail_medicines,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: _saving ? null : () => _save(addMedicine: true),
                child: Text(texts.visitForm_saveAndAddMedicine),
              ),
            ),
            const SizedBox(height: 16),
            RecordAttachmentsEditor(
              controller: _files,
              ownerType: 'doctor_visit',
              enabled: !_saving,
            ),
            _error(texts, VisitField.attachments),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              labelText: texts.visitForm_notesLabel,
              maxLines: 4,
              errorText: _errorFor(texts, VisitField.notes),
              onChanged: (_) => _edit(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
