import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// The "Data can't be unlocked" screen for E-KEY-201 (EC-KEY-01..03): the key
/// that protects the data cannot be read, or the database does not open with
/// it. The ways on are to restore a backup file or to erase everything and
/// start over. It is shown at start and also when an unlock runs into the same
/// error.
class KeyUnreadableScreen extends StatelessWidget {
  /// Creates the screen.
  const KeyUnreadableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    texts.keyUnreadable_title,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(texts.keyUnreadable_body),
                  const SizedBox(height: 8),
                  const Text('E-KEY-201', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => context.push('/key-unreadable/restore'),
                    child: Text(texts.keyUnreadable_restore),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/wipe'),
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                    ),
                    child: Text(texts.lockForgot_eraseButton),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
