import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/biometric_support.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/lock/ui/lock_setup_screen.dart';
import 'package:health_journal/features/onboarding/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/recycle_bin/domain/bin_entry.dart';
import 'package:health_journal/features/recycle_bin/providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_bin_repository.dart';
import '../../helpers/fake_platform.dart';
import '../../helpers/fake_profiles_repository.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _NoVault extends Fake implements MasterKeyVault {}

class _Biometrics implements BiometricSupport {
  @override
  Future<FingerprintAvailability> availability() async =>
      FingerprintAvailability.none;
}

void main() {
  late Directory dir;
  late FakePrefs prefs;
  late FakeOnboardingRepository onboarding;
  late FakeProfilesRepository profiles;
  late FakeBinRepository bin;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('hj_onboarding_test');
    prefs = FakePrefs();
    bin = FakeBinRepository();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  List<Override> overrides(BootResult boot) => [
    bootResultProvider.overrideWithValue(boot),
    masterKeyVaultProvider.overrideWithValue(_NoVault()),
    lockoutPolicyProvider.overrideWithValue(
      LockoutPolicy(
        store: MemoryStore(),
        clock: FakeClock(DateTime.utc(2026, 11, 17, 10)),
      ),
    ),
    tempFilesProvider.overrideWithValue(TempFiles(dir)),
    biometricSupportProvider.overrideWithValue(_Biometrics()),
    smallPrefsProvider.overrideWithValue(prefs),
    secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
    onboardingRepositoryProvider.overrideWithValue(onboarding),
    profilesRepositoryProvider.overrideWithValue(profiles),
    binRepositoryProvider.overrideWithValue(bin),
    zoneChangeProvider.overrideWith(FakeZoneChange.new),
    clockProvider.overrideWithValue(FakeClock(DateTime(2026, 11, 17, 10))),
  ];

  /// Starts the app as `main.dart` does: at `/home`, with the stored state of
  /// [onboarding] and [profiles].
  Future<ProviderContainer> start(WidgetTester tester) async {
    final boot = BootReady(_FakeDb());
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(boot),
        child: App(boot: boot),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    await tester.pumpAndSettle();
    return container;
  }

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Future<void> goTo(WidgetTester tester, String location) async {
    routerOf(tester).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> typeName(WidgetTester tester, String name) async {
    await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
    await tester.pump();
  }

  Future<void> continueButton(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'WT-ONB-01 first run shows the disclaimer, it cannot be skipped',
    (tester) async {
      onboarding = FakeOnboardingRepository();
      profiles = FakeProfilesRepository();
      await start(tester);
      expect(find.text('Welcome to Everkept'), findsOneWidget);
      expect(
        find.text(
          'Everkept is a personal diary. It does not give medical advice. '
          'Everything you enter stays on this phone.',
        ),
        findsOneWidget,
      );
      expect(find.text('I understand'), findsOneWidget);
      expect(find.text('Skip for now'), findsNothing);

      // Any other route bounces back to the disclaimer.
      for (final path in ['/home', '/settings', '/more/profiles']) {
        await goTo(tester, path);
        expect(find.text('I understand'), findsOneWidget, reason: path);
      }
    },
  );

  testWidgets('WT-ONB-02 a profile is required before home', (tester) async {
    onboarding = FakeOnboardingRepository();
    profiles = FakeProfilesRepository();
    await start(tester);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);

    await goTo(tester, '/home');
    expect(find.text('Your profile'), findsOneWidget);

    await continueButton(tester);
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(profiles.profiles, isEmpty);

    await typeName(tester, 'Test Person');
    await continueButton(tester);
    expect(profiles.profiles.single.name, 'Test Person');
    expect(profiles.activeId, profiles.profiles.single.id);
    expect(find.text('Protect your journal'), findsOneWidget);
    expect(onboarding.done, isFalse);
  });

  testWidgets('WT-ONB-03 "Skip for now" goes home with the lock off', (
    tester,
  ) async {
    onboarding = FakeOnboardingRepository();
    profiles = FakeProfilesRepository();
    final container = await start(tester);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    await typeName(tester, 'Test Person');
    await continueButton(tester);

    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    expect(find.text('Protect your journal'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget); // the home screen
    expect(onboarding.done, isTrue);
    expect(container.read(appLockProvider).lockOn, isFalse);
    // Nothing about onboarding is written to shared_preferences (Q-9).
    expect(prefs.values, isEmpty);

    // Once done, onboarding routes lead home.
    await goTo(tester, '/onboarding/disclaimer');
    expect(find.text('I understand'), findsNothing);
  });

  group('WT-ONB-04 resume rules', () {
    testWidgets('restart after the disclaimer, before the profile: the '
        'disclaimer again', (tester) async {
      onboarding = FakeOnboardingRepository();
      profiles = FakeProfilesRepository();
      await start(tester);
      await tester.tap(find.text('I understand'));
      await tester.pumpAndSettle();
      expect(find.text('Your profile'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await start(tester); // a new process: nothing is remembered in memory
      expect(find.text('Welcome to Everkept'), findsOneWidget);
      expect(prefs.values, isEmpty);
    });

    testWidgets('restart after the profile: the lock offer, not the '
        'disclaimer', (tester) async {
      onboarding = FakeOnboardingRepository();
      profiles = FakeProfilesRepository([
        const Profile(id: 'p0', name: 'Test Person'),
      ]);
      await start(tester);
      expect(find.text('Protect your journal'), findsOneWidget);
      expect(find.text('I understand'), findsNothing);
      expect(onboarding.done, isFalse);
    });

    testWidgets('the lock is already on at the lock offer: home and '
        'onboarding_done = 1', (tester) async {
      onboarding = FakeOnboardingRepository();
      profiles = FakeProfilesRepository([
        const Profile(id: 'p0', name: 'Test Person'),
      ]);
      final boot = BootReady(_FakeDb());
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(boot),
          child: App(boot: boot),
        ),
      );
      ProviderScope.containerOf(tester.element(find.byType(App)))
          .read(appLockProvider.notifier)
          .setLockSettings(lockOn: true, biometricAvailable: false);
      await tester.pumpAndSettle();
      expect(find.text('Protect your journal'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(onboarding.done, isTrue);
    });

    testWidgets('"Set up PIN" opens the setup; with the lock on afterwards '
        'onboarding finishes', (tester) async {
      onboarding = FakeOnboardingRepository();
      profiles = FakeProfilesRepository([
        const Profile(id: 'p0', name: 'Test Person'),
      ]);
      final container = await start(tester);
      await tester.tap(find.text('Set up PIN'));
      await tester.pumpAndSettle();
      expect(find.byType(LockSetupScreen), findsOneWidget);
      expect(onboarding.done, isFalse);

      container
          .read(appLockProvider.notifier)
          .setLockSettings(lockOn: true, biometricAvailable: false);
      routerOf(tester).pop();
      await tester.pumpAndSettle();
      expect(onboarding.done, isTrue);
      expect(find.text('Protect your journal'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('leaving the setup without a lock keeps the offer open', (
      tester,
    ) async {
      onboarding = FakeOnboardingRepository();
      profiles = FakeProfilesRepository([
        const Profile(id: 'p0', name: 'Test Person'),
      ]);
      await start(tester);
      await tester.tap(find.text('Set up PIN'));
      await tester.pumpAndSettle();
      routerOf(tester).pop();
      await tester.pumpAndSettle();
      expect(find.text('Protect your journal'), findsOneWidget);
      expect(onboarding.done, isFalse);
    });
  });

  testWidgets('WT-ONB-05 no profile left: create-profile screen, then home', (
    tester,
  ) async {
    onboarding = FakeOnboardingRepository(done: true);
    profiles = FakeProfilesRepository();
    await start(tester);
    expect(find.text('Create a profile to continue.'), findsOneWidget);
    expect(find.text('I understand'), findsNothing);

    // Every route except the lock screen goes there.
    for (final path in ['/home', '/settings', '/more/profiles']) {
      await goTo(tester, path);
      expect(
        find.text('Create a profile to continue.'),
        findsOneWidget,
        reason: path,
      );
    }

    await typeName(tester, 'Test Person');
    await continueButton(tester);
    expect(profiles.activeId, profiles.profiles.single.id);
    expect(find.text('Create a profile to continue.'), findsNothing);
    expect(find.text('Protect your journal'), findsNothing);
    expect(find.text('Welcome to Everkept'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(onboarding.marks, 0);
  });

  group(
    'WT-BIN-04 restore a deleted profile from the create-profile screen',
    () {
      const deleted = BinEntry(
        kind: BinKind.profile,
        id: 'old',
        profileId: 'old',
        profileName: 'Test Person',
        summary: 'Test Person',
        deletedUtcMs: 1763190000000,
        daysLeft: 5,
        profileDeleted: true,
      );

      testWidgets('the button opens the bin and restoring goes home', (
        tester,
      ) async {
        onboarding = FakeOnboardingRepository(done: true);
        profiles = FakeProfilesRepository();
        bin = FakeBinRepository(entries: [deleted], profiles: profiles);
        await start(tester);
        expect(find.text('Create a profile to continue.'), findsOneWidget);

        await tester.ensureVisible(find.text('Restore a deleted profile'));
        await tester.tap(find.text('Restore a deleted profile'));
        await tester.pumpAndSettle();
        // The guard lets the bin through while no profile exists.
        expect(find.text('Recently deleted'), findsOneWidget);
        expect(find.text('Create a profile to continue.'), findsNothing);

        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(profiles.activeId, 'old');
        expect(find.text('Recently deleted'), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget); // home
        expect(onboarding.marks, 0);
      });

      testWidgets('no button without a deleted profile in the bin', (
        tester,
      ) async {
        onboarding = FakeOnboardingRepository(done: true);
        profiles = FakeProfilesRepository();
        bin = FakeBinRepository(
          entries: [
            const BinEntry(
              kind: BinKind.foodEntry,
              id: 'f1',
              profileId: 'old',
              profileName: 'Test Person',
              summary: 'Tea',
              deletedUtcMs: 1763190000000,
              daysLeft: 5,
              profileDeleted: true,
            ),
          ],
        );
        await start(tester);
        expect(find.text('Create a profile to continue.'), findsOneWidget);
        expect(find.text('Restore a deleted profile'), findsNothing);
      });

      testWidgets('no button on the first-run profile screen', (tester) async {
        onboarding = FakeOnboardingRepository();
        profiles = FakeProfilesRepository();
        bin = FakeBinRepository(entries: [deleted], profiles: profiles);
        await start(tester);
        await tester.tap(find.text('I understand'));
        await tester.pumpAndSettle();
        expect(find.text('Your profile'), findsOneWidget);
        expect(find.text('Restore a deleted profile'), findsNothing);
      });
    },
  );

  testWidgets('WT-A11Y-ONB at 200 % text: the disclaimer has no overflow, tap '
      'targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    onboarding = FakeOnboardingRepository();
    profiles = FakeProfilesRepository();
    await start(tester);
    await expectAccessible(tester);
  });
}
