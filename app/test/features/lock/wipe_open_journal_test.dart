import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

class _Vault extends Fake implements MasterKeyVault {
  int wipes = 0;

  @override
  Future<void> wipe() async => wipes++;

  @override
  Future<VaultStatus> state() async =>
      const VaultStatus(VaultState.uninitialised);

  @override
  Future<Uint8List> createInitial() async =>
      Uint8List.fromList(List<int>.filled(32, 1));
}

void main() {
  late _Vault vault;
  late Directory dir;

  setUp(() {
    vault = _Vault();
    dir = Directory.systemTemp.createTempSync('hj_wipe_open');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  // Both screens watch streams of the journal while the erase screen covers
  // them, so Riverpod has paused those streams when `wipeAll` closes it.
  for (final below in ['/settings', '/more/reminders']) {
    testWidgets('WT-LOCK-19 erase with the journal open and $below below the '
        'erase screen ends', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final boot = BootReady(db);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bootResultProvider.overrideWithValue(boot),
            ...onboardedOverrides(),
            masterKeyVaultProvider.overrideWithValue(vault),
            lockoutPolicyProvider.overrideWithValue(
              LockoutPolicy(
                store: MemoryStore(),
                clock: FakeClock(DateTime.utc(2026, 12, 16, 10)),
              ),
            ),
            tempFilesProvider.overrideWithValue(
              TempFiles(Directory('${dir.path}/tmp')),
            ),
            databaseFileProvider.overrideWithValue(
              () async => File('${dir.path}/db/journal.db'),
            ),
            databaseOpenerProvider.overrideWithValue(
              (file, key) async => AppDatabase(NativeDatabase.memory()),
            ),
            smallPrefsProvider.overrideWithValue(FakePrefs()),
            secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          ],
          child: App(boot: boot),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
      // The way the owner gets there: Today, then the More tab.
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      unawaited(router.push(below));
      await tester.pumpAndSettle();
      unawaited(router.push('/wipe'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ERASE');
      await tester.pump();
      await tester.tap(find.text('Erase everything'));
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        if (find.text('Erasing your data…').evaluate().isEmpty) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(vault.wipes, 1, reason: 'the journal was closed');
      expect(find.text('Erasing your data…'), findsNothing);
      await tester.pumpAndSettle();
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);
      expect(container.read(appLockProvider).database, isNot(same(db)));
      final reopened = container.read(appLockProvider).database!;
      await tester.pumpWidget(const SizedBox());
      // drift drops a cancelled stream on a zero-length timer.
      await tester.pump(const Duration(milliseconds: 1));
      unawaited(reopened.close());
      await tester.pump(const Duration(milliseconds: 1));
    });
  }
}
