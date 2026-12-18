import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/repeatable_entry_list.dart';
import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../attachments/ui/attachments_editor_controller.dart';
import '../../attachments/ui/record_attachments_editor.dart';
import '../../profiles/providers.dart';
import '../../timers/domain/timer_rules.dart';
import '../data/symptoms_repository.dart';
import '../domain/symptom.dart';
import '../domain/symptom_rules.dart';
import 'symptom_entry_list_block.dart';
import 'symptom_field_error.dart';
import 'symptom_form_commit.dart';
import 'symptom_running_buttons.dart';
import 'symptom_sections_editor.dart';
import 'symptom_severity_field.dart';
import 'symptom_texts.dart';
import 'symptom_time_fields.dart';
import 'symptom_timer_dialogs.dart';

/// The symptom form itself, filled from [initial] when a saved symptom is
/// edited (`02_FEATURES.md` §9).
class SymptomForm extends ConsumerStatefulWidget {
  /// Creates the form.
  const SymptomForm({
    super.key,
    this.initial,
    this.savedAttachments = const [],
  });

  /// The symptom being edited, or `null` for a new one.
  final SymptomRecord? initial;

  /// The symptom's saved attachments.
  final List<RecordAttachment> savedAttachments;

  @override
  ConsumerState<SymptomForm> createState() => SymptomFormState();
}

