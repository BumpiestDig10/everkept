import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/import_plan.dart';

/// A new name and which profile gets it.
typedef NewName = ({String name, bool forPhone});

/// Asks for a new profile name (`02` §14 Import 6). With [phoneName] and
/// [backupName] the user also chooses which of the two gets it ([Keep both]
/// with equal names). [check] refuses a bad or used name. [Cancel] gives
/// `null`.
class NewNameDialog extends StatefulWidget {
  /// Creates the dialog.
  const NewNameDialog({
    super.key,
    required this.message,
    required this.check,
    this.chooseProfile = false,
  });

  /// Why a name is needed.
  final String message;

  /// What is wrong with a name for the chosen profile.
  final ImportDecisionProblem? Function(String name, bool forPhone) check;

  /// True when either profile may be renamed.
  final bool chooseProfile;

  /// Shows the dialog.
  static Future<NewName?> show(
    BuildContext context, {
    required String message,
    required ImportDecisionProblem? Function(String name, bool forPhone) check,
    bool chooseProfile = false,
  }) => showDialog<NewName>(
    context: context,
    builder: (context) => NewNameDialog(
      message: message,
      check: check,
      chooseProfile: chooseProfile,
    ),
  );

  @override
  State<NewNameDialog> createState() => _NewNameDialogState();
}

class _NewNameDialogState extends State<NewNameDialog> {
  final TextEditingController _name = TextEditingController();
  bool _forPhone = false;
  ImportDecisionProblem? _problem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _use() {
    final problem = widget.check(_name.text, _forPhone);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    Navigator.of(context)
        .pop<NewName>((name: _name.text.trim(), forPhone: _forPhone));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message),
          if (widget.chooseProfile)
            RadioGroup<bool>(
              groupValue: _forPhone,
              onChanged: (value) => setState(() {
                _forPhone = value ?? false;
                _problem = null;
              }),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    value: false,
                    title: Text(texts.restore_renameBackup),
                  ),
                  RadioListTile<bool>(
                    value: true,
                    title: Text(texts.restore_renamePhone),
                  ),
                ],
              ),
            ),
          AppTextField(
            controller: _name,
            labelText: texts.restore_newName,
            errorText: switch (_problem) {
              ImportDecisionProblem.invalidName => texts.restore_nameInvalid,
              ImportDecisionProblem.nameTaken => texts.restore_nameTaken,
              _ => null,
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.restore_cancel),
        ),
        FilledButton(onPressed: _use, child: Text(texts.restore_useName)),
      ],
    );
  }
}
