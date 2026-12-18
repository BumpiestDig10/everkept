import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/logging/log.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/event_time_field.dart';
import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../attachments/ui/attachments_editor_controller.dart';
import '../../attachments/ui/record_attachments_editor.dart';
import '../../labels/domain/label.dart';
import '../../labels/providers.dart';
import '../../profiles/providers.dart';
import '../data/activities_repository.dart';
import '../domain/activity.dart';
import '../domain/activity_rules.dart';
import '../../timers/domain/timer_models.dart';
import '../../timers/domain/timer_rules.dart';
import '../../timers/providers.dart';
import '../providers.dart';
import '../domain/activity_conflicts.dart';
import 'activity_conflict_dialogs.dart';
import 'activity_field_error.dart';
import 'activity_running_buttons.dart';
import 'activity_texts.dart';
import 'activity_timer_dialogs.dart';
import 'activity_type_picker.dart';

/// `/records/activities/new` and `/records/activities/:id/edit`: the activity
/// form (`02_FEATURES.md` §8). No field is required (D-40). Save is in the app
/// bar, leaving with unsaved changes asks "Discard changes?".
class ActivityFormScreen extends ConsumerWidget {
  /// Creates the form; [activityId] is set when an existing activity is
  /// edited.
  const ActivityFormScreen({super.key, this.activityId});

  /// The activity being edited, or `null` for a new one.
  final String? activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = activityId;
    if (id == null) return const _ActivityForm();
    final entry = ref.watch(activityByIdProvider(id));
    final files = ref.watch(activityAttachmentsProvider(id));
    final texts = AppLocalizations.of(context);
    final loaded = entry.value;
    if (entry.hasValue && loaded == null) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.activityForm_titleEdit)),
        body: Center(child: Text(texts.activityDetail_missing)),
      );
    }
    if (loaded == null || !files.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.activityForm_titleEdit)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _ActivityForm(
      key: ValueKey(id),
      initial: loaded,
      savedAttachments: files.requireValue,
    );
  }
}

class _ActivityForm extends ConsumerStatefulWidget {
  const _ActivityForm({
    super.key,
    this.initial,
    this.savedAttachments = const [],
  });

  final ActivityEntry? initial;
  final List<RecordAttachment> savedAttachments;

