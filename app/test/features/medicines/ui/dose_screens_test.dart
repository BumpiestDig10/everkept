import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/providers.dart';
import 'package:health_journal/features/medicines/ui/dose_detail_screen.dart';
import 'package:health_journal/features/medicines/ui/dose_form_screen.dart';
import 'package:health_journal/features/medicines/ui/medicine_detail_screen.dart';
import 'package:health_journal/features/medicines/ui/medicines_screen.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_medicines_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';
import '../../attachments/attachment_test_support.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);
final ZoneRef _ist = ZoneRef.iana('Asia/Kolkata');

GoRouter _router() => GoRouter(
  initialLocation: '/start',
  routes: [
    GoRoute(
      path: '/start',
      builder: (context, state) => const Scaffold(body: Text('start page')),
    ),
    GoRoute(
      path: '/records/medicines',
      builder: (context, state) => const MedicinesScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              MedicineDetailScreen(medicineId: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/records/doses/new',
      builder: (context, state) => DoseFormScreen(
        medicineId: state.uri.queryParameters['medicine'],
        now: state.uri.queryParameters['now'] == '1',
      ),
    ),
    GoRoute(
      path: '/records/doses/:id',
      builder: (context, state) =>
          DoseDetailScreen(doseId: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'edit',
          builder: (context, state) =>
              DoseFormScreen(doseId: state.pathParameters['id']),
        ),
      ],
    ),
    GoRoute(
      path: '/attachments/:id',
      builder: (context, state) => const Scaffold(body: Text('viewer')),
    ),
  ],
);

Medicine _medicine(
  String id,
  String name, {
  MedicineInput? content,
  String profileId = 'p1',
}) => Medicine(
  id: id,
  profileId: profileId,
  content: content ?? MedicineInput(name: name, strength: '650 mg'),
  createdUtcMs: 1000,
  updatedUtcMs: 1000,
);

const Map<String, String> _names = {
  'm1': 'Medicine A 650 mg',
  'm2': 'Medicine B 650 mg',
};

FakeMedicinesRepository _meds([MedicineInput? first]) =>
    FakeMedicinesRepository(
      initial: [
        _medicine('m1', 'Medicine A', content: first),
        _medicine('m2', 'Medicine B'),
      ],
    );

class _H {
  _H(this.meds, this.doses);

  final FakeMedicinesRepository meds;
  final FakeDosesRepository doses;
}

