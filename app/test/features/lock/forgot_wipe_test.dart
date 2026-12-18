import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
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

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

/// A vault that records the wipe and the fingerprint reset.
class _Vault extends Fake implements MasterKeyVault {
  BiometricUnlockResult resetResult = BiometricUnlockResult(
    BiometricOutcome.success,
    Uint8List.fromList(List<int>.filled(32, 5)),
  );
  String? resetPin;
  int wipes = 0;

  @override
  Future<BiometricUnlockResult> resetPinWithBiometric(String newPin) async {
    resetPin = newPin;
    return resetResult;
  }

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
  late FakePrefs prefs;
  late int opened;

  List<Override> overrides(BootResult boot) => [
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
    databaseOpenerProvider.overrideWithValue((file, key) async {
      opened++;
      return _FakeDb();
    }),
    smallPrefsProvider.overrideWithValue(prefs),
    secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
  ];

  setUp(() {
    vault = _Vault();
    dir = Directory.systemTemp.createTempSync('hj_wipe_test');
    prefs = FakePrefs();
    opened = 0;
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pumpApp(WidgetTester tester, {bool bio = false}) async {
    final boot = BootLocked(biometricAvailable: bio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(boot),
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  Future<void> pin(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, d));
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pumpAndSettle();
  }

  Future<void> openWipe(WidgetTester tester) async {
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase all data and start over'));
    await tester.pumpAndSettle();
  }

  VoidCallback? eraseAction(WidgetTester tester) => tester
      .widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Erase everything'),
      )
      .onPressed;

  testWidgets('WT-LOCK-09 wipe needs ERASE typed exactly', (tester) async {
    await pumpApp(tester);
    await openWipe(tester);
    expect(find.text('Type ERASE to confirm'), findsOneWidget);
    for (final wrong in ['', 'erase', 'Erase', 'ERASE ', 'ERAS']) {
      await tester.enterText(find.byType(TextField), wrong);
      await tester.pump();
      expect(eraseAction(tester), isNull, reason: '"$wrong"');
    }
    await tester.enterText(find.byType(TextField), 'ERASE');
    await tester.pump();
    expect(eraseAction(tester), isNotNull);
    expect(vault.wipes, 0);

    await tester.tap(find.text('Erase everything'));
    await tester.pump();
    // The wipe does real file I/O in several steps: give it real time, then
    // let the widgets catch up, until the erase screen is gone.
    for (var i = 0; i < 20; i++) {
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(vault.wipes, 1);
    expect(prefs.clears, 1);
    expect(opened, 1);
    final state = container(tester).read(appLockProvider);
    expect(state.phase, LockPhase.unlocked);
    expect(state.lockOn, isFalse);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Erase everything'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test(
    'IT-02 (host) wipe deletes the database files and the temp folder',
    () async {
      final db = File('${dir.path}/db/journal.db')..createSync(recursive: true);
      for (final suffix in ['-wal', '-shm', '-journal']) {
        File('${db.path}$suffix').writeAsStringSync('x');
      }
      final temp = Directory('${dir.path}/tmp')..createSync();
      File('${temp.path}/leftover.pdf').writeAsStringSync('x');
      final container = ProviderContainer(
        overrides: overrides(BootReady(_FakeDb())),
      );
      addTearDown(container.dispose);

      await container.read(appLockProvider.notifier).wipeAll();

      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        expect(File('${db.path}$suffix').existsSync(), isFalse, reason: suffix);
      }
      expect(File('${temp.path}/leftover.pdf').existsSync(), isFalse);
      expect(vault.wipes, 1);
    },
  );

  testWidgets('forgot PIN: reset with the fingerprint sets a new PIN', (
    tester,
  ) async {
    await pumpApp(tester, bio: true);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset PIN with fingerprint'));
    await tester.pumpAndSettle();
    await pin(tester, '5678');
    await pin(tester, '5678');
    expect(vault.resetPin, '5678');
    expect(container(tester).read(appLockProvider).phase, LockPhase.unlocked);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('forgot PIN: a cancelled fingerprint changes nothing', (
    tester,
  ) async {
    vault.resetResult = const BiometricUnlockResult(BiometricOutcome.cancelled);
    await pumpApp(tester, bio: true);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset PIN with fingerprint'));
    await tester.pumpAndSettle();
    await pin(tester, '5678');
    await pin(tester, '5678');
    expect(container(tester).read(appLockProvider).phase, LockPhase.locked);
    expect(find.text('Reset PIN with fingerprint'), findsOneWidget);
    expect(find.text('Fingerprint not available right now'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('forgot PIN: an unusable fingerprint says so', (tester) async {
    vault.resetResult = const BiometricUnlockResult(
      BiometricOutcome.unavailable,
    );
    await pumpApp(tester, bio: true);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset PIN with fingerprint'));
    await tester.pumpAndSettle();
    await pin(tester, '5678');
    await pin(tester, '5678');
    expect(find.text('Fingerprint not available right now'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-A11Y-LOCK at 200 % text: the erase screen has no overflow, '
      'tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    await openWipe(tester);
    await expectAccessible(tester);
    await tester.pumpWidget(const SizedBox());
  });
}
