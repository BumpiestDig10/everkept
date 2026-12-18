import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';

/// The password of the picked file.
class RestorePasswordStep extends StatefulWidget {
  /// Creates the step.
  const RestorePasswordStep({
    super.key,
    required this.message,
    required this.onContinue,
    required this.onPickAgain,
  });

  /// Why the last try failed, or `null`.
  final String? message;

  /// Called with the typed password.
  final ValueChanged<String> onContinue;

  /// Called to pick another file.
  final VoidCallback onPickAgain;

  @override
  State<RestorePasswordStep> createState() => _RestorePasswordStepState();
}

class _RestorePasswordStepState extends State<RestorePasswordStep> {
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final message = widget.message;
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
        AppTextField(
          controller: _password,
          labelText: texts.backup_password,
          obscure: true,
          onSubmitted: widget.onContinue,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => widget.onContinue(_password.text),
          child: Text(texts.restore_continue),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: widget.onPickAgain,
          child: Text(texts.restore_pickAnother),
        ),
      ],
    );
  }
}
