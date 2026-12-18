import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/duplicate_models.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';
import 'import_fixtures.dart';

void main() {
  late TestDb source;
  late ImportPhone phone;

  setUp(() async {
    source = await TestDb.create();
    await seedEveryTable(source.db);
    phone = await ImportPhone.create();
    await phone.replace(await phone.backupOf(source.db));
  });
  tearDown(() async {
    await source.dispose();
    await phone.dispose();
  });

  Future<void> sql(String statement) => phone.db.customStatement(statement);

  /// A remedy of the symptom was edited on the phone: an "edited" pair.
  Future<void> editSymptom() =>
      sql("UPDATE symptom_entries SET description = 'mine' WHERE id = 'e2'");

  test(
    'UT-DUP-07 "keep both" on an edited pair adds a copy with new ids',
    () async {
      await editSymptom();
      final counts = await phone.merge(
        await phone.backupOf(source.db),
        answer: PairResolution.keepBoth,
      );
      expect(counts, const ImportCounts(added: 1, skipped: 6, attachments: 1));
      final copy = (await phone.column(
        "SELECT id FROM symptoms WHERE id != 's1'",
      )).single;
      final entries = await phone.query(
        'SELECT id, description, section_id FROM symptom_entries '
        "WHERE symptom_id = '$copy' ORDER BY sort_order",
      );
      expect(entries.map((e) => e['description']), ['light', 'rest']);
      expect(
        entries.map((e) => e['id']),
        isNot(anyOf(contains('e1'), contains('e2'))),
      );
      final section = (await phone.column(
        "SELECT id FROM symptom_sections WHERE symptom_id = '$copy'",
      )).single;
      expect(section, isNot('sec1'));
      expect(entries.first['section_id'], section);
      // The attachment is a copy with its own id and the file's bytes.
      final attachment = (await phone.query(
        'SELECT a.id, length(d.bytes) AS length FROM attachments a '
        'JOIN attachment_data d ON d.attachment_id = a.id '
        "WHERE a.owner_id = '$copy'",
      )).single;
      expect(attachment['id'], isNot('att2'));
      expect(attachment['length'], 3);
      // The phone's record and its links are as they were.
      expect(
        await phone.column(
          "SELECT description FROM symptom_entries WHERE id = 'e2'",
        ),
        ['mine'],
      );
      expect(
        await phone.column('SELECT symptom_id FROM doctor_visit_symptoms'),
        ['s1'],
      );
    },
  );

  test('UT-DUP-08 "keep backup" on an edited pair replaces the record and its '
      'children', () async {
    await editSymptom();
    await sql("UPDATE symptoms SET severity = 2");
    await sql(
      'INSERT INTO symptom_entries (id, symptom_id, entry_kind, description, '
      "sort_order) VALUES ('extra', 's1', 'relief', 'phone only', 2)",
    );
    await addAttachment(phone.db, 'phone-att', 'symptom', 's1', bytes: [8, 8]);
    // A medicine that was edited keeps what links to it.
    await sql("UPDATE medicines SET notes = 'mine'");
    await sql('DELETE FROM medicine_schedule_times');
    await sql(
      'INSERT INTO medicine_schedule_times (id, medicine_id, sort_order) '
      "VALUES ('t-phone', 'm1', 0)",
    );
    final counts = await phone.merge(
      await phone.backupOf(source.db),
      answer: PairResolution.keepBackup,
    );
    expect(counts, const ImportCounts(replaced: 2, skipped: 5, attachments: 1));
    // Everything is as in the backup; the reminder went with the phone's
    // schedule, and came back with the backup's.
    expect(
      await dumpOf(phone.db, all: false),
      await dumpOf(source.db, all: false),
    );
  });

  test('UT-DUP-09 "keep all duplicates" keeps both for every pair', () async {
    await editSymptom();
    await sql("UPDATE food_entries SET notes = 'mine'");
    final file = await phone.backupOf(source.db);
    final found = await phone.detector(await phone.inspect(file));
    final findings = found.classifyRecords({'p1': 'p1'});
    final decisions = ImportDecisions.keepAll(findings);
    expect(decisions.records.values, [
      PairResolution.keepBoth,
      PairResolution.keepBoth,
    ]);
    final counts = await phone.service.merge(
      file: file,
      password: backupPassword,
      backup: await phone.inspect(file),
      decisions: decisions,
    );
    expect(counts, const ImportCounts(added: 2, skipped: 5, attachments: 1));
    expect(await phone.query('SELECT * FROM food_entries'), hasLength(2));
    expect(await phone.query('SELECT * FROM symptoms'), hasLength(2));
  });

  test('UT-DUP-12 the whole merge is one transaction', () async {
    await sql('DELETE FROM food_entries');
    await sql('DELETE FROM labels');
    await editSymptom();
    final before = await phone.dump();
    // The labels come last: a refused one fails after everything else.
    final file = await phone.backupOf(
      source.db,
      change: (json) {
        (jsonRows(json, 'labels').single!
                as Map<String, Object?>)['label_type'] =
            'nope';
      },
    );
    await expectLater(
      phone.merge(file, answer: PairResolution.keepBackup),
      throwsA(anything),
    );
    expect(await phone.dump(), before);
  });

  test('UT-DUP-14 labels merge silently by type and value', () async {
    await sql("UPDATE labels SET id = 'other-id', value = 'CITY hospital'");
    await addFood(source.db, 'f2', description: 'Coffee');
    for (final (id, type, value) in [
      ('l2', 'doctor', 'City Hospital'),
      ('other-id', 'hospital', 'New Clinic'),
    ]) {
      await insert(source.db, 'labels', {
        'id': id,
        'label_type': type,
        'value': value,
        'value_norm': value.toLowerCase(),
        'created_utc_ms': 1,
        'updated_utc_ms': 1,
      });
    }
    final file = await phone.backupOf(source.db);
    expect(await phone.pairs(file), isEmpty);
    await phone.merge(file);
    final labels = await phone.query(
      'SELECT id, label_type, value FROM labels ORDER BY value, label_type',
    );
    expect(labels.map((l) => (l['label_type'], l['value'])), [
      ('hospital', 'CITY hospital'),
      ('doctor', 'City Hospital'),
      ('hospital', 'New Clinic'),
    ]);
    // A backup label whose id is used gets a new one.
    expect(labels.last['id'], isNot('other-id'));
  });

  test('UT-DUP-17 lookalikes pair oldest first; links follow the answer; the '
      'counts', () async {
    // Three symptoms on each side look alike; a visit links each backup one.
    final other = await TestDb.create();
    await addProfileRow(other.db, 'p1');
    await sql('DELETE FROM labels');
    for (final (db, prefix) in [(other.db, 'b'), (phone.db, 'ph')]) {
      for (final age in [3, 1, 2]) {
        await addRow(
          db,
          'symptoms',
          '$prefix$age',
          extra: {'description': 'Cough', 'created_utc_ms': age},
        );
      }
    }
    await addRow(other.db, 'doctor_visits', 'bv');
    for (final age in [1, 2, 3]) {
      await insert(other.db, 'doctor_visit_symptoms', {
        'visit_id': 'bv',
        'symptom_id': 'b$age',
      });
    }
    await addAttachment(other.db, 'cough', 'symptom', 'b2', bytes: [1]);
    final file = await phone.backupOf(other.db);
    await other.dispose();
    final match = {'p1': const MergeProfile()};
    final found = await phone.pairs(file, match);
    expect(found.map((p) => (p.backupId, p.phoneId, p.kind)), [
      ('b1', 'ph1', DuplicateKind.lookalike),
      ('b2', 'ph2', DuplicateKind.lookalike),
      ('b3', 'ph3', DuplicateKind.lookalike),
    ]);
    final counts = await phone.service.merge(
      file: file,
      password: backupPassword,
      backup: await phone.inspect(file),
      decisions: ImportDecisions(
        profiles: match,
        records: {
          for (final (pair, answer) in [
            ('b1', PairResolution.keepPhone),
            ('b2', PairResolution.keepBoth),
            ('b3', PairResolution.keepBackup),
          ])
            (found.first.table, pair): answer,
        },
      ),
    );
    // The visit is added; so is b2; b3 replaces ph3; the profile and b1 are
    // skipped.
    expect(
      counts,
      const ImportCounts(added: 2, replaced: 1, skipped: 2, attachments: 1),
    );
    expect(
      await phone.column(
        'SELECT symptom_id FROM doctor_visit_symptoms '
        "WHERE visit_id = 'bv' ORDER BY symptom_id",
      ),
      ['b2', 'b3', 'ph1'],
    );
    expect(
      await phone.column(
        "SELECT id FROM symptoms WHERE description = 'Cough' ORDER BY id",
      ),
      ['b2', 'b3', 'ph1', 'ph2'],
    );
  });

  test(
    'UT-DUP-18 "keep backup" on a lookalike takes the record\'s place',
    () async {
      // The phone's medicine has another id than the backup's; a binned dose
      // and the dose in the journal link to it, and it has a photo.
      await addAttachment(source.db, 'strip', 'medicine', 'm1', bytes: [7, 7]);
      await sql('UPDATE medicine_doses SET deleted_utc_ms = 9');
      await addRow(phone.db, 'medicine_doses', 'live-dose');
      await addRow(
        phone.db,
        'medicines',
        'mine',
        extra: {'name': 'Medicine A', 'name_norm': 'medicine a', 'notes': 'x'},
      );
      await sql(
        "UPDATE medicine_dose_items SET medicine_id = 'mine' WHERE id = 'i1'",
      );
      await sql("UPDATE medicine_dose_item_replaced SET medicine_id = 'mine'");
      await insert(phone.db, 'medicine_dose_items', {
        'id': 'live-item',
        'dose_id': 'live-dose',
        'medicine_id': 'mine',
        'sort_order': 0,
      });
      await sql('DELETE FROM medicines WHERE id = \'m1\'');
      await addAttachment(
        phone.db,
        'phone-strip',
        'medicine',
        'mine',
        bytes: [7, 7],
      );
      // The backup has no attachment data.
      final file = await phone.backupOf(source.db, attachments: false);
      final pair = (await phone.pairs(file))
          .where((p) => p.kind == DuplicateKind.lookalike)
          .single;
      expect((pair.backupId, pair.phoneId), ('m1', 'mine'));
      final counts = await phone.merge(file, answer: PairResolution.keepBackup);
      expect(counts.replaced, 1);
      // The old record is gone, not binned.
      expect(await phone.column('SELECT id FROM medicines'), ['m1']);
      expect(
        await phone.column(
          "SELECT id FROM attachments WHERE owner_id = 'mine'",
        ),
        isEmpty,
      );
      // Phone links, also of the binned dose, point to the new record.
      expect(
        await phone.column(
          'SELECT medicine_id FROM medicine_dose_items '
          "WHERE id IN ('i1', 'live-item')",
        ),
        ['m1', 'm1'],
      );
      expect(
        await phone.column(
          "SELECT medicine_id FROM medicine_dose_item_replaced WHERE id = 'r1'",
        ),
        ['m1'],
      );
      // The photo came over from the erased record by its checksum.
      final strip = await phone.query(
        'SELECT a.owner_id, a.data_missing, length(d.bytes) AS length '
        'FROM attachments a JOIN attachment_data d ON d.attachment_id = a.id '
        "WHERE a.id = 'strip'",
      );
      expect(strip, [
        {'owner_id': 'm1', 'data_missing': 0, 'length': 2},
      ]);
      // Merging the same file again finds it identical.
      final again = await phone.detector(await phone.inspect(file));
      expect(
        again
            .classifyRecords({'p1': 'p1'})
            .where((f) => f.backupId == 'm1')
            .single,
        isA<SkippedRecord>(),
      );
    },
  );
}
