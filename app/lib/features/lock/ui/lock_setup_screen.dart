import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/crypto/master_key_vault.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../core/security/biometric_support.dart';
import '../../../core/security/security_providers.dart';
import '../../../l10n/app_localizations.dart';
import 'lock_error_text.dart';
import 'new_pin_form.dart';

/// The `/settings/lock/setup` screen: choose a PIN twice, offer the
/// fingerprint when the phone has strong biometrics, then turn the lock on.
class LockSetupScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const LockSetupScreen({super.key});

  @override
  ConsumerState<LockSetupScreen> createState() => _LockSetupScreenState();
}

enum _Phase { pin, offer, saving, done, failed }

class _LockSetupScreenState extends ConsumerState<LockSetupScreen> {
  _Phase _phase = _Phase.pin;
  String? _pin;
  bool _fingerprintNotOn = false;
  bool _fingerprintUnsupported = false;
  bool _probeRefused = false;
  AppError? _error;

  Future<void> _pinChosen(String pin) async {
    _pin = pin;
    final fingerprint = await ref.read(biometricSupportProvider).availability();
    if (!mounted) return;
    if (fingerprint == FingerprintAvailability.available) {
      setState(() => _phase = _Phase.offer);
    } else {
      // The phone refused the fingerprint key: no offer, and the done screen
      // says so (D-43, Q-26).
      _probeRefused = fingerprint == FingerprintAvailability.refused;
      await _save(withBiometric: false);
    }
  }

  Future<void> _save({required bool withBiometric}) async {
    final pin = _pin!;
    setState(() => _phase = _Phase.saving);
    try {
      final bio = await ref
          .read(appLockProvider.notifier)
          .enableLock(pin, withBiometric: withBiometric);
      if (!mounted) return;
      setState(() {
        _fingerprintUnsupported =
            _probeRefused || bio == BiometricOutcome.unsupported;
        _fingerprintNotOn =
            withBiometric &&
            bio != BiometricOutcome.success &&
            !_fingerprintUnsupported;
        _phase = _Phase.done;
      });
    } on AppError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _phase = _Phase.failed;
      });
    } finally {
      _pin = null;
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final Widget body = switch (_phase) {
      _Phase.pin => NewPinForm(
        firstPrompt: texts.lockSetup_choosePin,
        onChosen: _pinChosen,
      ),
      _Phase.offer => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(texts.lockSetup_offerFingerprint, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _save(withBiometric: true),
            child: Text(texts.lockSetup_turnOnFingerprint),
          ),
          TextButton(
            onPressed: () => _save(withBiometric: false),
            child: Text(texts.lockSetup_notNow),
          ),
        ],
      ),
      _Phase.saving => const CircularProgressIndicator(),
      _Phase.done => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(texts.lockSetup_done, textAlign: TextAlign.center),
          if (_fingerprintUnsupported) ...[
            const SizedBox(height: 8),
            Text(
              texts.lockSetup_fingerprintUnsupported,
              textAlign: TextAlign.center,
            ),
          ],
          if (_fingerprintNotOn) ...[
            const SizedBox(height: 8),
            Text(texts.lockSetup_fingerprintNotOn, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _close,
            child: Text(texts.lockSetup_doneButton),
          ),
        ],
      ),
      _Phase.failed => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(lockErrorText(texts, _error!), textAlign: TextAlign.center),
          Text(_error!.code),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() => _phase = _Phase.pin),
            child: Text(texts.common_tryAgain),
          ),
        ],
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(texts.lockSetup_title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
