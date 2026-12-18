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

/// A vault whose wipe waits until the test lets it end.
class _Vault extends Fake implements MasterKeyVault {
  final Completer<void> hold = Completer<void>();
  int wipes = 0;

  @override
  Future<void> finishInterruptedTransition(Uint8List mk) async {}

  @override
  Future<void> wipe() async {
    wipes++;
    await hold.future;
  }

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
    dir = Directory.systemTemp.createTempSync('hj_wipe_display');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pumpApp(WidgetTester tester, BootResult boot) async {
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
  }

  Future<void> eraseAndExpectDisplay(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'ERASE');
    await tester.pump();
    await tester.tap(find.text('Erase everything'));
    await tester.pump();
    for (var i = 0; i < 20 && vault.wipes == 0; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(vault.wipes, 1);
    expect(find.text('Erasing your data…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Erase everything'), findsNothing);

    // Back does nothing while it runs.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Erasing your data…'), findsOneWidget);

    vault.hold.complete();
    for (var i = 0; i < 20; i++) {
      if (find.text('Erasing your data…').evaluate().isEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Erasing your data…'), findsNothing);
  }

  testWidgets('WT-LOCK-18 the Erasing display from Settings', (tester) async {
    final boot = BootReady(_FakeDb());
    await pumpApp(tester, boot);
    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar))).push('/wipe'),
    );
    await tester.pumpAndSettle();
    await eraseAndExpectDisplay(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-LOCK-18 the Erasing display from Forgot PIN?', (
    tester,
  ) async {
    await pumpApp(tester, const BootLocked(biometricAvailable: false));
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase all data and start over'));
    await tester.pumpAndSettle();
    await eraseAndExpectDisplay(tester);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
          .read(appLockProvider)
          .phase,
      LockPhase.unlocked,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
