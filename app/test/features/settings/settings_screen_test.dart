import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/pin_sealed_key.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/biometric_support.dart';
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
  bool closed = false;

  @override
  Future<void> close() async => closed = true;
}

class _Biometrics implements BiometricSupport {
  _Biometrics(this.strong, {this.refused = false});

  final bool strong;
  final bool refused;
  int calls = 0;

  @override
  Future<FingerprintAvailability> availability() async {
    calls++;
    if (!strong) return FingerprintAvailability.none;
    return refused
        ? FingerprintAvailability.refused
        : FingerprintAvailability.available;
  }
}

class _Vault extends Fake implements MasterKeyVault {
  int unlocks = 0;
  List<int>? bioKey;
  bool bioWorks = true;
  bool bioUnsupported = false;
  int bioDisabled = 0;
  List<int>? disableKey;
  Object? disableError;

  @override
  Future<Uint8List> unlockWithPin(String pin) async {
    if (pin != '1234') throw const WrongPin();
    return Uint8List.fromList(List<int>.filled(32, ++unlocks));
  }

  @override
  Future<BiometricOutcome> enableBiometric(Uint8List mk) async {
    bioKey = List<int>.of(mk);
    if (bioUnsupported) return BiometricOutcome.unsupported;
    return bioWorks ? BiometricOutcome.success : BiometricOutcome.cancelled;
  }

  @override
  Future<void> disableBiometric() async => bioDisabled++;

  @override
  Future<void> disableLock(Uint8List mk) async {
    final e = disableError;
    if (e != null) throw e;
    disableKey = List<int>.of(mk);
  }
}

