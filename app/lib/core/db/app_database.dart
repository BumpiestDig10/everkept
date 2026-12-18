import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:uuid/uuid.dart';

import '../errors/app_error.dart';
import '../logging/log.dart';
import 'daos/activities_dao.dart';
import 'daos/attachments_dao.dart';
import 'daos/bin_dao.dart';
import 'daos/doctor_visits_dao.dart';
import 'daos/doses_dao.dart';
import 'daos/food_dao.dart';
import 'daos/labels_dao.dart';
import 'daos/medicines_dao.dart';
import 'daos/profiles_dao.dart';
import 'daos/reminders_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/symptoms_dao.dart';
import 'tables/attachment_tables.dart';
import 'tables/core_tables.dart';
import 'tables/diary_tables.dart';
import 'tables/medicine_tables.dart';
import 'tables/reminder_tables.dart';
import 'tables/symptom_tables.dart';
import 'tables/visit_tables.dart';
import 'app_database.steps.dart';

part 'app_database.g.dart';

/// The encrypted database, schema version 3 (`05_DATA_MODEL.md` §2, §9).
@DriftDatabase(
  tables: [
    Profiles,
    Labels,
    Settings,
    DoctorVisits,
    DoctorVisitSymptoms,
    Medicines,
    MedicineScheduleTimes,
    MedicineDoses,
    MedicineDoseItems,
    MedicineDoseItemReplaced,
    FoodEntries,
    Activities,
    Symptoms,
    SymptomSections,
    SymptomEntries,
    Attachments,
    AttachmentData,
    AttachmentThumbs,
    Reminders,
    ReminderMedicines,
    ReminderNotifications,
  ],
  daos: [
    ProfilesDao,
    LabelsDao,
    SettingsDao,
    DoctorVisitsDao,
    MedicinesDao,
    DosesDao,
    FoodDao,
    ActivitiesDao,
    SymptomsDao,
    AttachmentsDao,
    RemindersDao,
    BinDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Wraps an already opened [executor] (used by [open] and by tests).
  /// [migrationProbe] is only for tests: it runs after each step of the
  /// version 1 → 2 migration and may throw to simulate a failure.
  AppDatabase(super.executor, {this._migrationProbe});

  final MigrationProbe? _migrationProbe;
  bool _migrationFailed = false;

  /// Opens the encrypted database [file] with the SQLite passphrase
  /// [passphraseHex] (the 64-character hex of the database key).
  ///
  /// Follows `06_SECURITY.md` §8: cipher check, key, verify, pragmas. Throws
  /// [AppError] E-DB-101 when the SQLite build has no cipher, and E-KEY-201
  /// when the key does not open the file or the file is corrupt.
  static Future<AppDatabase> open(File file, String passphraseHex) async {
    await file.parent.create(recursive: true);
    final database = AppDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (raw) => applySetup(raw, passphraseHex),
      ),
    );
    try {
      // The first query runs the setup; a failure surfaces here.
      await database.customSelect('SELECT 1').get();
    } on Object catch (error) {
      await database.close();
      // The error of a failed migration may cross an isolate boundary and
      // lose its type, so the database remembers it (E-DB-102, never E-KEY-201).
      if (database._migrationFailed) throw const AppError.migrationFailed();
      throw error is AppError ? error : _mapOpenError(error);
    }
    return database;
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll(), onUpgrade: _upgrade);

  // The foreign-key pattern of drift's migration guide (`05` §9): keys off
  // (it can't change inside a transaction), all steps in one transaction, a
  // foreign key check inside it, keys on again, also after a failure. A
  // failed migration rolls back and is E-DB-102, never E-KEY-201.
  Future<void> _upgrade(Migrator m, int from, int to) async {
    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() async {
        await stepByStep(
          from1To2: (m, schema) => migrateFrom1To2(m, schema, _migrationProbe),
          from2To3: migrateFrom2To3,
        )(m, from, to);
        final wrong = await customSelect('PRAGMA foreign_key_check').get();
        if (wrong.isNotEmpty) {
          throw StateError('foreign key check failed after the migration');
        }
      });
    } on Object catch (error) {
      Log.e('db', 'E-DB-102', error);
      _migrationFailed = true;
      throw const AppError.migrationFailed();
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }
}

/// The step version 2 → 3 (`05_DATA_MODEL.md` §9.2, owner Q-86): the column
/// `reminders.bucket` (every existing row gets NULL) and the table
/// `reminder_medicines`. It uses only [schema], the snapshot of version 3.
Future<void> migrateFrom2To3(Migrator m, Schema3 schema) async {
  await m.addColumn(schema.reminders, schema.reminders.bucket);
  await m.createTable(schema.reminderMedicines);
}

/// Test hook: called after step [step] (1–6) of [migrateFrom1To2]; it may
/// throw to simulate a failing migration (UT-DB-15).
typedef MigrationProbe = FutureOr<void> Function(int step);

