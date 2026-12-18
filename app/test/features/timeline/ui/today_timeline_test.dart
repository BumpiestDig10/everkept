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
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/providers.dart';
import 'package:health_journal/features/home/ui/today_tab.dart';
import 'package:health_journal/features/timeline/ui/today_timeline.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

/// Pumps with real time in between, so the database can answer, until
/// [done] is true (at most about 8 seconds).
Future<void> _until(WidgetTester tester, bool Function() done) async {
  await tester.pump();
  for (var i = 0; i < 160 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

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

  // "Now" is 10:00 AM IST on Tuesday 17 Nov 2026.
  Future<ProviderContainer> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await addProfile(t.db, 'p1');
      await t.db.settingsDao.set('active_profile_id', 'p1');
    });
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: TodayTab(todayEntries: TodayTimeline())),
        ),
        GoRoute(
          path: '/records/food/:id',
          builder: (context, state) =>
              Scaffold(body: Text('food detail ${state.pathParameters['id']}')),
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
    await _shows(tester, find.text("Today's entries"));
    return ProviderScope.containerOf(tester.element(find.byType(TodayTab)));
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

  testWidgets('WT-TL-05 the Today tab lists only today\'s entries, "Nothing '
      'recorded" when there are none', (tester) async {
    final container = await pump(tester);
    await _shows(tester, find.text('Nothing recorded'));
    expect(find.text("Today's entries"), findsOneWidget);

    await addFood(tester, container, 'Tea', at('2026-11-17', 8, 0));
    await addFood(tester, container, 'Old', at('2026-11-16', 8, 0));
    await _shows(tester, find.text('~8:00 AM IST · Food/drink: Tea'));

    expect(find.text('Nothing recorded'), findsNothing);
    expect(find.textContaining('Old'), findsNothing);
    // Below the quick-add buttons.
    expect(
      tester.getTopLeft(find.text("Today's entries")).dy,
      greaterThan(tester.getTopLeft(find.text('Quick add')).dy),
    );
    await _finish(tester);
  });

  testWidgets('WT-TL-05 a tap on a line opens the record', (tester) async {
    final container = await pump(tester);
    final id = await addFood(tester, container, 'Tea', at('2026-11-17', 8, 0));
    await _shows(tester, find.text('~8:00 AM IST · Food/drink: Tea'));

    await tester.tap(find.text('~8:00 AM IST · Food/drink: Tea'));
    await tester.pumpAndSettle();

    expect(find.text('food detail $id'), findsOneWidget);
    await _finish(tester);
  });
}
