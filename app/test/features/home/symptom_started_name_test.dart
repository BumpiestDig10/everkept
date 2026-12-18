import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/home/ui/today_tab.dart';
import 'package:health_journal/features/symptoms/providers.dart';
import 'package:health_journal/features/timers/ui/running_timers_section.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';
import '../../helpers/fake_symptoms_repository.dart';
import '../../helpers/wait_until.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late TestDb t;

  setUp(() async {
    t = await TestDb.create();
  });
  tearDown(() => t.dispose());

  // The real timer service, database and providers on the Today tab. With
  // [failingNames] the symptoms repository is a fake whose setDescription
  // throws (the symptom itself is still started by the real service).
  Future<void> pump(WidgetTester tester, {bool failingNames = false}) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await addProfile(t.db, 'p1');
      await t.db.settingsDao.set('active_profile_id', 'p1');
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          if (failingNames)
            symptomsRepositoryProvider.overrideWithValue(
              FakeSymptomsRepository()..failSetDescription = StateError('x'),
            ),
          clockProvider.overrideWithValue(
            FakeClock(DateTime.utc(2026, 11, 17, 4, 30)),
          ),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TodayTab(runningTimers: RunningTimersSection(popups: true)),
          ),
        ),
      ),
    );
    await pumpUntil(tester, find.text('Symptom started now'));
  }

  Future<List<Map<String, Object?>>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final result = await t.db
            .customSelect(
              'SELECT description, is_ongoing, body_area, start_kind, '
              'end_kind FROM symptoms',
            )
            .get();
        return [for (final r in result) r.data];
      }))!;

  const dialogTitle = 'Symptom started · ~10:00 AM IST';
  const fieldLabel = 'What did you notice?';

  Future<void> startSymptom(WidgetTester tester) async {
    await tester.tap(find.text('Symptom started now'));
    await pumpUntil(tester, find.text(dialogTitle));
  }

  testWidgets('WT-SYM-07 the symptom is saved and running before the dialog '
      'shows; the dialog has the field and [Skip] [Save], and no "Symptom '
      'started" pop-up', (tester) async {
    await pump(tester);
    await startSymptom(tester);
    expect(find.text(dialogTitle), findsOneWidget);
    expect(find.widgetWithText(TextField, fieldLabel), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.textContaining('Symptom started:'), findsNothing);
    final saved = await rows(tester);
    expect(saved, hasLength(1));
    expect(saved.single['is_ongoing'], 1);
    expect(saved.single['description'], isNull);
    expect(saved.single['start_kind'], 'live');
    await tester.tap(find.text('Skip'));
    await pumpUntilGone(tester, find.text(dialogTitle));
    await _finish(tester);
  });

  testWidgets('WT-SYM-07 [Save] with "Headache" sets only the description; '
      'the banner shows [Restart Headache]', (tester) async {
    await pump(tester);
    await startSymptom(tester);
    await tester.enterText(
      find.widgetWithText(TextField, fieldLabel),
      '  Headache ',
    );
    await tester.tap(find.text('Save'));
    await pumpUntil(tester, find.text('Restart Headache'));
    final saved = (await rows(tester)).single;
    expect(saved['description'], 'Headache');
    expect(saved['is_ongoing'], 1);
    expect(saved['body_area'], isNull);
    expect(saved['start_kind'], 'live');
    expect(saved['end_kind'], isNull);
    expect(find.text('Restart Headache'), findsOneWidget);
    expect(find.text('It went away now'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-SYM-07 [Skip] leaves it unnamed and running', (tester) async {
    await pump(tester);
    await startSymptom(tester);
    await tester.tap(find.text('Skip'));
    await pumpUntilGone(tester, find.text(dialogTitle));
    await pumpUntil(tester, find.text('Restart Symptom'));
    expect((await rows(tester)).single['description'], isNull);
    expect(find.text('Restart Symptom'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('WT-SYM-07 Back and a tap outside leave it unnamed', (
    tester,
  ) async {
    await pump(tester);
    await startSymptom(tester);
    await tester.enterText(find.widgetWithText(TextField, fieldLabel), 'x');
    await tester.binding.handlePopRoute();
    await pumpUntilGone(tester, find.text(dialogTitle));
    expect(find.text(dialogTitle), findsNothing);
    expect((await rows(tester)).single['description'], isNull);

    await tester.tap(find.text('Symptom started now'));
    await pumpUntil(tester, find.text(dialogTitle));
    expect(find.text(dialogTitle), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    await pumpUntilGone(tester, find.text(dialogTitle));
    expect(find.text(dialogTitle), findsNothing);
    final all = await rows(tester);
    expect(all, hasLength(2));
    expect(all.every((r) => r['description'] == null), isTrue);
    expect(all.every((r) => r['is_ongoing'] == 1), isTrue);
    await _finish(tester);
  });

  testWidgets('WT-SYM-07 [Save] with an empty or only-spaces field leaves it '
      'unnamed', (tester) async {
    await pump(tester);
    await startSymptom(tester);
    await tester.tap(find.text('Save'));
    await pumpUntilGone(tester, find.text(dialogTitle));
    expect((await rows(tester)).single['description'], isNull);

    await tester.tap(find.text('Symptom started now'));
    await pumpUntil(tester, find.text(dialogTitle));
    await tester.enterText(find.widgetWithText(TextField, fieldLabel), '   ');
    await tester.tap(find.text('Save'));
    await pumpUntilGone(tester, find.text(dialogTitle));
    expect((await rows(tester)).every((r) => r['description'] == null), isTrue);
    await _finish(tester);
  });

  testWidgets('WT-SYM-07 more than 2000 characters is refused as in the '
      'form; 2000 is saved', (tester) async {
    await pump(tester);
    await startSymptom(tester);
    final field = find.widgetWithText(TextField, fieldLabel);
    await tester.enterText(field, 'a' * 2001);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('This text is too long.'), findsOneWidget);
    expect(find.text(dialogTitle), findsOneWidget);
    expect((await rows(tester)).single['description'], isNull);

    await tester.enterText(field, 'a' * 2000);
    await tester.tap(find.text('Save'));
    await pumpUntilGone(tester, find.text(dialogTitle));
    expect(((await rows(tester)).single['description'] as String).length, 2000);
    await _finish(tester);
  });

  testWidgets('WT-SYM-07 a failing save shows the generic error and the '
      'symptom stays running, unnamed', (tester) async {
    await pump(tester, failingNames: true);
    await startSymptom(tester);
    await tester.enterText(find.widgetWithText(TextField, fieldLabel), 'x');
    await tester.tap(find.text('Save'));
    await pumpUntil(
      tester,
      find.text('Something went wrong. Your data was not changed.'),
    );
    expect(
      find.text('Something went wrong. Your data was not changed.'),
      findsOneWidget,
    );
    final saved = (await rows(tester)).single;
    expect(saved['is_ongoing'], 1);
    expect(saved['description'], isNull);
    await _finish(tester);
  });
}