Future<_H> _pump(
  WidgetTester tester, {
  FakeMedicinesRepository? meds,
  FakeDosesRepository? doses,
  String location = '/records/doses/new',
  Size size = const Size(360, 3200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final m = meds ?? _meds();
  final d = doses ?? FakeDosesRepository(medicines: m, medicineNames: _names);
  final router = _router();
  final service = AttachmentService(
    picker: FakeAttachmentPicker(),
    guard: ExternalActivityGuard(),
    clock: FakeClock(_now),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        medicinesRepositoryProvider.overrideWithValue(m),
        dosesRepositoryProvider.overrideWithValue(d),
        profilesRepositoryProvider.overrideWithValue(
          FakeProfilesRepository(const [
            Profile(id: 'p1', name: 'Test Person'),
          ]),
        ),
        labelsRepositoryProvider.overrideWithValue(FakeLabelsRepository()),
        clockProvider.overrideWithValue(FakeClock(_now)),
        displayZoneProvider.overrideWith(_FixedZone.new),
        use24HourProvider.overrideWith((ref) => Stream.value(false)),
        attachmentServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp.router(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(router.push(location));
  await tester.pumpAndSettle();
  return _H(m, d);
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

/// Adds an item and picks [name] in the medicine drop-down of the last item.
Future<void> _addItem(WidgetTester tester, [String? name]) async {
  await tester.tap(find.text('Add a medicine'));
  await tester.pumpAndSettle();
  if (name == null) return;
  await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Dose _dose(
  String id, {
  DoseInput content = const DoseInput(),
  List<String?> itemNames = const [],
  List<List<DoseReplaced>> itemReplaced = const [],
}) => Dose(
  id: id,
  profileId: 'p1',
  content: content,
  createdUtcMs: 1000,
  updatedUtcMs: 1000,
  itemNames: itemNames,
  itemReplaced: itemReplaced,
);

void main() {
  group('WT-DOSE-01 pick medicines and save', () {
    testWidgets('an empty dose is saved (D-40) and listed as "Took medicine '
        '(not specified)"', (tester) async {
      final h = await _pump(tester, location: '/records/medicines');
      await tester.tap(find.text('Doses'));
      await tester.pumpAndSettle();
      expect(find.text('No doses logged yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Log a dose'));
      await tester.pumpAndSettle();
      expect(find.text('New medicine dose'), findsOneWidget);
      await _save(tester);
      expect(h.doses.doses.single.content.isEmpty, isTrue);
      expect(find.text('Took medicine (not specified)'), findsOneWidget);
    });

    testWidgets('a dose with a picked medicine, amount and time is saved', (
      tester,
    ) async {
      final h = await _pump(tester);
      await _addItem(tester, 'Medicine A 650 mg');
      await tester.enterText(
        find.widgetWithText(TextField, 'Amount taken'),
        '1 tablet',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes'),
        'With water',
      );
      await _save(tester);
      final c = h.doses.doses.single.content;
      expect(c.items.single.medicineId, 'm1');
      expect(c.items.single.amount, '1 tablet');
      expect(c.items.single.actualFoodRelation, isNull);
      expect(c.isSubstitution, isFalse);
      expect(c.notes, 'With water');
      expect(c.start, isNull);
    });

    testWidgets('the picker lists only this profile\'s medicines that are not '
        'in the bin (EC-MED-03)', (tester) async {
      final meds = _meds();
      await meds.softDelete('m2');
      await _pump(tester, meds: meds);
      await _addItem(tester);
      await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
      await tester.pumpAndSettle();
      expect(find.text('Medicine A 650 mg'), findsWidgets);
      expect(find.text('Medicine B 650 mg'), findsNothing);
    });

    testWidgets('a medicine in the bin stays selected on an old dose as "A '
        'medicine in Recently deleted" (Q-42)', (tester) async {
      final meds = _meds();
      await meds.softDelete('m2');
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: const DoseInput(items: [DoseItemInput(medicineId: 'm2')]),
            itemNames: ['Medicine B 650 mg'],
          ),
        ],
      );
      await _pump(
        tester,
        meds: meds,
        doses: doses,
        location: '/records/doses/d1/edit',
      );
      expect(find.text('A medicine in Recently deleted'), findsOneWidget);
      await _save(tester);
      expect(doses.doses.single.content.items.single.medicineId, 'm2');
    });

    testWidgets('a dose can be edited: items removed and times kept', (
      tester,
    ) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: DoseInput(
              start: EventTime.approx(
                localDate: '2026-11-16',
                minute: 525,
                zone: _ist,
              ),
              items: const [
                DoseItemInput(medicineId: 'm1', amount: '1'),
                DoseItemInput(medicineId: 'm2'),
              ],
            ),
            itemNames: ['Medicine A 650 mg', 'Medicine B 650 mg'],
          ),
        ],
      );
      await _pump(tester, doses: doses, location: '/records/doses/d1/edit');
      expect(find.text('Edit medicine dose'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove this medicine').last);
      await tester.pumpAndSettle();
      await _save(tester);
      final c = doses.doses.single.content;
      expect(c.items.map((i) => i.medicineId), ['m1']);
      expect(c.start!.minute, 525);
    });
  });

  group('WT-DOSE-02 inline "+ New medicine"', () {
    Future<void> makeNew(WidgetTester tester) async {
      await tester.tap(find.text('New medicine').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Medicine name'),
        'Medicine C',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Strength'),
        '5 mg',
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Syrup'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
    }

    testWidgets('a new medicine is picked for the item and created with the '
        'dose on Save, with its form and strength', (tester) async {
      final meds = FakeMedicinesRepository();
      final h = await _pump(tester, meds: meds);
      await _addItem(tester);
      await makeNew(tester);
      expect(find.text('Medicine C 5 mg'), findsOneWidget);
      expect(meds.medicines, isEmpty);

      await _save(tester);
      final created = meds.medicines.single;
      expect(created.content.name, 'Medicine C');
      expect(created.content.strength, '5 mg');
      expect(created.content.form, MedicineForm.syrup);
      expect(created.profileId, 'p1');
      final dose = h.doses.doses.single;
      expect(dose.content.items.single.medicineId, created.id);
      expect(dose.itemNames, ['Medicine C 5 mg']);
    });

    testWidgets('an empty quick form still makes an unnamed medicine on '
        'Save, and Cancel makes nothing', (tester) async {
      final meds = FakeMedicinesRepository();
      await _pump(tester, meds: meds);
      await _addItem(tester);
      await tester.tap(find.text('New medicine').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New medicine').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(meds.medicines, isEmpty);
      await _save(tester);
      expect(meds.medicines.single.content.isEmpty, isTrue);
    });
  });

  group('WT-DOSE-06 a new medicine lives only in the form (Q-43)', () {
    Future<void> makeNew(WidgetTester tester) async {
      await tester.tap(find.text('New medicine').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Medicine name'),
        'Medicine C',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
    }

    testWidgets('it is offered in the pickers of the other items, not in the '
        'medicines list before Save', (tester) async {
      final meds = _meds();
      await _pump(tester, meds: meds);
      await _addItem(tester);
      await makeNew(tester);
      await _addItem(tester);
      await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
      await tester.pumpAndSettle();
      expect(find.text('Medicine C'), findsWidgets);
      await tester.tap(find.text('Medicine C').last);
      await tester.pumpAndSettle();
      expect(meds.medicines.map((m) => m.content.name), [
        'Medicine A',
        'Medicine B',
      ]);
    });

    testWidgets('two items using it create it once, linked to both', (
      tester,
    ) async {
      final meds = FakeMedicinesRepository();
      final h = await _pump(tester, meds: meds);
      await _addItem(tester);
      await makeNew(tester);
      await _addItem(tester);
      await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Medicine C').last);
      await tester.pumpAndSettle();
      await _save(tester);
      expect(meds.medicines, hasLength(1));
      final items = h.doses.doses.single.content.items;
      expect(
        items.map((i) => i.medicineId),
        everyElement(meds.medicines.single.id),
      );
    });

    testWidgets('"Discard changes" drops it: no medicine and no dose', (
      tester,
    ) async {
      final meds = FakeMedicinesRepository();
      final h = await _pump(tester, meds: meds);
      await _addItem(tester);
      await makeNew(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(meds.medicines, isEmpty);
      expect(h.doses.doses, isEmpty);
    });

    testWidgets('an item removed before Save leaves no medicine behind', (
      tester,
    ) async {
      final meds = FakeMedicinesRepository();
      await _pump(tester, meds: meds);
      await _addItem(tester);
      await makeNew(tester);
      await tester.tap(find.byTooltip('Remove this medicine'));
      await tester.pumpAndSettle();
      await _save(tester);
      expect(meds.medicines, isEmpty);
    });
  });

  group('WT-DOSE-03 substitution (per item, owner Q-44)', () {
    testWidgets('B instead of A: ticking a substitute shows that item\'s '
        '"Instead of" and the medicine is picked', (tester) async {
      final h = await _pump(tester);
      await _addItem(tester, 'Medicine B 650 mg');
      expect(find.text('Instead of'), findsNothing);
      await tester.tap(find.text('This is a substitute'));
      await tester.pumpAndSettle();
      expect(find.text('Instead of'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilterChip, 'Medicine A 650 mg'));
      await tester.pumpAndSettle();
      await _save(tester);

      final c = h.doses.doses.single.content;
      expect(c.isSubstitution, isTrue);
      expect(c.items.single.isSubstitute, isTrue);
      expect(c.items.single.replacedMedicineIds, ['m1']);
    });

    testWidgets('a ticked item with nothing else is saved ("substitute, not '
        'specified") and the detail says "Medicine not specified"', (
      tester,
    ) async {
      final h = await _pump(tester);
      await _addItem(tester);
      await tester.tap(find.text('This is a substitute'));
      await tester.pumpAndSettle();
      await _save(tester);
      final dose = h.doses.doses.single;
      expect(dose.content.isSubstitution, isTrue);
      expect(dose.content.items.single.medicineId, isNull);
      expect(dose.itemNames, [null]);
    });

    testWidgets('the list and the detail say "instead of" after the item it '
        'belongs to', (tester) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: const DoseInput(
              items: [
                DoseItemInput(
                  medicineId: 'm2',
                  isSubstitute: true,
                  replacedMedicineIds: ['m1'],
                ),
              ],
            ),
            itemNames: ['Medicine B 650 mg'],
            itemReplaced: const [
              [DoseReplaced(medicineId: 'm1', name: 'Medicine A 650 mg')],
            ],
          ),
        ],
      );
      await _pump(tester, doses: doses, location: '/records/doses/d1');
      expect(
        find.text(
          'Medicine B 650 mg · substitute · instead of: Medicine A 650 mg',
        ),
        findsOneWidget,
      );
    });
  });

  group('WT-DOSE-08 "Instead of" belongs to each item (Q-44)', () {
    testWidgets('there is no dose-wide switch and no old text', (tester) async {
      await _pump(tester);
      await _addItem(tester, 'Medicine B 650 mg');
      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.text('Taken instead of a prescribed medicine'), findsNothing);
    });

    testWidgets('an item\'s list never offers its own medicine; changing the '
        'item\'s medicine to one already chosen removes it there', (
      tester,
    ) async {
      final h = await _pump(tester);
      await _addItem(tester, 'Medicine B 650 mg');
      await tester.tap(find.text('This is a substitute'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(FilterChip, 'Medicine B 650 mg'),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Medicine A 650 mg'));
      await tester.pumpAndSettle();
      // Change the item's medicine to A: A leaves the list, B is offered.
      await tester.tap(find.byType(DropdownButtonFormField<String?>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Medicine A 650 mg').last);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(FilterChip, 'Medicine A 650 mg'),
        findsNothing,
      );
      expect(
        tester
            .widget<FilterChip>(
              find.widgetWithText(FilterChip, 'Medicine B 650 mg'),
            )
            .selected,
        isFalse,
      );
      await _save(tester);
      final item = h.doses.doses.single.content.items.single;
      expect(item.medicineId, 'm1');
      expect(item.replacedMedicineIds, isEmpty);
    });

    testWidgets('unticking hides and clears the list', (tester) async {
      final h = await _pump(tester);
      await _addItem(tester, 'Medicine B 650 mg');
      await tester.tap(find.text('This is a substitute'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Medicine A 650 mg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('This is a substitute'));
      await tester.pumpAndSettle();
      expect(find.text('Instead of'), findsNothing);
      await _save(tester);
      final c = h.doses.doses.single.content;
      expect(c.isSubstitution, isFalse);
      expect(c.items.single.replacedMedicineIds, isEmpty);
    });

    testWidgets('two items keep separate lists', (tester) async {
      final h = await _pump(
        tester,
        meds: FakeMedicinesRepository(
          initial: [
            _medicine('m1', 'Medicine A'),
            _medicine('m2', 'Medicine B'),
            _medicine('m3', 'Medicine C'),
            _medicine('m4', 'Medicine D'),
          ],
        ),
        doses: FakeDosesRepository(
          medicineNames: const {
            'm1': 'Medicine A 650 mg',
            'm2': 'Medicine B 650 mg',
            'm3': 'Medicine C 650 mg',
            'm4': 'Medicine D 650 mg',
          },
        ),
      );
      await _addItem(tester, 'Medicine B 650 mg');
      await tester.tap(find.text('This is a substitute'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Medicine A 650 mg'));
      await tester.pumpAndSettle();
      await _addItem(tester, 'Medicine D 650 mg');
      await tester.tap(find.text('This is a substitute').last);
      await tester.pumpAndSettle();
      // Only the second item's list offers C and not D; the first item's
      // chips are separate widgets and keep their own choice.
      final chipsOfC = find.widgetWithText(FilterChip, 'Medicine C 650 mg');
      await tester.tap(chipsOfC.last);
      await tester.pumpAndSettle();
      await _save(tester);
      final items = h.doses.doses.single.content.items;
      expect(items[0].replacedMedicineIds, ['m1']);
      expect(items[1].replacedMedicineIds, ['m3']);
    });

    testWidgets('the detail shows each substitute item\'s own "instead of" '
        'and "Medicine not specified", never "(deleted)", for an item with no '
        'medicine', (tester) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: const DoseInput(
              items: [
                DoseItemInput(
                  medicineId: 'm2',
                  isSubstitute: true,
                  replacedMedicineIds: ['m1'],
                ),
                DoseItemInput(isSubstitute: true, amount: '2'),
                DoseItemInput(nameSnapshot: 'Medicine Z 5 mg'),
              ],
            ),
            itemNames: ['Medicine B 650 mg', null, 'Medicine Z 5 mg'],
            itemReplaced: const [
              [DoseReplaced(medicineId: 'm1', name: 'Medicine A 650 mg')],
              [],
              [],
            ],
          ),
        ],
      );
      await _pump(tester, doses: doses, location: '/records/doses/d1');
      expect(
        find.text(
          'Medicine B 650 mg · substitute · instead of: Medicine A 650 mg',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Medicine not specified · 2 · substitute'),
        findsOneWidget,
      );
      expect(find.text('Medicine Z 5 mg (deleted)'), findsOneWidget);
      expect(
        find.textContaining('Medicine not specified (deleted)'),
        findsNothing,
      );
    });
  });

  group('WT-DOSE-04 "Log a dose now"', () {
    testWidgets('the medicine detail button opens a dose with that medicine '
        'and the current minute', (tester) async {
      final h = await _pump(tester, location: '/records/medicines/m1');
      await tester.tap(find.text('Log a dose now'));
      await tester.pumpAndSettle();
      expect(find.text('New medicine dose'), findsOneWidget);
      expect(find.text('Medicine A 650 mg'), findsWidgets);
      expect(find.textContaining('10:00 AM'), findsOneWidget);
      await _save(tester);
      final c = h.doses.doses.single.content;
      expect(c.items.single.medicineId, 'm1');
      expect(c.start!.kind, EventTimeKind.approx);
      expect(c.start!.localDate, '2026-11-17');
      expect(c.start!.minute, 600);
    });
  });

  group('WT-DOSE-05 food-relation warning (PD-28)', () {
    const scheduled = MedicineInput(
      name: 'Medicine A',
      strength: '650 mg',
      schedule: [
        ScheduleTimeInput(minute: 480, foodRelation: FoodRelation.afterFood),
        ScheduleTimeInput(
          bucket: TimeBucket.night,
          foodRelation: FoodRelation.beforeFood,
        ),
      ],
    );
    const warning =
        "⚠ Medicine A 650 mg: doctor's instruction: after food (~8:00 AM), "
        'before food (night)';

    testWidgets('it lists the instructions, is not highlighted and pre-fills '
        'nothing', (tester) async {
      await _pump(
        tester,
        meds: _meds(scheduled),
        location: '/records/doses/new?medicine=m1',
      );
      expect(find.text(warning), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(warning)).style?.fontWeight,
        isNot(FontWeight.bold),
      );
      for (final relation in [
        'Before food',
        'After food',
        'Empty stomach',
        'No instruction',
      ]) {
        expect(
          tester
              .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, relation))
              .selected,
          isFalse,
          reason: relation,
        );
      }
    });

    testWidgets('a different actual relation highlights it and saving still '
        'works', (tester) async {
      final h = await _pump(
        tester,
        meds: _meds(scheduled),
        location: '/records/doses/new?medicine=m1',
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Empty stomach'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text(warning)).style?.fontWeight,
        FontWeight.bold,
      );
      await _save(tester);
      expect(
        h.doses.doses.single.content.items.single.actualFoodRelation,
        FoodRelation.emptyStomach,
      );
    });

    testWidgets('an actual relation equal to an instruction does not '
        'highlight', (tester) async {
      await _pump(
        tester,
        meds: _meds(scheduled),
        location: '/records/doses/new?medicine=m1',
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'After food'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text(warning)).style?.fontWeight,
        isNot(FontWeight.bold),
      );
    });

    testWidgets('a medicine without food instructions shows no warning', (
      tester,
    ) async {
      await _pump(tester, location: '/records/doses/new?medicine=m1');
      expect(find.textContaining('⚠'), findsNothing);
    });
  });

  group('detail and records in Recently deleted (Q-42, EC-MED-02)', () {
    testWidgets('the dose detail shows items, amounts, a deleted medicine\'s '
        'name and opens a visible medicine', (tester) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: DoseInput(
              start: EventTime.approx(
                localDate: '2026-11-16',
                minute: 525,
                zone: _ist,
              ),
              notes: 'After lunch',
              items: const [
                DoseItemInput(
                  medicineId: 'm1',
                  amount: '1 tablet',
                  actualFoodRelation: FoodRelation.afterFood,
                ),
                DoseItemInput(nameSnapshot: 'Medicine Z 5 mg'),
              ],
            ),
            itemNames: ['Medicine A 650 mg', 'Medicine Z 5 mg'],
          ),
        ],
      );
      await _pump(tester, doses: doses, location: '/records/doses/d1');
      expect(
        find.text('Medicine A 650 mg · 1 tablet · After food'),
        findsOneWidget,
      );
      expect(find.text('Medicine Z 5 mg (deleted)'), findsOneWidget);
      expect(find.text('After lunch'), findsOneWidget);
      expect(find.textContaining('~8:45 AM'), findsOneWidget);
      await tester.tap(find.text('Medicine A 650 mg · 1 tablet · After food'));
      await tester.pumpAndSettle();
      expect(find.text('Medicine'), findsOneWidget);
    });

    testWidgets('a dose in the bin says so and has no [Edit] or [Delete]', (
      tester,
    ) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [_dose('d1')],
      );
      await doses.softDelete('d1');
      await _pump(tester, doses: doses, location: '/records/doses/d1');
      expect(find.text('This record is in Recently deleted.'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a dose can be deleted after asking', (tester) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [_dose('d1')],
      );
      await _pump(tester, doses: doses, location: '/records/doses/d1');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(doses.deleted, isEmpty);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await tester.pumpAndSettle();
      expect(doses.deleted, {'d1'});
    });

    testWidgets('editing keeps the name of an erased medicine and an erased '
        'replaced medicine (EC-MED-02)', (tester) async {
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: const DoseInput(
              items: [
                DoseItemInput(
                  nameSnapshot: 'Medicine Z 5 mg',
                  isSubstitute: true,
                  erasedReplacedNames: ['Medicine Y'],
                ),
              ],
            ),
            itemNames: ['Medicine Z 5 mg'],
            itemReplaced: const [
              [DoseReplaced(name: 'Medicine Y')],
            ],
          ),
        ],
      );
      await _pump(tester, doses: doses, location: '/records/doses/d1/edit');
      await _save(tester);
      final dose = doses.doses.single;
      expect(dose.itemNames, ['Medicine Z 5 mg']);
      expect(dose.itemReplaced.single.single.name, 'Medicine Y');
      expect(dose.content.isSubstitution, isTrue);
    });

    testWidgets('a medicine in the bin opens read-only: no [Edit], [Delete] '
        'or [Log a dose now]', (tester) async {
      final meds = _meds();
      await meds.softDelete('m1');
      await _pump(tester, meds: meds, location: '/records/medicines/m1');
      expect(find.text('This record is in Recently deleted.'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Log a dose now'), findsNothing);
    });

    testWidgets('WT-DOSE-07 a dose item whose medicine is in the bin shows '
        '"(in Recently deleted)" and opens nothing; an erased one shows '
        '"(deleted)"; a normal one opens the medicine', (tester) async {
      final meds = _meds();
      await meds.softDelete('m1');
      final doses = FakeDosesRepository(
        medicineNames: _names,
        initial: [
          _dose(
            'd1',
            content: const DoseInput(
              items: [
                DoseItemInput(medicineId: 'm1', amount: '1'),
                DoseItemInput(medicineId: 'm2'),
                DoseItemInput(nameSnapshot: 'Medicine Z 5 mg'),
              ],
            ),
            itemNames: [
              'Medicine A 650 mg',
              'Medicine B 650 mg',
              'Medicine Z 5 mg',
            ],
          ),
        ],
      );
      await _pump(
        tester,
        meds: meds,
        doses: doses,
        location: '/records/doses/d1',
      );
      final binned = find.text('Medicine A 650 mg (in Recently deleted) · 1');
      expect(binned, findsOneWidget);
      expect(find.text('Medicine Z 5 mg (deleted)'), findsOneWidget);
      await tester.tap(binned);
      await tester.pumpAndSettle();
      expect(find.text('Medicine dose'), findsOneWidget);
      await tester.tap(find.text('Medicine B 650 mg'));
      await tester.pumpAndSettle();
      expect(find.text('Medicine'), findsOneWidget);
    });
  });

  group('WT-A11Y-5B text size 200 % on a 360-wide screen (Q-39), doses', () {
    final doses = FakeDosesRepository(
      medicineNames: _names,
      initial: [
        _dose(
          'd1',
          content: DoseInput(
            start: EventTime.approx(
              localDate: '2026-11-16',
              minute: 525,
              zone: _ist,
            ),
            notes: 'Some notes for the doctor. ' * 8,
            items: const [
              DoseItemInput(
                medicineId: 'm1',
                amount: 'two and a half tablets with water',
                actualFoodRelation: FoodRelation.afterFood,
                isSubstitute: true,
                replacedMedicineIds: ['m2'],
              ),
              DoseItemInput(medicineId: 'm2', amount: '1'),
            ],
          ),
          itemNames: ['Medicine A 650 mg', 'Medicine B 650 mg'],
          itemReplaced: const [
            [DoseReplaced(medicineId: 'm2', name: 'Medicine B 650 mg')],
            [],
          ],
        ),
      ],
    );
    const scheduled = MedicineInput(
      name: 'Medicine A with a very long name',
      strength: '650 mg',
      schedule: [
        ScheduleTimeInput(minute: 480, foodRelation: FoodRelation.afterFood),
        ScheduleTimeInput(
          bucket: TimeBucket.night,
          foodRelation: FoodRelation.beforeFood,
        ),
      ],
    );

    Future<void> scrollTo(WidgetTester tester, Finder target) async {
      for (var i = 0; i < 60 && target.evaluate().isEmpty; i++) {
        await tester.dragFrom(const Offset(4, 500), const Offset(0, -300));
        await tester.pump();
      }
      expect(target, findsOneWidget);
    }

    testWidgets('the form with every section filled has no overflow and '
        'every control is reachable', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _pump(
        tester,
        meds: _meds(scheduled),
        doses: doses,
        location: '/records/doses/d1/edit',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      await scrollTo(tester, find.text('Instead of'));
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.text('Add a medicine'));
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.text('Add'));
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.widgetWithText(TextField, 'Notes'));
      expect(tester.takeException(), isNull);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('the detail screen has no overflow and its buttons and '
        'sections are reachable', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _pump(
        tester,
        doses: doses,
        location: '/records/doses/d1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await scrollTo(tester, find.text('Some notes for the doctor. ' * 8));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the medicine detail with the new button has no overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _pump(
        tester,
        meds: _meds(scheduled),
        location: '/records/medicines/m1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Log a dose now'), findsOneWidget);
    });
  });
}
