import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';

import 'test_db.dart';

const _tables = [
  'profiles',
  'labels',
  'settings',
  'doctor_visits',
  'doctor_visit_symptoms',
  'medicines',
  'medicine_schedule_times',
  'medicine_doses',
  'medicine_dose_items',
  'medicine_dose_item_replaced',
  'food_entries',
  'activities',
  'symptoms',
  'symptom_sections',
  'symptom_entries',
  'attachments',
  'attachment_data',
  'attachment_thumbs',
  'reminders',
  'reminder_medicines',
  'reminder_notifications',
];

void main() {
  late TestDb t;

  setUp(() async => t = await TestDb.create());
  tearDown(() async => t.dispose());

  Future<List<String>> names(String type) async {
    final rows = await t.db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = '$type' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    return rows.map((r) => r.read<String>('name')).toList()..sort();
  }

  test('schema version 3 creates all 21 tables of 05 section 2', () async {
    expect(t.db.schemaVersion, 3);
    expect(await names('table'), (List<String>.of(_tables)..sort()));
  });

  test('the indexes of 05 section 2.12 exist', () async {
    final indexes = await names('index');
    for (final table in [
      'doctor_visits',
      'food_entries',
      'activities',
      'symptoms',
    ]) {
      expect(indexes, contains('idx_${table}_start'));
      expect(indexes, contains('idx_${table}_end'));
      expect(indexes, contains('idx_${table}_created'));
    }
    expect(indexes, contains('idx_medicine_doses_start'));
    expect(indexes, contains('idx_medicine_doses_created'));
    expect(indexes, contains('idx_attachments_owner'));
    expect(indexes, contains('idx_medicines_name'));
  });

  test('the pragmas of 06 section 8 are on', () async {
    Future<Object?> pragma(String name) async {
      final rows = await t.db.customSelect('PRAGMA $name').get();
      return rows.first.data.values.first;
    }

    expect(await pragma('foreign_keys'), 1);
    expect(await pragma('secure_delete'), 1);
    expect(await pragma('temp_store'), 2);
    expect(await pragma('auto_vacuum'), 2);
  });

  test('CHECK constraints from 05 section 2 are in the schema', () async {
    final rows = await t.db
        .customSelect("SELECT name, sql FROM sqlite_master WHERE type='table'")
        .get();
    final sql = {
      for (final r in rows) r.read<String>('name'): r.read<String>('sql'),
    };
    for (final table in [
      'doctor_visits',
      'food_entries',
      'activities',
      'symptoms',
    ]) {
      expect(sql[table], contains('start_kind IN'), reason: table);
      expect(sql[table], contains('end_kind IN'), reason: table);
    }
    expect(sql['medicine_doses'], contains('start_kind IN'));
    expect(sql['medicine_doses'], isNot(contains('end_kind')));
    expect(sql['symptom_entries'], contains('start_kind IN'));
    expect(sql['symptoms'], contains('severity BETWEEN 1 AND 10'));
    expect(sql['labels'], contains('UNIQUE'));
    expect(sql['attachments'], contains("'application/pdf'"));
    expect(sql['reminders'], contains('weekdays_mask BETWEEN 0 AND 127'));
  });

  test('a row that breaks a CHECK is rejected', () async {
    await t.db.customStatement(
      "INSERT INTO profiles (id, name, name_norm, created_utc_ms, "
      "updated_utc_ms) VALUES ('p', 'Test Person', 'test person', 1, 1)",
    );
    await expectLater(
      t.db.customStatement(
        'INSERT INTO symptoms (id, profile_id, severity, is_ongoing, '
        "created_utc_ms, updated_utc_ms) VALUES ('s', 'p', 11, 0, 1, 1)",
      ),
      throwsA(anything),
    );
    // A bucket time with a minute breaks the group rule.
    await expectLater(
      t.db.customStatement(
        'INSERT INTO food_entries (id, profile_id, start_kind, '
        'start_local_date, start_minute, start_bucket, start_tz_id, '
        'start_utc_offset_min, start_sort_utc_ms, created_utc_ms, '
        "updated_utc_ms) VALUES ('f', 'p', 'bucket', '2026-11-15', 480, "
        "'morning', 'Asia/Kolkata', 330, 1, 1, 1)",
      ),
      throwsA(anything),
    );
    // A foreign key to a missing profile is rejected.
    await expectLater(
      t.db.customStatement(
        "INSERT INTO food_entries (id, profile_id, created_utc_ms, "
        "updated_utc_ms) VALUES ('f2', 'nobody', 1, 1)",
      ),
      throwsA(anything),
    );
    // A valid row with no time at all is accepted (D-40/D-41).
    await t.db.customStatement(
      "INSERT INTO food_entries (id, profile_id, created_utc_ms, "
      "updated_utc_ms) VALUES ('f3', 'p', 1, 1)",
    );
    final count = await t.db
        .customSelect('SELECT count(*) AS c FROM food_entries')
        .getSingle();
    expect(count.read<int>('c'), 1);
  });

  test('UT-DB-02 opening with the wrong key fails with E-KEY-201', () async {
    await t.db.close();
    await expectLater(
      AppDatabase.open(t.file, otherPassphrase),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-201')),
    );
    await t.reopen();
  });
}
