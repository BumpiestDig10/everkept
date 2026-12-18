import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/notifications/notification_permission.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminder_form_screen.dart';
import 'package:health_journal/features/timers/ui/timer_notification_prompt.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_reminders_repository.dart';

const _reminderDenied =
    'Notifications are off, so the reminder was saved switched off. Turn them '
    'on in Android Settings, under Apps, Everkept, Notifications, then '
    "in this app's Settings.";
const _timerDenied =
    'Notifications are off, so the timer shows only in the app. Turn them on '
    'in Android Settings, under Apps, Everkept, Notifications, then in '
    "this app's Settings.";

Widget _app(Widget home, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    // The screen sits above a base route, so it can pop itself.
    initialRoute: '/screen',
    routes: {'/': (_) => const Scaffold(), '/screen': (_) => home},
  ),
);

void main() {
  /// The app goes to Android's page; the user sets [allowed] and comes back.
  void leaveAndReturn(
    WidgetTester tester,
    FakeNotificationGateway gateway, {
    required bool allowed,
  }) {
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    gateway.allowed = allowed;
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  for (final (turnedOn, expected) in [
    (true, NotificationPermissionOutcome.granted),
    (false, NotificationPermissionOutcome.denied),
  ]) {
    testWidgets('UT-NOT-06 Android 12: [Allow] opens the notification page; '
        'back with them ${turnedOn ? 'on' : 'off'} → ${expected.name}', (
      tester,
    ) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final gateway = FakeNotificationGateway(allowed: false)..sdk = 32;
      final guard = ExternalActivityGuard();
      NotificationPermissionOutcome? outcome;
      final asked = ensureNotificationPermission(
        gateway,
        explain: () async => true,
        guard: guard,
      ).then((value) => outcome = value);
      await tester.pump();
      expect(gateway.settingsOpens, 1);
      expect(gateway.permissionRequests, 0);
      expect(outcome, isNull, reason: 'waits for the return');
      expect(guard.active, isTrue);

      leaveAndReturn(tester, gateway, allowed: turnedOn);
      await asked;
      expect(outcome, expected);
      expect(guard.active, isFalse);
    });
  }

  testWidgets('UT-NOT-06 Android 13: the system request; the page is never '
      'opened', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false)..sdk = 33;
    final outcome = await ensureNotificationPermission(
      gateway,
      explain: () async => true,
    );
    expect(outcome, NotificationPermissionOutcome.granted);
    expect(gateway.permissionRequests, 1);
    expect(gateway.settingsOpens, 0);
  });

  testWidgets('UT-NOT-06 Android 12, [Not now]: neither', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false)..sdk = 32;
    final outcome = await ensureNotificationPermission(
      gateway,
      explain: () async => false,
    );
    expect(outcome, NotificationPermissionOutcome.declined);
    expect(gateway.permissionRequests, 0);
    expect(gateway.settingsOpens, 0);
  });

  /// A screen whose button asks as the first running timer does.
  Future<void> askForTimer(
    WidgetTester tester,
    FakeNotificationGateway gateway,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => askTimerNotificationPermission(context, ref),
              child: const Text('ask'),
            ),
          ),
        ),
        [
          databaseProvider.overrideWithValue(db),
          notificationGatewayProvider.overrideWithValue(gateway),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
  }

  testWidgets('UT-NOT-06 the timer message after "Don\'t allow" (Android 13)', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway(allowed: false)
      ..grantOnRequest = false;
    await askForTimer(tester, gateway);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.text(_timerDenied), findsOneWidget);
  });

  testWidgets('UT-NOT-06 the timer message after a return with them still off '
      '(Android 12)', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false)..sdk = 32;
    await askForTimer(tester, gateway);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.text(_timerDenied), findsNothing);
    leaveAndReturn(tester, gateway, allowed: false);
    await tester.pumpAndSettle();
    expect(find.text(_timerDenied), findsOneWidget);
  });

  testWidgets('UT-NOT-06 no timer message after [Not now]', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false);
    await askForTimer(tester, gateway);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('UT-NOT-06 the reminder message after a denial', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeRemindersRepository();
    final gateway = FakeNotificationGateway(allowed: false)
      ..grantOnRequest = false;
    await tester.pumpWidget(
      _app(const ReminderFormScreen(type: ReminderType.food), [
        use24HourProvider.overrideWith((ref) => Stream.value(false)),
        activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
        remindersRepositoryProvider.overrideWithValue(repo),
        notificationGatewayProvider.overrideWithValue(gateway),
      ]),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(repo.created.single.enabled, isFalse);
    expect(find.text(_reminderDenied), findsOneWidget);
  });
}
