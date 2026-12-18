import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

PendingAttachment _pending(
  String id, {
  AttachmentLabel label = AttachmentLabel.other,
  String name = 'photo.jpg',
}) => PendingAttachment(
  id: id,
  label: label,
  fileName: name,
  mimeType: 'image/jpeg',
  bytes: Uint8List.fromList([1, 2, 3]),
  sha256Hex: 'ab' * 32,
  thumbnailJpeg: Uint8List.fromList([9]),
  widthPx: 10,
  heightPx: 10,
);

void main() {
  late TestDb t;
  late DriftDoctorVisitsRepository repo;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 12));

  EventTime at(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    repo = DriftDoctorVisitsRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
  });
  tearDown(() => t.dispose());

  Future<int> count(String table) async =>
      (await t.db.customSelect('SELECT count(*) AS c FROM $table').getSingle())
          .read<int>('c');

  Future<List<String>> labelValues(String type) async =>
      (await t.db.labelsDao.watchByType(type).first)
          .map((l) => l.value)
          .toList();

  group('DoctorVisitsRepository', () {
    test('UT-REPO-01 a visit is saved and loaded with its fields, times, '
        'links, labels and attachments', () async {
      await recordKinds[5].add(t.db, 'sym-1', 'p1');
      final id = await repo.create(
        'p1',
        DoctorVisitInput(
          reasonType: VisitReasonType.symptoms,
          reasonText: 'Headache',
          hospitalName: 'City Hospital',
          doctorName: 'Dr. Test',
          notes: 'Bring the report',
          start: at('2026-11-17', 600),
          end: EventTime.bucket(
            localDate: '2026-11-17',
            bucket: TimeBucket.afternoon,
            zone: zone,
          ),
          linkedSymptomIds: const ['sym-1'],
        ),
        changes: AttachmentChanges(
          added: [
            _pending('a1', label: AttachmentLabel.report),
            _pending('a2', label: AttachmentLabel.prescription),
          ],
        ),
      );

      final visit = (await repo.byId(id))!;
      expect(visit.profileId, 'p1');
      expect(visit.createdUtcMs, clock.now().millisecondsSinceEpoch);
      final c = visit.content;
      expect(c.reasonType, VisitReasonType.symptoms);
      expect(c.reasonText, 'Headache');
      expect(c.hospitalName, 'City Hospital');
      expect(c.doctorName, 'Dr. Test');
      expect(c.notes, 'Bring the report');
      expect(c.start, at('2026-11-17', 600));
      expect(c.end!.bucket, TimeBucket.afternoon);
      expect(c.linkedSymptomIds, ['sym-1']);

      final row = (await t.db.doctorVisitsDao.byId(id))!;
      expect(row.hospitalNorm, 'city hospital');
      expect(row.doctorNorm, 'dr. test');

      expect(await labelValues('hospital'), ['City Hospital']);
      expect(await labelValues('doctor'), ['Dr. Test']);

      final files = await repo.watchAttachments(id).first;
      expect(files.map((f) => f.id), ['a1', 'a2']);
      expect(files.map((f) => f.label), [
        AttachmentLabel.report,
        AttachmentLabel.prescription,
      ]);
      expect(files.first.thumbnailJpeg, isNotNull);
      expect(await repo.watchList('p1').first, hasLength(1));
    });

    test('UT-REPO-01 a visit with nothing filled in is saved (D-40)', () async {
      final id = await repo.create('p1', const DoctorVisitInput());
      final visit = (await repo.byId(id))!;
      expect(visit.content.isEmpty, isTrue);
      expect(await labelValues('hospital'), isEmpty);
    });

    test('UT-REPO-01 an edit changes fields, clears others, replaces the '
        'links and applies the attachment changes', () async {
      await recordKinds[5].add(t.db, 'sym-1', 'p1');
      await recordKinds[5].add(t.db, 'sym-2', 'p1');
      final id = await repo.create(
        'p1',
        DoctorVisitInput(
          reasonText: 'Old',
          hospitalName: 'City Hospital',
          start: at('2026-11-17', 600),
          linkedSymptomIds: const ['sym-1'],
        ),
        changes: AttachmentChanges(
          added: [_pending('a1'), _pending('a2'), _pending('a3')],
        ),
      );

      final ok = await repo.update(
        id,
        const DoctorVisitInput(
          reasonText: 'New',
          hospitalName: 'Other Clinic',
          linkedSymptomIds: ['sym-2'],
        ),
        changes: AttachmentChanges(
          added: [_pending('a4')],
          removedIds: const {'a2'},
          labels: const {'a1': AttachmentLabel.prescription},
          names: const {'a3': 'renamed.jpg'},
        ),
      );
      expect(ok, isTrue);

      final c = (await repo.byId(id))!.content;
      expect(c.reasonText, 'New');
      expect(c.hospitalName, 'Other Clinic');
      expect(c.start, isNull);
      expect(c.linkedSymptomIds, ['sym-2']);
      final files = await repo.watchAttachments(id).first;
      expect(files.map((f) => f.id), ['a1', 'a3', 'a4']);
      expect(files[0].label, AttachmentLabel.prescription);
      expect(files[1].fileName, 'renamed.jpg');
      expect(await t.db.attachmentsDao.dataOf('a2'), isNull);
      // New hospital label added; the old label stays a suggestion.
      expect(await labelValues('hospital'), ['City Hospital', 'Other Clinic']);
      expect(await repo.update('missing', const DoctorVisitInput()), isFalse);
    });

    test(
      'UT-REPO-01 delete moves it to the bin with its attachments and '
      'restore brings it back; a deleted profile blocks the restore',
      () async {
        final id = await repo.create(
          'p1',
          const DoctorVisitInput(doctorName: 'Dr. Test'),
          changes: AttachmentChanges(added: [_pending('a1')]),
        );
        await repo.softDelete(id);
        expect(await repo.watchList('p1').first, isEmpty);
        expect((await repo.byId(id))!.content.doctorName, 'Dr. Test');
        expect(await t.db.attachmentsDao.dataOf('a1'), isNotNull);

        await t.db.profilesDao.softDelete('p1', t0);
        expect(await repo.restore(id), isFalse);
        await t.db.profilesDao.restore('p1', t0);
        expect(await repo.restore(id), isTrue);
        expect(await repo.watchList('p1').first, hasLength(1));
        expect(await repo.restore('missing'), isFalse);
      },
    );

    test('UT-REPO-01 listInWindow returns the candidates with their '
        'links', () async {
      await recordKinds[5].add(t.db, 'sym-1', 'p1');
      final inside = await repo.create(
        'p1',
        DoctorVisitInput(
          start: at('2026-11-17', 600),
          linkedSymptomIds: const ['sym-1'],
        ),
      );
      await repo.create('p1', DoctorVisitInput(start: at('2026-10-01', 600)));
      final found = await repo.listInWindow(
        'p1',
        fromUtcMs: DateTime.utc(2026, 11, 17).millisecondsSinceEpoch,
        toUtcMs: DateTime.utc(2026, 11, 18).millisecondsSinceEpoch,
        fromDate: '2026-11-17',
        toDate: '2026-11-17',
      );
      expect(found.map((v) => v.id), [inside]);
      expect(found.single.content.linkedSymptomIds, ['sym-1']);
    });

    test('UT-REPO-02 a failing attachment rolls back the whole new visit, '
        'its links and its labels', () async {
      await recordKinds[5].add(t.db, 'sym-1', 'p1');
      await expectLater(
        repo.create(
          'p1',
          const DoctorVisitInput(
            hospitalName: 'City Hospital',
            doctorName: 'Dr. Test',
            linkedSymptomIds: ['sym-1'],
          ),
          // The same attachment id twice: the second insert fails.
          changes: AttachmentChanges(added: [_pending('a1'), _pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('doctor_visits'), 0);
      expect(await count('doctor_visit_symptoms'), 0);
      expect(await count('attachments'), 0);
      expect(await count('attachment_data'), 0);
      expect(await count('labels'), 0);
    });

    test('UT-REPO-02 a link to a missing symptom rolls the visit back and '
        'saves no attachment', () async {
      await expectLater(
        repo.create(
          'p1',
          const DoctorVisitInput(linkedSymptomIds: ['no-such-symptom']),
          changes: AttachmentChanges(added: [_pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('doctor_visits'), 0);
      expect(await count('attachments'), 0);
    });

    test('UT-REPO-02 a failing attachment in an edit leaves the saved visit '
        'and its attachments exactly as they were', () async {
      final id = await repo.create(
        'p1',
        const DoctorVisitInput(reasonText: 'Before', doctorName: 'Dr. One'),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      await expectLater(
        repo.update(
          id,
          const DoctorVisitInput(reasonText: 'After', doctorName: 'Dr. Two'),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1'), _pending('b1')],
          ),
        ),
        throwsA(anything),
      );
      final c = (await repo.byId(id))!.content;
      expect(c.reasonText, 'Before');
      expect(c.doctorName, 'Dr. One');
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['a1']);
      expect(await labelValues('doctor'), ['Dr. One']);
    });

    test('UT-REPO-01 medicinesOfVisit lists the medicines prescribed at the '
        'visit and leaves out the ones in the bin', () async {
      final id = await repo.create('p1', const DoctorVisitInput());
      Future<void> add(String mid, String name, {int? deleted}) =>
          t.db.medicinesDao.insertRow(
            MedicinesCompanion.insert(
              id: mid,
              profileId: 'p1',
              name: Value(name),
              strength: const Value('650 mg'),
              prescribedVisitId: Value(id),
              createdUtcMs: t0,
              updatedUtcMs: t0,
              deletedUtcMs: Value(deleted),
            ),
          );
      await add('m1', 'Medicine A');
      await add('m2', 'Medicine B', deleted: t0);
      final found = await repo.medicinesOfVisit(id);
      expect(found.map((m) => m.id), ['m1']);
      expect(found.single.name, 'Medicine A');
      expect(found.single.strength, '650 mg');
      expect(await repo.medicinesOfVisit('other'), isEmpty);
    });
  });
}
