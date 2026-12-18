import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/app_lock_controller.dart';
import '../../../core/security/biometric_support.dart';
import '../../../core/security/security_providers.dart';
import '../../../l10n/app_localizations.dart';
import 'turn_fingerprint_on.dart';

/// Wraps the screens that are only shown while unlocked. After a PIN unlock
/// that follows an invalidated fingerprint (`06_SECURITY.md` §2.4) it offers,
/// once, to turn fingerprint unlock on again.
class FingerprintOfferHost extends ConsumerStatefulWidget {
  /// Creates the host around [child].
  const FingerprintOfferHost({super.key, required this.child});

  /// The unlocked screens.
  final Widget child;

  @override
  ConsumerState<FingerprintOfferHost> createState() =>
      _FingerprintOfferHostState();
}

class _FingerprintOfferHostState extends ConsumerState<FingerprintOfferHost> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(
      appLockProvider.select(
        (s) => s.phase == LockPhase.unlocked && s.offerFingerprint,
      ),
      (previous, due) {
        if (due) _offer();
      },
      fireImmediately: true,
    );
  }

  Future<void> _offer() async {
    final fingerprint = await ref.read(biometricSupportProvider).availability();
    if (!mounted) return;
    final controller = ref.read(appLockProvider.notifier);
    final state = ref.read(appLockProvider);
    // The offer is made once, even if the dialog is not shown.
    controller.dismissFingerprintOffer();
    // Nothing to offer when the phone has no strong fingerprint any more, or
    // refuses the fingerprint key (D-43, Q-26).
    if (fingerprint != FingerprintAvailability.available ||
        !state.lockOn ||
        state.biometricAvailable) {
      return;
    }
    final texts = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(texts.lockOffer_title),
        content: Text(texts.lockOffer_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(texts.lockSetup_notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(texts.lockSetup_turnOnFingerprint),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) await turnFingerprintOn(context, ref);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