/// The step version 1 → 2 (`05_DATA_MODEL.md` §9.1, owner Q-44): "Instead of"
/// moves from the dose to its items and `medicine_name_snapshot` of an item
/// may be NULL. It uses only [schema], the snapshot of version 2.
Future<void> migrateFrom1To2(
  Migrator m,
  Schema2 schema, [
  MigrationProbe? probe,
]) async {
  final db = m.database;
  const uuid = Uuid();
  // 1. Rebuild the items with a nullable snapshot; an old "Unnamed medicine"
  // item without a medicine link means "no medicine picked".
  await m.alterTable(
    TableMigration(
      schema.medicineDoseItems,
      columnTransformer: {
        schema.medicineDoseItems.medicineNameSnapshot: const CustomExpression(
          'CASE WHEN medicine_id IS NULL AND '
          "medicine_name_snapshot = 'Unnamed medicine' THEN NULL "
          'ELSE medicine_name_snapshot END',
        ),
      },
    ),
  );
  await probe?.call(1);
  // 2. The new table.
  await m.create(schema.medicineDoseItemReplaced);
  await probe?.call(2);
  // 3 and 4. Copy each old "instead of" row to every ticked item of its dose;
  // a dose with none ticked gets one "Medicine not specified" substitute item.
  final old = await db
      .customSelect(
        'SELECT dose_id, medicine_id, medicine_name_snapshot '
        'FROM medicine_dose_replaced ORDER BY rowid',
      )
      .get();
  final oldByDose = <String, List<QueryRow>>{};
  for (final row in old) {
    oldByDose.putIfAbsent(row.read<String>('dose_id'), () => []).add(row);
  }
  final doses = await db
      .customSelect('SELECT id, is_substitution FROM medicine_doses')
      .get();
  for (final dose in doses) {
    final doseId = dose.read<String>('id');
    final rows = oldByDose[doseId] ?? const <QueryRow>[];
    final ticked = <String>[
      for (final r
          in await db
              .customSelect(
                'SELECT id FROM medicine_dose_items WHERE dose_id = ? '
                'AND is_substitute = 1 ORDER BY sort_order',
                variables: [Variable<String>(doseId)],
              )
              .get())
        r.read<String>('id'),
    ];
    if (ticked.isEmpty &&
        (rows.isNotEmpty || dose.read<int>('is_substitution') == 1)) {
      final next = await db
          .customSelect(
            'SELECT COALESCE(MAX(sort_order) + 1, 0) AS next '
            'FROM medicine_dose_items WHERE dose_id = ?',
            variables: [Variable<String>(doseId)],
          )
          .getSingle();
      final itemId = uuid.v4();
      await db.customStatement(
        'INSERT INTO medicine_dose_items (id, dose_id, medicine_id, '
        'medicine_name_snapshot, amount, actual_food_relation, '
        'is_substitute, sort_order) VALUES (?, ?, NULL, NULL, NULL, NULL, 1, ?)',
        [itemId, doseId, next.read<int>('next')],
      );
      ticked.add(itemId);
    }
    for (final itemId in ticked) {
      for (var i = 0; i < rows.length; i++) {
        await db.customStatement(
          'INSERT INTO medicine_dose_item_replaced (id, item_id, '
          'medicine_id, medicine_name_snapshot, sort_order) '
          'VALUES (?, ?, ?, ?, ?)',
          [
            uuid.v4(),
            itemId,
            rows[i].readNullable<String>('medicine_id'),
            rows[i].read<String>('medicine_name_snapshot'),
            i,
          ],
        );
      }
    }
  }
  await probe?.call(3);
  await probe?.call(4);
  // 5. is_substitution is 1 exactly when an item is ticked.
  await db.customStatement(
    'UPDATE medicine_doses SET is_substitution = EXISTS '
    '(SELECT 1 FROM medicine_dose_items i WHERE i.dose_id = medicine_doses.id '
    'AND i.is_substitute = 1)',
  );
  await probe?.call(5);
  // 6. The old table goes.
  await m.deleteTable('medicine_dose_replaced');
  await probe?.call(6);
}

/// Marker text carried through the background isolate for each open failure.
const String _cipherMissingMarker = 'HJ-E-DB-101';
const String _keyUnreadableMarker = 'HJ-E-KEY-201';

/// The setup of `06_SECURITY.md` §8, steps 1–7, run on the raw connection in
/// the order the document gives. Errors carry a marker text because they cross
/// an isolate boundary; [AppDatabase.open] turns them into [AppError]s.
void applySetup(CommonDatabase raw, String passphraseHex) {
  if (raw.select('PRAGMA cipher;').isEmpty) {
    throw StateError(_cipherMissingMarker);
  }
  raw.execute("PRAGMA key = '$passphraseHex';");
  try {
    raw.select('SELECT count(*) FROM sqlite_master;');
  } on Object {
    throw StateError(_keyUnreadableMarker);
  }
  raw.execute('PRAGMA foreign_keys = ON;');
  raw.execute('PRAGMA secure_delete = ON;');
  raw.execute('PRAGMA temp_store = MEMORY;');
  raw.execute('PRAGMA auto_vacuum = INCREMENTAL;');
}

AppError _mapOpenError(Object error) {
  final text = error.toString();
  if (text.contains(_cipherMissingMarker)) {
    return const AppError.cipherMissing();
  }
  return const AppError.keyUnreadable();
}

/// The database file: `<app support dir>/db/journal.db` (internal storage).
Future<File> defaultDatabaseFile() async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'db', 'journal.db'));
}
