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
import 'package:health_journal/features/backup/domain/backup_parser.dart';
import 'package:health_journal/features/backup/domain/duplicate_detector.dart';
import 'package:health_journal/features/backup/domain/duplicate_models.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';
import 'package:health_journal/features/backup/domain/record_content.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:health_journal/l10n/app_localizations_en.dart';
import 'package:integration_test/integration_test.dart';

/// IT-07 (`10_TEST_PLAN.md`): on the device, the same backup is merged twice.
/// The second time nothing is a duplicate and nothing would be added: "No
/// duplicates found. 0 items will be added." It uses the real key vault,
/// database, key derivation and storage channel.
///
/// WARNING: it ERASES the journal on the device it runs on, and `flutter test`
/// uninstalls the app when it ends. Made-up data only. Run with:
/// `flutter test integration_test/it_07_merge_twice_test.dart -d DEVICE_ID`
Future<void> _seed(AppDatabase db) async {
  await db.customStatement(
    'INSERT INTO profiles (id, name, name_norm, created_utc_ms, '
    "updated_utc_ms) VALUES ('p1', 'Test Person', 'test person', 1000, 1000)",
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
      "VALUES ('it07-$table', 'p1', 1000, 1000)",
    );
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-07 merging the same backup twice adds nothing the second '
      'time', (tester) async {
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

      await _seed(container.read(databaseProvider));
      final export = container.read(backupExportServiceProvider);
      final backup = await export.create(
        password: 'testpass1',
        includeAttachments: true,
      );
      final folder = await Directory.systemTemp.createTemp('it07_');
      addTearDown(() => folder.deleteSync(recursive: true));
      final saved = await File(backup.path).copy('${folder.path}/b.everkept');
      await export.delete(backup);
      await container.read(appLockProvider.notifier).wipeAll();

      final import = container.read(importServiceProvider);
      final ParsedBackup parsed = await import.inspect(saved, 'testpass1');
      Future<ImportCounts> merge() => import.merge(
        file: saved,
        password: 'testpass1',
        backup: parsed,
        decisions: const ImportDecisions(),
      );
      // Into the empty journal everything is added.
      expect((await merge()).added, 7);

      // The second time: what the restore screen would show.
      final detector = DuplicateDetector(
        backup: parsed.data,
        phone: await import.phoneJournal(),
      );
      final matches = detector.matchProfiles();
      const decisions = ImportDecisions();
      final findings = detector.classifyRecords(decisions.targets(matches));
      expect(findings.whereType<DuplicatePair>(), isEmpty);
      final content = RecordContent(parsed.data);
      final preview = countImport(
        matches: matches,
        findings: findings,
        decisions: decisions,
        attachmentsOf: (f) => content.attachments(f.table, f.backupId).length,
      );
      expect(
        AppLocalizationsEn().restore_noDuplicates(preview.added),
        'No duplicates found. 0 items will be added.',
      );
      expect(await merge(), const ImportCounts(skipped: 7));

      // Leave the device as it was found.
      final db = container.read(databaseProvider);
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
