import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/attachment_rules.dart';

/// Asks for the new file name of an attachment (at most 120 characters,
/// `02_FEATURES.md` §10). Returns the cleaned name, or `null` when cancelled.
class AttachmentRenameDialog extends StatefulWidget {
  /// Creates the dialog for a file that is called [current] now.
  const AttachmentRenameDialog({super.key, required this.current});

  /// The name now.
  final String current;

  @override
  State<AttachmentRenameDialog> createState() => _AttachmentRenameDialogState();
}

class _AttachmentRenameDialogState extends State<AttachmentRenameDialog> {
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

  String? get _cleaned {
    final text = AttachmentRules.cleanFileName(_name.text, fallback: '');
    return text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.viewer_renameTitle),
      content: AppTextField(
        controller: _name,
        labelText: texts.viewer_renameField,
        maxLength: AttachmentRules.maxFileNameLength,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          final name = _cleaned;
          if (name != null) Navigator.of(context).pop(name);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.viewer_renameCancel),
        ),
        TextButton(
          onPressed: _cleaned == null
              ? null
              : () => Navigator.of(context).pop(_cleaned),
          child: Text(texts.viewer_renameSave),
        ),
      ],
    );
  }
}
