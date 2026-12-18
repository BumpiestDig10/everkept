import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_entry.dart';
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
    'UT-BAK-05 schemaVersion 4 gives E-BAK-602 after the first chunk',
    () async {
      final newer = withJson(await plaintextOf(t.db), (j) {
        j['schemaVersion'] = 4;
        // A newer version may also have tables this one does not know.
        (j['tables']! as Map<String, Object?>)['new_table'] = <Object?>[];
      });
      final file = await fileOf(newer, schemaVersion: 4);
      await expectLater(parseFile(file), failsWith('E-BAK-602'));
      await expectLater(
        parseFile(file, password: 'wrong password'),
        failsWith('E-BAK-601'),
      );
    },
  );

  test('UT-BAK-06 bad plaintext gives E-BAK-601', () async {
    final plain = await plaintextOf(t.db);
    final all = entriesOf(plain);
    final json = all.first;
    final att = all[1];
    final end = all.last;
    final Uint8List nothing = Uint8List(0);
    final bad = <String, Uint8List>{
      'no data.json': streamOf([att, end]),
      'data.json not first': streamOf([att, json, end]),
      'two data.json': streamOf([json, json, end]),
      'other JSON name': streamOf([
        (type: 1, name: 'x.json', data: json.data),
        end,
      ]),
      'unknown entry type': streamOf([
        json,
        (type: 3, name: 'att/att1', data: att.data),
        end,
      ]),
      'no end marker': streamOf([json, att]),
      'end marker with data': streamOf([
        json,
        (type: 255, name: '', data: Uint8List(1)),
      ]),
      'data after the end': Uint8List.fromList([...plain, 0]),
      'cut inside an entry': plain.sublist(0, plain.length - 20),
      'unknown attachment': streamOf([
        json,
        (type: 2, name: 'att/none', data: att.data),
        end,
      ]),
      'attachment twice': streamOf([json, att, att, end]),
      'wrong length': streamOf([
        json,
        (type: 2, name: att.name, data: nothing),
        end,
      ]),
      'att without includesAttachments': withJson(
        plain,
        (j) => j['includesAttachments'] = false,
      ),
      'not JSON': streamOf([
        (type: 1, name: 'data.json', data: Uint8List.fromList([123, 0])),
        end,
      ]),
      'huge length': Uint8List.fromList([
        ...streamOf([json]),
        ...backupEntryHeader(2, att.name, 1 << 40),
      ]),
    };
    for (final MapEntry(:key, :value) in bad.entries) {
      await expectLater(parsePlain(value), failsWith('E-BAK-601'), reason: key);
    }
    // A file cut short stays "incomplete".
    final file = await fileOf(plain);
    await expectLater(
      parseFile(file.sublist(0, file.length - 10)),
      failsWith('E-BAK-603'),
    );
  });

  test('UT-BAK-07 a child row without its parent is rejected', () async {
    final plain = await plaintextOf(t.db);
    // (table, column) that must name a row in the file.
    const parents = [
      ('doctor_visits', 'profile_id'),
      ('medicines', 'profile_id'),
      ('attachments', 'profile_id'),
      ('reminders', 'profile_id'),
      ('doctor_visit_symptoms', 'visit_id'),
      ('medicine_schedule_times', 'medicine_id'),
      ('medicine_dose_items', 'dose_id'),
      ('medicine_dose_item_replaced', 'item_id'),
      ('symptom_sections', 'symptom_id'),
      ('symptom_entries', 'symptom_id'),
      ('symptom_entries', 'section_id'),
      ('attachments', 'owner_id'),
      ('attachments', 'owner_type'),
    ];
    for (final (table, column) in parents) {
      final changed = withJson(plain, (j) {
        (jsonRows(j, table).first! as Map<String, Object?>)[column] = 'none';
      });
      await expectLater(
        parsePlain(changed),
        failsWith('E-BAK-601'),
        reason: '$table.$column',
      );
    }
  });

  test(
    'UT-BAK-08 unknown, missing or wrongly typed values are rejected',
    () async {
      final plain = await plaintextOf(t.db);
      Map<String, Object?> first(Map<String, Object?> j, String table) =>
          jsonRows(j, table).first! as Map<String, Object?>;
      final bad = <String, void Function(Map<String, Object?>)>{
        'unknown column': (j) => first(j, 'food_entries')['extra'] = 1,
        'missing id': (j) => first(j, 'food_entries').remove('id'),
        'missing created': (j) =>
            first(j, 'food_entries').remove('created_utc_ms'),
        'required is null': (j) => first(j, 'medicines')['status'] = null,
        'text for int': (j) => first(j, 'symptoms')['severity'] = '6',
        'int for text': (j) => first(j, 'food_entries')['description'] = 5,
        'decimal': (j) => first(j, 'symptoms')['severity'] = 6.5,
        'bool flag': (j) => first(j, 'symptoms')['is_ongoing'] = true,
        'flag 2': (j) => first(j, 'symptoms')['is_ongoing'] = 2,
        'unknown table': (j) =>
            (j['tables']! as Map<String, Object?>)['settings'] = <Object?>[],
        'missing table': (j) =>
            (j['tables']! as Map<String, Object?>).remove('labels'),
        'table not a list': (j) =>
            (j['tables']! as Map<String, Object?>)['labels'] = 1,
        'row not an object': (j) => jsonRows(j, 'labels').add(1),
        'repeated id': (j) =>
            jsonRows(j, 'food_entries').add(first(j, 'food_entries')),
        'unknown top key': (j) => j['extra'] = 1,
        'other format': (j) => j['format'] = 'other',
      };
      for (final MapEntry(:key, :value) in bad.entries) {
        await expectLater(
          parsePlain(withJson(plain, value)),
          failsWith('E-BAK-601'),
          reason: key,
        );
      }
      // A column that may be empty can be left out.
      final left = await parsePlain(
        withJson(plain, (j) => first(j, 'food_entries').remove('notes')),
      );
      expect(left.data.rows(BackupTable.foodEntries).single['notes'], isNull);
    },
  );

  test('UT-BAK-15 schema versions and attachment checksums', () async {
    final plain = await plaintextOf(t.db);
    Uint8List version(int v) => withJson(plain, (j) => j['schemaVersion'] = v);
    // Version 1 in both.
    await expectLater(
      parseFile(await fileOf(version(1), schemaVersion: 1)),
      failsWith('E-BAK-601'),
    );
    // The header and data.json disagree.
    await expectLater(parsePlain(version(1)), failsWith('E-BAK-601'));
    // A checksum that doesn't match its bytes.
    final changed = withJson(plain, (j) {
      (jsonRows(j, 'attachments').first!
              as Map<String, Object?>)['sha256_hex'] =
          '0' * 64;
    });
    await expectLater(parsePlain(changed), failsWith('E-BAK-601'));
    // The export's empty mark is accepted.
    final marked = await parsePlain(
      withJson(plain, (j) {
        (jsonRows(j, 'attachments').first!
                as Map<String, Object?>)['sha256_hex'] =
            '';
      }),
    );
    expect(marked.attachmentsWithData, {'att1', 'att2'});
  });
}
