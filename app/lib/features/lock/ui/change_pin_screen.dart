import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';
import 'lock_error_text.dart';
import 'new_pin_form.dart';
import 'unlock_panel.dart';

/// The `/settings/lock/change` screen: a fresh unlock with the current PIN (or
/// the fingerprint), then the new PIN twice. The vault gets the key of that
/// fresh unlock, never the session key (`06_SECURITY.md` §2.4, Q-18).
class ChangePinScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

enum _Phase { current, newPin, saving, done, failed }

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  _Phase _phase = _Phase.current;
  Uint8List? _freshKey;
  AppError? _error;

  @override
  void dispose() {
    final key = _freshKey;
    key?.fillRange(0, key.length, 0);
    super.dispose();
  }

  Future<UnlockResult> _unlocked(Future<UnlockResult> unlock) async {
    final result = await unlock;
    if (result.key != null && mounted) {
      setState(() {
        _freshKey = result.key;
        _phase = _Phase.newPin;
      });
    }
    return result;
  }

  Future<void> _save(String newPin) async {
    final key = _freshKey!;
    _freshKey = null;
    setState(() => _phase = _Phase.saving);
    try {
      await ref.read(appLockProvider.notifier).changePin(newPin, key);
      if (mounted) setState(() => _phase = _Phase.done);
    } on AppError catch (error) {
      if (mounted) {
        setState(() {
          _error = error;
          _phase = _Phase.failed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final controller = ref.read(appLockProvider.notifier);
    final bio = ref.watch(appLockProvider.select((s) => s.biometricAvailable));
    final Widget body = switch (_phase) {
      _Phase.current => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texts.lockChange_enterCurrent,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          UnlockPanel(
            onPin: (pin) => _unlocked(controller.freshUnlockWithPin(pin)),
            onFingerprint: bio
                ? () => _unlocked(controller.freshUnlockWithBiometric())
                : null,
          ),
        ],
      ),
      _Phase.newPin => NewPinForm(
        firstPrompt: texts.lockChange_newPin,
        onChosen: _save,
      ),
      _Phase.saving => const CircularProgressIndicator(),
      _Phase.done => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(texts.lockChange_done),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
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
            onPressed: () => setState(() => _phase = _Phase.current),
            child: Text(texts.common_tryAgain),
          ),
        ],
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(texts.lockChange_title)),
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
