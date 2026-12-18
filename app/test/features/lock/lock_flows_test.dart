import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/lock/ui/change_pin_screen.dart';
import 'package:health_journal/features/lock/ui/lock_error_text.dart';
import 'package:health_journal/features/lock/ui/lock_screen.dart';
import 'package:health_journal/features/lock/ui/lock_setup_screen.dart';
import 'package:health_journal/features/lock/ui/turn_lock_off.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _FakeBiometrics implements BiometricSupport {
  _FakeBiometrics(this.strong, {this.refused = false});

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

/// A vault with PIN `1234`. Every PIN unlock returns a different key (1, 2,
/// 3 ...), so a test can tell which unlock a key came from.
class _FlowVault extends Fake implements MasterKeyVault {
  int unlocks = 0;
  bool fingerprintWorks = true;
  bool unsupported = false;
  Object? enableError;
  String? enabledPin;
  bool? enabledWithBiometric;
  String? changedPin;
  List<int>? changePinKey;
  List<int>? disableKey;
  Object? disableError;

  @override
  Future<Uint8List> unlockWithPin(String pin) async {
    if (pin != '1234') throw const WrongPin();
    return Uint8List.fromList(List<int>.filled(32, ++unlocks));
  }

  @override
  Future<void> finishInterruptedTransition(Uint8List mk) async {}

  @override
  Future<BiometricOutcome?> enableLock(
    String pin, {
    required bool withBiometric,
  }) async {
    final error = enableError;
    if (error != null) throw error;
    enabledPin = pin;
    enabledWithBiometric = withBiometric;
    if (!withBiometric) return null;
    if (unsupported) return BiometricOutcome.unsupported;
    return fingerprintWorks
        ? BiometricOutcome.success
        : BiometricOutcome.cancelled;
  }

  @override
  Future<void> changePin(String newPin, Uint8List mk) async {
    changedPin = newPin;
    changePinKey = List<int>.of(mk);
  }

  @override
  Future<void> disableLock(Uint8List mk) async {
    final error = disableError;
    if (error != null) throw error;
    disableKey = List<int>.of(mk);
  }
}

