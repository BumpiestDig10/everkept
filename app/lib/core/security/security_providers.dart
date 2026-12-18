import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../crypto/master_key_vault.dart';
import '../db/app_boot.dart';
import '../db/app_database.dart';
import '../files/temp_files.dart';
import '../time/clock.dart';
import 'app_data_gateway.dart';
import 'biometric_support.dart';
import 'external_activity_guard.dart';
import 'lockout_policy.dart';
import 'small_prefs.dart';

/// How the app started. `main.dart` overrides it (owner, Q-21).
final bootResultProvider = Provider<BootResult>(
  (ref) => throw UnimplementedError('bootResultProvider needs an override'),
);

/// The master key vault. `main.dart` overrides it (owner, Q-21).
final masterKeyVaultProvider = Provider<MasterKeyVault>(
  (ref) => throw UnimplementedError('masterKeyVaultProvider needs an override'),
);

/// The wrong-PIN lockout. `main.dart` overrides it (owner, Q-21).
final lockoutPolicyProvider = Provider<LockoutPolicy>(
  (ref) => throw UnimplementedError('lockoutPolicyProvider needs an override'),
);

/// The temp folder helper. `main.dart` overrides it (owner, Q-21).
final tempFilesProvider = Provider<TempFiles>(
  (ref) => throw UnimplementedError('tempFilesProvider needs an override'),
);

/// The clock; tests replace it with a `FakeClock`.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// The guard that every camera, picker, save and share call is wrapped in.
final externalActivityGuardProvider = Provider<ExternalActivityGuard>(
  (ref) => ExternalActivityGuard(),
);

/// Opens the encrypted database after an unlock; tests replace it.
final databaseOpenerProvider = Provider<DatabaseOpener>(
  (ref) => AppDatabase.open,
);

/// Finds the database file; tests replace it.
final databaseFileProvider = Provider<Future<File> Function()>(
  (ref) => defaultDatabaseFile,
);

/// Tells whether strong biometrics are enrolled; tests replace it.
final biometricSupportProvider = Provider<BiometricSupport>(
  (ref) => const LocalAuthBiometricSupport(),
);

/// The small unencrypted preferences (`06` §6); tests replace it.
final smallPrefsProvider = Provider<SmallPrefs>((ref) => AsyncSmallPrefs());

/// The erase fallback that clears all app data through Android; tests replace
/// it.
final appDataGatewayProvider = Provider<AppDataGateway>(
  (ref) => const ChannelAppDataGateway(),
);
