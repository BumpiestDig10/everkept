import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_data.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';

void main() {
  late TestDb t;

  setUp(() async {
    t = await TestDb.create();
    await seedEveryTable(t.db);
  });
  tearDown(() async => t.dispose());

  test(
    'UT-BAK-01 serialise → parse equals the database in every table',
    () async {
      // A list medicine reminder of its own (`seedEveryTable` has none).
      await addRow(
        t.db,
        'reminders',
        'rem-list',
        extra: {
          'reminder_type': 'medicine',
          'schedule_time_id': null,
          'bucket': 'morning',
          'weekdays_mask': 127,
          'enabled': 1,
        },
      );
      await insert(t.db, 'reminder_medicines', {
        'reminder_id': 'rem-list',
        'medicine_id': 'm1',
        'sort_order': 0,
      });
      // The table list matches the real schema: names, types and NOT NULL.
      for (final table in BackupTable.values) {
        final info = await t.db
            .customSelect('PRAGMA table_info(${table.sqlName})')
            .get();
        expect(
          {for (final c in info) c.read<String>('name')},
          table.columns.keys.toSet(),
          reason: table.sqlName,
        );
        for (final c in info) {
          final column = table.columns[c.read<String>('name')]!;
          expect(
            c.read<String>('type') == 'TEXT',
            column.type == BackupColumnType.text,
            reason: '${table.sqlName}.${c.read<String>('name')}',
          );
          expect(
            c.read<int>('notnull') == 0 && c.read<int>('pk') == 0,
            column.nullable,
            reason: '${table.sqlName}.${c.read<String>('name')}',
          );
        }
      }
      final attachments = <String, Uint8List>{};
      final backup = await parseFile(
        await fileOf(await plaintextOf(t.db)),
        onAttachment: (id, bytes) async => attachments[id] = bytes,
      );
      expect(backup.data.schemaVersion, 3);
      expect(backup.data.appVersion, '1.0.0+1');
      expect(backup.data.exportedAtUtcMs, 1763190000000);
      for (final table in BackupTable.values) {
        final rows = await databaseRows(t.db, table.sqlName);
        expect(rows, isNotEmpty, reason: table.sqlName);
        expect(backup.data.rows(table), rows, reason: table.sqlName);
      }
      expect(attachments.keys, ['att1', 'att2']);
      expect(attachments['att1'], await t.db.attachmentsDao.dataOf('att1'));
      expect(backup.attachmentsWithData, {'att1', 'att2'});
    },
  );

  test('UT-BAK-02 items in the bin are excluded', () async {
    final db = t.db;
    await addProfileRow(db, 'gone', deleted: 9);
    // Visible rows of a deleted profile are hidden with it.
    await addRow(db, 'food_entries', 'f-gone', profile: 'gone');
    await addAttachment(
      db,
      'att-gone',
      'food_entry',
      'f-gone',
      profile: 'gone',
      bytes: [9],
    );
    for (final table in [
      'doctor_visits',
      'symptoms',
      'medicines',
      'medicine_doses',
      'food_entries',
      'activities',
    ]) {
      await addRow(db, table, 'bin-$table', deleted: 9);
    }
    await insert(db, 'medicine_schedule_times', {
      'id': 't-bin',
      'medicine_id': 'bin-medicines',
      'sort_order': 0,
    });
    await insert(db, 'medicine_dose_items', {
      'id': 'i-bin',
      'dose_id': 'bin-medicine_doses',
      'is_substitute': 1,
      'sort_order': 0,
    });
    await insert(db, 'medicine_dose_item_replaced', {
      'id': 'r-bin',
      'item_id': 'i-bin',
      'medicine_name_snapshot': 'Medicine B',
      'sort_order': 0,
    });
    await insert(db, 'symptom_sections', {
      'id': 'sec-bin',
      'symptom_id': 'bin-symptoms',
      'name': 'Mood',
      'sort_order': 0,
    });
    await insert(db, 'symptom_entries', {
      'id': 'e-bin',
      'symptom_id': 'bin-symptoms',
      'entry_kind': 'relief',
      'description': 'x',
      'sort_order': 0,
    });
    // A link that belongs to a binned visit goes with it.
    await insert(db, 'doctor_visit_symptoms', {
      'visit_id': 'bin-doctor_visits',
      'symptom_id': 's1',
    });
    await addAttachment(
      db,
      'att-bin',
      'activity',
      'bin-activities',
      bytes: [7],
    );
    // A binned reminder, and one of a binned medicine (Q-66).
    for (final (id, time, deleted) in [
      ('rem-bin', null, 9),
      ('rem-med', 't-bin', null),
    ]) {
      await addRow(
        db,
        'reminders',
        id,
        deleted: deleted,
        extra: {
          'reminder_type': 'medicine',
          'schedule_time_id': time,
          'weekdays_mask': 1,
          'enabled': 1,
        },
      );
    }
    final backup = await parsePlain(await plaintextOf(db));
    expect(ids(backup, BackupTable.profiles), {'p1'});
    expect(ids(backup, BackupTable.doctorVisits), {'v1'});
    expect(ids(backup, BackupTable.symptoms), {'s1'});
    expect(ids(backup, BackupTable.medicines), {'m1'});
    expect(ids(backup, BackupTable.medicineDoses), {'d1'});
    expect(ids(backup, BackupTable.foodEntries), {'f1'});
    expect(ids(backup, BackupTable.activities), {'a1'});
    expect(ids(backup, BackupTable.doctorVisitSymptoms), {'v1'});
    expect(ids(backup, BackupTable.medicineScheduleTimes), {'t1'});
    expect(ids(backup, BackupTable.medicineDoseItems), {'i1'});
    expect(ids(backup, BackupTable.medicineDoseItemReplaced), {'r1'});
    expect(ids(backup, BackupTable.symptomSections), {'sec1'});
    expect(ids(backup, BackupTable.symptomEntries), {'e1', 'e2'});
    expect(ids(backup, BackupTable.attachments), {'att1', 'att2'});
    expect(ids(backup, BackupTable.reminders), {'rem1'});
    expect(backup.attachmentsWithData, {'att1', 'att2'});
  });

  test(
    'UT-BAK-03 without attachments: no att/ entries, rows present',
    () async {
      final plain = await plaintextOf(t.db, includeAttachments: false);
      expect(entriesOf(plain).map((e) => e.name), ['data.json', '']);
      final backup = await parsePlain(plain);
      expect(backup.data.includesAttachments, isFalse);
      expect(ids(backup, BackupTable.attachments), {'att1', 'att2'});
      expect(backup.attachmentsWithData, isEmpty);
    },
  );

  test('UT-BAK-04 each att/<id> entry is size_bytes long', () async {
    final db = t.db;
    // A wrong stored size, a wrong checksum, no bytes and data_missing (Q-66).
    await addAttachment(db, 'att3', 'food_entry', 'f1', bytes: [1, 2], size: 9);
    await addAttachment(db, 'att4', 'food_entry', 'f1', bytes: [3], sha: 'bad');
    await addAttachment(db, 'att5', 'food_entry', 'f1');
    await addAttachment(db, 'att6', 'food_entry', 'f1', dataMissing: 1);
    final plain = await plaintextOf(db);
    final entries = entriesOf(plain);
    expect(entries.map((e) => e.name), [
      'data.json',
      'att/att1',
      'att/att2',
      'att/att3',
      'att/att4',
      '',
    ]);
    final backup = await parsePlain(plain);
    final rows = {
      for (final r in backup.data.rows(BackupTable.attachments)) r['id']: r,
    };
    for (final e in entries.where((e) => e.type == 2)) {
      expect(e.data.length, rows[e.name.substring(4)]!['size_bytes']);
    }
    expect(rows['att3']!['size_bytes'], 2);
    expect(rows['att4']!['sha256_hex'], '');
    expect(backup.attachmentsWithData, {'att1', 'att2', 'att3', 'att4'});
    // The phone's own rows are not changed.
    final own = await databaseRows(db, 'attachments');
    expect(own[2]['size_bytes'], 9);
    expect(own[3]['sha256_hex'], 'bad');
  });

  test('UT-BAK-16 links to records in the bin stay in the file', () async {
    final db = t.db;
    // A medicine, a visit and a symptom are in the bin; visible rows link to
    // them (Q-42).
    await addRow(db, 'medicines', 'm-bin', deleted: 9);
    await addRow(db, 'doctor_visits', 'v-bin', deleted: 9);
    await addRow(db, 'symptoms', 's-bin', deleted: 9);
    await db.customStatement(
      "UPDATE medicines SET prescribed_visit_id = 'v-bin' WHERE id = 'm1'",
    );
    await db.customStatement(
      "UPDATE medicine_dose_items SET medicine_id = 'm-bin' WHERE id = 'i1'",
    );
    await db.customStatement(
      'UPDATE medicine_dose_item_replaced '
      "SET medicine_id = 'm-bin' WHERE id = 'r1'",
    );
    await insert(db, 'doctor_visit_symptoms', {
      'visit_id': 'v1',
      'symptom_id': 's-bin',
    });
    final plain = await plaintextOf(db);
    final backup = await parsePlain(plain);
    BackupRow one(BackupTable table) => backup.data.rows(table).single;
    expect(one(BackupTable.medicines)['prescribed_visit_id'], 'v-bin');
    expect(one(BackupTable.medicineDoseItems)['medicine_id'], 'm-bin');
    expect(one(BackupTable.medicineDoseItemReplaced)['medicine_id'], 'm-bin');
    expect(
      backup.data
          .rows(BackupTable.doctorVisitSymptoms)
          .map((r) => r['symptom_id']),
      ['s1', 's-bin'],
    );
    expect(ids(backup, BackupTable.medicines), {'m1'});
    expect(ids(backup, BackupTable.symptoms), {'s1'});
    // A required parent that is missing is still refused.
    final orphan = withJson(plain, (j) => jsonRows(j, 'medicines').clear());
    await expectLater(parsePlain(orphan), failsWith('E-BAK-601'));
  });
}
