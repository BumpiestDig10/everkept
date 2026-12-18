import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminders_screen.dart';
import 'package:health_journal/features/settings/ui/notifications_switch.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_notification_gateway.dart';

const _note = 'Android is blocking notifications for Everkept.';

Widget _app(Widget home, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  testWidgets('WT-SET-04 blocked by Android: the switch is Off and disabled, '
      'with the note and the button; allowed again it is enabled and still '
      'Off', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false)..sdk = 32;
    await tester.pumpWidget(
      _app(const Scaffold(body: NotificationsSwitch()), [
        notificationGatewayProvider.overrideWithValue(gateway),
        notificationsEnabledProvider.overrideWith((ref) => Stream.value(false)),
      ]),
    );
    await tester.pumpAndSettle();
    SwitchListTile tile() =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile().value, isFalse);
    expect(tile().onChanged, isNull);
    expect(find.text(_note), findsOneWidget);

    await tester.tap(find.text('Open Android settings'));
    await tester.pump();
    expect(gateway.settingsOpens, 1);
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    gateway.allowed = true;
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text(_note), findsNothing);
    expect(tile().onChanged, isNotNull);
    expect(tile().value, isFalse);
  });

  testWidgets('WT-SET-04 blocked: the Reminders list shows only the Android '
      'banner', (tester) async {
    await tester.pumpWidget(
      _app(const RemindersScreen(), [
        notificationGatewayProvider.overrideWithValue(
          FakeNotificationGateway(allowed: false)..sdk = 32,
        ),
        use24HourProvider.overrideWith((ref) => Stream.value(false)),
        activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
        remindersProvider.overrideWith(
          (ref) => Stream.value(const <ReminderListItem>[]),
        ),
        preciseRemindersProvider.overrideWith((ref) async => false),
        notificationsEnabledProvider.overrideWith((ref) => Stream.value(false)),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notifications are off in Settings'), findsNothing);
    expect(
      find.text(
        'Notifications are off for Everkept. Turn them on in Android '
        'Settings, under Apps, Everkept, Notifications, then in this '
        "app's Settings, to get reminders.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('WT-SET-04 Android 13, not asked yet: the switch is On and '
      'enabled, no note; asked, it is blocked', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    Future<void> show() async {
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: _app(const Scaffold(body: NotificationsSwitch()), [
            databaseProvider.overrideWithValue(db),
            notificationGatewayProvider.overrideWithValue(
              FakeNotificationGateway(allowed: false),
            ),
            notificationsEnabledProvider.overrideWith(
              (ref) => Stream.value(true),
            ),
          ]),
        ),
      );
      await tester.pumpAndSettle();
    }

    SwitchListTile tile() =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    await show();
    expect(tile().value, isTrue);
    expect(tile().onChanged, isNotNull);
    expect(find.text(_note), findsNothing);

    await db.settingsDao.set('notif_asked', '1');
    await show();
    expect(tile().value, isFalse);
    expect(tile().onChanged, isNull);
    expect(find.text(_note), findsOneWidget);
  });

  testWidgets('WT-SET-04 Android 13: the Reminders list shows no Android '
      'banner before the app has asked, then it does', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    Future<void> show() async {
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: _app(const RemindersScreen(), [
            databaseProvider.overrideWithValue(db),
            notificationGatewayProvider.overrideWithValue(
              FakeNotificationGateway(allowed: false),
            ),
            use24HourProvider.overrideWith((ref) => Stream.value(false)),
            activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
            remindersProvider.overrideWith(
              (ref) => Stream.value(const <ReminderListItem>[]),
            ),
            preciseRemindersProvider.overrideWith((ref) async => false),
            notificationsEnabledProvider.overrideWith(
              (ref) => Stream.value(true),
            ),
          ]),
        ),
      );
      await tester.pumpAndSettle();
    }

    final banner = find.textContaining('Notifications are off for Everkept.');
    await show();
    expect(banner, findsNothing);
    await db.settingsDao.set('notif_asked', '1');
    await show();
    expect(banner, findsOneWidget);
  });
}
