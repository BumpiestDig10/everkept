import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

import 'permission_helpers.dart';

/// IT-12 (MT-PERM-03): the notification permission of a running timer on
/// Android 13 or newer (owner Q-97).
void main() {
  patrolTest('IT-12 (a) not asked yet: the switch is On, no note, no banner', (
    $,
  ) async {
    await startFreshApp($);
    await openMore($, 'Settings');
    final tile = await notificationsSwitch($);
    expect(tile.value, isTrue);
    expect(tile.onChanged, isNotNull);
    expect($(blockedNote), findsNothing);
    await $(BackButton).tap();
    await $('Reminders').tap();
    await $('Precise reminders').waitUntilExists();
    expect(find.textContaining(remindersBanner), findsNothing);
  });

  patrolTest('IT-12 (b) Not now: no dialog, no message, the timer banner', (
    $,
  ) async {
    await startFreshApp($);
    await startActivity($, 'Walk');
    await $(timerExplanation).waitUntilVisible();
    await $('Not now').tap();
    expect(await permissionDialog($), isFalse);
    await closeTimerPopup($);
    expect($(timerOff), findsNothing);
    await $('Stop Walk').waitUntilVisible();
  });

  patrolTest('IT-12 (c) Allow: the timer is in the shade, the switch On', (
    $,
  ) async {
    await startFreshApp($);
    await startActivity($, 'Walk');
    await $(timerExplanation).waitUntilVisible();
    await $('Allow').tap(settlePolicy: SettlePolicy.noSettle);
    expect(await permissionDialog($), isTrue);
    await $.platform.mobile.grantPermissionWhenInUse();
    await $.pumpAndSettle();
    await closeTimerPopup($);

    await $.platform.mobile.openNotifications();
    final shade = await $.platform.mobile.getNotifications();
    await $.platform.mobile.closeNotifications();
    expect(shade.map((n) => n.title), contains('Timer running'));

    await openMore($, 'Settings');
    final tile = await notificationsSwitch($);
    expect(tile.value, isTrue);
    expect(tile.onChanged, isNotNull);
  });

  patrolTest("IT-12 (d) Don't allow: the message, the switch Off and grey", (
    $,
  ) async {
    await startFreshApp($);
    await startActivity($, 'Walk');
    await $(timerExplanation).waitUntilVisible();
    await $('Allow').tap(settlePolicy: SettlePolicy.noSettle);
    expect(await permissionDialog($), isTrue);
    await $.platform.mobile.denyPermission();
    await $(timerOff).waitUntilExists();
    await closeTimerPopup($);

    await openMore($, 'Settings');
    await notificationsSwitch($);
    // The note shows once the app has read that Android blocks them.
    await $(blockedNote).scrollTo();
    final tile = await notificationsSwitch($);
    expect(tile.value, isFalse);
    expect(tile.onChanged, isNull);
    expect($('Open Android settings'), findsOneWidget);
  });

  patrolTest('IT-12 (e) closed by tapping outside: a denial; a second timer '
      'shows the message again', ($) async {
    await startFreshApp($);
    await startActivity($, 'Walk');
    await $(timerExplanation).waitUntilVisible();
    await $.tester.tapAt(const Offset(5, 5));
    await $(timerOff).waitUntilExists();
    expect(await permissionDialog($), isFalse);
    await closeTimerPopup($);
    // The first message goes before the second start.
    await $.pump(const Duration(seconds: 6));
    await $.pumpAndSettle();
    expect($(timerOff), findsNothing);

    await startActivity($, 'Run');
    await $(timerOff).waitUntilExists();
    expect($(timerExplanation), findsNothing);
  });
}
