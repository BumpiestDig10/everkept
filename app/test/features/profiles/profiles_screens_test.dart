import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/profiles/ui/profile_edit_screen.dart';
import 'package:health_journal/features/profiles/ui/profile_switcher_chip.dart';
import 'package:health_journal/features/profiles/ui/profiles_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_profiles_repository.dart';

const _a = Profile(id: 'pa', name: 'Test A');
const _b = Profile(id: 'pb', name: 'Test B');

/// A small router with the three profile routes and a start page that shows
/// the switcher chip.
GoRouter _router() => GoRouter(
  initialLocation: '/start',
  routes: [
    GoRoute(
      path: '/start',
      builder: (context, state) => Scaffold(
        appBar: AppBar(actions: const [ProfileSwitcherChip()]),
        body: const Text('start page'),
      ),
    ),
    GoRoute(
      path: '/more/profiles',
      builder: (context, state) => const ProfilesScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const ProfileEditScreen(),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              ProfileEditScreen(profileId: state.pathParameters['id']),
        ),
      ],
    ),
  ],
);

Future<GoRouter> _pump(
  WidgetTester tester,
  FakeProfilesRepository repository, {
  String location = '/start',
}) async {
  final router = _router()..go(location);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profilesRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 11, 17, 10))),
      ],
      child: MaterialApp.router(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Finder _field(String label) =>
    find.widgetWithText(TextField, label, skipOffstage: false);

void main() {
  testWidgets('WT-PROF-01 create a profile from the list', (tester) async {
    final repo = FakeProfilesRepository();
    await _pump(tester, repo, location: '/more/profiles');
    expect(find.text('No profiles yet.'), findsOneWidget);

    await tester.tap(find.text('Add profile'));
    await tester.pumpAndSettle();

    // An empty name is the required-field error and nothing is saved.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(repo.profiles, isEmpty);

    await tester.enterText(_field('Name'), 'Test1');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Use letters only, with one space between words.'),
      findsOneWidget,
    );

    await tester.enterText(_field('Name'), '  Test Person  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.profiles.single.name, 'Test Person');
    expect(find.text('Test Person'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('WT-PROF-01 a name used already is refused', (tester) async {
    final repo = FakeProfilesRepository([_a]);
    await _pump(tester, repo, location: '/more/profiles/new');
    await tester.enterText(_field('Name'), 'test a ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('A profile with this name already exists.'),
      findsOneWidget,
    );
    expect(repo.profiles.length, 1);
  });

  testWidgets('WT-PROF-01 leaving a changed form asks to discard', (
    tester,
  ) async {
    final repo = FakeProfilesRepository();
    await _pump(tester, repo, location: '/more/profiles');
    await tester.tap(find.text('Add profile'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Name'), 'Test');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilesScreen), findsOneWidget);
    expect(repo.profiles, isEmpty);
  });

  testWidgets('WT-PROF-02 edit name, date of birth and notes', (tester) async {
    final repo = FakeProfilesRepository([_a]);
    await _pump(tester, repo, location: '/more/profiles');
    await tester.tap(find.text('Test A'));
    await tester.pumpAndSettle();
    expect(find.text('Edit profile'), findsOneWidget);

    await tester.enterText(_field('Name'), 'Test Renamed');
    await tester.enterText(
      _field('Notes for doctor (optional)'),
      'No allergies',
    );
    await tester.tap(find.text('Date of birth (optional)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('17 Nov 2026'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = repo.profiles.single;
    expect(saved.name, 'Test Renamed');
    expect(saved.dateOfBirth, '2026-11-17');
    expect(saved.doctorNotes, 'No allergies');
    expect(find.text('Test Renamed'), findsOneWidget);
  });

  testWidgets('WT-PROF-03 switching changes the active profile', (
    tester,
  ) async {
    final repo = FakeProfilesRepository([_a, _b]);
    await _pump(tester, repo);
    expect(find.widgetWithText(ActionChip, 'Test A'), findsOneWidget);

    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    expect(find.text('Manage profiles'), findsOneWidget);
    await tester.tap(find.text('Test B'));
    await tester.pumpAndSettle();

    expect(repo.activeId, 'pb');
    expect(find.widgetWithText(ActionChip, 'Test B'), findsOneWidget);
  });

  testWidgets('WT-PROF-03 "Manage profiles" opens the list', (tester) async {
    final repo = FakeProfilesRepository([_a, _b]);
    await _pump(tester, repo);
    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage profiles'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilesScreen), findsOneWidget);
  });

  Future<void> deleteFromEdit(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete profile'));
    await tester.tap(find.text('Delete profile'));
    await tester.pumpAndSettle();
    expect(
      find.text('Move to Recently deleted? You can restore it for 7 days.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
  }

  testWidgets('WT-PROF-04 deleting the active profile switches to another', (
    tester,
  ) async {
    final repo = FakeProfilesRepository([_a, _b]);
    await _pump(tester, repo, location: '/more/profiles');
    await deleteFromEdit(tester, 'Test A');
    expect(repo.profiles.map((p) => p.id), ['pb']);
    expect(repo.activeId, 'pb');
    expect(find.byType(ProfilesScreen), findsOneWidget);
    expect(find.text('Test A'), findsNothing);
  });

  testWidgets('REG-MT-PROF-04-1 after Delete the Profiles screen has its '
      'back button', (tester) async {
    final repo = FakeProfilesRepository([_a, _b]);
    final router = await _pump(tester, repo);
    // Reach Profiles the way the app does: from another screen, by push.
    unawaited(router.push('/more/profiles'));
    await tester.pumpAndSettle();
    await deleteFromEdit(tester, 'Test A');
    expect(find.byType(ProfilesScreen), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('start page'), findsOneWidget);
  });

  testWidgets('WT-PROF-04 cancelling the confirmation keeps the profile', (
    tester,
  ) async {
    final repo = FakeProfilesRepository([_a]);
    await _pump(tester, repo, location: '/more/profiles');
    await tester.tap(find.text('Test A'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete profile'));
    await tester.tap(find.text('Delete profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.profiles.length, 1);
  });

  testWidgets('WT-PROF-04 deleting the last profile leaves none active', (
    tester,
  ) async {
    final repo = FakeProfilesRepository([_a]);
    await _pump(tester, repo, location: '/more/profiles');
    await deleteFromEdit(tester, 'Test A');
    expect(repo.profiles, isEmpty);
    expect(repo.activeId, isNull);
    expect(find.text('No profiles yet.'), findsOneWidget);
  });

  testWidgets('WT-A11Y-PROF at 200 % text: list and form have no overflow, '
      'tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final repo = FakeProfilesRepository([
      const Profile(id: 'p1', name: 'Test A'),
      const Profile(id: 'p2', name: 'Test B'),
    ]);
    await _pump(tester, repo, location: '/more/profiles');
    await expectAccessible(tester);
    await tester.tap(find.text('Add profile'));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
  });
}
