import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/home/ui/today_tab.dart';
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

/// Unmounts the screen and lets drift's stream-closing timer run.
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

  // The real service, database and providers on the Today tab; only the
  // clock (10:00 AM IST on 17 Nov 2026), the zone and the 12/24 h setting are
  // fixed.
  Future<ProviderContainer> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await addProfile(t.db, 'p1');
      await t.db.settingsDao.set('active_profile_id', 'p1');
    });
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
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TodayTab(runningTimers: RunningTimersSection(popups: true)),
          ),
        ),
      ),
    );
    await pumpUntil(tester, find.text('Symptom started now'));
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  Future<String> startSymptom(
    WidgetTester tester,
    ProviderContainer container, {
    String? description,
  }) async => (await tester.runAsync(
    () => container
        .read(timerServiceProvider)
        .start(
          TimerRecordType.symptom,
          TimerInput(profileId: 'p1', description: description),
        ),
  ))!;

  Future<void> okPopup(WidgetTester tester) async {
    await tester.tap(find.text('OK'));
    await pumpUntilGone(tester, find.text('OK'));
  }

  testWidgets('WT-TIMER-07 "Symptom started now" starts a symptom and shows '
      'the name dialog (no "Symptom started:" pop-up, Q-52); its banner shows '
      '[It went away now] and [Restart Symptom]', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Symptom started now'));
    await pumpUntil(tester, find.text('Symptom started · ~10:00 AM IST'));
    expect(find.text('Symptom started · ~10:00 AM IST'), findsOneWidget);
    expect(find.textContaining('Symptom started:'), findsNothing);
    await tester.tap(find.text('Skip'));
    await pumpUntilGone(tester, find.text('Symptom started · ~10:00 AM IST'));

    await pumpUntil(tester, find.textContaining('Symptom · started'));
    expect(find.textContaining('Symptom · started'), findsOneWidget);
    expect(find.text('It went away now'), findsOneWidget);
    expect(find.text('Restart Symptom'), findsOneWidget);
    expect(find.text('Stop Symptom'), findsNothing);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-07 a running symptom and an activity side by side: '
      'the symptom shows [It went away now], the activity still [Stop Walk]', (
    tester,
  ) async {
    final container = await pump(tester);
    await startSymptom(tester, container, description: 'Headache');
    await tester.runAsync(
      () => container
          .read(timerServiceProvider)
          .start(
            TimerRecordType.activity,
            const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
          ),
    );
    await pumpUntil(tester, find.text('Stop Walk'));
    await pumpUntil(tester, find.text('Restart Headache'));
    expect(find.text('It went away now'), findsOneWidget);
    expect(find.text('Restart Headache'), findsOneWidget);
    expect(find.text('Stop Walk'), findsOneWidget);
    expect(find.text('Restart Walk'), findsOneWidget);
    expect(find.text('Stop Headache'), findsNothing);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-07 [It went away now] stops the symptom and the '
      'pop-up says "Went away: …"', (tester) async {
    final container = await pump(tester);
    await startSymptom(tester, container, description: 'Headache');
    await pumpUntil(tester, find.text('It went away now'));

    await tester.tap(find.text('It went away now'));
    await pumpUntil(
      tester,
      find.text('Went away: Headache · ~10:00 AM IST – ~10:01 AM IST'),
    );
    // The clock is fixed, so Stop ends one minute after the start (Q-48).
    expect(
      find.text('Went away: Headache · ~10:00 AM IST – ~10:01 AM IST'),
      findsOneWidget,
    );
    await okPopup(tester);
    await pumpUntilGone(tester, find.textContaining('Headache · started'));
    expect(find.textContaining('Headache · started'), findsNothing);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-07 [Restart Headache] → [Start over from now] says '
      '"Symptom restarted: …" and it keeps running', (tester) async {
    final container = await pump(tester);
    await startSymptom(tester, container, description: 'Headache');
    await pumpUntil(tester, find.text('Restart Headache'));

    await tester.tap(find.text('Restart Headache'));
    await tester.pumpAndSettle();
    expect(find.text('Restart Headache?'), findsOneWidget);
    await tester.tap(find.text('Start over from now'));
    await pumpUntil(
      tester,
      find.text('Symptom restarted: Headache · ~10:00 AM IST'),
    );
    expect(
      find.text('Symptom restarted: Headache · ~10:00 AM IST'),
      findsOneWidget,
    );
    await okPopup(tester);
    expect(find.text('It went away now'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-07 an activity next to it keeps the "Timer …" '
      'pop-ups', (tester) async {
    final container = await pump(tester);
    await tester.runAsync(
      () => container
          .read(timerServiceProvider)
          .start(
            TimerRecordType.activity,
            const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
          ),
    );
    await pumpUntil(tester, find.text('Stop Walk'));
    await tester.tap(find.text('Stop Walk'));
    await pumpUntil(
      tester,
      find.text('Timer stopped: Walk · ~10:00 AM IST – ~10:01 AM IST'),
    );
    expect(
      find.text('Timer stopped: Walk · ~10:00 AM IST – ~10:01 AM IST'),
      findsOneWidget,
    );
    await okPopup(tester);
    await _finish(tester);
  });
}