/// The state of [SymptomForm].
class SymptomFormState extends ConsumerState<SymptomForm> {
  late final TextEditingController _description;
  late final TextEditingController _bodyArea;
  late final TextEditingController _notes;
  late final AttachmentsEditorController _files;
  int? _severity;
  EventTime? _start;
  EventTime? _end;
  late List<RepeatableEntry> _remedies;
  late List<RepeatableEntry> _relief;
  late List<SymptomSectionInput> _sections;
  List<RecordIssue<SymptomField>> _issues = const [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  /// "Stop it and start new" was chosen: on Save a new symptom starts (Q-47).
  bool _startNewAfterSave = false;

  static List<SymptomEntryInput> _entries(List<RepeatableEntry> rows) => [
    for (final r in rows) SymptomEntryInput(text: r.text, time: r.time),
  ];

  static List<RepeatableEntry> _rows(List<SymptomEntryInput> entries) => [
    for (final e in entries) RepeatableEntry(text: e.text ?? '', time: e.time),
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.initial?.content;
    _description = TextEditingController(text: c?.description ?? '');
    _bodyArea = TextEditingController(text: c?.bodyArea ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _severity = c?.severity;
    _start = c?.start;
    _end = c?.end;
    _remedies = _rows(c?.remedies ?? const []);
    _relief = _rows(c?.relief ?? const []);
    _sections = c?.sections ?? const [];
    _files = AttachmentsEditorController(widget.savedAttachments)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _description.dispose();
    _bodyArea.dispose();
    _notes.dispose();
    _files.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) => setState(() {
    _dirty = true;
    change();
  });

  bool get _hasChanges => !_saved && (_dirty || _files.isDirty);

  /// True while the symptom is a running timer: a "Starting now" start that
  /// was just chosen or belonged to a running record, and no end (D-18).
  bool get _ongoing {
    final start = _start;
    if (start == null || start.kind != EventTimeKind.live || _end != null) {
      return false;
    }
    final initial = widget.initial?.content;
    return initial == null || initial.isOngoing || start != initial.start;
  }

  void _applyStart(EventTime? value) => _edit(() {
    // "Starting now" starts a running timer, which has no end yet.
    if (value != null && value.kind == EventTimeKind.live && value != _start) {
      _end = null;
    }
    _start = value;
    _startNewAfterSave = false;
  });

  int get _nowMs =>
      ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;

  /// The start field changed. "Starting now" on a saved, stopped symptom asks
  /// first (Q-47); on a running one it is ignored (Q-49).
  Future<void> _onStartChanged(EventTime? value) async {
    final initial = widget.initial?.content;
    final chosenNow = value != null && value.kind == EventTimeKind.live;
    if (!chosenNow || initial == null) return _applyStart(value);
    if (initial.isOngoing) return;
    final go = await askSymptomStartNow(
      context,
      ref,
      initial: initial,
      currentStart: _start,
    );
    if (go && mounted) _applyStart(value);
  }

  /// [It went away now]: the form's end becomes now; it stops on Save.
  void _stopInForm() {
    final zone = ref.read(displayZoneProvider).value;
    final initial = widget.initial?.content;
    if (zone == null || initial == null) return;
    _edit(() {
      _start = initial.start;
      _end = TimerRules.liveEnd(
        start: initial.start,
        nowMs: _nowMs,
        zone: zone,
      );
      _startNewAfterSave = false;
    });
  }

  /// [Restart NAME] on the edit page of a running symptom (Q-49).
  Future<void> _restartInForm() async {
    final initial = widget.initial?.content;
    if (initial == null) return;
    final name = symptomTitle(AppLocalizations.of(context), initial);
    final choice = await askSymptomRestart(context, name);
    final zone = ref.read(displayZoneProvider).value;
    if (choice == null || !mounted || zone == null) return;
    if (choice == SymptomRestartChoice.startOver) {
      _edit(() {
        _start = EventTime.liveAt(utcMs: _nowMs, zone: zone);
        _end = null;
        _startNewAfterSave = false;
      });
    } else {
      _stopInForm();
      setState(() => _startNewAfterSave = true);
    }
  }

  SymptomInput _input() => SymptomInput(
    description: _description.text,
    bodyArea: _bodyArea.text,
    severity: _severity,
    start: _start,
    end: _end,
    notes: _notes.text,
    isOngoing: _ongoing,
    remedies: _entries(_remedies),
    relief: _entries(_relief),
    sections: _sections,
  );

  Future<void> _save() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final check = SymptomRules.check(
      _input(),
      today: symptomTodayDate(ref),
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
    final startNew =
        initial != null &&
        initial.content.isOngoing &&
        _startNewAfterSave &&
        check.value!.end != null &&
        !check.value!.isOngoing;
    String? newId;
    try {
      newId = await commitSymptom(
        ref,
        initial: initial,
        profileId: profileId,
        value: check.value!,
        changes: _files.changes,
        startNew: startNew,
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      Log.e('symptoms', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
    router.pop();
    if (newId != null) {
      unawaited(router.pushReplacement('/records/symptoms/$newId'));
    }
  }

  String? _errorFor(AppLocalizations texts, SymptomField field) =>
      symptomIssueText(texts, _issues, field);

  String? _firstError(AppLocalizations texts, List<SymptomField> fields) {
    for (final field in fields) {
      final text = _errorFor(texts, field);
      if (text != null) return text;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final editing = widget.initial != null;
    ref.watch(activeProfileIdProvider);
    final ongoing = _ongoing;
    final sectionNames = symptomSectionNames(ref);
    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            editing ? texts.symptomForm_titleEdit : texts.symptomForm_titleNew,
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(texts.symptomForm_save),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (ongoing && (widget.initial?.content.isOngoing ?? false)) ...[
              SymptomRunningButtons(
                name: symptomTitle(texts, widget.initial!.content),
                onStop: _stopInForm,
                onRestart: _restartInForm,
              ),
              const SizedBox(height: 16),
            ],
            AppTextField(
              controller: _description,
              labelText: texts.symptomForm_descriptionLabel,
              maxLines: 3,
              errorText: _errorFor(texts, SymptomField.description),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _bodyArea,
              labelText: texts.symptomForm_bodyAreaLabel,
              errorText: _errorFor(texts, SymptomField.bodyArea),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            SymptomSeverityField(
              value: _severity,
              errorText: _errorFor(texts, SymptomField.severity),
              onChanged: (v) => _edit(() => _severity = v),
            ),
            const SizedBox(height: 8),
            SymptomTimeFields(
              start: _start,
              end: _end,
              ongoing: ongoing,
              startError: _errorFor(texts, SymptomField.start),
              endError: _errorFor(texts, SymptomField.end),
              onStartChanged: _onStartChanged,
              onEndChanged: (v) => _edit(() => _end = v),
            ),
            const SizedBox(height: 16),
            SymptomEntryListBlock(
              heading: texts.symptomForm_remediesHeading,
              hint: texts.symptomForm_remediesHint,
              initial: _remedies,
              errorText: _firstError(texts, const [
                SymptomField.remedies,
                SymptomField.remedyText,
                SymptomField.remedyTime,
              ]),
              onChanged: (rows) => _edit(() => _remedies = rows),
            ),
            const SizedBox(height: 16),
            SymptomEntryListBlock(
              heading: texts.symptomForm_reliefHeading,
              hint: texts.symptomForm_reliefHint,
              initial: _relief,
              errorText: _firstError(texts, const [
                SymptomField.relief,
                SymptomField.reliefText,
                SymptomField.reliefTime,
              ]),
              onChanged: (rows) => _edit(() => _relief = rows),
            ),
            const SizedBox(height: 16),
            SymptomSectionsEditor(
              initial: _sections,
              names: sectionNames,
              errorText: _firstError(texts, const [
                SymptomField.sections,
                SymptomField.sectionName,
                SymptomField.sectionEntries,
                SymptomField.sectionEntryText,
                SymptomField.sectionEntryTime,
              ]),
              onChanged: (sections) => _edit(() => _sections = sections),
            ),
            const SizedBox(height: 16),
            RecordAttachmentsEditor(
              controller: _files,
              ownerType: symptomOwnerType,
              enabled: !_saving,
            ),
            SymptomFieldError(_errorFor(texts, SymptomField.attachments)),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              labelText: texts.symptomForm_notesLabel,
              maxLines: 4,
              errorText: _errorFor(texts, SymptomField.notes),
              onChanged: (_) => _edit(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
