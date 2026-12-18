import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show Database;
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';

import '../../core/db/test_db.dart';
import 'generated/schema.dart';

/// UT-DB-14 and UT-DB-15 (owner Q-44): the migration of `05_DATA_MODEL.md`
/// §9.1 on a version 1 database with data.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // The version 1 data of UT-DB-14. A = Medicine A, B = Medicine B, C = C.
  void seedV1(Database raw) {
    void run(String sql) => raw.execute(sql);
    run(
      "INSERT INTO profiles (id, name, name_norm, created_utc_ms, "
      "updated_utc_ms) VALUES ('p1', 'Test Person', 'test person', 1, 1)",
    );
    for (final m in ['a', 'b', 'c']) {
      run(
        "INSERT INTO medicines (id, profile_id, name, name_norm, status, "
        "created_utc_ms, updated_utc_ms) VALUES ('m$m', 'p1', "
        "'Medicine ${m.toUpperCase()}', 'medicine $m', 'active', 1, 1)",
      );
    }
    void dose(String id, int substitution, {int? deleted}) => run(
      "INSERT INTO medicine_doses (id, profile_id, is_substitution, "
      "created_utc_ms, updated_utc_ms, deleted_utc_ms) VALUES ('$id', 'p1', "
      '$substitution, 1, 1, ${deleted ?? 'NULL'})',
    );
    void item(
      String id,
      String dose,
      String? medicine,
      String name,
      int sub,
      int sort,
    ) => run(
      "INSERT INTO medicine_dose_items (id, dose_id, medicine_id, "
      'medicine_name_snapshot, is_substitute, sort_order) VALUES '
      "('$id', '$dose', ${medicine == null ? 'NULL' : "'$medicine'"}, "
      "'$name', $sub, $sort)",
    );
    void replaced(String id, String dose, String medicine, String name) => run(
      "INSERT INTO medicine_dose_replaced (id, dose_id, medicine_id, "
      "medicine_name_snapshot) VALUES ('$id', '$dose', '$medicine', '$name')",
    );
    // d1: B + C instead of A.
    dose('d1', 1);
    item('i1', 'd1', 'mb', 'Medicine B', 1, 0);
    item('i2', 'd1', 'mc', 'Medicine C', 1, 1);
    replaced('r1', 'd1', 'ma', 'Medicine A');
    // d2: C instead of A + B.
    dose('d2', 1);
    item('i3', 'd2', 'mc', 'Medicine C', 1, 0);
    replaced('r2', 'd2', 'ma', 'Medicine A');
    replaced('r3', 'd2', 'mb', 'Medicine B');
    // d3: A normally, C instead of B.
    dose('d3', 1);
    item('i4', 'd3', 'ma', 'Medicine A', 0, 0);
    item('i5', 'd3', 'mc', 'Medicine C', 1, 1);
    replaced('r4', 'd3', 'mb', 'Medicine B');
    // d4: the old switch on and nothing else.
    dose('d4', 1);
    // d5: replaced medicines but no ticked item.
    dose('d5', 1);
    item('i6', 'd5', 'ma', 'Medicine A', 0, 0);
    replaced('r5', 'd5', 'mb', 'Medicine B');
    // d6: an item with no medicine and an item of an erased medicine.
    dose('d6', 0);
    item('i7', 'd6', null, 'Unnamed medicine', 0, 0);
    item('i8', 'd6', null, 'Medicine X', 0, 1);
    // d7: a dose in the bin, C instead of A.
    dose('d7', 1, deleted: 5);
    item('i9', 'd7', 'mc', 'Medicine C', 1, 0);
    replaced('r6', 'd7', 'ma', 'Medicine A');
    run(
      "INSERT INTO attachments (id, profile_id, owner_type, owner_id, label, "
      "file_name, mime_type, size_bytes, sha256_hex, created_utc_ms) VALUES "
      "('f1', 'p1', 'medicine_dose', 'd1', 'other', 'x.jpg', 'image/jpeg', "
      "3, 'abc', 1)",
    );
  }

  Future<List<Map<String, Object?>>> rows(AppDatabase db, String sql) async =>
      (await db.customSelect(sql).get()).map((r) => r.data).toList();

  test('UT-DB-14 version 1 data is converted as 05 §9.1 says', () async {
    final schema = await verifier.schemaAt(1);
    seedV1(schema.rawDatabase);
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);

    // Item rows: every old one keeps its id and columns; the old "Unnamed
    // medicine" item with no link has a NULL snapshot, the erased one keeps
    // its real name.
    final items = {
      for (final r in await rows(db, 'SELECT * FROM medicine_dose_items'))
        r['id']: r,
    };
    expect(items['i7']!['medicine_name_snapshot'], isNull);
    expect(items['i8']!['medicine_name_snapshot'], 'Medicine X');
    expect(items['i1']!['medicine_name_snapshot'], 'Medicine B');
    expect(items['i1']!['medicine_id'], 'mb');

    // d1: A is copied to B and to C.
    Future<List<String>> insteadOf(String itemId) async => [
      for (final r in await rows(
        db,
        'SELECT medicine_name_snapshot AS n FROM medicine_dose_item_replaced '
        "WHERE item_id = '$itemId' ORDER BY sort_order",
      ))
        r['n']! as String,
    ];
    expect(await insteadOf('i1'), ['Medicine A']);
    expect(await insteadOf('i2'), ['Medicine A']);
    // d2: A and B, in their old order.
    expect(await insteadOf('i3'), ['Medicine A', 'Medicine B']);
    // d3: B only on the ticked item.
    expect(await insteadOf('i4'), isEmpty);
    expect(await insteadOf('i5'), ['Medicine B']);
    // d7 (in the bin) is converted the same way.
    expect(await insteadOf('i9'), ['Medicine A']);

    // d4 (switch only) and d5 (replaced, none ticked) each get one
    // "Medicine not specified" substitute item.
    Future<List<Map<String, Object?>>> added(String dose) => rows(
      db,
      'SELECT * FROM medicine_dose_items WHERE dose_id = '
      "'$dose' AND medicine_id IS NULL AND medicine_name_snapshot IS NULL "
      'AND is_substitute = 1',
    );
    final d4 = await added('d4');
    expect(d4, hasLength(1));
    expect(d4.single['sort_order'], 0);
    expect(d4.single['amount'], isNull);
    expect(d4.single['actual_food_relation'], isNull);
    expect(d4.single['id'], matches(RegExp(r'^[0-9a-f-]{36}$')));
    final d5 = await added('d5');
    expect(d5, hasLength(1));
    expect(d5.single['sort_order'], 1);
    expect(await insteadOf(d5.single['id']! as String), ['Medicine B']);
    expect(await insteadOf(d4.single['id']! as String), isEmpty);
    // d6 got nothing added.
    expect(await added('d6'), isEmpty);

    // is_substitution is 1 exactly when an item is ticked.
    final doses = {
      for (final r in await rows(
        db,
        'SELECT id, is_substitution FROM medicine_doses',
      ))
        r['id']: r['is_substitution'],
    };
    expect(doses, {
      'd1': 1,
      'd2': 1,
      'd3': 1,
      'd4': 1,
      'd5': 1,
      'd6': 0,
      'd7': 1,
    });

    // Nothing is left behind or broken.
    expect(await rows(db, 'PRAGMA foreign_key_check'), isEmpty);
    expect(
      await rows(
        db,
        "SELECT name FROM sqlite_master WHERE name = 'medicine_dose_replaced'",
      ),
      isEmpty,
    );
    expect(await rows(db, 'SELECT id, owner_id, file_name FROM attachments'), [
      {'id': 'f1', 'owner_id': 'd1', 'file_name': 'x.jpg'},
    ]);
    expect(await rows(db, 'SELECT id FROM medicine_doses'), hasLength(7));
    await db.close();
  });

  test(
    'UT-DB-15 a migration that fails part-way rolls back as E-DB-102',
    () async {
      final schema = await verifier.schemaAt(1);
      seedV1(schema.rawDatabase);
      final db = AppDatabase(
        schema.newConnection(),
        migrationProbe: (step) {
          if (step == 3) throw StateError('forced failure after step 3');
        },
      );
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(
          isA<AppError>()
              .having((e) => e.code, 'code', 'E-DB-102')
              .having((e) => e.kind, 'kind', AppErrorKind.migrationFailed),
        ),
      );
      await db.close();
      // Still version 1 with its data: nothing was changed.
      final raw = schema.rawDatabase;
      expect(raw.select('PRAGMA user_version').single.values.single, 1);
      expect(
        raw
            .select(
              "SELECT name FROM sqlite_master WHERE type = 'table' "
              "AND name IN ('medicine_dose_replaced', 'medicine_dose_item_replaced')",
            )
            .map((r) => r['name']),
        ['medicine_dose_replaced'],
      );
      expect(raw.select('SELECT id FROM medicine_dose_replaced'), hasLength(6));
      expect(raw.select('SELECT id FROM medicine_dose_items'), hasLength(9));
      final unnamed = raw.select(
        "SELECT medicine_name_snapshot AS n FROM medicine_dose_items WHERE id = 'i7'",
      );
      expect(unnamed.single['n'], 'Unnamed medicine');
      expect(raw.select('PRAGMA foreign_keys').single.values.single, 1);
    },
  );

  test('UT-DB-15 opening an encrypted version 1 file that cannot be migrated '
      'reports E-DB-102, never E-KEY-201', () async {
    final t = await TestDb.create();
    // Make the file look like version 1 with a broken schema.
    await t.db.customStatement('PRAGMA foreign_keys = OFF');
    await t.db.customStatement('DROP TABLE medicine_dose_items');
    await t.db.customStatement('DROP TABLE medicine_dose_item_replaced');
    await t.db.customStatement('PRAGMA user_version = 1');
    await t.db.close();
    await expectLater(
      AppDatabase.open(t.file, testPassphrase),
      throwsA(
        isA<AppError>()
            .having((e) => e.code, 'code', 'E-DB-102')
            .having((e) => e.code, 'not E-KEY-201', isNot('E-KEY-201')),
      ),
    );
    final dir = t.dir;
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
}
