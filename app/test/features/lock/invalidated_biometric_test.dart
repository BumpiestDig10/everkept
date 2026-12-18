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
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/biometric_support.dart';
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

/// A vault whose fingerprint key is permanently invalidated.
class _Vault extends Fake implements MasterKeyVault {
  int bioDisabled = 0;
  int unlocks = 0;
  List<int>? bioKey;
  BiometricUnlockResult resetResult = const BiometricUnlockResult(
    BiometricOutcome.invalidated,
  );

  @override
  Future<BiometricUnlockResult> unlockWithBiometric() async =>
      const BiometricUnlockResult(BiometricOutcome.invalidated);

  @override
  Future<BiometricUnlockResult> resetPinWithBiometric(String newPin) async =>
      resetResult;

  @override
  Future<void> disableBiometric() async => bioDisabled++;

  @override
  Future<Uint8List> unlockWithPin(String pin) async {
    if (pin != '1234') throw const WrongPin();
    return Uint8List.fromList(List<int>.filled(32, ++unlocks));
  }

  @override
  Future<void> finishInterruptedTransition(Uint8List mk) async {}

  @override
  Future<BiometricOutcome> enableBiometric(Uint8List mk) async {
    bioKey = List<int>.of(mk);
    return BiometricOutcome.success;
  }
}

void main() {
  late _Vault vault;
  late Directory dir;

  setUp(() {
    vault = _Vault();
    dir = Directory.systemTemp.createTempSync('hj_invalid_test');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<ProviderContainer> pumpLocked(
    WidgetTester tester, {
    bool strong = true,
    bool refused = false,
  }) async {
    const boot = BootLocked(biometricAvailable: true);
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
          tempFilesProvider.overrideWithValue(TempFiles(dir)),
          biometricSupportProvider.overrideWithValue(
            _Biometrics(strong, refused: refused),
          ),
          smallPrefsProvider.overrideWithValue(FakePrefs()),
          secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          databaseFileProvider.overrideWithValue(() async => File('unused.db')),
          databaseOpenerProvider.overrideWithValue(
            (file, key) async => _FakeDb(),
          ),
        ],
        child: const App(boot: boot),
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

  Future<void> invalidate(WidgetTester tester) async {
    await tester.tap(find.text('Use fingerprint'));
    await tester.pumpAndSettle();
  }

  Future<void> end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  testWidgets('WT-LOCK-10 the message is shown and the button disappears', (
    tester,
  ) async {
    final container = await pumpLocked(tester);
    expect(find.text('Use fingerprint'), findsOneWidget);
    await invalidate(tester);
    expect(
      find.text(
        "Fingerprint unlock was turned off because your phone's "
        'fingerprints changed. Use your PIN.',
      ),
      findsOneWidget,
    );
    expect(find.text('Use fingerprint'), findsNothing);
    expect(vault.bioDisabled, 1);
    final state = container.read(appLockProvider);
    expect(state.biometricAvailable, isFalse);
    expect(state.offerFingerprint, isTrue);
    expect(state.lockOn, isTrue);
    await end(tester);
  });

  testWidgets('the PIN still works and then offers the fingerprint again', (
    tester,
  ) async {
    final container = await pumpLocked(tester);
    await invalidate(tester);
    await pin(tester, '1234');
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    expect(find.text('Turn fingerprint unlock on again?'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Turn fingerprint unlock on again?'), findsNothing);
    expect(container.read(appLockProvider).offerFingerprint, isFalse);
    expect(vault.bioKey, isNull);
    await end(tester);
  });

  testWidgets('accepting the offer asks for a fresh PIN and turns it on', (
    tester,
  ) async {
    final container = await pumpLocked(tester);
    await invalidate(tester);
    await pin(tester, '1234'); // the session unlock: key 1
    await tester.tap(find.text('Turn on fingerprint'));
    await tester.pumpAndSettle();
    expect(find.text("Confirm it's you"), findsOneWidget);
    await pin(tester, '1234'); // the fresh unlock: key 2
    expect(vault.bioKey, everyElement(2));
    expect(container.read(appLockProvider).biometricAvailable, isTrue);
    expect(container.read(appLockProvider).offerFingerprint, isFalse);
    await end(tester);
  });

  testWidgets('no offer when the phone has no strong fingerprint left', (
    tester,
  ) async {
    final container = await pumpLocked(tester, strong: false);
    await invalidate(tester);
    await pin(tester, '1234');
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    expect(find.text('Turn fingerprint unlock on again?'), findsNothing);
    expect(container.read(appLockProvider).offerFingerprint, isFalse);
    await end(tester);
  });

  testWidgets('WT-LOCK-16 no re-offer when the phone refuses the key', (
    tester,
  ) async {
    final container = await pumpLocked(tester, refused: true);
    await invalidate(tester);
    await pin(tester, '1234');
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    expect(find.text('Turn fingerprint unlock on again?'), findsNothing);
    expect(container.read(appLockProvider).offerFingerprint, isFalse);
    await end(tester);
  });

  testWidgets('forgot PIN with an invalidated fingerprint cleans up too', (
    tester,
  ) async {
    final container = await pumpLocked(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset PIN with fingerprint'));
    await tester.pumpAndSettle();
    await pin(tester, '5678');
    await pin(tester, '5678');
    expect(vault.bioDisabled, 1);
    expect(container.read(appLockProvider).biometricAvailable, isFalse);
    expect(find.text('Reset PIN with fingerprint'), findsNothing);
    expect(find.textContaining('Fingerprint unlock was turned off'), findsOne);
    expect(find.text('Erase all data and start over'), findsOneWidget);
    await end(tester);
  });
}