void main() {
  late _Vault vault;
  late _FakeDb db;
  late FakePrefs prefs;
  late FakeSecureWindow window;
  late Directory dir;

  List<Override> overrides(
    BootResult boot, {
    bool strong = false,
    bool refused = false,
  }) => [
    bootResultProvider.overrideWithValue(boot),
    ...onboardedOverrides(),
    masterKeyVaultProvider.overrideWithValue(vault),
    lockoutPolicyProvider.overrideWithValue(
      LockoutPolicy(
        store: MemoryStore(),
        clock: FakeClock(DateTime.utc(2026, 11, 17, 10)),
      ),
    ),
    tempFilesProvider.overrideWithValue(TempFiles(dir)),
    biometricSupportProvider.overrideWithValue(
      _Biometrics(strong, refused: refused),
    ),
    smallPrefsProvider.overrideWithValue(prefs),
    secureWindowGatewayProvider.overrideWithValue(window),
  ];

  setUp(() {
    vault = _Vault();
    db = _FakeDb();
    prefs = FakePrefs();
    window = FakeSecureWindow();
    dir = Directory.systemTemp.createTempSync('hj_settings_test');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<ProviderContainer> pumpHome(
    WidgetTester tester, {
    bool lockOn = false,
    bool bio = false,
    bool strong = false,
    bool refused = false,
  }) async {
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(boot, strong: strong, refused: refused),
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    if (lockOn) {
      container
          .read(appLockProvider.notifier)
          .setLockSettings(lockOn: true, biometricAvailable: bio);
      await tester.pumpAndSettle();
    }
    return container;
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
  }

  Future<void> pin(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, d));
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pumpAndSettle();
  }

  SwitchListTile switchTile(WidgetTester tester, String title) =>
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, title));

  Future<void> end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  testWidgets(
    'WT-SET-01 the screenshot toggle calls the channel and persists',
    (tester) async {
      await pumpHome(tester);
      // Reading the setting at start applies the stored (default) value.
      expect(window.calls, [true]);
      await openSettings(tester);
      expect(switchTile(tester, 'Block screenshots').value, isTrue);

      await tester.tap(find.text('Block screenshots'));
      await tester.pumpAndSettle();
      expect(window.calls, [true, false]);
      expect(prefs.values[secureWindowPrefKey], isFalse);
      expect(switchTile(tester, 'Block screenshots').value, isFalse);

      await tester.tap(find.text('Block screenshots'));
      await tester.pumpAndSettle();
      expect(window.calls, [true, false, true]);
      expect(prefs.values[secureWindowPrefKey], isTrue);
      await end(tester);
    },
  );

  testWidgets('WT-SET-01 a stored "off" is applied at the next start', (
    tester,
  ) async {
    prefs.values[secureWindowPrefKey] = false;
    await pumpHome(tester);
    expect(window.calls, [false]);
    await openSettings(tester);
    expect(switchTile(tester, 'Block screenshots').value, isFalse);
    await end(tester);
  });

  testWidgets('WT-SET-01 a failing channel keeps the old value', (
    tester,
  ) async {
    await pumpHome(tester);
    await openSettings(tester);
    window.error = StateError('boom');
    await tester.tap(find.text('Block screenshots'));
    await tester.pumpAndSettle();
    expect(switchTile(tester, 'Block screenshots').value, isTrue);
    expect(prefs.values.containsKey(secureWindowPrefKey), isFalse);
    expect(
      find.text('Something went wrong. Your data was not changed.'),
      findsOneWidget,
    );
    await end(tester);
  });

  testWidgets('settings: with the lock off only the lock switch is shown', (
    tester,
  ) async {
    await pumpHome(tester, strong: true);
    await openSettings(tester);
    expect(switchTile(tester, 'App lock').value, isFalse);
    expect(find.text('Change PIN'), findsNothing);
    expect(find.text('Use fingerprint'), findsNothing);
    await tester.tap(find.widgetWithText(SwitchListTile, 'App lock'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a PIN (4 to 8 digits)'), findsOneWidget);
    await end(tester);
  });

  testWidgets('WT-LOCK-16 a refused phone shows the switch off and disabled', (
    tester,
  ) async {
    await pumpHome(tester, lockOn: true, strong: true, refused: true);
    await openSettings(tester);
    final tile = switchTile(tester, 'Use fingerprint');
    expect(tile.value, isFalse);
    expect(tile.onChanged, isNull);
    expect(
      find.text(
        "Fingerprint unlock isn't available on this phone. Use your PIN.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(SwitchListTile, 'Use fingerprint'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your PIN'), findsNothing);
    await end(tester);
  });

  testWidgets('WT-LOCK-16 without strong biometrics there is no switch', (
    tester,
  ) async {
    await pumpHome(tester, lockOn: true);
    await openSettings(tester);
    expect(find.text('Use fingerprint'), findsNothing);
    await end(tester);
  });

  testWidgets('settings: the lock switch off asks for a fresh PIN first', (
    tester,
  ) async {
    final container = await pumpHome(tester, lockOn: true);
    await openSettings(tester);
    expect(find.text('Change PIN'), findsOneWidget);
    await tester.tap(find.widgetWithText(SwitchListTile, 'App lock'));
    await tester.pumpAndSettle();
    expect(find.text("Confirm it's you"), findsOneWidget);
    await pin(tester, '1234');
    expect(vault.disableKey, everyElement(1));
    expect(container.read(appLockProvider).lockOn, isFalse);
    expect(find.text('Change PIN'), findsNothing);
    await end(tester);
  });

  testWidgets('settings: E-KEY-202 while turning the lock off is shown', (
    tester,
  ) async {
    vault.disableError = const AppError.keyWriteFailed();
    final container = await pumpHome(tester, lockOn: true);
    await openSettings(tester);
    await tester.tap(find.widgetWithText(SwitchListTile, 'App lock'));
    await tester.pumpAndSettle();
    await pin(tester, '1234');
    expect(container.read(appLockProvider).lockOn, isTrue);
    expect(
      find.text(
        "Couldn't save the lock settings. Nothing was changed. "
        'Please try again.',
      ),
      findsOneWidget,
    );
    await end(tester);
  });

  testWidgets('settings: the fingerprint switch turns it on with a fresh key', (
    tester,
  ) async {
    final container = await pumpHome(tester, lockOn: true, strong: true);
    await openSettings(tester);
    expect(switchTile(tester, 'Use fingerprint').value, isFalse);
    await tester.tap(find.text('Use fingerprint'));
    await tester.pumpAndSettle();
    await pin(tester, '1234');
    expect(vault.bioKey, everyElement(1));
    expect(container.read(appLockProvider).biometricAvailable, isTrue);
    expect(switchTile(tester, 'Use fingerprint').value, isTrue);

    await tester.tap(find.text('Use fingerprint'));
    await tester.pumpAndSettle();
    expect(vault.bioDisabled, 1);
    expect(container.read(appLockProvider).biometricAvailable, isFalse);
    await end(tester);
  });

  testWidgets('settings: a cancelled fingerprint prompt says so', (
    tester,
  ) async {
    vault.bioWorks = false;
    final container = await pumpHome(tester, lockOn: true, strong: true);
    await openSettings(tester);
    await tester.tap(find.text('Use fingerprint'));
    await tester.pumpAndSettle();
    await pin(tester, '1234');
    expect(container.read(appLockProvider).biometricAvailable, isFalse);
    expect(
      find.text(
        "Fingerprint unlock wasn't turned on. You can turn it on in Settings.",
      ),
      findsOneWidget,
    );
    await end(tester);
  });

  testWidgets(
    'WT-LOCK-14 settings: unsupported fingerprint says so, stays off',
    (tester) async {
      vault.bioUnsupported = true;
      final container = await pumpHome(tester, lockOn: true, strong: true);
      await openSettings(tester);
      await tester.tap(find.text('Use fingerprint'));
      await tester.pumpAndSettle();
      await pin(tester, '1234');
      expect(container.read(appLockProvider).biometricAvailable, isFalse);
      expect(
        find.text(
          "Fingerprint unlock isn't available on this phone. Use your PIN.",
        ),
        findsOneWidget,
      );
      await end(tester);
    },
  );

  testWidgets('settings: Erase all data opens the erase screen', (
    tester,
  ) async {
    await pumpHome(tester);
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Erase all data'), 200);
    await tester.ensureVisible(find.text('Erase all data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase all data'));
    await tester.pumpAndSettle();
    expect(find.text('Type ERASE to confirm'), findsOneWidget);
    await end(tester);
  });

  testWidgets('the home shell shows Lock now only with the lock on', (
    tester,
  ) async {
    await pumpHome(tester);
    expect(find.byTooltip('Lock now'), findsNothing);
    await end(tester);

    await pumpHome(tester, lockOn: true);
    expect(find.byTooltip('Lock now'), findsOneWidget);
    await tester.tap(find.byTooltip('Lock now'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(db.closed, isTrue);
    expect(find.text('Enter your PIN'), findsOneWidget);
    await end(tester);
  });

  testWidgets('WT-A11Y-SET at 200 % text: More and Settings have no overflow, '
      'tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpHome(tester, lockOn: true, bio: true, strong: true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await end(tester);
  });

  testWidgets('WT-A11Y-DARK in dark mode: More and Settings keep the text '
      'contrast and the tap targets', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpHome(tester, lockOn: true, bio: true, strong: true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await end(tester);
  });
}