void main() {
  late _FlowVault vault;
  late _FakeBiometrics bio;
  late FakeClock clock;
  late MemoryStore store;
  late GoRouter router;
  late String hostResult;

  Future<void> pumpApp(
    WidgetTester tester, {
    required String start,
    BootResult? boot,
    bool strong = false,
    bool refused = false,
  }) async {
    vault = _FlowVault();
    clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    store = MemoryStore();
    hostResult = '';
    router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(path: '/lock', builder: (_, _) => const LockScreen()),
        GoRoute(
          path: '/settings/lock/setup',
          builder: (_, _) => const LockSetupScreen(),
        ),
        GoRoute(
          path: '/settings/lock/change',
          builder: (_, _) => const ChangePinScreen(),
        ),
        GoRoute(
          path: '/host',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  Text(hostResult),
                  FilledButton(
                    onPressed: () async {
                      final result = await turnLockOff(context, ref);
                      hostResult = switch (result) {
                        LockTurnedOff() => 'off',
                        LockOffCancelled() => 'cancelled',
                        LockOffFailed(:final error) => lockErrorText(
                          AppLocalizations.of(context),
                          error,
                        ),
                      };
                      if (context.mounted) router.go('/host?r=$hostResult');
                    },
                    child: const Text('Turn lock off'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    final bootResult = boot ?? BootReady(_FakeDb());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(bootResult),
          ...onboardedOverrides(),
          masterKeyVaultProvider.overrideWithValue(vault),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: store, clock: clock),
          ),
          tempFilesProvider.overrideWithValue(
            TempFiles(Directory.systemTemp.createTempSync('hj_flow')),
          ),
          clockProvider.overrideWithValue(clock),
          biometricSupportProvider.overrideWithValue(
            (bio = _FakeBiometrics(strong, refused: refused)),
          ),
          databaseFileProvider.overrideWithValue(() async => File('unused.db')),
          databaseOpenerProvider.overrideWithValue(
            (file, key) async => _FakeDb(),
          ),
        ],
        child: App(boot: bootResult, router: router),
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

  Future<void> end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  testWidgets('WT-LOCK-06 setup: a mismatched confirmation is refused', (
    tester,
  ) async {
    await pumpApp(tester, start: '/settings/lock/setup');
    expect(find.text('Choose a PIN (4 to 8 digits)'), findsOneWidget);
    await pin(tester, '1234');
    expect(find.text('Enter the PIN again'), findsOneWidget);
    await pin(tester, '4321');
    expect(find.text("PINs don't match"), findsOneWidget);
    expect(find.text('Choose a PIN (4 to 8 digits)'), findsOneWidget);
    expect(vault.enabledPin, isNull);

    await pin(tester, '5678');
    await pin(tester, '5678');
    expect(vault.enabledPin, '5678');
    expect(vault.enabledWithBiometric, isFalse);
    expect(find.text('App lock is on.'), findsOneWidget);
    expect(container(tester).read(appLockProvider).lockOn, isTrue);
    await end(tester);
  });

  testWidgets('WT-LOCK-07 no fingerprint offer without strong biometrics', (
    tester,
  ) async {
    await pumpApp(tester, start: '/settings/lock/setup');
    await pin(tester, '1234');
    await pin(tester, '1234');
    expect(find.text('Turn on fingerprint'), findsNothing);
    expect(find.text('App lock is on.'), findsOneWidget);
    await end(tester);

    await pumpApp(tester, start: '/settings/lock/setup', strong: true);
    await pin(tester, '1234');
    await pin(tester, '1234');
    expect(find.text('Turn on fingerprint'), findsOneWidget);
    expect(vault.enabledPin, isNull);
    await tester.tap(find.text('Turn on fingerprint'));
    await tester.pumpAndSettle();
    expect(vault.enabledWithBiometric, isTrue);
    expect(find.text('App lock is on.'), findsOneWidget);
    expect(find.textContaining("Fingerprint unlock wasn't"), findsNothing);
    expect(container(tester).read(appLockProvider).biometricAvailable, isTrue);
    await end(tester);
  });

  testWidgets(
    'WT-LOCK-12 a cancelled fingerprint step still turns the lock on',
    (tester) async {
      await pumpApp(tester, start: '/settings/lock/setup', strong: true);
      vault.fingerprintWorks = false;
      await pin(tester, '1234');
      await pin(tester, '1234');
      await tester.tap(find.text('Turn on fingerprint'));
      await tester.pumpAndSettle();
      expect(find.text('App lock is on.'), findsOneWidget);
      expect(
        find.text(
          "Fingerprint unlock wasn't turned on. You can turn it on in Settings.",
        ),
        findsOneWidget,
      );
      final state = container(tester).read(appLockProvider);
      expect(state.lockOn, isTrue);
      expect(state.biometricAvailable, isFalse);
      await end(tester);
    },
  );

  testWidgets('WT-LOCK-14 an unsupported fingerprint is said so in setup', (
    tester,
  ) async {
    await pumpApp(tester, start: '/settings/lock/setup', strong: true);
    vault.unsupported = true;
    await pin(tester, '1234');
    await pin(tester, '1234');
    await tester.tap(find.text('Turn on fingerprint'));
    await tester.pumpAndSettle();
    expect(find.text('App lock is on.'), findsOneWidget);
    expect(
      find.text(
        "Fingerprint unlock isn't available on this phone. Use your PIN.",
      ),
      findsOneWidget,
    );
    expect(find.textContaining("wasn't turned on"), findsNothing);
    final state = container(tester).read(appLockProvider);
    expect(state.lockOn, isTrue);
    expect(state.biometricAvailable, isFalse);
    await end(tester);
  });

  testWidgets('WT-LOCK-16 a refused fingerprint check: no offer in setup', (
    tester,
  ) async {
    await pumpApp(
      tester,
      start: '/settings/lock/setup',
      strong: true,
      refused: true,
    );
    await pin(tester, '1234');
    await pin(tester, '1234');
    expect(find.text('Turn on fingerprint'), findsNothing);
    expect(find.text('App lock is on.'), findsOneWidget);
    expect(
      find.text(
        "Fingerprint unlock isn't available on this phone. Use your PIN.",
      ),
      findsOneWidget,
    );
    expect(find.textContaining("wasn't turned on"), findsNothing);
    expect(vault.enabledWithBiometric, isFalse);
    final state = container(tester).read(appLockProvider);
    expect(state.lockOn, isTrue);
    expect(state.biometricAvailable, isFalse);
    await end(tester);
  });

  testWidgets('WT-LOCK-16 an available fingerprint check still offers it', (
    tester,
  ) async {
    await pumpApp(tester, start: '/settings/lock/setup', strong: true);
    await pin(tester, '1234');
    await pin(tester, '1234');
    expect(find.text('Turn on fingerprint'), findsOneWidget);
    expect(bio.calls, 1);
    await end(tester);
  });

  testWidgets('WT-LOCK-12 E-KEY-202 shows its message', (tester) async {
    await pumpApp(tester, start: '/settings/lock/setup');
    vault.enableError = const AppError.keyWriteFailed();
    await pin(tester, '1234');
    await pin(tester, '1234');
    expect(
      find.text(
        "Couldn't save the lock settings. Nothing was changed. "
        'Please try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('E-KEY-202'), findsOneWidget);
    expect(container(tester).read(appLockProvider).lockOn, isFalse);
    await end(tester);
  });

  testWidgets('WT-LOCK-08 change PIN requires the current PIN', (tester) async {
    await pumpApp(tester, start: '/settings/lock/change');
    expect(find.text('Enter your current PIN'), findsOneWidget);
    await pin(tester, '9999');
    expect(find.text('Wrong PIN. Failed attempts: 1'), findsOneWidget);
    expect(find.text('Enter your new PIN (4 to 8 digits)'), findsNothing);
    await pin(tester, '1234');
    expect(find.text('Enter your new PIN (4 to 8 digits)'), findsOneWidget);
    await end(tester);
  });

  testWidgets(
    'WT-LOCK-12 the vault gets the fresh unlock key, not the session key',
    (tester) async {
      await pumpApp(
        tester,
        start: '/lock',
        boot: const BootLocked(biometricAvailable: false),
      );
      await pin(tester, '1234'); // the session unlock: key 1
      final session = container(tester).read(appLockProvider.notifier);
      expect(session.sessionKeyForTest!.first, 1);

      router.go('/settings/lock/change');
      await tester.pumpAndSettle();
      await pin(tester, '1234'); // the fresh unlock: key 2
      await pin(tester, '5678');
      await pin(tester, '5678');
      expect(vault.changedPin, '5678');
      expect(vault.changePinKey, everyElement(2));
      expect(find.text('Your PIN was changed.'), findsOneWidget);

      router.go('/host');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn lock off'));
      await tester.pumpAndSettle();
      await pin(tester, '0000');
      await pin(tester, '1111');
      expect(
        (await LockoutPolicy(store: store, clock: clock).status()).failCount,
        2,
      );
      await pin(tester, '1234'); // the fresh unlock: key 3
      expect(vault.disableKey, everyElement(3));
      expect(container(tester).read(appLockProvider).lockOn, isFalse);
      expect(session.sessionKeyForTest!.first, 1);
      await end(tester);
    },
  );

  testWidgets('WT-LOCK-12 backing out of the fresh unlock changes nothing', (
    tester,
  ) async {
    await pumpApp(tester, start: '/host');
    container(tester)
        .read(appLockProvider.notifier)
        .setLockSettings(lockOn: true, biometricAvailable: false);
    await tester.tap(find.text('Turn lock off'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm it\'s you'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(vault.disableKey, isNull);
    expect(container(tester).read(appLockProvider).lockOn, isTrue);
    await end(tester);
  });

  testWidgets('WT-LOCK-12 E-KEY-202 while turning the lock off keeps it on', (
    tester,
  ) async {
    await pumpApp(tester, start: '/host');
    vault.disableError = const AppError.keyWriteFailed();
    container(tester)
        .read(appLockProvider.notifier)
        .setLockSettings(lockOn: true, biometricAvailable: false);
    await tester.tap(find.text('Turn lock off'));
    await tester.pumpAndSettle();
    await pin(tester, '1234');
    expect(container(tester).read(appLockProvider).lockOn, isTrue);
    await end(tester);
  });

  testWidgets('WT-A11Y-LOCK at 200 % text: PIN setup has no overflow, tap '
      'targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester, start: '/settings/lock/setup');
    await expectAccessible(tester);
    await end(tester);
  });
}
