import 'dart:io';

import '../crypto/hkdf.dart';
import '../crypto/master_key_vault.dart';
import '../errors/app_error.dart';
import '../files/temp_files.dart';
import '../logging/log.dart';
import 'app_database.dart';

/// How the app starts (`04_ARCHITECTURE.md` §4, steps 4–6).
sealed class BootResult {
  const BootResult();
}

/// The lock is off: the database is open.
final class BootReady extends BootResult {
  /// Creates the result.
  const BootReady(this.database);

  /// The open encrypted database.
  final AppDatabase database;
}

/// The lock is on: the master key stays sealed until the lock screen exists.
final class BootLocked extends BootResult {
  /// Creates the result.
  const BootLocked({required this.biometricAvailable});

  /// True when fingerprint unlock is switched on.
  final bool biometricAvailable;
}

/// The app can't run. E-DB-101 means the SQLite build has no encryption.
final class BootFatal extends BootResult {
  /// Creates the result.
  const BootFatal(this.error);

  /// The error with its code.
  final AppError error;
}

/// Opens an encrypted database file with a passphrase.
typedef DatabaseOpener = Future<AppDatabase> Function(
  File file,
  String passphraseHex,
);

/// Starts the app: sweeps the temp folder, reads the vault state and opens the
/// database when the lock is off (first launch creates the master key).
///
/// Never throws: every failure becomes [BootFatal] with its error code, and no
/// unencrypted database is ever created.
Future<BootResult> bootApp({
  required MasterKeyVault vault,
  required TempFiles temp,
  required Future<File> Function() databaseFile,
  DatabaseOpener openDatabase = AppDatabase.open,
}) async {
  try {
    await temp.sweep();
    final status = await vault.state();
    if (status.state == VaultState.lockedPin) {
      return BootLocked(biometricAvailable: status.biometricAvailable);
    }
    final mk = status.state == VaultState.uninitialised
        ? await vault.createInitial()
        : await vault.unlockPlain();
    final String passphrase;
    try {
      passphrase = dbPassphraseHex(await deriveDbKey(mk));
    } finally {
      mk.fillRange(0, mk.length, 0);
    }
    return BootReady(await openDatabase(await databaseFile(), passphrase));
  } on AppError catch (error) {
    return BootFatal(error);
  } on Object catch (error) {
    Log.e('boot', 'E-GEN-901', error);
    return const BootFatal(AppError.unexpected());
  }
}
