import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/crypto/master_key_vault.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';
import 'fresh_unlock_screen.dart';
import 'lock_error_text.dart';

/// Turns fingerprint unlock on: asks for a fresh PIN first and passes the key
/// of that unlock to the vault (`06_SECURITY.md` §2.4 "Enable biometrics
/// later", Q-23). Shows a message when it did not work.
Future<void> turnFingerprintOn(BuildContext context, WidgetRef ref) async {
  final key = await FreshUnlockScreen.ask(context);
  if (key == null || !context.mounted) return;
  final texts = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final outcome = await ref
        .read(appLockProvider.notifier)
        .enableBiometric(key);
    if (outcome != BiometricOutcome.success) {
      final text = outcome == BiometricOutcome.unsupported
          ? texts.lockSetup_fingerprintUnsupported
          : texts.lockSetup_fingerprintNotOn;
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  } on AppError catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(lockErrorText(texts, error))),
    );
  }
}
