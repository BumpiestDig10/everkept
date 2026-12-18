import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'IT-02 wipe leaves no old DB files and no old keys, then starts fresh',
    (tester) async {
      final vaultStore = PluginKeyValueStore.vault();
      final vault = MasterKeyVault(
        vault: vaultStore,
        bio: PluginKeyValueStore.bio(
          promptTitle: 'Test title',
          promptCancel: 'Test cancel',
        ),
      );
      final temp = await TempFiles.create();
      // Start from a clean first launch so the test is repeatable.
      await vault.wipe();
      final boot = await bootApp(
        vault: vault,
        temp: temp,
        databaseFile: defaultDatabaseFile,
      );
      expect(boot, isA<BootReady>());
      final database = (boot as BootReady).database;
      // Put something in the database, so a leftover would be visible.
      await database.customStatement('CREATE TABLE it02_marker (a)');
      await database.customStatement('INSERT INTO it02_marker VALUES (1)');
      final oldKey = await vaultStore.read('mk_plain');
      expect(oldKey, isNotNull);
      final file = await defaultDatabaseFile();
      expect(file.existsSync(), isTrue);

      final container = ProviderContainer(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          masterKeyVaultProvider.overrideWithValue(vault),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: vaultStore, clock: const SystemClock()),
          ),
          tempFilesProvider.overrideWithValue(temp),
        ],
      );
      addTearDown(container.dispose);
      await container.read(appLockProvider.notifier).wipeAll();

      // A new key and a new, empty, still encrypted database.
      final newKey = await vaultStore.read('mk_plain');
      expect(newKey, isNotNull);
      expect(newKey, isNot(oldKey));
      final state = container.read(appLockProvider);
      expect(state.phase, LockPhase.unlocked);
      final tables = await state.database!
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name = 'it02_marker'",
          )
          .get();
      expect(tables, isEmpty);
      final header = file.readAsBytesSync().sublist(0, 16);
      expect(String.fromCharCodes(header), isNot(contains('SQLite format')));
      expect(File('${file.path}-journal').existsSync(), isFalse);

      // Leave the phone as it was found.
      await state.database!.close();
      await vault.wipe();
      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        final part = File('${file.path}$suffix');
        if (part.existsSync()) part.deleteSync();
      }
    },
  );
}
