import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';
import 'unlock_panel.dart';

/// The `/lock` screen: PIN pad, fingerprint button, wrong-PIN wait and the
/// "Forgot PIN?" link (`03_UI_SCREENS.md` §2).
class LockScreen extends ConsumerWidget {
  /// Creates the screen.
  const LockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final bio = ref.watch(appLockProvider.select((s) => s.biometricAvailable));
    final controller = ref.read(appLockProvider.notifier);
    return Scaffold(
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
                    texts.appTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  UnlockPanel(
                    onPin: controller.unlockWithPin,
                    onFingerprint: bio ? controller.unlockWithBiometric : null,
                  ),
                  TextButton(
                    onPressed: () => context.push('/lock/forgot'),
                    child: Text(texts.lock_forgotPinLink),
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
