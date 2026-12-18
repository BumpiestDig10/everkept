import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/data/reminder_medicines.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminder_form_screen.dart';
import 'package:health_journal/features/reminders/ui/reminders_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_reminders_repository.dart';

Widget _app(
  Widget home,
  FakeRemindersRepository repo, {
  List<Override>? more,
}) => ProviderScope(
  overrides: [
    use24HourProvider.overrideWith((ref) => Stream.value(false)),
    activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
    remindersRepositoryProvider.overrideWithValue(repo),
    notificationGatewayProvider.overrideWithValue(FakeNotificationGateway()),
    ...?more,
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
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const a = PickableMedicine(
    id: 'a',
    name: 'Medicine A',
    strength: '650 mg',
    stopped: false,
  );
  const b = PickableMedicine(
    id: 'b',
    name: 'Medicine B',
    strength: null,
    stopped: true,
  );

  testWidgets('WT-REM-08 "+" → Medicine lists the saved medicines, stopped '
      'ones marked; Save without a tick is refused; ticked ones are saved in '
      'tick order', (tester) async {
    tall(tester);
    final repo = FakeRemindersRepository()..pickable = [a, b];
    await tester.pumpWidget(
      _app(const ReminderFormScreen(type: ReminderType.medicine), repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Medicine A · 650 mg'), findsOneWidget);
    expect(find.text('Medicine B'), findsOneWidget);
    expect(find.text('Stopped'), findsOneWidget);
    expect(find.text('Clock time'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Tick at least one medicine.'), findsOneWidget);
    expect(repo.created, isEmpty);

    await tester.tap(find.text('Medicine B'));
    await tester.tap(find.text('Medicine A · 650 mg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Time of day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = repo.created.single;
    expect(saved.type, ReminderType.medicine);
    expect(saved.medicineIds, ['b', 'a']);
    expect(saved.scheduleTimeId, isNull);
  });

  testWidgets('WT-REM-08 with no saved medicine the form says so and Save '
      'is refused', (tester) async {
    tall(tester);
    final repo = FakeRemindersRepository();
    await tester.pumpWidget(
      _app(const ReminderFormScreen(type: ReminderType.medicine), repo),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('No saved medicines yet. Add one in Medicines first.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Tick at least one medicine.'), findsOneWidget);
  });

  testWidgets('WT-REM-08 editing a list reminder loads its medicines', (
    tester,
  ) async {
    tall(tester);
    final repo = FakeRemindersRepository()
      ..pickable = [a, b]
      ..linked = ['b']
      ..row = reminderRow(id: 'r1', type: 'medicine', minute: 600);
    await tester.pumpWidget(
      _app(const ReminderFormScreen(reminderId: 'r1'), repo),
    );
    await tester.pumpAndSettle();
    final boxes = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .map((c) => c.value)
        .toList();
    expect(boxes, [false, true]);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.updated.single.$2.medicineIds, ['b']);
  });

  testWidgets('WT-REM-08 a list reminder shows in the list with its '
      'medicines and opens its form; a schedule reminder does not', (
    tester,
  ) async {
    tall(tester);
    final repo = FakeRemindersRepository();
    await tester.pumpWidget(
      _app(
        const RemindersScreen(),
        repo,
        more: [
          remindersProvider.overrideWith(
            (ref) => Stream.value([
              ReminderListItem(
                reminderRow(id: 'l', type: 'medicine', minute: 600),
                medicineName: 'Medicine A, Medicine B',
              ),
              ReminderListItem(
                reminderRow(id: 's', type: 'medicine', scheduleTimeId: 'st'),
                medicineName: 'Medicine C',
                medicineMinute: 480,
              ),
            ]),
          ),
          preciseRemindersProvider.overrideWith((ref) async => false),
          notificationsEnabledProvider.overrideWith(
            (ref) => Stream.value(true),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Medicine A, Medicine B'), findsOneWidget);
    ListTile tile(String title) => tester.widget<ListTile>(
      find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
    );
    expect(tile('Medicine A, Medicine B').onTap, isNotNull);
    expect(tile('Medicine C').onTap, isNull);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Medicine'), findsOneWidget);
  });
}
