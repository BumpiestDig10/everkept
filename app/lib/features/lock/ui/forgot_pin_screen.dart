import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';
import 'new_pin_form.dart';

/// The `/lock/forgot` screen (D-09): reset the PIN with the fingerprint (only
/// when fingerprint unlock is on) or erase everything.
class ForgotPinScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const ForgotPinScreen({super.key});

  @override
  ConsumerState<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

enum _Phase { choose, newPin, working }

class _ForgotPinScreenState extends ConsumerState<ForgotPinScreen> {
  _Phase _phase = _Phase.choose;
  UnlockResult? _failure;

  Future<void> _reset(String newPin) async {
    setState(() => _phase = _Phase.working);
    final result = await ref
        .read(appLockProvider.notifier)
        .resetPinWithBiometric(newPin);
    if (!mounted || result.outcome == UnlockOutcome.success) return;
    setState(() {
      _failure = result;
      _phase = _Phase.choose;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final bio = ref.watch(appLockProvider.select((s) => s.biometricAvailable));
    final scheme = Theme.of(context).colorScheme;
    final failure = _failure;
    final Widget body = switch (_phase) {
      _Phase.working => const Center(child: CircularProgressIndicator()),
      _Phase.newPin => Center(
        child: NewPinForm(
          firstPrompt: texts.lockChange_newPin,
          onChosen: _reset,
        ),
      ),
      _Phase.choose => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(texts.lockForgot_explanation),
          const SizedBox(height: 24),
          if (failure != null &&
              failure.outcome != UnlockOutcome.cancelled) ...[
            Text(switch (failure.outcome) {
              UnlockOutcome.failed => texts.error_generic,
              UnlockOutcome.invalidated => texts.lock_fingerprintTurnedOff,
              _ => texts.lock_fingerprintUnavailable,
            }, style: TextStyle(color: scheme.error)),
            if (failure.error != null) Text(failure.error!.code),
            const SizedBox(height: 16),
          ],
          if (bio) ...[
            FilledButton(
              onPressed: () => setState(() {
                _failure = null;
                _phase = _Phase.newPin;
              }),
              child: Text(texts.lockForgot_resetWithFingerprint),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: () => context.push('/wipe'),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            child: Text(texts.lockForgot_eraseButton),
          ),
        ],
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(texts.lockForgot_title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: body,
        ),
      ),
    );
  }
}
