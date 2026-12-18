import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The delete confirmation dialog (D-28): a message with [Cancel] and a
/// [Delete] button in the error colour.
class ConfirmDeleteDialog extends StatelessWidget {
  /// Creates the dialog. [message] and [confirmLabel] replace the default
  /// "Move to Recently deleted?" texts, e.g. for "Erase now".
  const ConfirmDeleteDialog({super.key, this.message, this.confirmLabel});

  /// The question; the default is the move-to-bin text.
  final String? message;

  /// The label of the destructive button; the default is "Delete".
  final String? confirmLabel;

  /// Shows the dialog and returns true only when the user confirmed.
  static Future<bool> show(
    BuildContext context, {
    String? message,
    String? confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) =>
          ConfirmDeleteDialog(message: message, confirmLabel: confirmLabel),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      content: Text(message ?? texts.confirmDelete_message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.confirmDelete_cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel ?? texts.confirmDelete_delete),
        ),
      ],
    );
  }
}
