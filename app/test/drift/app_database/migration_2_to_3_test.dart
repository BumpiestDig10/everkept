import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

import 'generated/schema.dart';

/// UT-DB-17 (owner Q-86): the migration of `05_DATA_MODEL.md` §9.2 on a
/// version 2 database with reminders of every type.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  void seedV2(Database raw, {bool orphan = false}) {
    void run(String sql) => raw.execute(sql);
    run(
      "INSERT INTO profiles (id, name, name_norm, created_utc_ms, "
      "updated_utc_ms) VALUES ('p1', 'Test Person', 'test person', 1, 1)",
    );
    run(
      "INSERT INTO medicines (id, profile_id, name, name_norm, status, "
      "created_utc_ms, updated_utc_ms) VALUES ('m1', 'p1', 'Medicine A', "
      "'medicine a', 'active', 1, 1)",
    );
    run(
      "INSERT INTO medicine_schedule_times (id, medicine_id, time_kind, "
      "minute, bucket) VALUES ('st1', 'm1', 'approx', 480, NULL)",
    );
    void reminder(
      String id,
      String type, {
      String? time,
      int? minute,
      int? start,
      int? end,
      int? interval,
      int mask = 127,
      int enabled = 1,
      String profile = 'p1',
    }) => run(
      'INSERT INTO reminders (id, profile_id, reminder_type, schedule_time_id, '
      'minute, window_start_minute, window_end_minute, interval_hours, '
      'weekdays_mask, enabled, created_utc_ms, updated_utc_ms) VALUES '
      "('$id', '$profile', '$type', ${time == null ? 'NULL' : "'$time'"}, "
      '${minute ?? 'NULL'}, ${start ?? 'NULL'}, ${end ?? 'NULL'}, '
      '${interval ?? 'NULL'}, $mask, $enabled, 5, 6)',
    );
    reminder('r1', 'medicine', time: 'st1');
    reminder('r2', 'water', start: 480, end: 1200, interval: 45, mask: 31);
    reminder('r3', 'food', minute: 720, enabled: 0);
    reminder('r4', 'sleep', minute: 1320);
    reminder('r5', 'exercise', minute: 420, mask: 96);
    if (orphan) reminder('r6', 'food', minute: 60, profile: 'ghost');
  }

  Future<List<Map<String, Object?>>> rows(
    GeneratedDatabase db,
    String sql,
  ) async => [for (final r in await db.customSelect(sql).get()) r.data];

  test('UT-DB-17 version 2 → 3 keeps every reminder and adds bucket NULL and '
      'an empty reminder_medicines', () async {
    final schema = await verifier.schemaAt(2);
    seedV2(schema.rawDatabase);
    final before = schema.rawDatabase
        .select('SELECT * FROM reminders ORDER BY id')
        .map((r) => Map<String, Object?>.of(r))
        .toList();
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);

    final after = await rows(db, 'SELECT * FROM reminders ORDER BY id');
    expect(after, hasLength(5));
    for (var i = 0; i < after.length; i++) {
      expect(after[i]['bucket'], isNull);
      final same = Map<String, Object?>.of(after[i])..remove('bucket');
      expect(same, before[i]);
    }
    expect(await rows(db, 'SELECT * FROM reminder_medicines'), isEmpty);
    // The new column's CHECK is there.
    await expectLater(
      db.customStatement(
        "UPDATE reminders SET bucket = 'noon' WHERE id = 'r3'",
      ),
      throwsA(isA<Object>()),
    );
    await db.customStatement(
      "UPDATE reminders SET bucket = 'morning', minute = NULL WHERE id = 'r3'",
    );
    await db.close();
  });

  test('UT-DB-17 a step that fails (a row with a missing profile) rolls back '
      'as E-DB-102 and keeps version 2', () async {
    final schema = await verifier.schemaAt(2);
    seedV2(schema.rawDatabase, orphan: true);
    final db = AppDatabase(schema.newConnection());
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(
        isA<AppError>()
            .having((e) => e.code, 'code', 'E-DB-102')
            .having((e) => e.kind, 'kind', AppErrorKind.migrationFailed),
      ),
    );
    await db.close();
    final raw = schema.rawDatabase;
    expect(raw.select('PRAGMA user_version').single.values.single, 2);
    expect(
      raw
          .select(
            "SELECT name FROM sqlite_master WHERE name = 'reminder_medicines'",
          )
          .length,
      0,
    );
    final columns = raw
        .select("SELECT name FROM pragma_table_info('reminders')")
        .map((r) => r['name'])
        .toList();
    expect(columns, isNot(contains('bucket')));
    expect(raw.select('SELECT id FROM reminders').length, 6);
  });
}
