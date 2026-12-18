import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/ui/schedule_editor.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminder_form_screen.dart';
import 'package:health_journal/features/reminders/ui/reminders_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_reminders_repository.dart';

Widget _app(Widget home, List<Override> overrides) => ProviderScope(
  overrides: [
    use24HourProvider.overrideWith((ref) => Stream.value(false)),
    activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
    ...overrides,
  ],
  child: MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    // The screen sits above a base route, so it can pop itself.
    initialRoute: '/screen',
    routes: {'/': (_) => const SizedBox(), '/screen': (_) => home},
  ),
);

/// A widget test on a tall screen, so the whole form is built and reachable.
void _test(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await body(tester);
    });

void main() {
  late FakeRemindersRepository repo;
  late FakeNotificationGateway gateway;
  setUp(() {
    repo = FakeRemindersRepository();
    gateway = FakeNotificationGateway();
  });

  List<Override> base() => [
    remindersRepositoryProvider.overrideWithValue(repo),
    notificationGatewayProvider.overrideWithValue(gateway),
  ];

  group('the reminder form', () {
    _test('WT-REM-01 water: window, interval and days; saves the '
        'minutes', (tester) async {
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.water), base()),
      );
      await tester.pumpAndSettle();
      expect(find.text('First reminder'), findsOneWidget);
      expect(find.text('Last reminder'), findsOneWidget);
      expect(find.text('Every (minutes, 15 to 120)'), findsOneWidget);
      expect(find.text('Time'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '45');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.created.single.intervalMinutes, 45);
      expect(repo.created.single.type, ReminderType.water);
      expect(repo.created.single.weekdaysMask, 127);
    });

    _test('WT-REM-01 meal, bedtime and exercise: one time and days', (
      tester,
    ) async {
      for (final type in [
        ReminderType.food,
        ReminderType.sleep,
        ReminderType.exercise,
      ]) {
        await tester.pumpWidget(_app(ReminderFormScreen(type: type), base()));
        await tester.pumpAndSettle();
        expect(find.text('Time'), findsOneWidget);
        expect(find.text('Every (minutes, 15 to 120)'), findsNothing);
        expect(find.text('Days'), findsOneWidget);
      }
    });

    _test('WT-REM-01 a wrong interval and no day are refused with a '
        'message', (tester) async {
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.water), base()),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '14');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Choose 15 to 120 minutes.'), findsOneWidget);
      expect(repo.created, isEmpty);
      await tester.pump(const Duration(seconds: 10)); // the message goes
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '30');
      for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
        await tester.tap(find.widgetWithText(FilterChip, day));
      }
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Choose at least one day.'), findsOneWidget);
      expect(repo.created, isEmpty);
    });

    _test('WT-REM-07 while it saves, Save is disabled and reads Saving…; '
        'it returns to Save if the save fails', (tester) async {
      repo.holdCreate = Completer<void>();
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.sleep), base()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Saving…'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Saving…'))
            .onPressed,
        isNull,
      );
      repo.holdCreate!.complete();
      await tester.pumpAndSettle();
      expect(repo.created, hasLength(1));
    });

    _test('WT-REM-07 a refused save puts Save back', (tester) async {
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.water), base()),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '14');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Choose 15 to 120 minutes.'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Saving…'), findsNothing);
    });

    _test('WT-REM-03 without the notification permission the reminder '
        'is saved switched off, after the explanation', (tester) async {
      gateway.allowed = false;
      gateway.grantOnRequest = false;
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.food), base()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Allow reminders?'), findsOneWidget);
      expect(gateway.permissionRequests, 0);
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 1);
      expect(repo.created.single.enabled, isFalse);
    });

    _test('WT-REM-03 [Not now] never opens the system dialog and saves '
        'it off; an allowed permission saves it on', (tester) async {
      gateway.allowed = false;
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.sleep), base()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 0);
      expect(repo.created.single.enabled, isFalse);
    });

    _test('WT-REM-03 an allowed permission saves the reminder on, with no '
        'explanation', (tester) async {
      await tester.pumpWidget(
        _app(const ReminderFormScreen(type: ReminderType.sleep), base()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Allow reminders?'), findsNothing);
      expect(repo.created.single.enabled, isTrue);
    });

    _test('editing loads the reminder; Delete asks first', (tester) async {
      repo.row = reminderRow(id: 'r9', interval: 90, label: 'Sip');
      await tester.pumpWidget(
        _app(const ReminderFormScreen(reminderId: 'r9'), base()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Edit reminder'), findsOneWidget);
      expect(find.text('Sip'), findsOneWidget);
      expect(find.text('90'), findsOneWidget);
      await tester.tap(find.text('Delete reminder'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this reminder?'), findsOneWidget);
      expect(repo.deleted, isEmpty);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(repo.deleted, ['r9']);
    });
  });

  group('the Reminders list', () {
    List<Override> list(List<ReminderListItem> items) => [
      ...base(),
      remindersProvider.overrideWith((ref) => Stream.value(items)),
      preciseRemindersProvider.overrideWith((ref) async => false),
    ];

    _test('WT-REM-04 shows each reminder with its switch; a switch '
        'saves', (tester) async {
      await tester.pumpWidget(
        _app(
          const RemindersScreen(),
          list([
            ReminderListItem(reminderRow(id: 'w')),
            ReminderListItem(
              reminderRow(id: 'm', type: 'medicine', scheduleTimeId: 'st'),
              medicineName: 'Medicine A',
              medicineMinute: 480,
            ),
            ReminderListItem(
              reminderRow(
                id: 's',
                type: 'sleep',
                minute: 22 * 60,
                enabled: false,
              ),
            ),
          ]),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Water'), findsOneWidget);
      expect(
        find.text('Every 30 min, 8:00 AM to 10:00 AM · Every day'),
        findsOneWidget,
      );
      expect(find.text('Medicine A'), findsOneWidget);
      expect(find.textContaining('8:00 AM · Every day'), findsWidgets);
      expect(find.text('Bedtime'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(4)); // 3 reminders + precise
      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();
      expect(repo.switched, [('s', true)]);
    });

    _test('WT-REM-04 an empty list says so; notifications off shows '
        'the hint (EC-NOT-01)', (tester) async {
      gateway.allowed = false;
      gateway.sdk = 32; // Android 12: a block needs no "asked" (Q-96).
      await tester.pumpWidget(_app(const RemindersScreen(), list([])));
      await tester.pumpAndSettle();
      expect(find.text('No reminders yet. Tap + to add one.'), findsOneWidget);
      expect(find.textContaining('Notifications are off'), findsOneWidget);
    });

    _test('WT-REM-04 a refused switch-on shows the message', (tester) async {
      repo.refuseOn = const ReminderRefused(
        ReminderProblem.tooManyAlarms,
        count: 500,
      );
      await tester.pumpWidget(
        _app(
          const RemindersScreen(),
          list([ReminderListItem(reminderRow(id: 'w', enabled: false))]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();
      expect(find.textContaining('500 alarms'), findsOneWidget);
    });

    _test('WT-REM-06 the list shows the battery help text, also when empty, '
        'and asks no permission', (tester) async {
      await tester.pumpWidget(_app(const RemindersScreen(), list([])));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Settings → Apps → Everkept → Battery → '
          'Unrestricted',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('the names differ by phone brand'),
        findsOneWidget,
      );
      expect(gateway.permissionRequests, 0);
      expect(gateway.exactRequests, 0);
    });

    _test('WT-REM-01 the + offers the five types', (tester) async {
      await tester.pumpWidget(_app(const RemindersScreen(), list([])));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      for (final name in ['Medicine', 'Water', 'Meal', 'Bedtime', 'Exercise']) {
        expect(find.text(name), findsOneWidget);
      }
    });
  });

  group('the medicine schedule "Remind me"', () {
    Widget editor(List<ScheduleRowState> rows) => _app(
      Scaffold(
        body: SingleChildScrollView(
          child: ScheduleEditor(
            rows: rows,
            onChanged: () {},
            onAdd: () {},
            onRemove: (_) {},
          ),
        ),
      ),
      base(),
    );

    _test('WT-REM-02 the switch works for a clock time and a time of day, '
        'and is disabled with the hint for no time', (tester) async {
      final rows = [
        ScheduleRowState(const ScheduleTimeInput(minute: 480)),
        ScheduleRowState(const ScheduleTimeInput(bucket: TimeBucket.night)),
        ScheduleRowState(const ScheduleTimeInput()),
      ];
      await tester.pumpWidget(editor(rows));
      await tester.pumpAndSettle();
      final switches = find.widgetWithText(SwitchListTile, 'Remind me');
      expect(switches, findsNWidgets(3));
      expect(
        tester.widget<SwitchListTile>(switches.at(0)).onChanged,
        isNotNull,
      );
      expect(
        tester.widget<SwitchListTile>(switches.at(1)).onChanged,
        isNotNull,
      );
      expect(tester.widget<SwitchListTile>(switches.at(2)).onChanged, isNull);
      expect(
        find.text('Pick a time or a time of day to get a reminder'),
        findsOneWidget,
      );
    });

    _test('WT-REM-03 turning Remind me on explains the permission '
        'first; Allow turns it on, Not now leaves it off', (tester) async {
      gateway.allowed = false;
      final row = ScheduleRowState(const ScheduleTimeInput(minute: 480));
      await tester.pumpWidget(editor([row]));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SwitchListTile, 'Remind me'));
      await tester.pumpAndSettle();
      expect(find.text('Allow reminders?'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(row.remind, isFalse);
      expect(gateway.permissionRequests, 0);

      await tester.tap(find.widgetWithText(SwitchListTile, 'Remind me'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 1);
      expect(row.remind, isTrue);
      expect(row.input.remind, isTrue);
    });

    _test('WT-REM-02 the row keeps its id and changing it to a bucket '
        'turns Remind me off', (tester) async {
      final row = ScheduleRowState(
        const ScheduleTimeInput(id: 'st1', minute: 480, remind: true),
      );
      expect(row.input.id, 'st1');
      expect(row.input.remind, isTrue);
      await tester.pumpWidget(editor([row]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Time of day'));
      await tester.pumpAndSettle();
      expect(row.remind, isFalse);
      expect(row.input.id, 'st1');
      expect(row.input.remind, isFalse);
    });
  });

  _test('WT-A11Y-REM at 200 % text: the water form has no overflow, tap '
      'targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    await tester.pumpWidget(
      _app(const ReminderFormScreen(type: ReminderType.water), base()),
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
  });
}
