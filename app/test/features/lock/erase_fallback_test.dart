import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_data_gateway.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

/// A vault whose `wipe()` fails, like a lost Keystore key (EC-KEY-01).
class _FailingVault extends Fake implements MasterKeyVault {
  int wipes = 0;

  @override
  Future<void> wipe() async {
    wipes++;
    throw StateError('the Keystore key is lost');
  }
}

class _FakeAppData implements AppDataGateway {
  int calls = 0;
  bool result = true;
  Object? error;

  @override
  Future<bool> clearAll() async {
    calls++;
    final e = error;
    if (e != null) throw e;
    return result;
  }
}

void main() {
  late _FailingVault vault;
  late _FakeAppData appData;
  late Directory dir;

  setUp(() {
    vault = _FailingVault();
    appData = _FakeAppData();
    dir = Directory.systemTemp.createTempSync('hj_fallback_test');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> openEraseScreen(WidgetTester tester) async {
    const boot = BootLocked(biometricAvailable: false);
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
          smallPrefsProvider.overrideWithValue(FakePrefs()),
          secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          appDataGatewayProvider.overrideWithValue(appData),
        ],
        child: const App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase all data and start over'));
    await tester.pumpAndSettle();
  }

  Future<void> typeEraseAndConfirm(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'ERASE');
    await tester.pump();
    await tester.tap(find.text('Erase everything'));
    await tester.pump();
    // The erase does real file I/O before it reaches the failing vault.
    for (var i = 0; i < 20; i++) {
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  const fallbackText =
      "Erasing couldn't finish. Clear all app data removes everything this "
      'app stores on this phone and closes the app. Open the app again '
      'afterwards. Backup files you saved elsewhere are not affected.';
  const lastResort =
      'Open Android Settings → Apps → Everkept → Storage and choose '
      'Clear storage (or Clear data).';

  testWidgets('WT-LOCK-13 the fallback is not reachable before ERASE', (
    tester,
  ) async {
    await openEraseScreen(tester);
    expect(find.text('Clear all app data'), findsNothing);
    expect(find.text(fallbackText), findsNothing);
    await tester.enterText(find.byType(TextField), 'erase');
    await tester.pump();
    final erase = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Erase everything'),
    );
    expect(erase.onPressed, isNull);
    expect(vault.wipes, 0);
    expect(appData.calls, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-LOCK-13 a failing erase offers Clear all app data', (
    tester,
  ) async {
    await openEraseScreen(tester);
    await typeEraseAndConfirm(tester);
    expect(vault.wipes, 1);
    expect(find.text(fallbackText), findsOneWidget);
    expect(find.text('Clear all app data'), findsOneWidget);
    expect(find.text('E-GEN-901'), findsNothing);
    expect(find.textContaining('Something went wrong'), findsNothing);
    expect(find.text(lastResort), findsNothing);
    expect(appData.calls, 0);

    await tester.tap(find.text('Clear all app data'));
    // When it works Android closes the app, so the spinner never ends here.
    await tester.pump();
    await tester.pump();
    expect(appData.calls, 1);
    expect(find.text(lastResort), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-LOCK-13 clearAll returning false shows the last resort', (
    tester,
  ) async {
    appData.result = false;
    await openEraseScreen(tester);
    await typeEraseAndConfirm(tester);
    await tester.tap(find.text('Clear all app data'));
    await tester.pumpAndSettle();
    expect(appData.calls, 1);
    expect(find.text(lastResort), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-LOCK-13 clearAll throwing shows the last resort', (
    tester,
  ) async {
    appData.error = StateError('refused');
    await openEraseScreen(tester);
    await typeEraseAndConfirm(tester);
    await tester.tap(find.text('Clear all app data'));
    await tester.pumpAndSettle();
    expect(appData.calls, 1);
    expect(find.text(lastResort), findsOneWidget);
    expect(find.text('Clear all app data'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
