import 'dart:io';
import 'dart:typed_data';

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
import 'package:health_journal/features/backup/data/storage_space.dart';
import 'package:health_journal/features/backup/domain/backup_parser.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:integration_test/integration_test.dart';

/// IT-06 (`10_TEST_PLAN.md`): on the device, a backup with attachments, then
/// a wipe, then Replace: every count and every attachment hash is the same.
/// It uses the real key vault, database, key derivation and storage channel.
/// The save dialog is replaced by a copy of the file.
///
/// WARNING: it ERASES the journal on the device it runs on, and `flutter test`
/// uninstalls the app when it ends. Made-up data only. Run with:
/// `flutter test integration_test/it_06_backup_round_trip_test.dart -d DEVICE_ID`
const List<String> _tables = [
  'profiles',
  'doctor_visits',
  'medicines',
  'medicine_doses',
  'medicine_dose_items',
  'food_entries',
  'activities',
  'symptoms',
  'attachments',
  'attachment_data',
];

Future<Map<String, int>> _counts(AppDatabase db) async => {
  for (final table in _tables)
    table:
        (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
            .read<int>('n'),
};

/// The SHA-256 of every attachment's stored bytes, by its id.
Future<Map<String, String>> _hashes(AppDatabase db) async {
  final rows = await db.customSelect('SELECT id FROM attachments').get();
  return {
    for (final row in rows)
      row.read<String>('id'): await sha256Hex(
        (await db.attachmentsDao.dataOf(row.read<String>('id')))!,
      ),
  };
}

/// Made-up records of every type, with two attachments (one of 3 MB).
Future<void> _seed(AppDatabase db) async {
  const stamps = '1000, 1000';
  await db.customStatement(
    'INSERT INTO profiles (id, name, name_norm, created_utc_ms, '
    "updated_utc_ms) VALUES ('p1', 'Test Person', 'test person', $stamps)",
  );
  for (final table in [
    'doctor_visits',
    'medicines',
    'medicine_doses',
    'food_entries',
    'activities',
    'symptoms',
  ]) {
    await db.customStatement(
      'INSERT INTO $table (id, profile_id, created_utc_ms, updated_utc_ms) '
      "VALUES ('it06-$table', 'p1', $stamps)",
    );
  }
  await db.customStatement(
    'INSERT INTO medicine_dose_items (id, dose_id, medicine_id, sort_order) '
    "VALUES ('it06-item', 'it06-medicine_doses', 'it06-medicines', 0)",
  );
  for (final (id, size) in [('it06-a', 3 * 1024 * 1024), ('it06-b', 1200)]) {
    final bytes = Uint8List.fromList(
      List<int>.generate(size, (i) => (i * 31 + i ~/ 251) & 255),
    );
    await db.customStatement(
      'INSERT INTO attachments (id, profile_id, owner_type, owner_id, '
      'file_name, mime_type, size_bytes, sha256_hex, created_utc_ms) '
      "VALUES (?, 'p1', 'food_entry', 'it06-food_entries', ?, "
      "'application/pdf', ?, ?, 1000)",
      [id, '$id.pdf', size, await sha256Hex(bytes)],
    );
    await db.customStatement(
      'INSERT INTO attachment_data (attachment_id, bytes) VALUES (?, ?)',
      [id, bytes],
    );
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-06 backup with attachments, wipe, Replace: all counts and '
      'attachment hashes are equal', (tester) async {
    await tester.runAsync(() async {
      final vaultStore = PluginKeyValueStore.vault();
      final vault = MasterKeyVault(
        vault: vaultStore,
        bio: PluginKeyValueStore.bio(
          promptTitle: 'Test title',
          promptCancel: 'Test cancel',
        ),
      );
      final temp = await TempFiles.create();
      await vault.wipe();
      final boot = await bootApp(
        vault: vault,
        temp: temp,
        databaseFile: defaultDatabaseFile,
      );
      expect(boot, isA<BootReady>());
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

      // The phone answers how much space there is.
      await temp.root.create(recursive: true);
      final free = await const ChannelStorageSpace().allocatableBytes(
        temp.root.path,
      );
      expect(free, greaterThan(0));

      var db = container.read(databaseProvider);
      await _seed(db);
      final counts = await _counts(db);
      final hashes = await _hashes(db);

      final export = container.read(backupExportServiceProvider);
      final backup = await export.create(
        password: 'testpass1',
        includeAttachments: true,
      );
      // The "save": a copy outside the temp folder that the wipe removes.
      final folder = await Directory.systemTemp.createTemp('it06_');
      addTearDown(() => folder.deleteSync(recursive: true));
      final saved = await File(backup.path).copy('${folder.path}/b.everkept');
      await export.delete(backup);

      await container.read(appLockProvider.notifier).wipeAll();
      db = container.read(databaseProvider);
      expect((await _counts(db)).values, everyElement(0));

      final import = container.read(importServiceProvider);
      final parsed = await import.inspect(saved, 'testpass1');
      final result = await import.replace(
        file: saved,
        password: 'testpass1',
        backup: parsed,
      );
      expect(result.attachments, 2);
      expect(await _counts(db), counts);
      expect(await _hashes(db), hashes);

      // Leave the device as it was found.
      await db.close();
      await vault.wipe();
      final file = await defaultDatabaseFile();
      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        final part = File('${file.path}$suffix');
        if (part.existsSync()) part.deleteSync();
      }
    });
  }, timeout: const Timeout(Duration(minutes: 10)));
}
