import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/medicines/data/doses_repository.dart';
import 'package:health_journal/features/medicines/data/medicines_repository.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

PendingAttachment _pending(
  String id, {
  AttachmentLabel label = AttachmentLabel.other,
}) => PendingAttachment(
  id: id,
  label: label,
  fileName: 'strip.jpg',
  mimeType: 'image/jpeg',
  bytes: Uint8List.fromList([1, 2, 3]),
  sha256Hex: 'ab' * 32,
  thumbnailJpeg: Uint8List.fromList([9]),
  widthPx: 10,
  heightPx: 10,
);

void main() {
  late TestDb t;
  late DriftMedicinesRepository meds;
  late DriftDosesRepository doses;
  late DriftDoctorVisitsRepository visits;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 12));

  EventTime at(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    final attachments = DriftAttachmentsRepository(t.db, clock);
    meds = DriftMedicinesRepository(t.db, clock, attachments);
    doses = DriftDosesRepository(t.db, clock, attachments);
    visits = DriftDoctorVisitsRepository(t.db, clock, attachments);
  });
  tearDown(() => t.dispose());

  Future<int> count(String table) async =>
      (await t.db.customSelect('SELECT count(*) AS c FROM $table').getSingle())
          .read<int>('c');

  Future<List<String>> labelValues(String type) async =>
      (await t.db.labelsDao.watchByType(type).first)
          .map((l) => l.value)
          .toList();

  Future<String> medicine(String name, {String? strength}) =>
      meds.create('p1', MedicineInput(name: name, strength: strength));

  group('MedicinesRepository', () {
    test('UT-REPO-03 a medicine is saved and loaded with its fields, '
        'schedule, label and attachments', () async {
      final visitId = await visits.create(
        'p1',
        const DoctorVisitInput(reasonType: VisitReasonType.symptoms),
      );
      final id = await meds.create(
        'p1',
        MedicineInput(
          name: 'Medicine A',
          strength: '650 mg',
          form: MedicineForm.tablet,
          doseAmount: '1 tablet',
          isPrescribed: true,
          prescribedVisitId: visitId,
          courseStartDate: '2026-11-18',
          courseEndDate: '2026-11-25',
          status: MedicineStatus.stopped,
          notes: 'With water',
          schedule: const [
            ScheduleTimeInput(
              minute: 493,
              foodRelation: FoodRelation.afterFood,
              amountOverride: '2 tablets',
            ),
            ScheduleTimeInput(
              bucket: TimeBucket.night,
              foodRelation: FoodRelation.beforeFood,
            ),
            ScheduleTimeInput(amountOverride: 'half'),
          ],
        ),
        changes: AttachmentChanges(
          added: [
            _pending('a1', label: AttachmentLabel.medicineStrip),
            _pending('a2', label: AttachmentLabel.prescription),
          ],
        ),
      );

      final saved = (await meds.byId(id))!;
      expect(saved.profileId, 'p1');
      final c = saved.content;
      expect(c.name, 'Medicine A');
      expect(c.strength, '650 mg');
      expect(c.form, MedicineForm.tablet);
      expect(c.doseAmount, '1 tablet');
      expect(c.isPrescribed, isTrue);
      expect(c.prescribedVisitId, visitId);
      expect(c.courseStartDate, '2026-11-18');
      expect(c.courseEndDate, '2026-11-25');
      expect(c.status, MedicineStatus.stopped);
      expect(c.notes, 'With water');
      expect(c.schedule, const [
        ScheduleTimeInput(
          minute: 493,
          foodRelation: FoodRelation.afterFood,
          amountOverride: '2 tablets',
        ),
        ScheduleTimeInput(
          bucket: TimeBucket.night,
          foodRelation: FoodRelation.beforeFood,
        ),
        ScheduleTimeInput(amountOverride: 'half'),
      ]);
      expect((await t.db.medicinesDao.byId(id))!.nameNorm, 'medicine a');
      expect(await labelValues('medicine_name'), ['Medicine A']);
      final files = await meds.watchAttachments(id).first;
      expect(files.map((f) => f.label), [
        AttachmentLabel.medicineStrip,
        AttachmentLabel.prescription,
      ]);
      expect(
        (await meds.watchList('p1').first).single.content.schedule,
        hasLength(3),
      );
      // The visit lists the medicine as prescribed at it (PD-29).
      expect((await visits.medicinesOfVisit(visitId)).single.id, id);
    });

    test(
      'UT-REPO-03 an empty medicine is saved, with status active (D-40)',
      () async {
        final id = await meds.create('p1', const MedicineInput());
        final c = (await meds.byId(id))!.content;
        expect(c.isEmpty, isTrue);
        expect(await count('labels'), 0);
      },
    );

    test('UT-REPO-03 an edit changes the fields, replaces the schedule and '
        'applies attachment changes', () async {
      final id = await meds.create(
        'p1',
        const MedicineInput(
          name: 'Medicine A',
          schedule: [
            ScheduleTimeInput(minute: 480),
            ScheduleTimeInput(minute: 1200),
          ],
        ),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      final ok = await meds.update(
        id,
        const MedicineInput(
          name: 'Medicine B',
          schedule: [ScheduleTimeInput(minute: 600)],
        ),
        changes: AttachmentChanges(
          removedIds: const {'a1'},
          added: [_pending('a2', label: AttachmentLabel.medicineStrip)],
        ),
      );
      expect(ok, isTrue);
      final c = (await meds.byId(id))!.content;
      expect(c.name, 'Medicine B');
      expect(c.schedule, const [ScheduleTimeInput(minute: 600)]);
      expect(await count('medicine_schedule_times'), 1);
      expect((await meds.watchAttachments(id).first).map((f) => f.id), ['a2']);
      expect(await labelValues('medicine_name'), ['Medicine A', 'Medicine B']);
      expect(await meds.update('missing', const MedicineInput()), isFalse);
    });

    test('UT-REPO-03 delete moves it to the bin; restore brings it back; a '
        'deleted profile blocks restore', () async {
      final id = await medicine('Medicine A');
      await meds.softDelete(id);
      expect(await meds.watchList('p1').first, isEmpty);
      expect(await meds.byId(id), isNotNull);
      expect(await meds.restore(id), isTrue);
      expect(await meds.watchList('p1').first, hasLength(1));
      await meds.softDelete(id);
      await t.db.profilesDao.softDelete('p1', t0);
      expect(await meds.restore(id), isFalse);
      expect(await meds.restore('missing'), isFalse);
    });
  });

  group('DosesRepository', () {
    test('UT-REPO-04 a dose is saved and loaded with its time, items, '
        'replaced medicines, snapshots and attachments', () async {
      final a = await medicine('Medicine A', strength: '650 mg');
      final b = await medicine('Medicine B');
      final c = await meds.create('p1', const MedicineInput());
      final id = await doses.create(
        'p1',
        DoseInput(
          start: at('2026-11-18', 525),
          notes: 'Chemist had no A',
          items: [
            DoseItemInput(
              medicineId: b,
              amount: '1 tablet',
              actualFoodRelation: FoodRelation.afterFood,
              isSubstitute: true,
              replacedMedicineIds: [a],
            ),
            DoseItemInput(medicineId: c),
            const DoseItemInput(amount: 'a sip'),
          ],
        ),
        changes: AttachmentChanges(added: [_pending('d1')]),
      );
      final dose = (await doses.byId(id))!;
      expect(dose.profileId, 'p1');
      expect(dose.content.start, at('2026-11-18', 525));
      expect(dose.content.isSubstitution, isTrue);
      expect(dose.content.notes, 'Chemist had no A');
      expect(dose.content.items.map((i) => i.medicineId), [b, c, null]);
      expect(dose.content.items.first.amount, '1 tablet');
      expect(
        dose.content.items.first.actualFoodRelation,
        FoodRelation.afterFood,
      );
      expect(dose.content.items.first.isSubstitute, isTrue);
      expect(dose.content.items[1].actualFoodRelation, isNull);
      expect(dose.content.items.first.replacedMedicineIds, [a]);
      // The names at save time (05 §2.5); an item with no medicine has none.
      expect(dose.itemNames, ['Medicine B', 'Unnamed medicine', null]);
      expect(dose.itemReplaced.first.single.name, 'Medicine A 650 mg');
      expect(dose.itemReplaced[1], isEmpty);
      expect((await doses.watchAttachments(id).first).map((f) => f.id), ['d1']);
      expect(await doses.watchList('p1').first, hasLength(1));
    });

    test('UT-REPO-04 a dose with nothing filled in is saved (D-40)', () async {
      final id = await doses.create('p1', const DoseInput());
      expect((await doses.byId(id))!.content.isEmpty, isTrue);
    });

    test('UT-REPO-04 an edit replaces items and replaced medicines and keeps '
        'one set of rows', () async {
      final a = await medicine('Medicine A');
      final b = await medicine('Medicine B');
      final id = await doses.create(
        'p1',
        DoseInput(
          items: [
            DoseItemInput(
              medicineId: a,
              isSubstitute: true,
              replacedMedicineIds: [b],
            ),
          ],
        ),
      );
      await doses.update(
        id,
        DoseInput(
          start: at('2026-11-18', 600),
          items: [
            DoseItemInput(
              medicineId: b,
              isSubstitute: true,
              replacedMedicineIds: [a],
            ),
          ],
        ),
      );
      final dose = (await doses.byId(id))!;
      expect(dose.content.items.single.medicineId, b);
      expect(dose.content.items.single.replacedMedicineIds, [a]);
      expect(await count('medicine_dose_items'), 1);
      expect(await count('medicine_dose_item_replaced'), 1);
      expect(await doses.update('missing', const DoseInput()), isFalse);
    });

    test('UT-REPO-04 delete and restore, and a deleted profile blocks '
        'restore', () async {
      final id = await doses.create('p1', const DoseInput());
      await doses.softDelete(id);
      expect(await doses.watchList('p1').first, isEmpty);
      expect(await doses.restore(id), isTrue);
      await doses.softDelete(id);
      await t.db.profilesDao.softDelete('p1', t0);
      expect(await doses.restore(id), isFalse);
    });

    test('UT-REPO-04 dosesOfMedicine lists the newest doses of one medicine '
        'and leaves out the ones in the bin', () async {
      final a = await medicine('Medicine A');
      final b = await medicine('Medicine B');
      final d1 = await doses.create(
        'p1',
        DoseInput(
          start: at('2026-11-17', 480),
          items: [DoseItemInput(medicineId: a)],
        ),
      );
      final d2 = await doses.create(
        'p1',
        DoseInput(
          start: at('2026-11-18', 480),
          items: [DoseItemInput(medicineId: a)],
        ),
      );
      final d3 = await doses.create(
        'p1',
        DoseInput(items: [DoseItemInput(medicineId: a)]),
      );
      await doses.create(
        'p1',
        DoseInput(items: [DoseItemInput(medicineId: b)]),
      );
      await doses.softDelete(d3);
      expect((await doses.dosesOfMedicine(a)).map((d) => d.id), [d2, d1]);
    });

    test('UT-REPO-04 listInWindow returns the doses in the window with their '
        'items', () async {
      final a = await medicine('Medicine A');
      final inside = await doses.create(
        'p1',
        DoseInput(
          start: at('2026-11-18', 525),
          items: [DoseItemInput(medicineId: a)],
        ),
      );
      await doses.create('p1', DoseInput(start: at('2026-10-01', 525)));
      final from = at('2026-11-18', 0).sortUtcMs!;
      final found = await doses.listInWindow(
        'p1',
        fromUtcMs: from,
        toUtcMs: from + 86399999,
        fromDate: '2026-11-18',
        toDate: '2026-11-18',
      );
      expect(found.map((d) => d.id), [inside]);
      expect(found.single.content.items.single.medicineId, a);
    });
  });

  group('substitutes per item (Q-44)', () {
    test('UT-REPO-08 each item keeps its own "Instead of"; B for A and D for '
        'C stay paired', () async {
      final a = await medicine('Medicine A');
      final b = await medicine('Medicine B');
      final c = await medicine('Medicine C');
      final d = await medicine('Medicine D');
      final id = await doses.create(
        'p1',
        DoseInput(
          items: [
            DoseItemInput(
              medicineId: b,
              isSubstitute: true,
              replacedMedicineIds: [a],
            ),
            DoseItemInput(
              medicineId: d,
              isSubstitute: true,
              replacedMedicineIds: [c],
            ),
          ],
        ),
      );
      final dose = (await doses.byId(id))!;
      expect(dose.content.items[0].replacedMedicineIds, [a]);
      expect(dose.content.items[1].replacedMedicineIds, [c]);
      expect(dose.itemReplaced[0].single.name, 'Medicine A');
      expect(dose.itemReplaced[1].single.name, 'Medicine C');
      expect(await count('medicine_dose_item_replaced'), 2);
    });

    test('UT-REPO-08 an item with no medicine is saved with a NULL snapshot '
        'and loads as "no medicine", not as erased', () async {
      final id = await doses.create(
        'p1',
        const DoseInput(items: [DoseItemInput(isSubstitute: true)]),
      );
      final rows = await t.db.dosesDao.itemsOf(id);
      expect(rows.single.medicineId, isNull);
      expect(rows.single.medicineNameSnapshot, isNull);
      final dose = (await doses.byId(id))!;
      expect(dose.itemNames, [null]);
      expect(dose.content.items.single.nameSnapshot, isNull);
      expect(dose.content.items.single.isSubstitute, isTrue);
    });

    test('UT-REPO-08 is_substitution follows the ticks', () async {
      final a = await medicine('Medicine A');
      final plain = await doses.create(
        'p1',
        DoseInput(items: [DoseItemInput(medicineId: a)]),
      );
      final ticked = await doses.create(
        'p1',
        DoseInput(items: [DoseItemInput(medicineId: a, isSubstitute: true)]),
      );
      expect((await t.db.dosesDao.byId(plain))!.isSubstitution, isFalse);
      expect((await t.db.dosesDao.byId(ticked))!.isSubstitution, isTrue);
      await doses.update(
        ticked,
        DoseInput(items: [DoseItemInput(medicineId: a)]),
      );
      expect((await t.db.dosesDao.byId(ticked))!.isSubstitution, isFalse);
    });
  });

  group('new medicines saved with the dose (Q-43)', () {
    test('UT-REPO-07 new medicines, their labels and the dose items that use '
        'them are created in one save; unused ones are not created', () async {
      final id = await doses.create(
        'p1',
        const DoseInput(
          items: [
            DoseItemInput(medicineId: 'new:1', amount: '5 ml'),
            DoseItemInput(medicineId: 'new:1'),
            DoseItemInput(medicineId: 'new:2', isSubstitute: true),
          ],
          newMedicines: {
            'new:1': MedicineInput(
              name: 'Medicine C',
              strength: '5 mg',
              form: MedicineForm.syrup,
            ),
            'new:2': MedicineInput(name: 'Medicine D'),
            'new:3': MedicineInput(name: 'Never used'),
          },
        ),
      );
      expect(await count('medicines'), 2);
      expect(await labelValues('medicine_name'), ['Medicine C', 'Medicine D']);
      final dose = (await doses.byId(id))!;
      final ids = dose.content.items.map((i) => i.medicineId).toList();
      expect(ids[0], ids[1]);
      expect(ids[0], isNot('new:1'));
      expect(ids[2], isNot('new:2'));
      expect(dose.itemNames, [
        'Medicine C 5 mg',
        'Medicine C 5 mg',
        'Medicine D',
      ]);
      final c = (await meds.byId(ids[0]!))!;
      expect(c.profileId, 'p1');
      expect(c.content.form, MedicineForm.syrup);
      expect(c.content.status, MedicineStatus.active);
    });

    test('UT-REPO-07 an edit can add a new medicine to an old dose', () async {
      final id = await doses.create('p1', const DoseInput());
      await doses.update(
        id,
        const DoseInput(
          items: [DoseItemInput(medicineId: 'new:1')],
          newMedicines: {'new:1': MedicineInput(name: 'Medicine C')},
        ),
      );
      expect(await count('medicines'), 1);
      expect((await doses.byId(id))!.itemNames, ['Medicine C']);
    });

    test('UT-REPO-07 a failure later in the save leaves no medicine, no '
        'label, no dose and no attachment', () async {
      await expectLater(
        doses.create(
          'p1',
          const DoseInput(
            items: [DoseItemInput(medicineId: 'new:1')],
            newMedicines: {'new:1': MedicineInput(name: 'Medicine C')},
          ),
          changes: AttachmentChanges(added: [_pending('d1'), _pending('d1')]),
        ),
        throwsA(anything),
      );
      expect(await count('medicines'), 0);
      expect(await count('labels'), 0);
      expect(await count('medicine_doses'), 0);
      expect(await count('medicine_dose_items'), 0);
      expect(await count('attachments'), 0);
    });
  });

  group('rollback and erased medicines', () {
    test('UT-REPO-05 a failing attachment rolls back a new medicine, its '
        'schedule and its label', () async {
      await expectLater(
        meds.create(
          'p1',
          const MedicineInput(
            name: 'Medicine A',
            schedule: [ScheduleTimeInput(minute: 480)],
          ),
          changes: AttachmentChanges(added: [_pending('a1'), _pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('medicines'), 0);
      expect(await count('medicine_schedule_times'), 0);
      expect(await count('attachments'), 0);
      expect(await count('labels'), 0);
    });

    test('UT-REPO-05 a prescribing visit that does not exist rolls the '
        'medicine back', () async {
      await expectLater(
        meds.create(
          'p1',
          const MedicineInput(isPrescribed: true, prescribedVisitId: 'nope'),
          changes: AttachmentChanges(added: [_pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('medicines'), 0);
      expect(await count('attachments'), 0);
    });

    test('UT-REPO-05 a failing attachment in an edit leaves the saved '
        'medicine and its schedule as they were', () async {
      final id = await meds.create(
        'p1',
        const MedicineInput(
          name: 'Before',
          schedule: [ScheduleTimeInput(minute: 480)],
        ),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      await expectLater(
        meds.update(
          id,
          const MedicineInput(
            name: 'After',
            schedule: [ScheduleTimeInput(minute: 900)],
          ),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1'), _pending('b1')],
          ),
        ),
        throwsA(anything),
      );
      final c = (await meds.byId(id))!.content;
      expect(c.name, 'Before');
      expect(c.schedule.single.minute, 480);
      expect((await meds.watchAttachments(id).first).map((f) => f.id), ['a1']);
    });

    test('UT-REPO-05 a failing attachment, or a medicine that does not '
        'exist, rolls a new dose back with its items', () async {
      await expectLater(
        doses.create(
          'p1',
          const DoseInput(items: [DoseItemInput(medicineId: 'nope')]),
        ),
        throwsA(anything),
      );
      final a = await medicine('Medicine A');
      await expectLater(
        doses.create(
          'p1',
          DoseInput(
            items: [
              DoseItemInput(
                medicineId: a,
                isSubstitute: true,
                replacedMedicineIds: [a],
              ),
            ],
          ),
          changes: AttachmentChanges(added: [_pending('d1'), _pending('d1')]),
        ),
        throwsA(anything),
      );
      expect(await count('medicine_doses'), 0);
      expect(await count('medicine_dose_items'), 0);
      expect(await count('medicine_dose_item_replaced'), 0);
      expect(await count('attachments'), 0);
    });

    test('UT-REPO-05 erasing a medicine keeps its name in the doses '
        '(EC-MED-02) and the dose stays valid', () async {
      final a = await medicine('Medicine A', strength: '650 mg');
      final b = await medicine('Medicine B');
      final id = await doses.create(
        'p1',
        DoseInput(
          items: [
            DoseItemInput(
              medicineId: b,
              isSubstitute: true,
              replacedMedicineIds: [a],
            ),
          ],
        ),
      );
      await t.db.medicinesDao.hardDelete(a);
      await t.db.medicinesDao.hardDelete(b);
      final dose = (await doses.byId(id))!;
      expect(dose.content.items.single.medicineId, isNull);
      expect(dose.itemNames, ['Medicine B']);
      expect(dose.itemReplaced.single.single.medicineId, isNull);
      expect(dose.itemReplaced.single.single.name, 'Medicine A 650 mg');
    });

    test('UT-REPO-05 editing a dose keeps the saved names of erased '
        'medicines (EC-MED-02)', () async {
      final a = await medicine('Medicine A', strength: '650 mg');
      final b = await medicine('Medicine B');
      final id = await doses.create(
        'p1',
        DoseInput(
          items: [
            DoseItemInput(
              medicineId: b,
              isSubstitute: true,
              replacedMedicineIds: [a],
            ),
          ],
        ),
      );
      await t.db.medicinesDao.hardDelete(a);
      await t.db.medicinesDao.hardDelete(b);
      final before = (await doses.byId(id))!;
      expect(before.content.items.single.erasedReplacedNames, [
        'Medicine A 650 mg',
      ]);
      await doses.update(
        id,
        DoseInput(items: before.content.items, notes: 'edited'),
      );
      final after = (await doses.byId(id))!;
      expect(after.itemNames, ['Medicine B']);
      expect(after.itemReplaced.single.single.name, 'Medicine A 650 mg');
      expect(after.itemReplaced.single.single.medicineId, isNull);
      expect(after.content.notes, 'edited');
    });

    test('UT-REPO-05 a medicine in the bin still shows its name in doses '
        '(EC-MED-03)', () async {
      final a = await medicine('Medicine A');
      final id = await doses.create(
        'p1',
        DoseInput(items: [DoseItemInput(medicineId: a)]),
      );
      await meds.softDelete(a);
      final dose = (await doses.byId(id))!;
      expect(dose.itemNames, ['Medicine A']);
      expect(dose.content.items.single.medicineId, a);
    });
  });
}
