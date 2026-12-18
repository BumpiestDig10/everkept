import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
import 'package:health_journal/core/notifications/notification_permission.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/notifications/plugin_notification_gateway.dart';
import 'package:health_journal/l10n/app_localizations.dart';

import '../../helpers/fake_notification_gateway.dart';

NotificationTexts _texts() =>
    NotificationTexts.from(lookupAppLocalizations(const Locale('en')));

void main() {
  group('UT-NOT-01 generic text unless details are on (PD-11)', () {
    test('details off: the timer and reminder text is generic', () {
      final builder = NotificationTextBuilder(_texts(), showDetails: false);
      final timer = builder.timer(name: 'Walk');
      expect(timer.title, 'Timer running');
      expect(timer.body, isNull);
      final reminder = builder.reminder(
        title: 'Medicine A 650 mg',
        body: 'after food',
      );
      expect(reminder.title, 'Everkept reminder');
      expect(reminder.body, isNull);
    });

    test('details on: the detailed text is used', () {
      final builder = NotificationTextBuilder(_texts(), showDetails: true);
      final timer = builder.timer(name: 'Walk');
      expect(timer.title, 'Walk');
      expect(timer.body, 'Timer running');
      final reminder = builder.reminder(
        title: 'Medicine A 650 mg',
        body: 'after food',
      );
      expect(reminder.title, 'Medicine A 650 mg');
      expect(reminder.body, 'after food');
    });

    test('the texts come from the ARB file', () {
      final texts = _texts();
      expect(texts.stopAction, 'Stop');
      expect(
        texts.waterKeepGoing,
        'Open Everkept to keep water reminders going',
      );
      expect(texts.timersChannelName, 'Timers');
      expect(texts.remindersChannelName, 'Reminders');
    });
  });

  group('UT-NOT-04 the timer counter', () {
    test('with a start, the chronometer runs from it', () {
      final details = timerNotificationDetails(
        _texts(),
        startUtcMs: 1700000000000,
      );
      expect(details.usesChronometer, isTrue);
      expect(details.showWhen, isTrue);
      expect(details.when, 1700000000000);
    });

    test('without a start there is no counter and no time', () {
      final details = timerNotificationDetails(_texts());
      expect(details.usesChronometer, isFalse);
      expect(details.showWhen, isFalse);
      expect(details.when, isNull);
    });
  });

  group('UT-NOT-02 lock-screen visibility is private', () {
    test('timer notification details', () {
      final details = timerNotificationDetails(_texts());
      expect(details.visibility, NotificationVisibility.private);
      expect(details.channelId, timersChannelId);
      expect(details.ongoing, isTrue);
      expect(details.autoCancel, isFalse);
      expect(details.importance, Importance.low);
      final actions = details.actions!;
      expect(actions, hasLength(1));
      expect(actions.single.id, stopActionId);
      expect(actions.single.title, 'Stop');
      expect(actions.single.showsUserInterface, isFalse);
    });

    test('reminder notification details', () {
      final details = reminderNotificationDetails(_texts());
      expect(details.visibility, NotificationVisibility.private);
      expect(details.channelId, remindersChannelId);
      expect(details.importance, Importance.defaultImportance);
      expect(details.ongoing, isFalse);
    });

    test('a scheduled moment keeps the wall clock of its zone', () {
      final moment = scheduledMoment(
        const ScheduledNotification(
          id: 1,
          title: 't',
          payload: 'reminder:x',
          zoneId: 'Asia/Kolkata',
          localDate: '2026-11-15',
          minute: 8 * 60 + 5,
          repeat: NotificationRepeat.daily,
          exact: false,
        ),
      );
      expect(moment.location.name, 'Asia/Kolkata');
      expect(moment.hour, 8);
      expect(moment.minute, 5);
      expect(moment.day, 15);
    });
  });

  group('UT-NOT-03 the permission is asked just in time', () {
    test('already allowed: no explanation and no system dialog', () async {
      final gateway = FakeNotificationGateway(allowed: true);
      var explained = 0;
      final outcome = await ensureNotificationPermission(
        gateway,
        explain: () async {
          explained++;
          return true;
        },
      );
      expect(outcome, NotificationPermissionOutcome.granted);
      expect(explained, 0);
      expect(gateway.permissionRequests, 0);
    });

    test('"Not now" never opens the system dialog', () async {
      final gateway = FakeNotificationGateway(allowed: false);
      final outcome = await ensureNotificationPermission(
        gateway,
        explain: () async => false,
      );
      expect(outcome, NotificationPermissionOutcome.declined);
      expect(gateway.permissionRequests, 0);
    });

    test('[Allow] asks the system once; a yes is granted', () async {
      final gateway = FakeNotificationGateway(allowed: false);
      final outcome = await ensureNotificationPermission(
        gateway,
        explain: () async => true,
      );
      expect(outcome, NotificationPermissionOutcome.granted);
      expect(gateway.permissionRequests, 1);
    });

    test('a system "no" is denied (the reminder saves disabled)', () async {
      final gateway = FakeNotificationGateway(allowed: false)
        ..grantOnRequest = false;
      final outcome = await ensureNotificationPermission(
        gateway,
        explain: () async => true,
      );
      expect(outcome, NotificationPermissionOutcome.denied);
      expect(gateway.permissionRequests, 1);
    });

    test('a revoked permission is noticed on the next use', () async {
      final gateway = FakeNotificationGateway(allowed: true);
      Future<NotificationPermissionOutcome> ask() =>
          ensureNotificationPermission(gateway, explain: () async => false);
      expect(await ask(), NotificationPermissionOutcome.granted);
      gateway.allowed = false;
      expect(await ask(), NotificationPermissionOutcome.declined);
    });
  });

  group('notification payloads', () {
    test('round trip and rejection of foreign text', () {
      const timer = TimerPayload(recordType: 'activity', recordId: 'a1');
      final parsed = NotificationPayload.parse(timer.encode());
      expect(parsed, isA<TimerPayload>());
      expect((parsed! as TimerPayload).recordId, 'a1');
      expect(
        NotificationPayload.parse(const ReminderPayload('r1').encode()),
        isA<ReminderPayload>(),
      );
      for (final text in [
        null,
        '',
        'timer:food:x',
        'timer:activity:',
        'reminder:',
        'other:1',
        'timer:activity:a:b',
      ]) {
        expect(NotificationPayload.parse(text), isNull, reason: '$text');
      }
    });
  });
}
