import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// A message with [Cancel] and one button to go on. True only when that
/// button was pressed.
Future<bool> _confirm(BuildContext context, String message, String goOn) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(AppLocalizations.of(context).export_cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(goOn),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// The warning above 100 MB of attachments (Q-57): [Cancel] [Create anyway].
Future<bool> confirmLargeExport(BuildContext context, int megabytes) {
  final texts = AppLocalizations.of(context);
  return _confirm(
    context,
    texts.export_large(megabytes),
    texts.export_createAnyway,
  );
}

/// The warning above 100 attached PDF pages (Q-64): [Cancel] [Create without
/// attachments].
Future<bool> confirmWithoutAttachments(BuildContext context) {
  final texts = AppLocalizations.of(context);
  return _confirm(
    context,
    texts.export_tooManyPages,
    texts.export_createWithoutAttachments,
  );
}

/// "PDF saved." with [OK], after a successful save (Q-63).
Future<void> showSaved(BuildContext context) {
  final texts = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(texts.export_saved),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.export_ok),
        ),
      ],
    ),
  );
}

/// The "NOT encrypted" warning before every Save and Share (Q-61): [Cancel]
/// [Continue].
Future<bool> confirmUnencrypted(BuildContext context) {
  final texts = AppLocalizations.of(context);
  return _confirm(context, texts.export_notEncrypted, texts.export_continue);
}
