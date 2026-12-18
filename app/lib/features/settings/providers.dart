import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart';
import '../../core/security/biometric_support.dart';
import '../../core/security/security_providers.dart';

/// What the phone can do about fingerprint unlock (D-08, D-43); decides
/// whether the fingerprint switch in Settings is offered, greyed out or
/// hidden. It runs the silent check each time and stores nothing.
final fingerprintAvailabilityProvider = FutureProvider<FingerprintAvailability>(
  (ref) => ref.read(biometricSupportProvider).availability(),
  retry: (retryCount, error) => null,
);

/// Stores the time format setting (D-21): `true` for 24-hour, `false` for
/// 12-hour. It writes the encrypted `time_format` setting, which
/// `use24HourProvider` watches, so every time label follows at once.
final setUse24HourProvider = Provider<Future<void> Function(bool)>((ref) {
  final settings = ref.watch(databaseProvider).settingsDao;
  return (use24Hour) => settings.set('time_format', use24Hour ? '24h' : '12h');
});
