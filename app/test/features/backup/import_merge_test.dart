import 'package:flutter_test/flutter_test.dart';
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
  });
  tearDown(() async {
    await source.dispose();
    await phone.dispose();
  });

  Future<void> sql(String statement) => phone.db.customStatement(statement);

  test('UT-BAK-11 a merge with no overlap adds everything', () async {
    await addProfileRow(phone.db, 'x');
    await addFood(phone.db, 'own', profile: 'x');
    final counts = await phone.merge(await phone.backupOf(source.db));
    expect(counts, const ImportCounts(added: 7, attachments: 2));
    final after = await dumpOf(phone.db, all: false);
    final theirs = await dumpOf(source.db, all: false);
    for (final MapEntry(key: table, value: rows) in theirs.entries) {
      expect(after[table], containsAll(rows), reason: table);
    }
    // The phone's own rows are still there.
    expect(await phone.column('SELECT id FROM food_entries ORDER BY id'), [
      'f1',
      'own',
    ]);
  });

  test('UT-BAK-12 rows without data keep the phone\'s data', () async {
    await phone.replace(await phone.backupOf(source.db));
    final without = await phone.backupOf(source.db, attachments: false);
    Future<List<Map<String, Object?>>> data() => phone.query(
      'SELECT a.id, a.data_missing, a.sha256_hex, d.bytes FROM attachments a '
      'LEFT JOIN attachment_data d ON d.attachment_id = a.id ORDER BY a.id',
    );
    final before = (await data()).toString();
    // Identical records are left alone.
    expect(await phone.merge(without), const ImportCounts(skipped: 7));
    expect((await data()).toString(), before);
    // An overwritten record keeps its attachments' data too.
    await sql("UPDATE doctor_visits SET notes = 'mine' WHERE id = 'v1'");
    final counts = await phone.merge(
      without,
      answer: PairResolution.keepBackup,
    );
    expect(counts, const ImportCounts(replaced: 1, skipped: 6, attachments: 1));
    expect((await data()).toString(), before);
    expect(await phone.column('SELECT notes FROM doctor_visits'), [null]);
  });

  test(
    'UT-BAK-13 links point to the phone medicine after "keep phone"',
    () async {
      // The phone has the same medicine under another id, and not the dose.
      await addProfileRow(phone.db, 'p1');
      await addRow(
        phone.db,
        'medicines',
        'mine',
        extra: {'name': 'Medicine A', 'name_norm': 'medicine a'},
      );
      await phone.merge(
        await phone.backupOf(source.db),
        answer: PairResolution.keepPhone,
      );
      expect(await phone.column('SELECT id FROM medicines'), ['mine']);
      expect(
        await phone.column('SELECT medicine_id FROM medicine_dose_items'),
        ['mine'],
      );
      expect(
        await phone.column(
          'SELECT medicine_id FROM medicine_dose_item_replaced',
        ),
        ['mine'],
      );
      // Nothing of the left-out medicine came along: no schedule, so its
      // reminder is skipped too.
      expect(
        await phone.query('SELECT * FROM medicine_schedule_times'),
        isEmpty,
      );
      expect(await phone.query('SELECT * FROM reminders'), isEmpty);
    },
  );

  test('UT-BAK-18 links to the bin: identical on the same phone, empty on '
      'another', () async {
    final db = source.db;
    await addRow(db, 'medicines', 'm-bin', deleted: 9);
    await addRow(db, 'doctor_visits', 'v-bin', deleted: 9);
    await addRow(db, 'symptoms', 's-bin', deleted: 9);
    for (final statement in [
      "UPDATE medicines SET prescribed_visit_id = 'v-bin' WHERE id = 'm1'",
      "UPDATE medicine_dose_items SET medicine_id = 'm-bin' WHERE id = 'i1'",
      "UPDATE medicine_dose_item_replaced SET medicine_id = 'm-bin' "
          "WHERE id = 'r1'",
      "INSERT INTO doctor_visit_symptoms VALUES ('v1', 's-bin')",
    ]) {
      await db.customStatement(statement);
    }
    final file = await phone.backupOf(db);
    // Back into the phone it came from, with its bin.
    final same = await ImportPhone.on(source);
    final before = await same.dump();
    expect(await same.merge(file), const ImportCounts(skipped: 7));
    expect(await same.dump(), before);
    await same.dispose();

    // Into an empty phone: the links are empty, the names stay.
    await phone.merge(file);
    expect(await phone.column('SELECT prescribed_visit_id FROM medicines'), [
      null,
    ]);
    expect(
      await phone.query(
        'SELECT medicine_id, medicine_name_snapshot FROM medicine_dose_items',
      ),
      [
        {'medicine_id': null, 'medicine_name_snapshot': 'Medicine A'},
      ],
    );
    expect(
      await phone.column('SELECT medicine_id FROM medicine_dose_item_replaced'),
      [null],
    );
    expect(await phone.column('SELECT symptom_id FROM doctor_visit_symptoms'), [
      's1',
    ]);
  });

  test('UT-BAK-20 copies take the phone\'s bytes only when the checksums '
      'match', () async {
    await phone.replace(await phone.backupOf(source.db));
    await sql("UPDATE doctor_visits SET notes = 'mine' WHERE id = 'v1'");
    await sql("UPDATE symptoms SET notes = 'mine' WHERE id = 's1'");
    final without = await phone.backupOf(
      source.db,
      attachments: false,
      change: (json) {
        for (final row in jsonRows(json, 'attachments')) {
          final map = row! as Map<String, Object?>;
          // The symptom's attachment carries the export's empty mark.
          if (map['id'] == 'att2') map['sha256_hex'] = '';
        }
      },
    );
    await phone.merge(without, answer: PairResolution.keepBoth);
    Future<Map<String, Object?>> copyOf(
      String ownerType,
      String original,
    ) async => (await phone.query(
      'SELECT a.id, a.data_missing, length(d.bytes) AS length '
      'FROM attachments a LEFT JOIN attachment_data d '
      'ON d.attachment_id = a.id '
      "WHERE a.owner_type = '$ownerType' AND a.id != '$original'",
    )).single;
    final matching = await copyOf('doctor_visit', 'att1');
    expect((matching['data_missing'], matching['length']), (0, 150000));
    final marked = await copyOf('symptom', 'att2');
    expect((marked['data_missing'], marked['length']), (1, null));

    // [Keep both] for a matched profile; one checksum differs now.
    await phone.replace(await phone.backupOf(source.db));
    await sql("UPDATE profiles SET doctor_notes = 'mine' WHERE id = 'p1'");
    await sql("UPDATE attachments SET sha256_hex = 'other' WHERE id = 'att2'");
    await phone.merge(
      await phone.backupOf(source.db, attachments: false),
      profiles: {'p1': const AddProfile(newName: 'Backup Person')},
    );
    final copies = await phone.query(
      "SELECT owner_type, data_missing FROM attachments WHERE id NOT IN "
      "('att1', 'att2') ORDER BY owner_type",
    );
    expect(copies, [
      {'owner_type': 'doctor_visit', 'data_missing': 0},
      {'owner_type': 'symptom', 'data_missing': 1},
    ]);
  });
}
