import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/recycle_bin/domain/bin_entry.dart';
import 'package:health_journal/features/recycle_bin/providers.dart';
import 'package:health_journal/features/recycle_bin/ui/bin_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_bin_repository.dart';
import '../../helpers/fake_profiles_repository.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 15 Nov 2026, 10:00 in Asia/Kolkata.
final int _deleted = DateTime.utc(2026, 11, 15, 4, 30).millisecondsSinceEpoch;

BinEntry _entry(
  BinKind kind,
  String id, {
  String profileId = 'p1',
  String profileName = 'Test A',
  String? summary,
  bool profileDeleted = false,
  int daysLeft = 5,
}) => BinEntry(
  kind: kind,
  id: id,
  profileId: profileId,
  profileName: profileName,
  summary: summary,
  deletedUtcMs: _deleted,
  daysLeft: daysLeft,
  profileDeleted: profileDeleted,
);

Future<GoRouter> _pump(
  WidgetTester tester,
  FakeBinRepository bin, {
  FakeProfilesRepository? profiles,
}) async {
  final router = GoRouter(
    initialLocation: '/more/bin',
    routes: [
      GoRoute(path: '/home', builder: (c, s) => const Text('HOME PAGE')),
      GoRoute(path: '/more/bin', builder: (c, s) => const BinScreen()),
      GoRoute(
        path: '/records/activities/:id',
        builder: (c, s) => Text('DETAIL ${s.pathParameters['id']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        binRepositoryProvider.overrideWithValue(bin),
        profilesRepositoryProvider.overrideWithValue(
          profiles ??
              FakeProfilesRepository([const Profile(id: 'p1', name: 'Test A')]),
        ),
        displayZoneProvider.overrideWith(_FixedZone.new),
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

/// The new-name dialog focuses its field, whose blinking cursor keeps
/// `pumpAndSettle` from finishing: pump by hand until the dialog is open.
Future<void> _openDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('WT-BIN-01 the bin lists items grouped by profile', (
    tester,
  ) async {
    final bin = FakeBinRepository(
      entries: [
        _entry(BinKind.foodEntry, 'f1', summary: '2 rotis, dal'),
        _entry(BinKind.symptom, 's1'),
        _entry(
          BinKind.doctorVisit,
          'v1',
          profileId: 'p2',
          profileName: 'Test B',
          summary: 'City Hospital',
          profileDeleted: true,
          daysLeft: 1,
        ),
        _entry(
          BinKind.profile,
          'p2',
          profileId: 'p2',
          profileName: 'Test B',
          summary: 'Test B',
          profileDeleted: true,
          daysLeft: 1,
        ),
      ],
    );
    await _pump(tester, bin);
    expect(find.text('Recently deleted'), findsOneWidget);
    // One heading per profile.
    expect(find.text('Test A'), findsOneWidget);
    expect(find.text('Test B'), findsNWidgets(2)); // heading + profile summary
    expect(find.text('2 rotis, dal'), findsOneWidget);
    expect(find.text('City Hospital'), findsOneWidget);
    expect(find.text('Symptom (not specified)'), findsOneWidget);
    expect(
      find.text('Deleted 15 Nov 2026 · Erased in 5 days'),
      findsNWidgets(2),
    );
    expect(
      find.text('Deleted 15 Nov 2026 · Erased in 1 day'),
      findsNWidgets(2),
    );
    // A record whose profile is in the bin cannot be restored alone.
    expect(find.text('Restore the profile first.'), findsOneWidget);
    expect(find.text('Restore'), findsNWidgets(3));
    expect(find.text('Erase now'), findsNWidgets(4));
  });

  testWidgets('WT-BIN-01 an empty bin says so', (tester) async {
    await _pump(tester, FakeBinRepository());
    expect(
      find.text('Nothing here. Deleted items stay here for 7 days.'),
      findsOneWidget,
    );
    final empty = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Empty bin'),
    );
    expect(empty.onPressed, isNull);
  });

  testWidgets('WT-BIN-02 restore takes the item out of the bin', (
    tester,
  ) async {
    final bin = FakeBinRepository(
      entries: [_entry(BinKind.foodEntry, 'f1', summary: 'Tea')],
    );
    await _pump(tester, bin);
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(bin.entries, isEmpty);
    expect(find.text('Restored.'), findsOneWidget);
    expect(find.text('Tea'), findsNothing);
  });

  testWidgets('UT-BIN-06 a profile whose name is used asks for a new name', (
    tester,
  ) async {
    final profiles = FakeProfilesRepository([
      const Profile(id: 'p1', name: 'Test A'),
    ]);
    final bin = FakeBinRepository(
      entries: [
        _entry(
          BinKind.profile,
          'p2',
          profileId: 'p2',
          profileName: 'Test B',
          summary: 'Test B',
          profileDeleted: true,
        ),
      ],
      profiles: profiles,
      clashingNames: {'Test B'},
    );
    await _pump(tester, bin, profiles: profiles);
    await tester.tap(find.text('Restore'));
    await _openDialog(tester);
    expect(find.text('Name already in use'), findsOneWidget);
    expect(find.textContaining('"Test B"'), findsOneWidget);

    // An invalid name is refused in the dialog.
    await tester.enterText(find.byType(TextField), 'Test2');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Restore'),
      ),
    );
    await tester.pump();
    expect(
      find.text('Use letters only, with one space between words.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Test Renamed');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Restore'),
      ),
    );
    await tester.pumpAndSettle();

    expect(bin.restoreNames, [null, 'Test Renamed']);
    expect(profiles.profiles.map((p) => p.name), ['Test A', 'Test Renamed']);
    expect(bin.entries, isEmpty);
  });

  testWidgets('UT-BIN-06 cancelling the new-name dialog restores nothing', (
    tester,
  ) async {
    final bin = FakeBinRepository(
      entries: [
        _entry(
          BinKind.profile,
          'p2',
          profileId: 'p2',
          profileName: 'Test B',
          profileDeleted: true,
        ),
      ],
      clashingNames: {'Test B'},
    );
    await _pump(tester, bin);
    await tester.tap(find.text('Restore'));
    await _openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bin.entries.length, 1);
    expect(bin.restoreNames, [null]);
  });

  testWidgets('WT-BIN-03 erase now asks first', (tester) async {
    final bin = FakeBinRepository(
      entries: [_entry(BinKind.foodEntry, 'f1', summary: 'Tea')],
    );
    await _pump(tester, bin);
    await tester.tap(find.text('Erase now'));
    await tester.pumpAndSettle();
    expect(
      find.text('Erase this for good? It cannot be restored.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bin.entries.length, 1);

    await tester.tap(find.text('Erase now'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Erase'));
    await tester.pumpAndSettle();
    expect(bin.entries, isEmpty);
    expect(
      find.text('Nothing here. Deleted items stay here for 7 days.'),
      findsOneWidget,
    );
  });

  testWidgets('WT-BIN-03 empty bin asks for confirmation', (tester) async {
    final bin = FakeBinRepository(
      entries: [
        _entry(BinKind.foodEntry, 'f1', summary: 'Tea'),
        _entry(BinKind.symptom, 's1', summary: 'Headache'),
      ],
    );
    await _pump(tester, bin);
    await tester.tap(find.widgetWithText(TextButton, 'Empty bin'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Erase everything in Recently deleted for good? This cannot be undone.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bin.entries.length, 2);

    await tester.tap(find.widgetWithText(TextButton, 'Empty bin'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Empty bin'),
      ),
    );
    await tester.pumpAndSettle();
    expect(bin.entries, isEmpty);
  });

  group('WT-BIN-05 a refused activity restore (Q-50)', () {
    BinEntry run() => _entry(BinKind.activity, 'a1', summary: 'Run');

    testWidgets('a running Run while another Run runs says so; [Open it] '
        'opens the running one and the item stays', (tester) async {
      final bin = FakeBinRepository(entries: [run()])
        ..restoreError = const ActivityAlreadyRunning(
          'r1',
          ActivityType.run,
          null,
        );
      await _pump(tester, bin);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(find.text('A Run timer is already running.'), findsOneWidget);
      expect(find.text('Open it'), findsOneWidget);
      await tester.tap(find.text('Open it'));
      await tester.pumpAndSettle();
      expect(find.text('DETAIL r1'), findsOneWidget);
      expect(bin.entries, hasLength(1));
    });

    testWidgets('[OK] closes the message and the item stays in the list', (
      tester,
    ) async {
      final bin = FakeBinRepository(entries: [run()])
        ..restoreError = const ActivityAlreadyRunning(
          'r1',
          ActivityType.run,
          null,
        );
      await _pump(tester, bin);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('A Run timer is already running.'), findsNothing);
      expect(find.text('Restore'), findsOneWidget);
      expect(find.text('Recently deleted'), findsOneWidget);
      expect(bin.entries, hasLength(1));
    });

    testWidgets('an exact duplicate says so with only [OK]', (tester) async {
      final bin = FakeBinRepository(entries: [run()])
        ..restoreError = const DuplicateActivity(ActivityType.run, null);
      await _pump(tester, bin);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(
        find.text('A Run with the same start and end is already saved.'),
        findsOneWidget,
      );
      expect(find.text('Open it'), findsNothing);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(bin.entries, hasLength(1));
    });

    testWidgets('an Other activity is named by its custom name', (
      tester,
    ) async {
      final bin = FakeBinRepository(entries: [run()])
        ..restoreError = const ActivityAlreadyRunning(
          'r1',
          ActivityType.other,
          'Cycling',
        );
      await _pump(tester, bin);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(find.text('A Cycling timer is already running.'), findsOneWidget);
    });
  });

  testWidgets('WT-A11Y-BIN at 200 % text: no overflow, tap targets, labels, '
      'contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      FakeBinRepository(
        entries: [
          _entry(BinKind.foodEntry, 'f1', summary: '2 rotis, dal'),
          _entry(BinKind.symptom, 's1'),
        ],
      ),
    );
    await expectAccessible(tester);
  });
}
