import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';
import 'unlock_panel.dart';

/// Asks for the PIN or the fingerprint again before a lock setting changes
/// (`06_SECURITY.md` §2.4 "Fresh unlock"). Pops with the key that this unlock
/// read, or with `null` when the user backs out. The session key is never
/// used. Whoever receives the key passes it on and zeroes it.
class FreshUnlockScreen extends ConsumerWidget {
  /// Creates the screen.
  const FreshUnlockScreen({super.key});

  /// Opens the screen over [context] and returns the fresh key, or `null`.
  static Future<Uint8List?> ask(BuildContext context) =>
      Navigator.of(context).push<Uint8List>(
        MaterialPageRoute<Uint8List>(
          fullscreenDialog: true,
          builder: (_) => const FreshUnlockScreen(),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final controller = ref.read(appLockProvider.notifier);
    final bio = ref.watch(appLockProvider.select((s) => s.biometricAvailable));
    return Scaffold(
      appBar: AppBar(title: Text(texts.lockFresh_title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    texts.lockFresh_explanation,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  UnlockPanel(
                    onPin: (pin) =>
                        _finish(context, controller.freshUnlockWithPin(pin)),
                    onFingerprint: bio
                        ? () => _finish(
                            context,
                            controller.freshUnlockWithBiometric(),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<UnlockResult> _finish(
    BuildContext context,
    Future<UnlockResult> unlock,
  ) async {
    final result = await unlock;
    if (result.key != null && context.mounted) {
      Navigator.of(context).pop(result.key);
    }
    return result;
  }
}
