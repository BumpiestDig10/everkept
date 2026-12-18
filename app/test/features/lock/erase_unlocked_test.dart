import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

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

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _Vault extends Fake implements MasterKeyVault {
  int wipes = 0;

  @override
  Future<void> finishInterruptedTransition(Uint8List mk) async {}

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
    dir = Directory.systemTemp.createTempSync('hj_erase_unlocked');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  for (final lockOn in [false, true]) {
    testWidgets('WT-LOCK-17 Settings → Erase all data with the lock '
        '${lockOn ? 'on' : 'off'}: ERASE ends at the journal, never at the '
        'PIN screen', (tester) async {
      final boot = BootReady(_FakeDb());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bootResultProvider.overrideWithValue(boot),
            ...onboardedOverrides(),
            masterKeyVaultProvider.overrideWithValue(vault),
            lockoutPolicyProvider.overrideWithValue(
              LockoutPolicy(
                store: MemoryStore(),
                clock: FakeClock(DateTime.utc(2026, 11, 17, 10)),
              ),
            ),
            tempFilesProvider.overrideWithValue(
              TempFiles(Directory('${dir.path}/tmp')),
            ),
            databaseFileProvider.overrideWithValue(
              () async => File('${dir.path}/db/journal.db'),
            ),
            databaseOpenerProvider.overrideWithValue(
              (file, key) async => _FakeDb(),
            ),
            smallPrefsProvider.overrideWithValue(FakePrefs()),
            secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          ],
          child: App(boot: boot),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NavigationBar)),
      );
      if (lockOn) {
        container
            .read(appLockProvider.notifier)
            .setLockSettings(lockOn: true, biometricAvailable: false);
      }

      // Where Settings → Erase all data goes: a pushed route.
      unawaited(
        GoRouter.of(tester.element(find.byType(NavigationBar))).push('/wipe'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ERASE');
      await tester.pump();
      await tester.tap(find.text('Erase everything'));
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(vault.wipes, 1);
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);
      expect(container.read(appLockProvider).lockOn, isFalse);
      expect(find.text('Forgot PIN?'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
