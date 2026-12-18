import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

import 'permission_helpers.dart';

/// IT-13 (MT-PERM-04): the notification permission of a reminder on Android 13
/// or newer (owner Q-97).
void main() {
  /// A new Meal reminder, saved: the explanation comes up.
  Future<void> saveReminder(PatrolIntegrationTester $) async {
    await startFreshApp($);
    await openMore($, 'Reminders');
    await $(FloatingActionButton).tap();
    await $(find.widgetWithText(ListTile, 'Meal')).tap();
    await $('Save').scrollTo().tap(settlePolicy: SettlePolicy.noSettle);
    await $(reminderExplanation).waitUntilVisible();
  }

  /// The switch of the saved reminder in the list, once the form has closed.
  Future<bool> savedOn(PatrolIntegrationTester $) async {
    final row = find.descendant(
      of: find.widgetWithText(ListTile, 'Meal'),
      matching: find.byType(Switch),
    );
    await $(row).waitUntilVisible();
    return $.tester.widget<Switch>(row).value;
  }

  Future<void> expectSavedOff(PatrolIntegrationTester $) async {
    await $(reminderOff).waitUntilExists();
    expect(await savedOn($), isFalse);
  }

  patrolTest('IT-13 (a) Allow: the reminder is saved switched on', ($) async {
    await saveReminder($);
    await $('Allow').tap(settlePolicy: SettlePolicy.noSettle);
    expect(await permissionDialog($), isTrue);
    await $.platform.mobile.grantPermissionWhenInUse();
    expect(await savedOn($), isTrue);
    expect($(reminderOff), findsNothing);
  });

  patrolTest("IT-13 (b) Don't allow: saved off, the message, the banner", (
    $,
  ) async {
    await saveReminder($);
    await $('Allow').tap(settlePolicy: SettlePolicy.noSettle);
    expect(await permissionDialog($), isTrue);
    await $.platform.mobile.denyPermission();
    await expectSavedOff($);
    await $.pumpAndSettle();
    await $(find.textContaining(remindersBanner)).waitUntilExists();
  });

  patrolTest('IT-13 (c) Not now: no dialog, saved off with the message', (
    $,
  ) async {
    await saveReminder($);
    await $('Not now').tap(settlePolicy: SettlePolicy.noSettle);
    await expectSavedOff($);
    expect(await permissionDialog($), isFalse);
  });

  patrolTest('IT-13 (d) closed by tapping outside: as [Not now]', ($) async {
    await saveReminder($);
    await $.tester.tapAt(const Offset(5, 5));
    await expectSavedOff($);
    expect(await permissionDialog($), isFalse);
  });
}
