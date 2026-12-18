import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/backup_rules.dart';
import 'backup_texts.dart';

/// The first step of the backup screen: counts and sizes, "Include
/// attachments", the password twice, the notes and [Create backup].
class BackupForm extends StatelessWidget {
  /// Creates the form.
  const BackupForm({
    super.key,
    required this.overview,
    required this.includeAttachments,
    required this.onIncludeAttachments,
    required this.password,
    required this.confirm,
    required this.problem,
    required this.failure,
    required this.onCreate,
  });

  /// The counts and sizes, or `null` while they are read.
  final BackupOverview? overview;

  /// Whether the checkbox is ticked.
  final bool includeAttachments;

  /// Called when the checkbox changes.
  final ValueChanged<bool> onIncludeAttachments;

  /// The password field's text.
  final TextEditingController password;

  /// The second entry's text.
  final TextEditingController confirm;

  /// What is wrong with the password, or `null`.
  final BackupPasswordProblem? problem;

  /// The message of a failed backup, or `null`.
  final String? failure;

  /// Called by [Create backup].
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final counts = overview;
    final message = failure;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (counts == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          Text(texts.backup_profileCount(counts.profiles)),
          Text(texts.backup_recordCount(counts.records)),
          Text(texts.backup_attachmentCount(counts.attachments)),
          const SizedBox(height: 8),
          Text(
            texts.backup_sizeWithout(
              backupSizeText(texts, counts.estimate(includeAttachments: false)),
            ),
          ),
          Text(
            texts.backup_sizeWith(
              backupSizeText(texts, counts.estimate(includeAttachments: true)),
            ),
          ),
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.backup_includeAttachments),
          value: includeAttachments,
          onChanged: (on) => onIncludeAttachments(on ?? false),
        ),
        AppTextField(
          controller: password,
          labelText: texts.backup_password,
          obscure: true,
          errorText: problem == BackupPasswordProblem.tooShort
              ? texts.backup_passwordTooShort
              : null,
        ),
        const SizedBox(height: 8),
        AppTextField(
          controller: confirm,
          labelText: texts.backup_passwordConfirm,
          obscure: true,
          errorText: problem == BackupPasswordProblem.mismatch
              ? texts.backup_passwordMismatch
              : null,
        ),
        const SizedBox(height: 16),
        Text(texts.backup_forgetWarning),
        const SizedBox(height: 8),
        Text(texts.backup_uninstallNote),
        const SizedBox(height: 8),
        Text(texts.backup_strongPasswordNote),
        const SizedBox(height: 16),
        FilledButton(onPressed: onCreate, child: Text(texts.backup_create)),
      ],
    );
  }
}
