import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/local_date.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profiles_repository.dart';
import '../domain/profile_rules.dart';
import '../providers.dart';

/// The profile form as a whole page (PD-01): name (the only required field),
/// optional date of birth and optional "Notes for doctor". It creates a new
/// profile, or edits [initial]. The same page is the first-profile screen of
/// onboarding (P3-T1).
class ProfileFormPage extends ConsumerStatefulWidget {
  /// Creates the page. [onSaved] gets the id of the saved profile.
  ///
  /// With [submitInAppBar] false the save button is placed under the fields
  /// (onboarding). [header] goes above the fields and [footer] under them.
  const ProfileFormPage({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSaved,
    this.initial,
    this.submitInAppBar = true,
    this.header,
    this.footer,
  });

  /// The app bar title.
  final String title;

  /// The text of the save button.
  final String submitLabel;

  /// Called after a successful save.
  final void Function(String id) onSaved;

  /// The profile being edited, or null to create one.
  final Profile? initial;

  /// True for the app bar button, false for a button under the fields.
  final bool submitInAppBar;

  /// A widget above the fields.
  final Widget? header;

  /// A widget under the fields (the delete button of the edit screen).
  final Widget? footer;

  @override
  ConsumerState<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends ConsumerState<ProfileFormPage> {
  late final TextEditingController _name;
  late final TextEditingController _notes;
  String? _dob;
  ProfileNameError? _nameError;
  bool _nameTaken = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _name = TextEditingController(text: initial?.name ?? '');
    _notes = TextEditingController(text: initial?.doctorNotes ?? '');
    _dob = initial?.dateOfBirth;
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    if (_saved) return false;
    final initial = widget.initial;
    return _name.text != (initial?.name ?? '') ||
        _notes.text != (initial?.doctorNotes ?? '') ||
        _dob != initial?.dateOfBirth;
  }

  String _today() {
    final now = ref.read(clockProvider).now();
    return LocalDate.format(now.year, now.month, now.day);
  }

  String _dobText(String value) {
    final p = value.split('-').map(int.parse).toList();
    return DateFormat('d MMM yyyy').format(DateTime(p[0], p[1], p[2]));
  }

  Future<void> _pickDob() async {
    final today = _today();
    final last = DateTime.parse(today);
    final current = _dob == null ? last : DateTime.parse(_dob!);
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(last) ? last : current,
      firstDate: DateTime(1900),
      lastDate: last,
    );
    if (picked == null || !mounted) return;
    setState(
      () => _dob = LocalDate.format(picked.year, picked.month, picked.day),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = ProfileRules.validateName(_name.text);
    final dobOk = ProfileRules.isValidDateOfBirth(_dob, _today());
    if (!result.isValid || !dobOk) {
      setState(() {
        _nameError = result.error;
        _nameTaken = false;
        if (!dobOk) _dob = null;
      });
      return;
    }
    final notes = _notes.text.trim();
    final input = ProfileInput(
      name: result.name!,
      dateOfBirth: _dob,
      doctorNotes: notes.isEmpty ? null : notes,
    );
    setState(() {
      _saving = true;
      _nameError = null;
      _nameTaken = false;
    });
    final repository = ref.read(profilesRepositoryProvider);
    ProfileSaveResult? saved;
    try {
      final initial = widget.initial;
      saved = initial == null
          ? await repository.create(input)
          : await repository.update(initial.id, input);
    } on Object catch (error) {
      Log.e('profiles', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
    }
    if (!mounted) return;
    if (saved == null) {
      setState(() => _saving = false);
      return;
    }
    if (saved.outcome == ProfileSaveOutcome.nameTaken) {
      setState(() {
        _saving = false;
        _nameTaken = true;
      });
      return;
    }
    setState(() {
      _saving = false;
      _saved = true;
    });
    widget.onSaved(saved.id!);
  }

  String? _nameErrorText(AppLocalizations texts) {
    if (_nameTaken) return texts.profileForm_nameTaken;
    return switch (_nameError) {
      ProfileNameError.required => texts.profileForm_nameRequired,
      ProfileNameError.tooLong => texts.profileForm_nameTooLong,
      ProfileNameError.invalidCharacters => texts.profileForm_nameInvalid,
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final dob = _dob;
    final saveButton = widget.submitInAppBar
        ? TextButton(
            onPressed: _saving ? null : _save,
            child: Text(widget.submitLabel),
          )
        : null;
    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title), actions: [?saveButton]),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ?widget.header,
            AppTextField(
              controller: _name,
              labelText: texts.profileForm_nameLabel,
              errorText: _nameErrorText(texts),
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {
                _nameError = null;
                _nameTaken = false;
              }),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              minVerticalPadding: 12,
              title: Text(texts.profileForm_dobLabel),
              subtitle: dob == null ? null : Text(_dobText(dob)),
              trailing: dob == null
                  ? const Icon(Icons.calendar_today_outlined)
                  : IconButton(
                      tooltip: texts.profileForm_dobClearTooltip,
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _dob = null),
                    ),
              onTap: _pickDob,
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: _notes,
              labelText: texts.profileForm_notesLabel,
              hintText: texts.profileForm_notesHint,
              maxLines: 4,
              maxLength: ProfileRules.maxNotesLength,
              onChanged: (_) => setState(() {}),
            ),
            if (!widget.submitInAppBar) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(widget.submitLabel),
              ),
            ],
            ?widget.footer,
          ],
        ),
      ),
    );
  }
}
