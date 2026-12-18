import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';

/// The Replace warning; `REPLACE` must be typed exactly.
class RestoreConfirmStep extends StatefulWidget {
  /// Creates the step.
  const RestoreConfirmStep({
    super.key,
    required this.message,
    required this.onReplace,
    required this.onCancel,
  });

  /// A failure to show, or `null`.
  final String? message;

  /// Called once `REPLACE` is typed and the button is tapped.
  final VoidCallback onReplace;

  /// Called by [Cancel].
  final VoidCallback onCancel;

  @override
  State<RestoreConfirmStep> createState() => _RestoreConfirmStepState();
}

class _RestoreConfirmStepState extends State<RestoreConfirmStep> {
  static const String _word = 'REPLACE';

  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final message = widget.message;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (message != null) ...[
          Text(message, style: TextStyle(color: scheme.error)),
          const SizedBox(height: 16),
        ],
        Text(texts.restore_replaceWarning),
        const SizedBox(height: 16),
        AppTextField(
          controller: _text,
          labelText: texts.restore_typeReplace,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _text.text == _word ? widget.onReplace : null,
          child: Text(texts.restore_replaceEverything),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: widget.onCancel,
          child: Text(texts.restore_cancel),
        ),
      ],
    );
  }
}
