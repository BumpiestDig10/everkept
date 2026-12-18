import 'package:local_auth/local_auth.dart';

import '../logging/log.dart';
import 'bio_probe_gateway.dart';

/// What the phone can do about fingerprint unlock (D-08, D-43).
enum FingerprintAvailability {
  /// No strong (Class 3) biometrics are enrolled: no offer, no switch.
  none,

  /// A strong fingerprint exists but the Keystore refuses the key (D-43): no
  /// offer; Settings shows the switch off and not tappable, with a message.
  refused,

  /// Fingerprint can be offered (the check said `ok` or `unknown`).
  available,
}

/// Asks the phone whether fingerprint unlock can be offered.
abstract interface class BiometricSupport {
  /// One answer for the whole check: `local_auth` first (the silent check is
  /// not called when there are no strong biometrics), then the `bio_probe`
  /// check. Nothing about the result is stored (`06_SECURITY.md` §2.1).
  Future<FingerprintAvailability> availability();
}

/// [BiometricSupport] backed by `local_auth` and the `bio_probe` channel. It is
/// used only to check the capability and never to authenticate
/// (`04_ARCHITECTURE.md` §1).
class LocalAuthBiometricSupport implements BiometricSupport {
  /// Creates the check; [probe] is the silent Keystore check. [hasStrong]
  /// replaces the `local_auth` question in tests.
  const LocalAuthBiometricSupport({
    this.probe = const ChannelBioProbeGateway(),
    this.hasStrong,
  });

  /// The silent Keystore check.
  final BioProbeGateway probe;

  /// Test replacement for the `local_auth` question.
  final Future<bool> Function()? hasStrong;

  @override
  Future<FingerprintAvailability> availability() async {
    final strong = await (hasStrong ?? _hasStrongBiometrics)();
    if (!strong) return FingerprintAvailability.none;
    final result = await probe.check();
    return result == BioProbeResult.refused
        ? FingerprintAvailability.refused
        : FingerprintAvailability.available;
  }

  Future<bool> _hasStrongBiometrics() async {
    try {
      final types = await LocalAuthentication().getAvailableBiometrics();
      return types.contains(BiometricType.strong);
    } on Object catch (error) {
      // If the phone cannot tell, the fingerprint is simply not offered.
      Log.e('lock', 'E-LOCK-301', error);
      return false;
    }
  }
}
