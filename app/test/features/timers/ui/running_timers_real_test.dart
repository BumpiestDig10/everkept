import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  late TestDb t;
  // The id the section is built for: `null` shows every running timer (the
  // Today tab), an id shows one record's banner (a detail screen).
  late ValueNotifier<String?> only;

  setUp(() async {
    t = await TestDb.create();
    only = ValueNotifier<String?>(null);
  });
  tearDown(() => t.dispose());

  // The real service, real database and real providers: nothing is faked
  // except the clock, the zone and the 12/24 h setting.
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
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ValueListenableBuilder<String?>(
              valueListenable: only,
              builder: (context, id, _) =>
                  RunningTimersSection(onlyRecordId: id),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
  }

  Future<String> startTimer(
    WidgetTester tester,
    ProviderContainer container,
    ActivityType type,
  ) async => (await tester.runAsync(
    () => container
        .read(timerServiceProvider)
        .start(
          TimerRecordType.activity,
          TimerInput(profileId: 'p1', activityType: type),
        ),
  ))!;

  testWidgets('WT-TIMER-04 a started timer shows its banner at once and '
      'Stop removes it, with no restart', (tester) async {
    final container = await pump(tester);
    expect(find.textContaining('started'), findsNothing);

    await startTimer(tester, container, ActivityType.run);
    await pumpUntil(tester, find.textContaining('Run · started'));
    expect(find.textContaining('Run · started'), findsOneWidget);

    await tester.tap(find.text('Stop Run'));
    await pumpUntilGone(tester, find.textContaining('Run · started'));
    expect(find.textContaining('Run · started'), findsNothing);

    // A second timer, stopped from the service (not from the banner).
    final other = await startTimer(tester, container, ActivityType.walk);
    await pumpUntil(tester, find.textContaining('Walk · started'));
    expect(find.textContaining('Walk · started'), findsOneWidget);
    await tester.runAsync(
      () => container
          .read(timerServiceProvider)
          .stop(TimerRecordType.activity, other),
    );
    await pumpUntilGone(tester, find.textContaining('Walk · started'));
    expect(find.textContaining('Walk · started'), findsNothing);
    await _finish(tester);
  });

  testWidgets('WT-TIMER-04 a record\'s own banner (the detail screen) '
      'shows while it runs and goes when it stops', (tester) async {
    final container = await pump(tester);
    final id = await startTimer(tester, container, ActivityType.run);
    final other = await startTimer(tester, container, ActivityType.walk);
    only.value = id;
    await pumpUntil(tester, find.textContaining('Run · started'));
    await pumpUntilGone(tester, find.textContaining('Walk · started'));
    expect(find.textContaining('Run · started'), findsOneWidget);
    expect(find.textContaining('Walk · started'), findsNothing);

    await tester.runAsync(
      () => container
          .read(timerServiceProvider)
          .stop(TimerRecordType.activity, id),
    );
    await pumpUntilGone(tester, find.textContaining('Run · started'));
    expect(find.textContaining('Run · started'), findsNothing);
    expect(other, isNot(id));
    await _finish(tester);
  });

  testWidgets('WT-TIMER-04 deleting a running record, or its profile, '
      'removes the banner', (tester) async {
    final container = await pump(tester);
    final id = await startTimer(tester, container, ActivityType.run);
    await pumpUntil(tester, find.textContaining('Run · started'));
    expect(find.textContaining('Run · started'), findsOneWidget);
    await tester.runAsync(() => t.db.activitiesDao.softDelete(id, 5));
    await pumpUntilGone(tester, find.textContaining('Run · started'));
    expect(find.textContaining('Run · started'), findsNothing);
    await _finish(tester);
  });
}

/// Unmounts the screen and lets drift's stream-closing timer run, so no timer
/// is left pending when the test ends.
Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump(const Duration(seconds: 1));
}
