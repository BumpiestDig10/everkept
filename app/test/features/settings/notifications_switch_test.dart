import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminders_screen.dart';
import 'package:health_journal/features/settings/ui/notifications_switch.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('WT-SET-03 the Notifications switch is on by default; off and '
      'on are written through the scheduler path', (tester) async {
    final changes = StreamController<bool>.broadcast(sync: true);
    final saved = <bool>[];
    var on = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationsEnabledProvider.overrideWith((ref) async* {
            yield on;
            yield* changes.stream;
          }),
          setNotificationsEnabledProvider.overrideWithValue((value) async {
            saved.add(value);
            on = value;
            changes.add(value);
          }),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: NotificationsSwitch()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    bool value() =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;
    expect(find.text('Notifications'), findsOneWidget);
    expect(value(), isTrue);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(saved, [false]);
    expect(value(), isFalse);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(saved, [false, true]);
    expect(value(), isTrue);
    await changes.close();
  });

  for (final masterOn in [true, false]) {
    testWidgets('WT-SET-03 the Reminders list says Notifications are off in '
        'Settings only while the switch is off (${masterOn ? 'on' : 'off'})', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            use24HourProvider.overrideWith((ref) => Stream.value(false)),
            activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
            remindersProvider.overrideWith(
              (ref) => Stream.value(const <ReminderListItem>[]),
            ),
            preciseRemindersProvider.overrideWith((ref) async => false),
            notificationsEnabledProvider.overrideWith(
              (ref) => Stream.value(masterOn),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: RemindersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Notifications are off in Settings'),
        masterOn ? findsNothing : findsOneWidget,
      );
    });
  }
}
