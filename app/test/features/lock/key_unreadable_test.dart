import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';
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

/// A vault whose keys cannot be read (E-KEY-201), but which can be wiped.
class _BrokenVault extends Fake implements MasterKeyVault {
  int wipes = 0;
  bool wiped = false;

  @override
  Future<Uint8List> unlockWithPin(String pin) async =>
      throw const AppError.keyUnreadable();

  @override
  Future<void> wipe() async {
    wipes++;
    wiped = true;
  }

  @override
  Future<VaultStatus> state() async =>
      const VaultStatus(VaultState.uninitialised);

  @override
  Future<Uint8List> createInitial() async =>
      Uint8List.fromList(List<int>.filled(32, 1));
}

void main() {
  late _BrokenVault vault;
  late Directory dir;
  Object? openError;

  List<Override> overrides(BootResult boot, [MasterKeyVault? useVault]) => [
    bootResultProvider.overrideWithValue(boot),
    ...onboardedOverrides(),
    masterKeyVaultProvider.overrideWithValue(useVault ?? vault),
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
      final error = openError;
      // After the wipe the same opener must work again.
      if (error != null && !vault.wiped) throw error;
      return _FakeDb();
    }),
    smallPrefsProvider.overrideWithValue(FakePrefs()),
    secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
  ];

  setUp(() {
    vault = _BrokenVault();
    openError = null;
    dir = Directory.systemTemp.createTempSync('hj_unreadable_test');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    BootResult boot,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(boot),
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(App)));
  }

  Future<void> pin(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, d));
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pumpAndSettle();
  }

  const title = "Your data can't be unlocked on this phone.";

  Future<void> eraseAndStartOver(WidgetTester tester) async {
    await tester.tap(find.text('Erase all data and start over'));
    await tester.pumpAndSettle();
    expect(find.text('Type ERASE to confirm'), findsOneWidget);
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
  }

  testWidgets('WT-LOCK-11 E-KEY-201 at start shows the screen, erase works', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      const BootFatal(AppError.keyUnreadable()),
    );
    expect(find.text(title), findsOneWidget);
    expect(find.text('E-KEY-201'), findsOneWidget);

    await eraseAndStartOver(tester);
    expect(vault.wipes, 1);
    expect(find.text(title), findsNothing);
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-LOCK-11 E-KEY-201 at unlock shows the screen', (
    tester,
  ) async {
    await pumpApp(tester, const BootLocked(biometricAvailable: false));
    await pin(tester, '1234');
    expect(find.text(title), findsOneWidget);
    expect(find.text('Enter your PIN'), findsNothing);
    await eraseAndStartOver(tester);
    expect(find.text(title), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-LOCK-11 a database that does not open (EC-KEY-03) too', (
    tester,
  ) async {
    openError = const AppError.keyUnreadable();
    vault = _BrokenVault();
    // The key is readable here, only the database is not.
    final working = _OpensKeyVault(vault);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(
          const BootLocked(biometricAvailable: false),
          working,
        ),
        child: const App(boot: BootLocked(biometricAvailable: false)),
      ),
    );
    await tester.pumpAndSettle();
    await pin(tester, '1234');
    expect(find.text(title), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('another fatal error keeps the fixed screen', (tester) async {
    await pumpApp(tester, const BootFatal(AppError.cipherMissing()));
    expect(find.text(title), findsNothing);
    expect(find.text('E-DB-101'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-A11Y-LOCK at 200 % text: the key-unreadable screen has no '
      'overflow, tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester, const BootFatal(AppError.keyUnreadable()));
    await expectAccessible(tester);
    await tester.pumpWidget(const SizedBox());
  });
}

/// Reads the key fine (PIN `1234`) but delegates the rest to [_inner].
class _OpensKeyVault extends Fake implements MasterKeyVault {
  _OpensKeyVault(this._inner);

  final _BrokenVault _inner;

  @override
  Future<Uint8List> unlockWithPin(String pin) async =>
      Uint8List.fromList(List<int>.filled(32, 3));

  @override
  Future<void> finishInterruptedTransition(Uint8List mk) async {}

  @override
  Future<void> wipe() => _inner.wipe();
}
