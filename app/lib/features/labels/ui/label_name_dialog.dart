import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/label.dart';

/// Asks for the new text of a label. It says that records that are already
/// saved are not changed (PD-13). Returns the trimmed text, or `null` when
/// cancelled. [error] is shown under the field after a refused attempt.
class LabelNameDialog extends StatefulWidget {
  /// Creates the dialog for a label that is called [current] now.
  const LabelNameDialog({super.key, required this.current, this.error});

  /// The text now.
  final String current;

  /// An error from the last attempt, or null.
  final String? error;

  @override
  State<LabelNameDialog> createState() => _LabelNameDialogState();
}

class _LabelNameDialogState extends State<LabelNameDialog> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.current);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.labels_renameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texts.labels_note),
          const SizedBox(height: 12),
          AppTextField(
            controller: _name,
            labelText: texts.labels_renameField,
            errorText: widget.error,
            maxLength: maxLabelLength,
            autofocus: true,
            onSubmitted: (_) => Navigator.of(context).pop(_name.text.trim()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.confirmDelete_cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_name.text.trim()),
          child: Text(texts.profileForm_save),
        ),
      ],
    );
  }
}
