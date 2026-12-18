import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/home/ui/today_tab.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/features/timers/ui/running_timers_section.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_activities_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../../helpers/fake_timer_service.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);

void main() {
  late FakeActivitiesRepository repo;
  late FakeTimerService service;

  Future<void> pump(
    WidgetTester tester, {
    Object? failWith,
    bool alreadyRunning = false,
  }) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final clock = FakeClock(_now);
    repo = FakeActivitiesRepository();
    service = FakeTimerService(repo, clock, ZoneRef.iana('Asia/Kolkata'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profilesRepositoryProvider.overrideWithValue(
            FakeProfilesRepository(const [
              Profile(id: 'p1', name: 'Test Person'),
            ]),
          ),
          timerServiceProvider.overrideWithValue(
            alreadyRunning
                ? _Failing(
                    service,
                    const ActivityAlreadyRunning('r1', ActivityType.run, null),
                  )
                : failWith == null
                ? service
                : _Failing(service, failWith),
          ),
          clockProvider.overrideWithValue(clock),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (c, s) => const Scaffold(
                  body: TodayTab(runningTimers: RunningTimersSection()),
                ),
              ),
              GoRoute(
                path: '/records/activities/:id',
                builder: (c, s) =>
                    Scaffold(body: Text('detail ${s.pathParameters['id']}')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('WT-TIMER-03 Start activity now', () {
    testWidgets('picking a type starts that activity at once, running, '
        'with no form', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Start activity now'));
      await tester.pumpAndSettle();
      expect(find.text('Start which activity?'), findsOneWidget);
      for (final name in [
        'Wake up',
        'Sleep',
        'Walk',
        'Run',
        'Exercise',
        'Yoga',
        'Sitting',
        'Bathroom',
        'Other',
      ]) {
        expect(find.widgetWithText(ListTile, name), findsOneWidget);
      }

      await tester.tap(find.widgetWithText(ListTile, 'Walk'));
      await tester.pumpAndSettle();
      expect(find.text('Start which activity?'), findsNothing);
      // The home pop-up says what happened; [OK] changes nothing (Q-49).
      expect(find.text('Timer started: Walk · ~10:00 AM IST'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Timer started'), findsNothing);
      final c = repo.entries.single.content;
      expect(c.type, ActivityType.walk);
      expect(c.isOngoing, isTrue);
      expect(c.start!.kind, EventTimeKind.live);
      expect(c.start!.minute, 600);
      expect(service.starts.single.profileId, 'p1');
    });

    testWidgets('dismissing the sheet starts nothing', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Start activity now'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(repo.entries, isEmpty);
    });

    testWidgets('a kind that is already running is refused with "Open it" '
        '(Q-49)', (tester) async {
      await pump(tester, alreadyRunning: true);
      await tester.tap(find.text('Start activity now'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Run'));
      await tester.pumpAndSettle();
      expect(find.text('A Run timer is already running.'), findsOneWidget);
      expect(find.textContaining('Timer started'), findsNothing);
      await tester.tap(find.text('Open it'));
      await tester.pumpAndSettle();
      expect(find.text('detail r1'), findsOneWidget);
    });

    testWidgets('[OK] on the already-running message closes it', (
      tester,
    ) async {
      await pump(tester, alreadyRunning: true);
      await tester.tap(find.text('Start activity now'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Walk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('already running'), findsNothing);
    });

    testWidgets('a failing start shows the generic message and no pop-up', (
      tester,
    ) async {
      await pump(tester, failWith: StateError('disk'));
      await tester.tap(find.text('Start activity now'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Run'));
      await tester.pumpAndSettle();
      expect(
        find.text('Something went wrong. Your data was not changed.'),
        findsOneWidget,
      );
      expect(repo.entries, isEmpty);
    });
  });
}

class _Failing extends FakeTimerService {
  _Failing(FakeTimerService base, this.error)
    : super(base.activities, base.clock, base.zone);

  /// What [start] throws.
  final Object error;

  @override
  Future<String> start(TimerRecordType type, TimerInput input) => throw error;
}
