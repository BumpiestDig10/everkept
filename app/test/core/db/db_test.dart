import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/db/norm.dart';
import 'package:health_journal/core/time/event_time.dart';

import 'seed.dart';
import 'test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;

  setUp(() async {
    t = await TestDb.create();
    db = t.db;
    await addProfile(db, 'p1');
  });
  tearDown(() async => t.dispose());

  Future<List<Map<String, Object?>>> rows(String sql) async =>
      (await db.customSelect(sql).get()).map((r) => r.data).toList();

  test('UT-DB-01 PRAGMA cipher is non-empty after open', () async {
    final result = await rows('PRAGMA cipher');
    expect(result, isNotEmpty);
    expect(result.first.values.first.toString(), isNotEmpty);
  });

  test('UT-DB-03 the file header is not "SQLite format 3"', () async {
    await db.close();
    final header = t.file.readAsBytesSync().sublist(0, 16);
    final plain = Uint8List.fromList('SQLite format 3\u0000'.codeUnits);
    expect(header, isNot(plain));
    expect(String.fromCharCodes(header), isNot(contains('SQLite format')));
    await t.reopen();
  });

  test('UT-DB-04 CHECK constraints reject invalid enum values', () async {
    final bad = <String>[
      "INSERT INTO doctor_visits (id, profile_id, reason_type, "
          "created_utc_ms, updated_utc_ms) VALUES ('x', 'p1', 'nope', 1, 1)",
      "INSERT INTO medicines (id, profile_id, form, created_utc_ms, "
          "updated_utc_ms) VALUES ('x', 'p1', 'nope', 1, 1)",
      "INSERT INTO medicines (id, profile_id, status, created_utc_ms, "
          "updated_utc_ms) VALUES ('x', 'p1', 'nope', 1, 1)",
      "INSERT INTO food_entries (id, profile_id, category, created_utc_ms, "
          "updated_utc_ms) VALUES ('x', 'p1', 'nope', 1, 1)",
      "INSERT INTO activities (id, profile_id, activity_type, "
          "created_utc_ms, updated_utc_ms) VALUES ('x', 'p1', 'nope', 1, 1)",
      "INSERT INTO symptoms (id, profile_id, severity, created_utc_ms, "
          "updated_utc_ms) VALUES ('x', 'p1', 0, 1, 1)",
      "INSERT INTO labels (id, label_type, value, value_norm, "
          "created_utc_ms, updated_utc_ms) VALUES ('x', 'nope', 'a', 'a', 1, 1)",
      "INSERT INTO reminders (id, profile_id, reminder_type, weekdays_mask, "
          "enabled, created_utc_ms, updated_utc_ms) "
          "VALUES ('x', 'p1', 'nope', 127, 1, 1, 1)",
      "INSERT INTO attachments (id, profile_id, owner_type, owner_id, label, "
          "file_name, mime_type, size_bytes, sha256_hex, data_missing, "
          "sort_order, created_utc_ms) VALUES ('x', 'p1', 'symptom', 'o', "
          "'other', 'f', 'image/gif', 1, 'a', 0, 0, 1)",
    ];
    for (final sql in bad) {
      await expectLater(
        db.customStatement(sql),
        throwsA(anything),
        reason: sql,
      );
    }
  });

  test('UT-DB-05 a bucket time with a minute is rejected', () async {
    await expectLater(
      db.customStatement(
        "INSERT INTO symptoms (id, profile_id, start_kind, start_local_date, "
        "start_minute, start_bucket, start_tz_id, start_utc_offset_min, "
        "start_sort_utc_ms, created_utc_ms, updated_utc_ms) VALUES ('x', 'p1', "
        "'bucket', '2026-11-15', 480, 'morning', 'Asia/Kolkata', 330, 1, 1, 1)",
      ),
      throwsA(anything),
    );
    expect(
      () => EventTime.fromColumns(
        kind: 'bucket',
        localDate: '2026-11-15',
        minute: 480,
        bucket: 'morning',
        tzId: 'Asia/Kolkata',
        utcOffsetMin: 330,
        sortUtcMs: 1,
      ),
      throwsArgumentError,
    );
  });

  test('UT-DB-06 CRUD round-trip for every table', () async {
    // profiles
    await db.profilesDao.updateRow(
      'p1',
      const ProfilesCompanion(
        name: Value('Renamed'),
        nameNorm: Value('renamed'),
      ),
    );
    expect((await db.profilesDao.byId('p1'))!.name, 'Renamed');

    // settings
    await db.settingsDao.set('k', 'v');
    expect(await db.settingsDao.get('k'), 'v');

    // labels
    final label = await db.labelsDao.upsert(
      id: 'l1',
      type: 'hospital',
      value: 'City Hospital',
      nowMs: t0,
    );
    expect(label!.value, 'City Hospital');
    expect(await db.labelsDao.rename('l1', 'City Clinic', t0), isTrue);
    expect((await db.labelsDao.byId('l1'))!.valueNorm, 'city clinic');
    await db.labelsDao.deleteById('l1');
    expect(await db.labelsDao.byId('l1'), isNull);

    // symptoms, sections, entries, visit links
    await db.symptomsDao.insertRow(
      SymptomsCompanion.insert(
        id: 's1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        severity: const Value(6),
      ),
    );
    await db.symptomsDao.replaceChildren(
      's1',
      sections: [
        SymptomSectionsCompanion.insert(
          id: 'sec1',
          symptomId: 's1',
          name: 'Triggers',
        ),
      ],
      entries: [
        SymptomEntriesCompanion.insert(
          id: 'e1',
          symptomId: 's1',
          entryKind: 'remedy',
          description: const Value('rest'),
        ),
        SymptomEntriesCompanion.insert(
          id: 'e2',
          symptomId: 's1',
          entryKind: 'custom',
          sectionId: const Value('sec1'),
          description: const Value('bright light'),
        ),
      ],
    );
    expect((await db.symptomsDao.sectionsOf('s1')).single.name, 'Triggers');
    expect((await db.symptomsDao.entriesOf('s1')).length, 2);
    await db.symptomsDao.updateRow(
      's1',
      const SymptomsCompanion(severity: Value(7)),
    );
    expect((await db.symptomsDao.byId('s1'))!.severity, 7);

    await db.doctorVisitsDao.insertRow(
      DoctorVisitsCompanion.insert(
        id: 'v1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        reasonType: const Value('other'),
      ),
    );
    await db.doctorVisitsDao.setLinkedSymptoms('v1', ['s1', 's1']);
    expect(await db.doctorVisitsDao.linkedSymptomIds('v1'), ['s1']);
    expect(await db.doctorVisitsDao.visitIdsForSymptom('s1'), ['v1']);

    // medicines, schedule, doses, items, replaced
    await db.medicinesDao.insertRow(
      MedicinesCompanion.insert(
        id: 'm1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        prescribedVisitId: const Value('v1'),
        name: const Value('Medicine A'),
      ),
    );
    await db.medicinesDao.insertScheduleRow(
      MedicineScheduleTimesCompanion.insert(
        id: 'st1',
        medicineId: 'm1',
        timeKind: const Value('approx'),
        minute: const Value(480),
        foodRelation: const Value('after_food'),
      ),
    );
    expect((await db.medicinesDao.scheduleOf('m1')).single.minute, 480);
    expect((await db.doctorVisitsDao.medicinesOfVisit('v1')).length, 1);

    await db.dosesDao.insertRow(
      MedicineDosesCompanion.insert(
        id: 'd1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        isSubstitution: const Value(true),
      ),
    );
    await db.dosesDao.replaceChildren(
      'd1',
      items: [
        MedicineDoseItemsCompanion.insert(
          id: 'i1',
          doseId: 'd1',
          medicineNameSnapshot: const Value('Medicine A 650 mg'),
          medicineId: const Value('m1'),
        ),
      ],
      replaced: [
        MedicineDoseItemReplacedCompanion.insert(
          id: 'r1',
          itemId: 'i1',
          medicineNameSnapshot: 'Medicine B',
        ),
      ],
    );
    expect((await db.dosesDao.itemsOf('d1')).single.medicineId, 'm1');
    expect((await db.dosesDao.replacedOfItems(['i1'])).length, 1);
    expect((await db.dosesDao.dosesOfMedicine('m1')).single.id, 'd1');

    // food, activities
    await db.foodDao.insertRow(
      FoodEntriesCompanion.insert(
        id: 'f1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        category: const Value('water'),
      ),
    );
    await db.activitiesDao.insertRow(
      ActivitiesCompanion.insert(
        id: 'a1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        isOngoing: const Value(true),
      ),
    );
    expect((await db.activitiesDao.ongoing('p1')).single.id, 'a1');
    expect((await db.foodDao.byId('f1'))!.category, 'water');

    // attachments, data, thumbs
    await addAttachment(db, 'at1', 'p1', 'food_entry', 'f1');
    expect((await db.attachmentsDao.forOwner('food_entry', 'f1')).length, 1);
    expect(await db.attachmentsDao.dataOf('at1'), [1, 2, 3]);
    expect(await db.attachmentsDao.thumbnailOf('at1'), [9]);
    await db.attachmentsDao.rename('at1', 'new.jpg');
    expect((await db.attachmentsDao.byId('at1'))!.fileName, 'new.jpg');

    // reminders, notifications
    await db.remindersDao.insertRow(
      RemindersCompanion.insert(
        id: 'rm1',
        profileId: 'p1',
        reminderType: 'water',
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    );
    await db.remindersDao.insertNotification(
      ReminderNotificationsCompanion.insert(
        notificationId: const Value(7),
        reminderId: 'rm1',
        fireMinute: 480,
      ),
    );
    expect(await db.remindersDao.maxNotificationId(), 7);
    expect((await db.remindersDao.list('p1')).length, 1);
    await db.remindersDao.deleteById('rm1');
    expect(await db.remindersDao.allNotifications(), isEmpty);

    // deletes
    await db.attachmentsDao.deleteById('at1');
    expect(await db.attachmentsDao.dataOf('at1'), isNull);
    await db.foodDao.hardDelete('f1');
    expect(await db.foodDao.byId('f1'), isNull);
    await db.profilesDao.hardDelete('p1');
    expect(await rows('SELECT * FROM symptoms'), isEmpty);
  });

  test(
    'UT-DB-07 soft-deleted records are excluded from every list and watch',
    () async {
      for (final kind in recordKinds) {
        await kind.add(db, '${kind.ownerType}-1', 'p1');
        await kind.add(db, '${kind.ownerType}-2', 'p1');
        expect((await kind.list(db, 'p1')).length, 2, reason: kind.ownerType);
        await kind.softDelete(db, '${kind.ownerType}-1', t0 + 1);
        expect(await kind.list(db, 'p1'), [
          '${kind.ownerType}-2',
        ], reason: kind.ownerType);
        expect(await kind.watch(db, 'p1'), [
          '${kind.ownerType}-2',
        ], reason: kind.ownerType);
        expect(await kind.exists(db, '${kind.ownerType}-1'), isTrue);
      }
      await db.remindersDao.insertRow(
        RemindersCompanion.insert(
          id: 'rm1',
          profileId: 'p1',
          reminderType: 'sleep',
          createdUtcMs: t0,
          updatedUtcMs: t0,
          deletedUtcMs: const Value(t0),
        ),
      );
      expect(await db.remindersDao.list('p1'), isEmpty);
    },
  );

  test(
    'UT-DB-08 hard-deleting an owner deletes its attachments, data and thumbs',
    () async {
      for (final kind in recordKinds) {
        final id = '${kind.ownerType}-1';
        await kind.add(db, id, 'p1');
        await addAttachment(db, 'at-$id', 'p1', kind.ownerType, id);
        await addAttachment(db, 'keep-$id', 'p1', 'symptom', 'other-owner');
        await kind.hardDelete(db, id);
        expect(await kind.exists(db, id), isFalse, reason: kind.ownerType);
        expect(await db.attachmentsDao.byId('at-$id'), isNull);
        expect(await db.attachmentsDao.dataOf('at-$id'), isNull);
        expect(await db.attachmentsDao.thumbnailOf('at-$id'), isNull);
        expect(await db.attachmentsDao.byId('keep-$id'), isNotNull);
      }
    },
  );

  test(
    'UT-DB-09 deleting a medicine keeps the dose item and its snapshot',
    () async {
      await db.medicinesDao.insertRow(
        MedicinesCompanion.insert(
          id: 'm1',
          profileId: 'p1',
          createdUtcMs: t0,
          updatedUtcMs: t0,
        ),
      );
      await db.dosesDao.insertRow(
        MedicineDosesCompanion.insert(
          id: 'd1',
          profileId: 'p1',
          createdUtcMs: t0,
          updatedUtcMs: t0,
        ),
      );
      await db.dosesDao.replaceChildren(
        'd1',
        items: [
          MedicineDoseItemsCompanion.insert(
            id: 'i1',
            doseId: 'd1',
            medicineId: const Value('m1'),
            medicineNameSnapshot: const Value('Medicine A 650 mg'),
          ),
        ],
        replaced: [
          MedicineDoseItemReplacedCompanion.insert(
            id: 'r1',
            itemId: 'i1',
            medicineId: const Value('m1'),
            medicineNameSnapshot: 'Medicine A 650 mg',
          ),
        ],
      );
      await db.medicinesDao.hardDelete('m1');
      final item = (await db.dosesDao.itemsOf('d1')).single;
      expect(item.medicineId, isNull);
      expect(item.medicineNameSnapshot, 'Medicine A 650 mg');
      final replaced = (await db.dosesDao.replacedOfItems(['i1'])).single;
      expect(replaced.medicineId, isNull);
      expect(replaced.medicineNameSnapshot, 'Medicine A 650 mg');
    },
  );

  test(
    'UT-DB-10 profile name uniqueness ignores deleted, case and spacing',
    () async {
      expect(
        await db.profilesDao.isNameTaken(normalize('  TEST   person ')),
        isTrue,
      );
      expect(
        await db.profilesDao.isNameTaken('test person', excludeId: 'p1'),
        isFalse,
      );
      expect(await db.profilesDao.isNameTaken('someone else'), isFalse);
      await db.profilesDao.softDelete('p1', t0);
      expect(await db.profilesDao.isNameTaken('test person'), isFalse);
      expect(await db.profilesDao.listActive(), isEmpty);
      await db.profilesDao.restore('p1', t0);
      expect((await db.profilesDao.listActive()).length, 1);
    },
  );

  test('UT-DB-11 records of a deleted profile are hidden', () async {
    for (final kind in recordKinds) {
      await kind.add(db, '${kind.ownerType}-1', 'p1');
    }
    await db.profilesDao.softDelete('p1', t0);
    for (final kind in recordKinds) {
      expect(await kind.list(db, 'p1'), isEmpty, reason: kind.ownerType);
      expect(await kind.watch(db, 'p1'), isEmpty, reason: kind.ownerType);
    }
    await db.profilesDao.restore('p1', t0);
    for (final kind in recordKinds) {
      expect((await kind.list(db, 'p1')).length, 1, reason: kind.ownerType);
    }
  });

  test('UT-DB-12 settings get and set', () async {
    expect(await db.settingsDao.get('time_format'), isNull);
    await db.settingsDao.set('time_format', '12h');
    expect(await db.settingsDao.get('time_format'), '12h');
    await db.settingsDao.set('time_format', '24h');
    expect(await db.settingsDao.get('time_format'), '24h');
    expect(await db.settingsDao.watch('time_format').first, '24h');
    await db.settingsDao.remove('time_format');
    expect(await db.settingsDao.get('time_format'), isNull);
  });

  test('data survives a close and reopen with the same key', () async {
    await db.settingsDao.set('k', 'v');
    await t.reopen();
    expect(await t.db.settingsDao.get('k'), 'v');
    expect(File(t.file.path).existsSync(), isTrue);
  });
}
