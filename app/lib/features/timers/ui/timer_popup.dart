import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// The information pop-up of the home screen (Q-49): says what happened with
/// [message] and an [OK] button. It changes nothing. It uses [navigator]
/// (taken before the action), because the banner that started it may already
/// be gone when the pop-up opens.
Future<void> showTimerPopup(NavigatorState navigator, String message) {
  return showDialog<void>(
    context: navigator.context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).timer_ok),
        ),
      ],
    ),
  );
}
