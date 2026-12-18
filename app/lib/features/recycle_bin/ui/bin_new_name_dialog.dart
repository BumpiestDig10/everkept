import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/domain/profile_rules.dart';

/// Asks for a new profile name when the old one is used now (EC-BIN-02). The
/// name follows the profile rules of PD-01. Returns the trimmed name, or
/// `null` when cancelled.
class BinNewNameDialog extends StatefulWidget {
  /// Creates the dialog for the profile that was called [oldName].
  const BinNewNameDialog({super.key, required this.oldName});

  /// The name that is taken.
  final String oldName;

  /// Shows the dialog.
  static Future<String?> show(BuildContext context, String oldName) =>
      showDialog<String>(
        context: context,
        builder: (context) => BinNewNameDialog(oldName: oldName),
      );

  @override
  State<BinNewNameDialog> createState() => _BinNewNameDialogState();
}

class _BinNewNameDialogState extends State<BinNewNameDialog> {
  final TextEditingController _name = TextEditingController();
  ProfileNameError? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirm() {
    final result = ProfileRules.validateName(_name.text);
    if (!result.isValid) {
      setState(() => _error = result.error);
      return;
    }
    Navigator.of(context).pop(result.name);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final errorText = switch (_error) {
      ProfileNameError.required => texts.profileForm_nameRequired,
      ProfileNameError.tooLong => texts.profileForm_nameTooLong,
      ProfileNameError.invalidCharacters => texts.profileForm_nameInvalid,
      null => null,
    };
    return AlertDialog(
      title: Text(texts.bin_nameClashTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texts.bin_nameClashText(widget.oldName)),
          const SizedBox(height: 12),
          AppTextField(
            controller: _name,
            labelText: texts.bin_newNameLabel,
            errorText: errorText,
            autofocus: true,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.confirmDelete_cancel),
        ),
        TextButton(onPressed: _confirm, child: Text(texts.bin_newNameConfirm)),
      ],
    );
  }
}
