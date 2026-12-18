import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/features/timers/ui/running_timers_section.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';
import '../../../helpers/wait_until.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late TestDb t;

  setUp(() async {
    t = await TestDb.create();
  });
  tearDown(() => t.dispose());

  // The real service, database and providers; the home screen is a list of
  // the banners, and each detail route shows the record's own banner.
  Future<ProviderContainer> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await addProfile(t.db, 'p1');
      await t.db.settingsDao.set('active_profile_id', 'p1');
    });
    Widget detail(String label, String id) => Scaffold(
      body: Column(
        children: [
          Text('$label detail $id'),
          RunningTimersSection(onlyRecordId: id),
        ],
      ),
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: RunningTimersSection(popups: true)),
        ),
        GoRoute(
          path: '/records/activities/:id',
          builder: (context, state) =>
              detail('activity', state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/records/symptoms/:id',
          builder: (context, state) =>
              detail('symptom', state.pathParameters['id']!),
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
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  Future<String> start(
    WidgetTester tester,
    ProviderContainer container,
    TimerRecordType type,
    TimerInput input,
  ) async => (await tester.runAsync(
    () => container.read(timerServiceProvider).start(type, input),
  ))!;

  testWidgets('WT-TIMER-08 tapping an activity banner (not a button) opens '
      'the activity\'s detail', (tester) async {
    final container = await pump(tester);
    final id = await start(
      tester,
      container,
      TimerRecordType.activity,
      const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
    );
    await pumpUntil(tester, find.textContaining('Walk · started'));
    await tester.tap(find.textContaining('Walk · started'));
    await tester.pumpAndSettle();
    expect(find.text('activity detail $id'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-08 tapping a symptom banner opens the symptom\'s '
      'detail', (tester) async {
    final container = await pump(tester);
    final id = await start(
      tester,
      container,
      TimerRecordType.symptom,
      const TimerInput(profileId: 'p1', description: 'Headache'),
    );
    await pumpUntil(tester, find.textContaining('Headache · started'));
    await tester.tap(find.textContaining('Headache · started'));
    await tester.pumpAndSettle();
    expect(find.text('symptom detail $id'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-08 on the record\'s own detail screen a tap on the '
      'banner does nothing', (tester) async {
    final container = await pump(tester);
    final id = await start(
      tester,
      container,
      TimerRecordType.activity,
      const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
    );
    await pumpUntil(tester, find.textContaining('Walk · started'));
    await tester.tap(find.textContaining('Walk · started'));
    await tester.pumpAndSettle();
    expect(find.text('activity detail $id'), findsOneWidget);
    await pumpUntil(tester, find.textContaining('Walk · started'));

    await tester.tap(find.textContaining('Walk · started'));
    await tester.pumpAndSettle();
    expect(find.text('activity detail $id'), findsOneWidget);
    expect(find.textContaining('Walk · started'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-08 a tap on [Stop] or [Restart] still only stops or '
      'restarts and does not open the record', (tester) async {
    final container = await pump(tester);
    await start(
      tester,
      container,
      TimerRecordType.activity,
      const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
    );
    await pumpUntil(tester, find.text('Restart Walk'));

    await tester.tap(find.text('Restart Walk'));
    await tester.pumpAndSettle();
    expect(find.text('Restart Walk?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('detail'), findsNothing);

    await tester.tap(find.text('Stop Walk'));
    await pumpUntil(tester, find.text('OK'));
    await tester.tap(find.text('OK'));
    await pumpUntilGone(tester, find.textContaining('Walk · started'));
    expect(find.textContaining('detail'), findsNothing);
    expect(find.textContaining('Walk · started'), findsNothing);
    await _finish(tester);
  });
}
