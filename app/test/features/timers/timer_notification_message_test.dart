import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminder_form_screen.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/features/timers/ui/running_timers_section.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_reminders_repository.dart';

const _timerDenied =
    'Notifications are off, so the timer shows only in the app. Turn them on '
    'in Android Settings, under Apps, Everkept, Notifications, then in '
    "this app's Settings.";
const _title = 'Show running timers in the notification shade?';

Widget _app(Widget home, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    initialRoute: '/screen',
    routes: {'/': (_) => const Scaffold(), '/screen': (_) => home},
  ),
);

RunningTimer _timer(String id) => RunningTimer(
  recordType: TimerRecordType.activity,
  id: id,
  profileId: 'p1',
  start: EventTime.liveAt(
    utcMs: DateTime.utc(2026, 12, 16, 10).millisecondsSinceEpoch,
    zone: ZoneRef.iana('Asia/Kolkata'),
  ),
);

void main() {
  late AppDatabase db;
  late FakeNotificationGateway gateway;
  late StreamController<List<RunningTimer>> timers;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    gateway = FakeNotificationGateway(allowed: false)..grantOnRequest = false;
    timers = StreamController<List<RunningTimer>>();
  });

  Future<String?> asked(WidgetTester tester) =>
      tester.runAsync<String?>(() => db.settingsDao.get('notif_asked'));

  /// The timers part of the home screen, showing no banner of its own.
  Future<void> home(WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        const Scaffold(
          body: RunningTimersSection(onlyRecordId: 'none', popups: true),
        ),
        [
          databaseProvider.overrideWithValue(db),
          notificationGatewayProvider.overrideWithValue(gateway),
          runningTimersProvider.overrideWith((ref) => timers.stream),
        ],
      ),
    );
    timers.add(const []);
    await tester.pumpAndSettle();
  }

  Future<void> emit(WidgetTester tester, List<String> ids) async {
    timers.add([for (final id in ids) _timer(id)]);
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    unawaited(timers.close());
    unawaited(db.close());
    await tester.pump(const Duration(milliseconds: 1));
  }

  for (final back in [false, true]) {
    testWidgets('UT-NOT-08 the timer explanation closed with '
        '${back ? 'Back' : 'a tap outside'} is a denial', (tester) async {
      await home(tester);
      await emit(tester, ['a']);
      expect(find.text(_title), findsOneWidget);
      if (back) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tapAt(const Offset(5, 5));
      }
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.text(_timerDenied), findsOneWidget);
      expect(await asked(tester), '1');
      await finish(tester);
    });
  }

  testWidgets('UT-NOT-08 every later start while blocked shows the message, '
      'never the explanation; allowed, none', (tester) async {
    await home(tester);
    await emit(tester, ['a']);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text(_timerDenied), findsNothing);

    await emit(tester, ['a', 'b']);
    expect(find.text(_title), findsNothing);
    expect(find.text(_timerDenied), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    // A stop is not a start.
    await emit(tester, ['a']);
    expect(find.text(_timerDenied), findsNothing);

    gateway.allowed = true;
    await emit(tester, ['a', 'c']);
    expect(find.text(_timerDenied), findsNothing);
    await finish(tester);
  });

  testWidgets('UT-NOT-08 the reminder explanation closed without a button: '
      'asked, saved switched off with its message', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeRemindersRepository();
    await tester.pumpWidget(
      _app(const ReminderFormScreen(type: ReminderType.food), [
        databaseProvider.overrideWithValue(db),
        use24HourProvider.overrideWith((ref) => Stream.value(false)),
        activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
        remindersRepositoryProvider.overrideWithValue(repo),
        notificationGatewayProvider.overrideWithValue(gateway),
      ]),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(repo.created.single.enabled, isFalse);
    expect(
      find.textContaining('the reminder was saved switched off'),
      findsOneWidget,
    );
    expect(await asked(tester), '1');
    await finish(tester);
  });
}
