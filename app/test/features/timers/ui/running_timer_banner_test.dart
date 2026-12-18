import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/features/timers/ui/running_timers_section.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_activities_repository.dart';
import '../../../helpers/fake_timer_service.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');
  // 9:00 AM on 17 Nov 2026 in Asia/Kolkata.
  final start0 = DateTime.utc(2026, 11, 17, 3, 30);
  late FakeClock clock;
  late FakeActivitiesRepository repo;
  late FakeTimerService service;

  RunningTimer timer({
    String id = 'a1',
    ActivityType type = ActivityType.run,
    TimerRecordType recordType = TimerRecordType.activity,
    String? description,
  }) => RunningTimer(
    recordType: recordType,
    id: id,
    profileId: 'p1',
    start: EventTime.liveAt(utcMs: start0.millisecondsSinceEpoch, zone: zone),
    activityType: recordType == TimerRecordType.activity ? type : null,
    description: description,
  );

  Future<void> pump(
    WidgetTester tester,
    List<RunningTimer> timers, {
    String? onlyRecordId,
    bool popups = false,
  }) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          runningTimersProvider.overrideWith((ref) => Stream.value(timers)),
          timerServiceProvider.overrideWithValue(service),
          clockProvider.overrideWithValue(clock),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: RunningTimersSection(
              onlyRecordId: onlyRecordId,
              popups: popups,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    clock = FakeClock(start0);
    repo = FakeActivitiesRepository();
    service = FakeTimerService(repo, clock, zone);
  });

  group('WT-TIMER-01 running timer banner', () {
    testWidgets('shows the name, the start and the elapsed time, which '
        'follows the clock every minute', (tester) async {
      await pump(tester, [timer()]);
      expect(find.text('Run · started ~9:00 AM IST · 0:00'), findsOneWidget);

      clock.advance(const Duration(minutes: 34));
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Run · started ~9:00 AM IST · 0:34'), findsOneWidget);

      clock.advance(const Duration(hours: 1, minutes: 5));
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Run · started ~9:00 AM IST · 1:39'), findsOneWidget);
      expect(find.text('Still going?'), findsNothing);
    });

    testWidgets('Stop calls the service for that record', (tester) async {
      await pump(tester, [timer()]);
      await tester.tap(find.text('Stop Run'));
      await tester.pumpAndSettle();
      expect(service.stops.single.id, 'a1');
      expect(service.stops.single.end, isNull);
    });

    testWidgets('two timers show two banners; a symptom without a '
        'description is named "Symptom"', (tester) async {
      await pump(tester, [
        timer(),
        timer(id: 's1', recordType: TimerRecordType.symptom),
        timer(
          id: 's2',
          recordType: TimerRecordType.symptom,
          description: 'Headache',
        ),
      ]);
      expect(find.text('Stop Run'), findsOneWidget);
      // A symptom's Stop reads "It went away now" (Q-51).
      expect(find.text('It went away now'), findsNWidgets(2));
      expect(find.text('Stop Headache'), findsNothing);
      expect(find.text('Restart Run'), findsOneWidget);
      expect(find.textContaining('Symptom · started'), findsOneWidget);
      expect(find.textContaining('Headache · started'), findsOneWidget);
    });

    testWidgets('"Other" shows its custom name', (tester) async {
      final other = RunningTimer(
        recordType: TimerRecordType.activity,
        id: 'a9',
        profileId: 'p1',
        start: EventTime.liveAt(
          utcMs: start0.millisecondsSinceEpoch,
          zone: zone,
        ),
        activityType: ActivityType.other,
        customName: 'Cycling',
      );
      await pump(tester, [other]);
      expect(find.textContaining('Cycling · started'), findsOneWidget);
    });

    testWidgets('the section shows only the asked record, or nothing', (
      tester,
    ) async {
      await pump(tester, [
        timer(),
        timer(id: 'a2', type: ActivityType.walk),
      ], onlyRecordId: 'a2');
      expect(find.textContaining('Walk · started'), findsOneWidget);
      expect(find.textContaining('Run · started'), findsNothing);
    });

    testWidgets('the section shows nothing for another record or when none '
        'runs', (tester) async {
      await pump(tester, [timer()], onlyRecordId: 'other');
      expect(find.textContaining('Stop'), findsNothing);
    });

    testWidgets('the section shows nothing when no timer runs', (tester) async {
      await pump(tester, const []);
      expect(find.textContaining('Stop'), findsNothing);
    });
  });

  group('WT-TIMER-02 "Still going?" after 6 hours', () {
    testWidgets('5 h 59 shows plain Stop; over 6 h asks "Still going?"', (
      tester,
    ) async {
      await pump(tester, [timer()]);
      clock.advance(const Duration(hours: 5, minutes: 59));
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Still going?'), findsNothing);
      expect(find.text('Stop Run'), findsOneWidget);

      clock.advance(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Still going?'), findsOneWidget);
      expect(find.text('Stop now'), findsOneWidget);
      expect(find.text('Set end time…'), findsOneWidget);
      expect(find.text('Stop Run'), findsNothing);
    });

    testWidgets('[Stop now] stops with the current time', (tester) async {
      clock.advance(const Duration(hours: 7));
      await pump(tester, [timer()]);
      await tester.tap(find.text('Stop now'));
      await tester.pumpAndSettle();
      expect(service.stops.single.id, 'a1');
      expect(service.stops.single.end, isNull);
    });

    testWidgets('[Set end time…] stops with the approximate end the user '
        'picks; Save waits for a time, and Cancel stops nothing', (
      tester,
    ) async {
      clock.advance(const Duration(hours: 7));
      await pump(tester, [timer()]);
      await tester.tap(find.text('Set end time…'));
      await tester.pumpAndSettle();
      expect(find.text('Set end time'), findsOneWidget);
      // Nothing chosen yet: Save is off.
      final save = find.widgetWithText(FilledButton, 'Save');
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.stops, isEmpty);

      await tester.tap(find.text('Set end time…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approximate time'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final stop = service.stops.single;
      expect(stop.id, 'a1');
      expect(stop.end!.kind, EventTimeKind.approx);
    });
  });

  // The running Run of the banner, also saved in the fake repository so the
  // fake service can change it.
  FakeActivitiesRepository withRun() => FakeActivitiesRepository(
    initial: [
      ActivityEntry(
        id: 'r1',
        profileId: 'p1',
        createdUtcMs: 1,
        updatedUtcMs: 1,
        content: ActivityInput(
          type: ActivityType.run,
          start: EventTime.liveAt(
            utcMs: start0.millisecondsSinceEpoch,
            zone: zone,
          ),
          isOngoing: true,
        ),
      ),
    ],
  );

  void useRun() {
    repo = withRun();
    service = FakeTimerService(repo, clock, zone);
  }

  group('WT-TIMER-05 Stop and Restart on the banner (Q-49)', () {
    testWidgets('both buttons carry the name; Stop acts at once', (
      tester,
    ) async {
      useRun();
      clock.advance(const Duration(minutes: 20));
      await pump(tester, [timer(id: 'r1')]);
      expect(find.text('Stop Run'), findsOneWidget);
      expect(find.text('Restart Run'), findsOneWidget);
      await tester.tap(find.text('Stop Run'));
      await tester.pumpAndSettle();
      final c = repo.entries.single.content;
      expect(c.isOngoing, isFalse);
      expect(c.end!.minute, 560);
    });

    testWidgets('Restart asks "Restart Run?" with three buttons; [Cancel] '
        'changes nothing', (tester) async {
      useRun();
      clock.advance(const Duration(minutes: 20));
      await pump(tester, [timer(id: 'r1')]);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      expect(find.text('Restart Run?'), findsOneWidget);
      expect(find.text('Start over from now'), findsOneWidget);
      expect(find.text('Stop it and start new'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Restart Run?'), findsNothing);
      expect(service.restarts, isEmpty);
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.end, isNull);
    });

    testWidgets('[Start over from now] sets the start to now at once and '
        'keeps it running', (tester) async {
      useRun();
      clock.advance(const Duration(minutes: 20));
      await pump(tester, [timer(id: 'r1')]);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over from now'));
      await tester.pumpAndSettle();
      final c = repo.entries.single.content;
      expect(c.isOngoing, isTrue);
      expect(c.start!.minute, 560);
      expect(c.end, isNull);
    });

    testWidgets('[Stop it and start new] stops the old one and starts a new '
        'one of the same kind', (tester) async {
      useRun();
      clock.advance(const Duration(minutes: 20));
      await pump(tester, [timer(id: 'r1')]);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop it and start new'));
      await tester.pumpAndSettle();
      expect(repo.entries, hasLength(2));
      expect(repo.entries.first.content.isOngoing, isFalse);
      expect(repo.entries.first.content.end!.minute, 560);
      expect(repo.entries.last.content.isOngoing, isTrue);
      expect(repo.entries.last.content.type, ActivityType.run);
    });

    testWidgets('[Stop it and start new] on a timer under one minute old '
        'erases the old one (Q-48)', (tester) async {
      useRun();
      await pump(tester, [timer(id: 'r1')]);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop it and start new'));
      await tester.pumpAndSettle();
      expect(repo.entries, hasLength(1));
      expect(repo.entries.single.id, isNot('r1'));
      expect(repo.entries.single.content.isOngoing, isTrue);
    });
  });

  group('WT-TIMER-06 home pop-ups (Q-49)', () {
    testWidgets('Stop on the home screen says what happened; [OK] changes '
        'nothing more', (tester) async {
      useRun();
      clock.advance(const Duration(minutes: 34));
      await pump(tester, [timer(id: 'r1')], popups: true);
      await tester.tap(find.text('Stop Run'));
      await tester.pumpAndSettle();
      expect(
        find.text('Timer stopped: Run · ~9:00 AM IST – ~9:34 AM IST'),
        findsOneWidget,
      );
      final before = repo.entries.single.content;
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Timer stopped'), findsNothing);
      expect(repo.entries.single.content.end, before.end);
    });

    testWidgets('Restart on the home screen says what happened', (
      tester,
    ) async {
      useRun();
      clock.advance(const Duration(minutes: 20));
      await pump(tester, [timer(id: 'r1')], popups: true);
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over from now'));
      await tester.pumpAndSettle();
      expect(find.text('Timer restarted: Run · ~9:20 AM IST'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Timer restarted'), findsNothing);
      expect(repo.entries.single.content.isOngoing, isTrue);
    });

    testWidgets('the same actions on a detail screen show no pop-up', (
      tester,
    ) async {
      useRun();
      clock.advance(const Duration(minutes: 20));
      await pump(tester, [timer(id: 'r1')], onlyRecordId: 'r1');
      await tester.tap(find.text('Restart Run'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over from now'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Timer restarted'), findsNothing);
      await tester.tap(find.text('Stop Run'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Timer stopped'), findsNothing);
      expect(repo.entries.single.content.isOngoing, isFalse);
    });
  });
}
