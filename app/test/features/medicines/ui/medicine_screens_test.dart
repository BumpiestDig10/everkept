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
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/doctor_visits/providers.dart';
import 'package:health_journal/features/doctor_visits/ui/visit_detail_screen.dart';
import 'package:health_journal/features/labels/domain/label.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/providers.dart';
import 'package:health_journal/features/medicines/ui/medicine_detail_screen.dart';
import 'package:health_journal/features/medicines/ui/medicine_form_screen.dart';
import 'package:health_journal/features/medicines/ui/medicines_screen.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/a11y_checks.dart';
import '../../../helpers/fake_doctor_visits_repository.dart';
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

class _Harness {
  _Harness(this.meds, this.picker);

  final FakeMedicinesRepository meds;
  final FakeAttachmentPicker picker;
}

GoRouter _router(String location) => GoRouter(
  initialLocation: location,
  routes: [
    GoRoute(
      path: '/start',
      builder: (context, state) => const Scaffold(body: Text('start page')),
    ),
    GoRoute(
      path: '/records/visits/:id',
      builder: (context, state) =>
          VisitDetailScreen(visitId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/records/medicines',
      builder: (context, state) => const MedicinesScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => MedicineFormScreen(
            linkVisitId: state.uri.queryParameters['visit'],
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              MedicineDetailScreen(medicineId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  MedicineFormScreen(medicineId: state.pathParameters['id']),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/attachments/:id',
      builder: (context, state) => const Scaffold(body: Text('viewer')),
    ),
  ],
);

Future<_Harness> _pump(
  WidgetTester tester, {
  FakeMedicinesRepository? meds,
  FakeDoctorVisitsRepository? visits,
  FakeDosesRepository? doses,
  List<Label> labels = const [],
  String location = '/records/medicines',
  Size size = const Size(360, 3200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final medicines = meds ?? FakeMedicinesRepository();
  final picker = FakeAttachmentPicker();
  final service = AttachmentService(
    picker: picker,
    guard: ExternalActivityGuard(),
    clock: FakeClock(_now),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        medicinesRepositoryProvider.overrideWithValue(medicines),
        dosesRepositoryProvider.overrideWithValue(
          doses ?? FakeDosesRepository(),
        ),
        doctorVisitsRepositoryProvider.overrideWithValue(
          visits ?? FakeDoctorVisitsRepository(),
        ),
        profilesRepositoryProvider.overrideWithValue(
          FakeProfilesRepository(const [
            Profile(id: 'p1', name: 'Test Person'),
          ]),
        ),
        labelsRepositoryProvider.overrideWithValue(
          FakeLabelsRepository(labels),
        ),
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
        routerConfig: _router(location),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(medicines, picker);
}

Medicine _medicine(
  String id, {
  MedicineInput content = const MedicineInput(),
  String profileId = 'p1',
}) => Medicine(
  id: id,
  profileId: profileId,
  content: content,
  createdUtcMs: 1000,
  updatedUtcMs: 1000,
);

Finder _field(String label) =>
    find.widgetWithText(TextField, label, skipOffstage: false);

Finder _chip(String text) => find.widgetWithText(ChoiceChip, text);

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

Future<void> _add(WidgetTester tester, String source) async {
  await tester.tap(find.text('Add').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(source));
  await tester.pumpAndSettle();
}

void main() {
  group('WT-MED-01 form', () {
    testWidgets('an empty medicine is saved (D-40) and listed as "Unnamed '
        'medicine"', (tester) async {
      final h = await _pump(tester);
      expect(find.text('No medicines yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Add medicine'));
      await tester.pumpAndSettle();
      expect(find.text('New medicine'), findsOneWidget);
      await _save(tester);

      expect(h.meds.medicines, hasLength(1));
      final c = h.meds.medicines.single.content;
      expect(c.isEmpty, isTrue);
      expect(c.status, MedicineStatus.active);
      expect(h.meds.medicines.single.profileId, 'p1');
      expect(find.text('Unnamed medicine'), findsOneWidget);
    });

    testWidgets('a filled form is saved with every field', (tester) async {
      final h = await _pump(
        tester,
        location: '/records/medicines/new',
        labels: [
          const Label(id: 'l1', type: LabelType.medicineName, value: 'Dolo'),
        ],
      );
      await tester.enterText(_field('Medicine name'), 'Medicine A');
      await tester.enterText(_field('Strength'), '650 mg');
      await tester.tap(_chip('Tablet'));
      await tester.enterText(_field('Amount per dose'), '1 tablet');
      await tester.tap(_chip('No'));
      await tester.tap(_chip('Stopped'));
      await tester.enterText(_field('Notes'), 'With water');
      await tester.pumpAndSettle();
      await _save(tester);

      final c = h.meds.medicines.single.content;
      expect(c.name, 'Medicine A');
      expect(c.strength, '650 mg');
      expect(c.form, MedicineForm.tablet);
      expect(c.doseAmount, '1 tablet');
      expect(c.isPrescribed, isFalse);
      expect(c.status, MedicineStatus.stopped);
      expect(c.notes, 'With water');
    });

    testWidgets('a text over its limit shows an error and saves nothing', (
      tester,
    ) async {
      final h = await _pump(tester, location: '/records/medicines/new');
      await tester.enterText(_field('Strength'), 'a' * 41);
      await tester.enterText(_field('Notes'), 'b' * 5001);
      await _save(tester);
      expect(find.text('This text is too long.'), findsNWidgets(2));
      expect(h.meds.medicines, isEmpty);
      await tester.enterText(_field('Strength'), '5 mg');
      await tester.enterText(_field('Notes'), 'ok');
      await _save(tester);
      expect(h.meds.medicines, hasLength(1));
    });

    testWidgets('leaving with changes asks "Discard changes?"', (tester) async {
      final h = await _pump(tester, location: '/records/medicines/new');
      await tester.enterText(_field('Strength'), '5 mg');
      await tester.pump();
      final back = find.byType(BackButton);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(h.meds.medicines, isEmpty);
    });

    testWidgets('a failing save keeps the form and shows a message', (
      tester,
    ) async {
      final meds = FakeMedicinesRepository()..failWith = StateError('x');
      await _pump(tester, meds: meds, location: '/records/medicines/new');
      await _save(tester);
      expect(
        find.text('Something went wrong. Your data was not changed.'),
        findsOneWidget,
      );
      expect(find.text('New medicine'), findsOneWidget);
    });
  });

  group('WT-MED-02 schedule editor', () {
    testWidgets('times are added, filled in and removed', (tester) async {
      final h = await _pump(tester, location: '/records/medicines/new');
      await tester.tap(find.text('Add a time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a time'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove this time'), findsNWidgets(2));

      // Row 1: a time of day, after food, with an amount.
      await tester.tap(find.text('Time of day').first);
      await tester.pumpAndSettle();
      await tester.tap(_chip('night'));
      await tester.pumpAndSettle();
      await tester.tap(_chip('After food').first);
      await tester.pumpAndSettle();
      await tester.enterText(_field('Amount (optional)').first, '2 tablets');
      // Row 2 stays completely blank and is dropped on save (EC-ENTRY-09).
      await _save(tester);

      final schedule = h.meds.medicines.single.content.schedule;
      expect(schedule, hasLength(1));
      expect(schedule.single.bucket, TimeBucket.night);
      expect(schedule.single.foodRelation, FoodRelation.afterFood);
      expect(schedule.single.amountOverride, '2 tablets');
    });

    testWidgets('a removed row is gone and the button stops at 8 rows', (
      tester,
    ) async {
      await _pump(
        tester,
        location: '/records/medicines/new',
        size: const Size(360, 9000),
      );
      for (var i = 0; i < 8; i++) {
        await tester.tap(find.text('Add a time'));
        await tester.pumpAndSettle();
      }
      expect(find.byTooltip('Remove this time'), findsNWidgets(8));
      final button = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Add a time'),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(button.onPressed, isNull);
      await tester.tap(find.byTooltip('Remove this time').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove this time'), findsNWidgets(7));
    });

    testWidgets('an existing schedule is shown when editing', (tester) async {
      final meds = FakeMedicinesRepository(
        initial: [
          _medicine(
            'm1',
            content: const MedicineInput(
              name: 'Medicine A',
              schedule: [
                ScheduleTimeInput(
                  minute: 480,
                  foodRelation: FoodRelation.afterFood,
                ),
                ScheduleTimeInput(bucket: TimeBucket.night),
              ],
            ),
          ),
        ],
      );
      await _pump(tester, meds: meds, location: '/records/medicines/m1/edit');
      expect(find.text('8:00 AM'), findsOneWidget);
      expect(find.byTooltip('Remove this time'), findsNWidgets(2));
    });
  });

  group('WT-MED-03 Scan medicine', () {
    testWidgets('the add menu offers it and the photo gets the label '
        'Medicine strip', (tester) async {
      final h = await _pump(tester, location: '/records/medicines/new');
      h.picker.next = FakePickedSource('front.jpg', jpegBytes(64, 48));
      await _add(tester, 'Scan medicine');
      expect(h.picker.calls, ['camera']);
      expect(find.bySemanticsLabel('Label: Medicine strip'), findsOneWidget);
      // Front and back are both allowed.
      h.picker.next = FakePickedSource('back.jpg', jpegBytes(64, 48));
      await _add(tester, 'Scan medicine');
      await _save(tester);
      final added = h.meds.lastChanges!.added;
      expect(added, hasLength(2));
      expect(
        added.map((a) => a.label),
        everyElement(AttachmentLabel.medicineStrip),
      );
    });

    testWidgets('Take photo still starts as Other, and the label menu offers '
        'Medicine strip / Prescription / Other', (tester) async {
      final h = await _pump(tester, location: '/records/medicines/new');
      h.picker.next = FakePickedSource('a.jpg', jpegBytes(64, 48));
      await _add(tester, 'Take photo');
      expect(find.bySemanticsLabel('Label: Other'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Label: Other'));
      await tester.pumpAndSettle();
      expect(find.text('Medicine strip'), findsOneWidget);
      expect(find.text('Prescription'), findsOneWidget);
    });
  });

  group('WT-MED-04 medicine from a visit (PD-29)', () {
    FakeDoctorVisitsRepository visitRepo() => FakeDoctorVisitsRepository(
      initial: [
        DoctorVisit(
          id: 'v1',
          profileId: 'p1',
          createdUtcMs: 1000,
          updatedUtcMs: 1000,
          content: DoctorVisitInput(
            hospitalName: 'City Hospital',
            start: EventTime.approx(
              localDate: '2026-11-16',
              minute: 600,
              zone: ZoneRef.iana('Asia/Kolkata'),
            ),
          ),
        ),
      ],
    );

    testWidgets('the visit detail button opens the form with the visit '
        'linked, and Save keeps the link', (tester) async {
      final meds = FakeMedicinesRepository();
      await _pump(
        tester,
        meds: meds,
        visits: visitRepo(),
        location: '/records/visits/v1',
      );
      await tester.tap(find.text('+ Add medicine from this visit'));
      await tester.pumpAndSettle();
      expect(find.text('New medicine'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Yes'))
            .selected,
        isTrue,
      );
      expect(find.text('2026-11-16 · City Hospital'), findsOneWidget);
      await tester.enterText(_field('Medicine name'), 'Medicine A');
      await _save(tester);

      final c = meds.medicines.single.content;
      expect(c.isPrescribed, isTrue);
      expect(c.prescribedVisitId, 'v1');
    });

    testWidgets('the visit can be changed to Not set, and answering No drops '
        'the link', (tester) async {
      final meds = FakeMedicinesRepository();
      await _pump(
        tester,
        meds: meds,
        visits: visitRepo(),
        location: '/records/medicines/new?visit=v1',
      );
      await tester.tap(_chip('No'));
      await tester.pumpAndSettle();
      expect(find.text('Prescribed at visit'), findsNothing);
      await _save(tester);
      final c = meds.medicines.single.content;
      expect(c.isPrescribed, isFalse);
      expect(c.prescribedVisitId, isNull);
    });
  });

  group('WT-MED-05 a visit in Recently deleted (Q-42)', () {
    final zone = ZoneRef.iana('Asia/Kolkata');

    FakeDoctorVisitsRepository visitRepo() => FakeDoctorVisitsRepository(
      initial: [
        DoctorVisit(
          id: 'v1',
          profileId: 'p1',
          createdUtcMs: 1000,
          updatedUtcMs: 1000,
          content: DoctorVisitInput(
            hospitalName: 'City Hospital',
            doctorName: 'Dr. Test',
            start: EventTime.approx(
              localDate: '2026-11-16',
              minute: 600,
              zone: zone,
            ),
          ),
        ),
      ],
    );

    FakeMedicinesRepository medicineRepo() => FakeMedicinesRepository(
      initial: [
        _medicine(
          'm1',
          content: const MedicineInput(
            name: 'Medicine A',
            isPrescribed: true,
            prescribedVisitId: 'v1',
          ),
        ),
      ],
    );

    testWidgets('the form shows "A visit in Recently deleted" selected, saving '
        'untouched keeps the link, None removes it', (tester) async {
      final visits = visitRepo();
      await visits.softDelete('v1');
      final meds = medicineRepo();
      await _pump(
        tester,
        meds: meds,
        visits: visits,
        location: '/records/medicines/m1/edit',
      );
      expect(find.text('A visit in Recently deleted'), findsOneWidget);
      await _save(tester);
      expect(meds.medicines.single.content.prescribedVisitId, 'v1');

      await _pump(
        tester,
        meds: meds,
        visits: visits,
        location: '/records/medicines/m1/edit',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String?>));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(DropdownMenuItem<String?>),
              matching: find.text('Not set'),
            )
            .last,
      );
      await tester.pumpAndSettle();
      await _save(tester);
      expect(meds.medicines.single.content.prescribedVisitId, isNull);
      expect(meds.medicines.single.content.isPrescribed, isTrue);
    });

    testWidgets('the detail shows that text and tapping it opens nothing', (
      tester,
    ) async {
      final visits = visitRepo();
      await visits.softDelete('v1');
      await _pump(
        tester,
        meds: medicineRepo(),
        visits: visits,
        location: '/records/medicines/m1',
      );
      expect(find.text('Prescribed at'), findsOneWidget);
      await tester.tap(find.text('A visit in Recently deleted'));
      await tester.pumpAndSettle();
      expect(find.text('Medicine'), findsOneWidget);
      expect(find.text('Doctor visit'), findsNothing);
    });

    testWidgets('a visit not in the bin shows as date · hospital · doctor and '
        'opens its detail', (tester) async {
      await _pump(
        tester,
        meds: medicineRepo(),
        visits: visitRepo(),
        location: '/records/medicines/m1',
      );
      expect(find.text('A visit in Recently deleted'), findsNothing);
      await tester.tap(find.text('2026-11-16 · City Hospital · Dr. Test'));
      await tester.pumpAndSettle();
      expect(find.text('Doctor visit'), findsOneWidget);
    });
  });

  group('WT-MED list and detail', () {
    MedicineInput full() => const MedicineInput(
      name: 'Medicine A',
      strength: '650 mg',
      form: MedicineForm.tablet,
      doseAmount: '1 tablet',
      isPrescribed: true,
      prescribedVisitId: 'v1',
      courseStartDate: '2026-11-10',
      courseEndDate: '2026-11-20',
      notes: 'With water',
      schedule: [
        ScheduleTimeInput(
          minute: 480,
          foodRelation: FoodRelation.afterFood,
          amountOverride: '2 tablets',
        ),
      ],
    );

    testWidgets('the list shows the active profile\'s medicines newest '
        'first, with status and first time', (tester) async {
      final meds = FakeMedicinesRepository(
        initial: [
          _medicine('m1', content: full()),
          _medicine('m2', content: const MedicineInput(name: 'Medicine B')),
          _medicine(
            'm3',
            profileId: 'other',
            content: const MedicineInput(name: 'Not mine'),
          ),
        ],
      );
      await _pump(tester, meds: meds);
      expect(find.text('Medicine A 650 mg'), findsOneWidget);
      expect(find.text('Medicine B'), findsOneWidget);
      expect(find.text('Not mine'), findsNothing);
      expect(
        find.text('Active · Tablet · 8:00 AM · After food · 2 tablets'),
        findsOneWidget,
      );
      expect(find.text('Doses'), findsOneWidget);
    });

    testWidgets('the detail shows the fields, schedule, attachments and '
        'recent doses', (tester) async {
      final meds = FakeMedicinesRepository(
        initial: [_medicine('m1', content: full())],
        attachments: {
          'm1': [
            RecordAttachment(
              id: 'a1',
              label: AttachmentLabel.medicineStrip,
              fileName: 'strip.jpg',
              mimeType: 'image/jpeg',
              sizeBytes: 3,
              dataMissing: false,
              thumbnailJpeg: jpegBytes(64, 48),
            ),
          ],
        },
      );
      final doses = FakeDosesRepository(
        initial: [
          const Dose(
            id: 'd1',
            profileId: 'p1',
            createdUtcMs: 1000,
            updatedUtcMs: 1000,
            itemNames: ['Medicine A 650 mg'],
            content: DoseInput(items: [DoseItemInput(medicineId: 'm1')]),
          ),
        ],
      );
      await _pump(
        tester,
        meds: meds,
        doses: doses,
        location: '/records/medicines/m1',
      );
      expect(find.text('Medicine A 650 mg'), findsWidgets);
      expect(find.text('10 Nov 2026 – 20 Nov 2026'), findsOneWidget);
      expect(find.text('8:00 AM · After food · 2 tablets'), findsOneWidget);
      expect(find.text('strip.jpg'), findsOneWidget);
      expect(find.text('Medicine strip'), findsOneWidget);
      expect(find.text('Recent doses'), findsOneWidget);
      expect(find.text('No doses logged yet.'), findsNothing);
      expect(find.text('Prescribed at'), findsOneWidget);
    });

    testWidgets('Delete asks first and moves it to the bin', (tester) async {
      final meds = FakeMedicinesRepository(
        initial: [_medicine('m1', content: full())],
      );
      await _pump(tester, meds: meds, location: '/records/medicines/m1');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(meds.deleted, isEmpty);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await tester.pumpAndSettle();
      expect(meds.deleted, {'m1'});
      expect(find.text('Moved to Recently deleted.'), findsOneWidget);
    });

    testWidgets('a medicine that no longer exists says so', (tester) async {
      await _pump(tester, location: '/records/medicines/nope');
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });

    testWidgets('[Edit] opens the form with the saved values', (tester) async {
      final meds = FakeMedicinesRepository(
        initial: [_medicine('m1', content: full())],
      );
      await _pump(tester, meds: meds, location: '/records/medicines/m1');
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit medicine'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field('Strength')).controller!.text,
        '650 mg',
      );
      await tester.enterText(_field('Strength'), '500 mg');
      await _save(tester);
      expect(meds.medicines.single.content.strength, '500 mg');
      expect(meds.medicines.single.content.name, 'Medicine A');
    });
  });

  group('WT-A11Y-5B text size 200 % on a 360-wide screen (Q-39)', () {
    final meds = FakeMedicinesRepository(
      initial: [
        _medicine(
          'm1',
          content: MedicineInput(
            name: 'Medicine A with a very long name for testing',
            strength: '650 mg per tablet',
            form: MedicineForm.creamOintment,
            doseAmount: '1 tablet twice a day with a full glass of water',
            isPrescribed: true,
            courseStartDate: '2026-11-10',
            courseEndDate: '2026-11-20',
            status: MedicineStatus.stopped,
            notes: 'Some notes for the doctor. ' * 8,
            schedule: [
              for (var i = 0; i < 3; i++)
                ScheduleTimeInput(
                  minute: 480 + i * 60,
                  foodRelation: FoodRelation.beforeFood,
                  amountOverride: 'two and a half tablets $i',
                ),
              const ScheduleTimeInput(bucket: TimeBucket.earlyMorning),
            ],
          ),
        ),
      ],
      attachments: {
        'm1': [
          for (var i = 0; i < 3; i++)
            RecordAttachment(
              id: 'a$i',
              label: AttachmentLabel.medicineStrip,
              fileName: 'a-very-long-strip-photo-file-name-$i.jpg',
              mimeType: 'image/jpeg',
              sizeBytes: 3,
              dataMissing: false,
              thumbnailJpeg: jpegBytes(64, 48),
            ),
        ],
      },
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
        meds: meds,
        location: '/records/medicines/m1/edit',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      await scrollTo(tester, find.text('Add a time'));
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
        meds: meds,
        location: '/records/medicines/m1',
        size: const Size(360, 800),
      );
      await expectAccessible(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await scrollTo(tester, find.text('No doses logged yet.'));
      expect(tester.takeException(), isNull);
    });
  });

  for (final location in ['/records/medicines', '/records/medicines/new']) {
    testWidgets('WT-A11Y list and new form at 200 % text: $location has no '
        'overflow, tap targets, labels, contrast', (tester) async {
      useTextScale200(tester);
      await _pump(tester, location: location, size: const Size(360, 800));
      await expectAccessible(tester);
    });
  }
}
