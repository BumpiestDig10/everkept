import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';
import 'import_fixtures.dart';

/// UT-BAK-22 (owner Q-86): backup format 3 with `reminders.bucket` and
/// `reminder_medicines`, and the mapper for version-2 backups.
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

  Future<void> listReminders() async {
    await addRow(
      source.db,
      'medicines',
      'm2',
      extra: {'name': 'Medicine B', 'name_norm': 'medicine b'},
    );
    await addRow(
      source.db,
      'medicines',
      'm-bin',
      deleted: 5,
      extra: {'name': 'Medicine C', 'name_norm': 'medicine c'},
    );
    for (final (id, bucket, minute) in [
      ('lr1', 'morning', null),
      ('lr2', null, 600),
      ('lr3', 'evening', null),
    ]) {
      await addRow(
        source.db,
        'reminders',
        id,
        extra: {
          'reminder_type': 'medicine',
          'bucket': bucket,
          'minute': minute,
          'weekdays_mask': 127,
          'enabled': 1,
        },
      );
    }
    await addRow(
      source.db,
      'reminders',
      'meal',
      extra: {
        'reminder_type': 'food',
        'bucket': 'afternoon',
        'weekdays_mask': 127,
        'enabled': 1,
      },
    );
    for (final (reminder, medicine, order) in [
      ('lr1', 'm1', 0),
      ('lr1', 'm2', 1),
      ('lr1', 'm-bin', 2),
      ('lr2', 'm2', 0),
      ('lr3', 'm-bin', 0),
    ]) {
      await insert(source.db, 'reminder_medicines', {
        'reminder_id': reminder,
        'medicine_id': medicine,
        'sort_order': order,
      });
    }
  }

  test('UT-BAK-22 a version 3 round trip keeps bucket and the links; a link '
      'to a medicine not in the file and a list reminder with no link left '
      'are not exported', () async {
    await listReminders();
    final backup = await parsePlain(await plaintextOf(source.db));
    final reminders = backup.data.rows(BackupTable.reminders);
    expect(
      {for (final r in reminders) r['id']},
      {'rem1', 'lr1', 'lr2', 'meal'},
    );
    expect(
      {for (final r in reminders) r['id']: r['bucket']},
      {'rem1': null, 'lr1': 'morning', 'lr2': null, 'meal': 'afternoon'},
    );
    expect(
      [
        for (final r in backup.data.rows(BackupTable.reminderMedicines))
          '${r['reminder_id']}/${r['medicine_id']}/${r['sort_order']}',
      ],
      ['lr1/m1/0', 'lr1/m2/1', 'lr2/m2/0'],
    );

    await phone.replace(await phone.backupOf(source.db));
    expect(await phone.column('SELECT id FROM reminders ORDER BY id'), [
      'lr1',
      'lr2',
      'meal',
      'rem1',
    ]);
    expect(await phone.column('SELECT bucket FROM reminders ORDER BY id'), [
      'morning',
      null,
      'afternoon',
      null,
    ]);
    expect(
      await phone.column(
        'SELECT reminder_id || medicine_id FROM reminder_medicines '
        'ORDER BY reminder_id, sort_order',
      ),
      ['lr1m1', 'lr1m2', 'lr2m2'],
    );
  });

  test('UT-BAK-22 on import a link to a medicine that does not exist is left '
      'out, and a list reminder left with none is not added', () async {
    await listReminders();
    // The file says lr1 also links to a medicine nobody has.
    final file = await phone.backupOf(
      source.db,
      change: (json) {
        jsonRows(json, 'reminder_medicines').add({
          'reminder_id': 'lr1',
          'medicine_id': 'm-ghost',
          'sort_order': 3,
        });
        jsonRows(json, 'reminder_medicines').removeWhere(
          (r) =>
              (r! as Map<String, Object?>)['reminder_id'] == 'lr2' ||
              (r as Map<String, Object?>)['reminder_id'] == 'lr3',
        );
      },
    );
    await phone.replace(file);
    expect(
      await phone.column(
        'SELECT medicine_id FROM reminder_medicines '
        "WHERE reminder_id = 'lr1' ORDER BY sort_order",
      ),
      ['m1', 'm2'],
    );
    expect(
      await phone.column("SELECT id FROM reminders WHERE id = 'lr2'"),
      isEmpty,
    );
  });

  for (final replace in [true, false]) {
    test(
      'UT-BAK-22 a version 2 backup imports with '
      '${replace ? 'Replace' : 'Merge'}: reminders get bucket NULL',
      () async {
        final plain = withJson(await plaintextOf(source.db), (json) {
          json['schemaVersion'] = 2;
          for (final r in jsonRows(json, 'reminders')) {
            (r! as Map<String, Object?>).remove('bucket');
          }
          (json['tables']! as Map<String, Object?>).remove(
            'reminder_medicines',
          );
        });
        final file = await phone.write(await fileOf(plain, schemaVersion: 2));
        if (replace) {
          await phone.replace(file);
        } else {
          await phone.merge(file);
        }
        expect(await phone.column('SELECT id FROM reminders'), ['rem1']);
        expect(await phone.column('SELECT bucket FROM reminders'), [null]);
        expect(await phone.column('SELECT * FROM reminder_medicines'), isEmpty);
      },
    );
  }
}
