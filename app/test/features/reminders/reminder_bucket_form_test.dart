import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminder_form_screen.dart';
import 'package:health_journal/features/reminders/ui/reminders_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_reminders_repository.dart';

Widget _app(Widget home, FakeRemindersRepository repo) => ProviderScope(
  overrides: [
    use24HourProvider.overrideWith((ref) => Stream.value(false)),
    activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
    remindersRepositoryProvider.overrideWithValue(repo),
    notificationGatewayProvider.overrideWithValue(FakeNotificationGateway()),
  ],
  child: MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    initialRoute: '/screen',
    routes: {'/': (_) => const SizedBox(), '/screen': (_) => home},
  ),
);

void main() {
  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('WT-REM-09 a meal form offers a clock time or a time of day; '
      'a time of day is saved as the period', (tester) async {
    tall(tester);
    final repo = FakeRemindersRepository();
    await tester.pumpWidget(
      _app(const ReminderFormScreen(type: ReminderType.food), repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Time of day'), findsOneWidget);
    expect(find.text('Time'), findsOneWidget);
    await tester.tap(find.text('Time of day'));
    await tester.pumpAndSettle();
    expect(find.text('Time'), findsNothing);
    await tester.tap(find.text('Evening'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = repo.created.single;
    expect(saved.bucket, TimeBucket.evening);
    expect(saved.minute, isNull);
  });

  testWidgets('WT-REM-09 the clock time is kept when it is chosen again, and '
      'the list and the reopened form show the period', (tester) async {
    tall(tester);
    final repo = FakeRemindersRepository()
      ..row = reminderRow(id: 'r1', type: 'sleep', bucket: 'night');
    await tester.pumpWidget(
      _app(const ReminderFormScreen(reminderId: 'r1'), repo),
    );
    await tester.pumpAndSettle();
    final night = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Night'),
    );
    expect(night.selected, isTrue);
    await tester.tap(find.text('Clock time'));
    await tester.pumpAndSettle();
    // The period's start becomes the clock time.
    expect(find.text('8:00 PM'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = repo.updated.single.$2;
    expect(saved.minute, 1200);
    expect(saved.bucket, isNull);
  });

  testWidgets('WT-REM-09 the list shows the period of a time-of-day '
      'reminder', (tester) async {
    tall(tester);
    final repo = FakeRemindersRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
          activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
          remindersRepositoryProvider.overrideWithValue(repo),
          notificationGatewayProvider.overrideWithValue(
            FakeNotificationGateway(),
          ),
          remindersProvider.overrideWith(
            (ref) => Stream.value([
              ReminderListItem(
                reminderRow(id: 'f', type: 'food', bucket: 'afternoon'),
              ),
            ]),
          ),
          preciseRemindersProvider.overrideWith((ref) async => false),
          notificationsEnabledProvider.overrideWith(
            (ref) => Stream.value(true),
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
    expect(find.textContaining('Afternoon'), findsOneWidget);
  });
}
