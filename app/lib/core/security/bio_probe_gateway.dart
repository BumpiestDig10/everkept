import 'package:flutter/services.dart';

import '../logging/log.dart';

/// What the silent fingerprint check found (`06_SECURITY.md` §2.1, Q-26).
enum BioProbeResult {
  /// The phone prepared the throwaway fingerprint key.
  ok,

  /// The Keystore refused the key before any prompt (D-43).
  refused,

  /// The check could not tell (Android 10, no screen lock, any error).
  unknown,
}

/// Asks Android to try a throwaway fingerprint-bound key, without any prompt.
abstract interface class BioProbeGateway {
  /// Runs the check. Never throws: any failure answers [BioProbeResult.unknown].
  Future<BioProbeResult> check();
}

/// [BioProbeGateway] over the `bio_probe` method channel of `MainActivity`.
class ChannelBioProbeGateway implements BioProbeGateway {
  /// Creates the gateway.
  const ChannelBioProbeGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.healthjournal.app/bio_probe',
  );

  @override
  Future<BioProbeResult> check() async {
    try {
      return switch (await _channel.invokeMethod<String>('check')) {
        'ok' => BioProbeResult.ok,
        'refused' => BioProbeResult.refused,
        _ => BioProbeResult.unknown,
      };
    } on Object catch (error) {
      Log.e('lock', 'E-LOCK-301', error);
      return BioProbeResult.unknown;
    }
  }
}
