import 'dart:io';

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
import 'package:health_journal/features/profiles/ui/profiles_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

import 'package:health_journal/features/timeline/domain/timeline_item.dart';
import 'package:health_journal/features/timeline/providers.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _NoVault extends Fake implements MasterKeyVault {}

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('hj_shell_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  List<Override> overrides(BootResult boot) => [
    // The shell tests run on a fake database: the Timeline tab gets an empty
    // timeline instead of reading it (the real screen is in `timeline/`).
    timelineProvider.overrideWith(
      (ref, params) => Timeline(
        startDate: params.startDate,
        lengthDays: params.lengthDays,
        zoneId: 'Asia/Kolkata',
        days: const [],
      ),
    ),
    bootResultProvider.overrideWithValue(boot),
    ...onboardedOverrides(),
    masterKeyVaultProvider.overrideWithValue(_NoVault()),
    lockoutPolicyProvider.overrideWithValue(
      LockoutPolicy(
        store: MemoryStore(),
        clock: FakeClock(DateTime.utc(2026, 11, 17, 10)),
      ),
    ),
    tempFilesProvider.overrideWithValue(TempFiles(dir)),
    smallPrefsProvider.overrideWithValue(FakePrefs()),
    secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
  ];

  Future<ProviderContainer> start(WidgetTester tester) async {
    final boot = BootReady(_FakeDb());
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(boot),
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(App)));
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  NavigationBar bar(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar));

  testWidgets('WT-NAV-01 the four tabs navigate', (tester) async {
    await start(tester);
    // Today is the start tab, with the quick-add buttons.
    expect(bar(tester).selectedIndex, 0);
    expect(find.text('Quick add'), findsOneWidget);
    expect(find.text('Start activity now'), findsOneWidget);

    await openTab(tester, 'Records');
    expect(bar(tester).selectedIndex, 1);
    for (final tile in [
      'Doctor visits',
      'Medicines',
      'Food & drink',
      'Activities',
      'Symptoms',
    ]) {
      expect(find.text(tile), findsOneWidget, reason: tile);
    }
    expect(find.text('0'), findsNWidgets(5)); // counts, until Phase 5

    await openTab(tester, 'Timeline');
    expect(bar(tester).selectedIndex, 2);
    // The real screen (its own tests: `test/features/timeline/ui/`), no longer
    // the placeholder.
    expect(find.text('This part is coming soon.'), findsNothing);

    await openTab(tester, 'More');
    expect(bar(tester).selectedIndex, 3);
    for (final entry in [
      'Export PDF',
      'Backup',
      'Reminders',
      'Profiles',
      'Recently deleted',
      'Settings',
      'About',
    ]) {
      expect(find.text(entry), findsOneWidget, reason: entry);
    }

    await openTab(tester, 'Today');
    expect(bar(tester).selectedIndex, 0);
  });

  testWidgets('WT-NAV-01 every tab shows the profile chip on the left', (
    tester,
  ) async {
    await start(tester);
    for (final tab in ['Today', 'Records', 'Timeline', 'More']) {
      await openTab(tester, tab);
      expect(find.widgetWithText(ActionChip, 'Test Person'), findsOneWidget);
    }
  });

  testWidgets('WT-NAV-01 the lock-now icon shows only when the lock is on', (
    tester,
  ) async {
    final container = await start(tester);
    for (final tab in ['Today', 'Records', 'Timeline', 'More']) {
      await openTab(tester, tab);
      expect(find.byTooltip('Lock now'), findsNothing, reason: tab);
    }
    container
        .read(appLockProvider.notifier)
        .setLockSettings(lockOn: true, biometricAvailable: false);
    await tester.pumpAndSettle();
    for (final tab in ['Today', 'Records', 'Timeline', 'More']) {
      await openTab(tester, tab);
      expect(find.byTooltip('Lock now'), findsOneWidget, reason: tab);
    }
  });

  testWidgets('WT-NAV-01 More entries open their screens', (tester) async {
    await start(tester);
    await openTab(tester, 'More');
    await tester.tap(find.text('Profiles'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilesScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Block screenshots'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Features of later phases show the shared "coming soon" screen; the bin
    // and Reminders are real.
    await tester.tap(find.text('Recently deleted'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nothing here. Deleted items stay here for 7 days.'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('No reminders yet. Tap + to add one.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openTab(tester, 'Today');
    await tester.tap(find.text('Symptom'));
    await tester.pumpAndSettle();
    expect(find.text('New symptom'), findsOneWidget);
  });
}
