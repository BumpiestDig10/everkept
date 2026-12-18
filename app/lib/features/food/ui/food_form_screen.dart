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
import '../../attachments/ui/attachments_editor_controller.dart';
import '../../attachments/ui/record_attachments_editor.dart';
import '../../profiles/providers.dart';
import '../data/food_repository.dart';
import '../domain/food_entry.dart';
import '../domain/food_rules.dart';
import '../providers.dart';
import 'food_texts.dart';

/// `/records/food/new` and `/records/food/:id/edit`: the food and drink form
/// (`02_FEATURES.md` §7). No field is required (D-40). Save is in the app bar,
/// leaving with unsaved changes asks "Discard changes?".
class FoodFormScreen extends ConsumerWidget {
  /// Creates the form; [foodId] is set when an existing entry is edited.
  const FoodFormScreen({super.key, this.foodId});

  /// The entry being edited, or `null` for a new one.
  final String? foodId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = foodId;
    if (id == null) return const _FoodForm();
    final entry = ref.watch(foodByIdProvider(id));
    final files = ref.watch(foodAttachmentsProvider(id));
    final texts = AppLocalizations.of(context);
    final loaded = entry.value;
    if (entry.hasValue && loaded == null) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.foodForm_titleEdit)),
        body: Center(child: Text(texts.foodDetail_missing)),
      );
    }
    if (loaded == null || !files.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.foodForm_titleEdit)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _FoodForm(
      key: ValueKey(id),
      initial: loaded,
      savedAttachments: files.requireValue,
    );
  }
}

class _FoodForm extends ConsumerStatefulWidget {
  const _FoodForm({super.key, this.initial, this.savedAttachments = const []});

  final FoodEntry? initial;
  final List<RecordAttachment> savedAttachments;

  @override
  ConsumerState<_FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends ConsumerState<_FoodForm> {
  late final TextEditingController _description;
  late final TextEditingController _quantity;
  late final TextEditingController _notes;
  late final AttachmentsEditorController _files;
  FoodCategory? _category;
  EventTime? _start;
  EventTime? _end;
  List<RecordIssue<FoodField>> _issues = const [];
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial?.content;
    _description = TextEditingController(text: c?.description ?? '');
    _quantity = TextEditingController(text: c?.quantity ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _category = c?.category;
    _start = c?.start;
    _end = c?.end;
    _files = AttachmentsEditorController(widget.savedAttachments)
      ..addListener(_filesChanged);
  }

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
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

  FoodEntryInput _input() => FoodEntryInput(
    category: _category,
    description: _description.text,
    quantity: _quantity.text,
    start: _start,
    end: _end,
    notes: _notes.text,
  );

  Future<void> _save() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final check = FoodRules.check(
      _input(),
      today: foodTodayDate(ref),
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
    final FoodRepository repository = ref.read(foodRepositoryProvider);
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
      Log.e('food', 'E-GEN-901', error);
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

  String? _errorFor(AppLocalizations texts, FoodField field) {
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

  Widget _error(AppLocalizations texts, FoodField field) {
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
            editing ? texts.foodForm_titleEdit : texts.foodForm_titleNew,
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(texts.foodForm_save),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              texts.foodForm_categoryLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final category in FoodCategory.values)
                  ChoiceChip(
                    label: Text(foodCategoryText(texts, category)),
                    selected: _category == category,
                    onSelected: (on) =>
                        _edit(() => _category = on ? category : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _description,
              labelText: texts.foodForm_descriptionLabel,
              hintText: texts.foodForm_descriptionHint,
              maxLines: 3,
              errorText: _errorFor(texts, FoodField.description),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _quantity,
              labelText: texts.foodForm_quantityLabel,
              hintText: texts.foodForm_quantityHint,
              errorText: _errorFor(texts, FoodField.quantity),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: 16),
            EventTimeField(
              label: texts.foodForm_startLabel,
              value: _start,
              onChanged: (v) => _edit(() => _start = v),
            ),
            _error(texts, FoodField.start),
            const SizedBox(height: 8),
            EventTimeField(
              label: texts.foodForm_endLabel,
              value: _end,
              notBefore: _start,
              onChanged: (v) => _edit(() => _end = v),
            ),
            _error(texts, FoodField.end),
            const SizedBox(height: 16),
            RecordAttachmentsEditor(
              controller: _files,
              ownerType: foodOwnerType,
              enabled: !_saving,
            ),
            _error(texts, FoodField.attachments),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              labelText: texts.foodForm_notesLabel,
              maxLines: 4,
              errorText: _errorFor(texts, FoodField.notes),
              onChanged: (_) => _edit(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
