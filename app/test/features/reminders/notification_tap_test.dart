import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
import 'package:health_journal/core/notifications/notification_taps.dart';
import 'package:health_journal/features/reminders/data/notification_route_resolver.dart';
import 'package:health_journal/features/reminders/ui/notification_tap_host.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';

void main() {
  group('WT-REM-05 tapping a notification', () {
    late NotificationTaps taps;
    late List<NotificationPayload> asked;
    String? answer;

    Future<void> pump(WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          ShellRoute(
            builder: (context, state, child) =>
                NotificationTapHost(child: child),
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const Scaffold(body: Text('HOME')),
              ),
              GoRoute(
                path: '/records/doses/new',
                builder: (context, state) => Scaffold(
                  body: Text('DOSE ${state.uri.queryParameters['medicine']}'),
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationTapsProvider.overrideWithValue(taps),
            notificationRouteResolverProvider.overrideWithValue((p) async {
              asked.add(p);
              return answer;
            }),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    setUp(() {
      taps = NotificationTaps();
      asked = [];
      answer = '/records/doses/new?medicine=m1&now=1';
    });

    testWidgets('a tap while the app is open opens its screen, and Back '
        'returns', (tester) async {
      await pump(tester);
      taps.add(const NotificationTap(payload: 'reminder:r1'));
      await tester.pumpAndSettle();
      expect(find.text('DOSE m1'), findsOneWidget);
      expect(asked.single, isA<ReminderPayload>());
      GoRouter.of(tester.element(find.text('DOSE m1'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('a tap that came before the app could show it (locked, or '
        'the app was closed) is opened as soon as it can', (tester) async {
      taps.add(const NotificationTap(payload: 'reminder:r1'));
      await pump(tester);
      expect(find.text('DOSE m1'), findsOneWidget);
      expect(taps.hasPending, isFalse);
    });

    testWidgets('a tap on something that is gone opens home with a message '
        '(EC-NOT-08)', (tester) async {
      answer = null;
      await pump(tester);
      taps.add(const NotificationTap(payload: 'timer:activity:a1'));
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });

    testWidgets('a pressed button and an unknown payload open nothing', (
      tester,
    ) async {
      await pump(tester);
      taps.add(
        const NotificationTap(payload: 'timer:activity:a1', actionId: 'stop'),
      );
      taps.add(const NotificationTap(payload: 'something else'));
      taps.add(const NotificationTap());
      await tester.pumpAndSettle();
      expect(asked, isEmpty);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('a water reminder opens the home screen', (tester) async {
      answer = '/home';
      await pump(tester);
      taps.add(const NotificationTap(payload: 'reminder:w'));
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsOneWidget);
    });
  });

  group('where each notification goes', () {
    late TestDb t;
    setUp(() async {
      t = await TestDb.create();
      await addProfile(t.db, 'p1');
    });
    tearDown(() => t.dispose());

    Future<String?> go(NotificationPayload p) =>
        resolveNotificationRoute(t.db, p);

    Future<void> reminder(String id, String type, {String? scheduleTimeId}) =>
        t.db.customStatement(
          'INSERT INTO reminders (id, profile_id, reminder_type, '
          'schedule_time_id, created_utc_ms, updated_utc_ms) '
          "VALUES ('$id', 'p1', '$type', "
          "${scheduleTimeId == null ? 'NULL' : "'$scheduleTimeId'"}, 1, 1)",
        );

    test(
      'WT-REM-05 medicine, water, food, sleep and exercise reminders',
      () async {
        await t.db.customStatement(
          "INSERT INTO medicines (id, profile_id, created_utc_ms, updated_utc_ms) "
          "VALUES ('m1', 'p1', 1, 1)",
        );
        await t.db.customStatement(
          "INSERT INTO medicine_schedule_times (id, medicine_id, time_kind, "
          "minute) VALUES ('st1', 'm1', 'approx', 480)",
        );
        await reminder('rm', 'medicine', scheduleTimeId: 'st1');
        await reminder('rw', 'water');
        await reminder('rf', 'food');
        await reminder('rs', 'sleep');
        await reminder('re', 'exercise');
        expect(
          await go(const ReminderPayload('rm')),
          '/records/doses/new?medicine=m1&now=1',
        );
        expect(await go(const ReminderPayload('rw')), '/home');
        expect(await go(const ReminderPayload('rf')), '/records/food/new');
        expect(
          await go(const ReminderPayload('rs')),
          '/records/activities/new',
        );
        expect(
          await go(const ReminderPayload('re')),
          '/records/activities/new',
        );
      },
    );

    test(
      'EC-NOT-08 a deleted medicine, reminder or record has no screen',
      () async {
        await t.db.customStatement(
          "INSERT INTO medicines (id, profile_id, created_utc_ms, updated_utc_ms, "
          "deleted_utc_ms) VALUES ('m1', 'p1', 1, 1, 5)",
        );
        await t.db.customStatement(
          "INSERT INTO medicine_schedule_times (id, medicine_id, time_kind, "
          "minute) VALUES ('st1', 'm1', 'approx', 480)",
        );
        await reminder('rm', 'medicine', scheduleTimeId: 'st1');
        expect(await go(const ReminderPayload('rm')), isNull);
        expect(await go(const ReminderPayload('nope')), isNull);
        expect(
          await go(const TimerPayload(recordType: 'activity', recordId: 'a1')),
          isNull,
        );
        expect(
          await go(const TimerPayload(recordType: 'symptom', recordId: 's1')),
          isNull,
        );
      },
    );
  });
}
