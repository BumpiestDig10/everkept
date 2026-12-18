import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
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

Future<void> _deleteDatabaseFiles() async {
  final file = await defaultDatabaseFile();
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final part = File('${file.path}$suffix');
    if (part.existsSync()) part.deleteSync();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'IT-04 lock on, 5 minutes in the background (fake clock), lock screen',
    (tester) async {
      // A clean first launch, so the test is repeatable. It erases this debug
      // install's data (fake data only).
      final vaultStore = PluginKeyValueStore.vault();
      final vault = MasterKeyVault(
        vault: vaultStore,
        bio: PluginKeyValueStore.bio(
          promptTitle: 'Test title',
          promptCancel: 'Test cancel',
        ),
      );
      await vault.wipe();
      await _deleteDatabaseFiles();

      final temp = await TempFiles.create();
      final boot = await bootApp(
        vault: vault,
        temp: temp,
        databaseFile: defaultDatabaseFile,
      );
      expect(boot, isA<BootReady>());

      // The injected clock: the test moves it, the app reads it.
      final clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bootResultProvider.overrideWithValue(boot),
            masterKeyVaultProvider.overrideWithValue(vault),
            lockoutPolicyProvider.overrideWithValue(
              LockoutPolicy(store: vaultStore, clock: clock),
            ),
            tempFilesProvider.overrideWithValue(temp),
            clockProvider.overrideWithValue(clock),
          ],
          child: App(boot: boot),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      final lock = container.read(appLockProvider.notifier);

      // Turn the lock on with a PIN, no fingerprint.
      expect(await lock.enableLock('1234', withBiometric: false), isNull);
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);

      Future<void> away(Duration time) async {
        for (final s in const [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        clock.advance(time);
        for (final s in const [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        await tester.pumpAndSettle();
      }

      await away(const Duration(minutes: 4, seconds: 59));
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);
      expect(find.text('Enter your PIN'), findsNothing);

      await away(const Duration(minutes: 5));
      expect(container.read(appLockProvider).phase, LockPhase.locked);
      expect(find.text('Enter your PIN'), findsOneWidget);

      // The right PIN opens the real encrypted database again.
      final result = await lock.unlockWithPin('1234');
      expect(result.outcome, UnlockOutcome.success);
      await tester.pumpAndSettle();
      expect(find.text('Enter your PIN'), findsNothing);

      // Leave the phone as it was found.
      await container.read(appLockProvider).database?.close();
      await vault.wipe();
      await _deleteDatabaseFiles();
    },
  );
}
