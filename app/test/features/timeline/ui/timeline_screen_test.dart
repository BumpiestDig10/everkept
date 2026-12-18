import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/providers.dart';
import 'package:health_journal/features/timeline/ui/timeline_screen.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/features/timers/ui/running_timers_section.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';
import '../../../helpers/a11y_checks.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

String _shown(WidgetTester tester) {
  final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data);
  final chips = tester
      .widgetList<FilterChip>(find.byType(FilterChip))
      .map((c) => c.selected);
  return '$texts CHIPS $chips';
}

/// Pumps (with real time in between, so the database can answer) until
/// [done] is true, at most about 8 seconds. The timeline reads the database
/// in several steps, and each step only moves on when the test pumps.
Future<void> _until(WidgetTester tester, bool Function() done) async {
  await tester.pump();
  for (var i = 0; i < 160 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

/// Lets a closing dialog finish its animation.
Future<void> _closeDialog(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Waits until the timeline has loaded (no progress indicator).
Future<void> _loaded(WidgetTester tester) => _until(
  tester,
  () => find.byType(CircularProgressIndicator).evaluate().isEmpty,
);

/// Waits until [finder] finds something.
Future<void> _shows(WidgetTester tester, Finder finder) =>
    _until(tester, () => finder.evaluate().isNotEmpty);

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late TestDb t;
  final zone = ZoneRef.iana('Asia/Kolkata');

  setUp(() async {
    t = await TestDb.create();
  });
  tearDown(() => t.dispose());

  EventTime at(String date, int hour, int minute) =>
      EventTime.approx(localDate: date, minute: hour * 60 + minute, zone: zone);

  // The real database, repositories, providers and timer service. "Now" is
  // 10:00 AM IST on Tuesday 17 Nov 2026.
  Future<ProviderContainer> pump(
    WidgetTester tester, {
    bool withTimers = false,
  }) async {
    tester.view.physicalSize = const Size(360, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await addProfile(t.db, 'p1');
      await t.db.settingsDao.set('active_profile_id', 'p1');
    });
    Widget detail(String label) => Scaffold(body: Text(label));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TimelineScreen(
              runningTimers: withTimers ? const RunningTimersSection() : null,
            ),
          ),
        ),
        GoRoute(
          path: '/records/food/:id',
          builder: (context, state) =>
              detail('food detail ${state.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/records/activities/:id',
          builder: (context, state) =>
              detail('activity detail ${state.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          clockProvider.overrideWithValue(
            FakeClock(DateTime.utc(2026, 11, 17, 4, 30)),
          ),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await _loaded(tester);
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  Future<String> addFood(
    WidgetTester tester,
    ProviderContainer container,
    String text,
    EventTime start,
  ) async => (await tester.runAsync(
    () => container
        .read(foodRepositoryProvider)
        .create('p1', FoodEntryInput(description: text, start: start)),
  ))!;

  testWidgets('WT-TL-01 the controls: start date, length, category chips, '
      'the zone, and the Export PDF button', (tester) async {
    await pump(tester);

    expect(find.text('Start date: 17 Nov 2026'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('1 week'), findsOneWidget);
    expect(find.text('1 month'), findsOneWidget);
    for (final name in [
      'Doctor visits',
      'Medicines',
      'Food & drink',
      'Activities',
      'Symptoms',
    ]) {
      final chip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, name),
      );
      expect(chip.selected, isTrue, reason: name);
    }
    expect(find.text('Times shown in IST'), findsOneWidget);
    // The export screen exists since Phase 7, so the button shows.
    expect(kExportEnabled, isTrue);
    expect(find.text('Export PDF'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TL-02 a week shows 7 day sections, oldest first, with '
      '"Nothing recorded" on the empty ones', (tester) async {
    final container = await pump(tester);
    await addFood(tester, container, 'Tea', at('2026-11-15', 8, 0));

    await tester.tap(find.text('1 week'));
    await _shows(tester, find.text('~8:00 AM IST · Food/drink: Tea'));

    expect(find.text('Start date: 11 Nov 2026'), findsOneWidget);
    for (final heading in [
      'Wed, 11 Nov 2026',
      'Thu, 12 Nov 2026',
      'Fri, 13 Nov 2026',
      'Sat, 14 Nov 2026',
      'Sun, 15 Nov 2026',
      'Mon, 16 Nov 2026',
      'Tue, 17 Nov 2026',
    ]) {
      expect(find.text(heading), findsOneWidget, reason: heading);
    }
    expect(find.text('Nothing recorded'), findsNWidgets(6));
    expect(find.text('~8:00 AM IST · Food/drink: Tea'), findsOneWidget);
    final order = [
      for (final h in ['Sat, 14 Nov 2026', 'Sun, 15 Nov 2026'])
        tester.getTopLeft(find.text(h)).dy,
    ];
    expect(order[0], lessThan(order[1]));
    await _finish(tester);
  });

  testWidgets('WT-TL-03 tapping a line opens that record\'s detail', (
    tester,
  ) async {
    final container = await pump(tester);
    final id = await addFood(tester, container, 'Tea', at('2026-11-17', 8, 0));
    await _shows(tester, find.text('~8:00 AM IST · Food/drink: Tea'));

    await tester.tap(find.text('~8:00 AM IST · Food/drink: Tea'));
    await tester.pumpAndSettle();

    expect(find.text('food detail $id'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TL-04 the category chips filter the lines, and the timeline '
      'follows new records without a restart', (tester) async {
    final container = await pump(tester);
    await addFood(tester, container, 'Tea', at('2026-11-17', 8, 0));
    await _shows(tester, find.text('~8:00 AM IST · Food/drink: Tea'));
    expect(find.text('~8:00 AM IST · Food/drink: Tea'), findsOneWidget);

    await tester.tap(find.text('Food & drink'));
    await _loaded(tester);
    expect(
      find.text('~8:00 AM IST · Food/drink: Tea'),
      findsNothing,
      reason: _shown(tester),
    );
    expect(find.text('Nothing recorded'), findsOneWidget);

    await tester.tap(find.text('Food & drink'));
    await _loaded(tester);
    await addFood(tester, container, 'Lunch', at('2026-11-17', 9, 0));
    await _shows(tester, find.text('~9:00 AM IST · Food/drink: Lunch'));
    expect(find.text('~8:00 AM IST · Food/drink: Tea'), findsOneWidget);
    expect(find.text('~9:00 AM IST · Food/drink: Lunch'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TL-04 the running-timer banners are at the top and a tap '
      'on one opens its record (Q-49, Q-52)', (tester) async {
    final container = await pump(tester, withTimers: true);
    final id = (await tester.runAsync(
      () => container
          .read(timerServiceProvider)
          .start(
            TimerRecordType.activity,
            const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
          ),
    ))!;
    await _shows(tester, find.textContaining('Walk · started'));

    final banner = find.textContaining('Walk · started');
    expect(banner, findsOneWidget);
    expect(
      tester.getTopLeft(banner).dy,
      lessThan(tester.getTopLeft(find.textContaining('Start date')).dy),
    );

    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.text('activity detail $id'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TL-06 the date rule: the default window ends today, no '
      'later start can be picked, a too-late start moves back', (tester) async {
    await pump(tester);

    // 1 day: the latest start is today.
    expect(find.text('Start date: 17 Nov 2026'), findsOneWidget);
    await tester.tap(find.textContaining('Start date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await _closeDialog(tester);
    await _loaded(tester);
    expect(find.text('Start date: 17 Nov 2026'), findsOneWidget);

    // Pick yesterday, then a week: today - 6.
    await tester.tap(find.textContaining('Start date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await _closeDialog(tester);
    await _loaded(tester);
    expect(find.text('Start date: 16 Nov 2026'), findsOneWidget);
    await tester.tap(find.text('1 week'));
    await _loaded(tester);
    expect(
      find.text('Start date: 11 Nov 2026'),
      findsOneWidget,
      reason: _shown(tester),
    );

    // A month: today - 29.
    await tester.tap(find.text('1 month'));
    await _loaded(tester);
    expect(find.text('Start date: 19 Oct 2026'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-A11Y-TL at 200 % text: the timeline has no overflow, tap '
      'targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    final container = await pump(tester, withTimers: true);
    await addFood(tester, container, 'Dal and rice', at('2026-11-17', 8, 30));
    await tester.runAsync(
      () => container
          .read(timerServiceProvider)
          .start(
            TimerRecordType.activity,
            const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
          ),
    );
    await _shows(tester, find.textContaining('Walk · started'));
    await _shows(tester, find.textContaining('Dal and rice'));
    await expectAccessible(tester);
    await _finish(tester);
  });
}