  @override
  ConsumerState<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends ConsumerState<_ActivityForm> {
  late final TextEditingController _notes;
  late final AttachmentsEditorController _files;
  ActivityType? _type;
  String _customName = '';
  EventTime? _start;
  EventTime? _end;
  List<RecordIssue<ActivityField>> _issues = const [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  /// "Stop it and start new" was chosen: on Save a new timer starts (Q-47).
  bool _startNewAfterSave = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial?.content;
    _notes = TextEditingController(text: c?.notes ?? '');
    _type = c?.type;
    _customName = c?.customName ?? '';
    _start = c?.start;
    _end = c?.end;
    _files = AttachmentsEditorController(widget.savedAttachments)
      ..addListener(_filesChanged);
  }

  @override
  void dispose() {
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

  /// True while the activity is a running timer: a "Starting now" start that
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

  /// The start field changed. "Starting now" on a saved, stopped activity
  /// asks first (Q-47); on a running one it is ignored (Q-49).
  Future<void> _onStartChanged(EventTime? value) async {
    final initial = widget.initial?.content;
    final chosenNow = value != null && value.kind == EventTimeKind.live;
    if (!chosenNow || initial == null) return _applyStart(value);
    if (initial.isOngoing) return;
    final go = await askStartNow(
      context,
      ref,
      initial: initial,
      currentStart: _start,
    );
    if (go && mounted) _applyStart(value);
  }

  /// [Stop NAME]: the form's end becomes now; it stops on Save.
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

  /// [Restart NAME] on the edit page of a running activity (Q-49).
  Future<void> _restartInForm() async {
    final initial = widget.initial?.content;
    if (initial == null) return;
    final name = activityTitle(AppLocalizations.of(context), initial);
    final choice = await askRestartOnPage(context, name);
    final zone = ref.read(displayZoneProvider).value;
    if (choice == null || !mounted || zone == null) return;
    if (choice == RestartPageChoice.startOver) {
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

  ActivityInput _input() => ActivityInput(
    type: _type,
    customName: _customName,
    start: _start,
    end: _end,
    notes: _notes.text,
    isOngoing: _ongoing,
  );

  Future<void> _save() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final check = ActivityRules.check(
      _input(),
      today: activityTodayDate(ref),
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
    final ActivitiesRepository repository = ref.read(
      activitiesRepositoryProvider,
    );
    final startNew =
        initial != null &&
        initial.content.isOngoing &&
        _startNewAfterSave &&
        check.value!.end != null &&
        !check.value!.isOngoing;
    String? newId;
    try {
      if (startNew) {
        final saved = check.value!;
        newId = await ref
            .read(timerServiceProvider)
            .stopAndStartNew(
              TimerRecordType.activity,
              TimerInput(
                profileId: initial.profileId,
                activityType: saved.type,
                customName: saved.customName,
              ),
              stoppedId: initial.id,
              saveStopped: () async {
                await repository.update(
                  initial.id,
                  saved,
                  changes: _files.changes,
                );
              },
            );
      } else if (initial == null) {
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
      if (!mounted) return;
      setState(() => _saving = false);
      if (error is ActivityAlreadyRunning || error is DuplicateActivity) {
        await showActivityConflict(context, error as Exception);
        return;
      }
      Log.e('activities', 'E-GEN-901', error);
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
      unawaited(router.pushReplacement('/records/activities/$newId'));
    }
  }

  String? _errorFor(AppLocalizations texts, ActivityField field) =>
      activityIssueText(texts, _issues, field);

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final editing = widget.initial != null;
    ref.watch(activeProfileIdProvider);
    final ongoing = _ongoing;
    final names = [
      for (final label
          in ref.watch(labelsProvider(LabelType.activity)).asData?.value ??
              const <Label>[])
        label.value,
    ];
    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            editing
                ? texts.activityForm_titleEdit
                : texts.activityForm_titleNew,
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(texts.activityForm_save),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ActivityTypePicker(
              type: _type,
              customName: _customName,
              names: names,
              error: _errorFor(texts, ActivityField.customName),
              onTypeChanged: (t) => _edit(() => _type = t),
              onNameChanged: (v) => _edit(() => _customName = v),
            ),
            if (ongoing && (widget.initial?.content.isOngoing ?? false)) ...[
              const SizedBox(height: 16),
              ActivityRunningButtons(
                name: activityTitle(texts, widget.initial!.content),
                onStop: _stopInForm,
                onRestart: _restartInForm,
              ),
            ],
            EventTimeField(
              label: texts.activityForm_startLabel,
              value: _start,
              allowStartingNow: ongoing || _start?.kind != EventTimeKind.live,
              onChanged: _onStartChanged,
            ),
            ActivityFieldError(_errorFor(texts, ActivityField.start)),
            if (!ongoing) ...[
              const SizedBox(height: 8),
              EventTimeField(
                label: texts.activityForm_endLabel,
                value: _end,
                notBefore: _start,
                onChanged: (v) => _edit(() => _end = v),
              ),
              ActivityFieldError(_errorFor(texts, ActivityField.end)),
            ],
            const SizedBox(height: 16),
            RecordAttachmentsEditor(
              controller: _files,
              ownerType: activityOwnerType,
              enabled: !_saving,
            ),
            ActivityFieldError(_errorFor(texts, ActivityField.attachments)),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              labelText: texts.activityForm_notesLabel,
              maxLines: 4,
              errorText: _errorFor(texts, ActivityField.notes),
              onChanged: (_) => _edit(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
