import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/pin_sealed_key.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_bin_repository.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

/// A vault whose PIN is `1234`; it skips the real Argon2id.
class _FakeVault extends Fake implements MasterKeyVault {
  @override
  Future<Uint8List> unlockWithPin(String pin) async {
    if (pin != '1234') throw const WrongPin();
    return Uint8List.fromList(List<int>.filled(32, 7));
  }

  @override
  Future<void> finishInterruptedTransition(Uint8List mk) async {}
}

void main() {
  late FakeClock clock;
  late FakeBinRepository bin;
  late FakeZoneChange zone;

  Future<void> pumpLock(WidgetTester tester, {bool bio = false}) async {
    clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    bin = FakeBinRepository();
    zone = FakeZoneChange();
    final store = MemoryStore();
    final boot = BootLocked(biometricAvailable: bio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(bin: bin, zone: zone),
          masterKeyVaultProvider.overrideWithValue(_FakeVault()),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: store, clock: clock),
          ),
          tempFilesProvider.overrideWithValue(
            TempFiles(Directory.systemTemp.createTempSync('hj_wt')),
          ),
          clockProvider.overrideWithValue(clock),
          databaseFileProvider.overrideWithValue(() async => File('unused.db')),
          databaseOpenerProvider.overrideWithValue(
            (file, key) async => _FakeDb(),
          ),
        ],
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, d));
      await tester.pump();
    }
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pumpAndSettle();
  }

  VoidCallback? okAction(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'OK'))
      .onPressed;

  Future<void> disposeApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  testWidgets('WT-LOCK-01 OK needs 4 digits and input stops at 8', (
    tester,
  ) async {
    await pumpLock(tester);
    expect(okAction(tester), isNull);
    await enter(tester, '123');
    expect(okAction(tester), isNull);
    await enter(tester, '4');
    expect(okAction(tester), isNotNull);
    await enter(tester, '567890');
    expect(find.byIcon(Icons.circle), findsNWidgets(8));
    await disposeApp(tester);
  });

  testWidgets('WT-LOCK-02 wrong PIN shows a counter, 5 start the wait', (
    tester,
  ) async {
    await pumpLock(tester);
    await enter(tester, '1111');
    await submit(tester);
    expect(find.text('Wrong PIN. Failed attempts: 1'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await enter(tester, '1111');
      await submit(tester);
    }
    expect(find.text('Wrong PIN. Failed attempts: 5'), findsOneWidget);
    expect(find.text('Too many tries. Try again in 0:30'), findsOneWidget);
    final one = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '1'),
    );
    expect(one.onPressed, isNull);

    clock.advance(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 31));
    expect(find.textContaining('Too many tries'), findsNothing);
    final again = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '1'),
    );
    expect(again.onPressed, isNotNull);
    await disposeApp(tester);
  });

  testWidgets('P3-T10 the zone is checked after the PIN unlock', (
    tester,
  ) async {
    await pumpLock(tester);
    expect(zone.checks, 0); // locked: the database is closed
    await enter(tester, '1234');
    await submit(tester);
    expect(zone.checks, 1);
    await disposeApp(tester);
  });

  testWidgets('P3-T6 the bin is purged after the PIN unlock', (tester) async {
    await pumpLock(tester);
    expect(bin.purges, 0); // still locked: the database is closed
    await enter(tester, '1234');
    await submit(tester);
    expect(bin.purges, 1);
    await disposeApp(tester);
  });

  testWidgets('WT-LOCK-03 the right PIN opens home', (tester) async {
    await pumpLock(tester);
    await enter(tester, '1234');
    await submit(tester);
    expect(find.text('Enter your PIN'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('WT-LOCK-04 the fingerprint button needs bio_enabled', (
    tester,
  ) async {
    await pumpLock(tester);
    expect(find.text('Use fingerprint'), findsNothing);
    await disposeApp(tester);
    await pumpLock(tester, bio: true);
    expect(find.text('Use fingerprint'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('WT-LOCK-05 Forgot PIN opens the forgot screen', (tester) async {
    await pumpLock(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    expect(find.text('Erase all data and start over'), findsOneWidget);
    expect(find.text('Reset PIN with fingerprint'), findsNothing);
    await disposeApp(tester);

    await pumpLock(tester, bio: true);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset PIN with fingerprint'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('WT-A11Y-LOCK at 200 % text: the lock screen has no overflow, '
      'tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpLock(tester, bio: true);
    await expectAccessible(tester);
    await disposeApp(tester);
  });
}
