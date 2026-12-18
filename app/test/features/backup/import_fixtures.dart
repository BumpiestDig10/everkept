import 'dart:io';
import 'dart:typed_data';

import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/backup/data/import_service.dart';
import 'package:health_journal/features/backup/data/storage_space.dart';
import 'package:health_journal/features/backup/domain/backup_parser.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/domain/duplicate_detector.dart';
import 'package:health_journal/features/backup/domain/duplicate_models.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';

class FakeSpace implements StorageSpace {
  int? free;
  final List<String> asked = [];

  @override
  Future<int?> allocatableBytes(String path) async {
    asked.add(path);
    return free;
  }
}

/// The phone a backup is imported into, and the folder for backup files.
class ImportPhone {
  ImportPhone._(this.test, this.folder, {this._ownsDatabase = true});

  static Future<ImportPhone> create() async => ImportPhone._(
    await TestDb.create(),
    await Directory.systemTemp.createTemp('hj_import_'),
  );

  /// The phone whose database is [test], which its owner disposes of.
  static Future<ImportPhone> on(TestDb test) async => ImportPhone._(
    test,
    await Directory.systemTemp.createTemp('hj_import_'),
    ownsDatabase: false,
  );

  final bool _ownsDatabase;

  final TestDb test;
  final Directory folder;
  final FakeSpace space = FakeSpace();
  int _files = 0;

  AppDatabase get db => test.db;

  late final ImportService service = ImportService(
    db: db,
    space: space,
    databaseFile: () async => test.file,
    clock: FakeClock(DateTime.utc(2026, 11, 28, 10)),
    deriveKey: fastKey,
  );

  Future<void> dispose() async {
    if (_ownsDatabase) await test.dispose();
    folder.deleteSync(recursive: true);
  }

  Future<File> write(Uint8List bytes) async {
    final file = File('${folder.path}/backup${_files++}.everkept');
    await file.writeAsBytes(bytes);
    return file;
  }

  /// A backup file of [source], with `data.json` optionally changed.
  Future<File> backupOf(
    AppDatabase source, {
    bool attachments = true,
    void Function(Map<String, Object?> json)? change,
  }) async {
    var plain = await plaintextOf(source, includeAttachments: attachments);
    if (change != null) plain = withJson(plain, change);
    return write(await fileOf(plain));
  }

  Future<ParsedBackup> inspect(File file) =>
      service.inspect(file, backupPassword);

  Future<DuplicateDetector> detector(ParsedBackup backup) async =>
      DuplicateDetector(
        backup: backup.data,
        phone: await service.phoneJournal(),
      );

  /// The pairs a merge of [file] with [profiles] decided would ask about.
  Future<List<DuplicatePair>> pairs(
    File file, [
    Map<String, ProfileDecision> profiles = const {},
  ]) async {
    final found = await detector(await inspect(file));
    return found
        .classifyRecords(
          ImportDecisions(profiles: profiles).targets(found.matchProfiles()),
        )
        .whereType<DuplicatePair>()
        .toList();
  }

  /// Merges [file]; every pair gets [answer].
  Future<ImportCounts> merge(
    File file, {
    PairResolution? answer,
    Map<String, ProfileDecision> profiles = const {},
  }) async {
    final found = answer == null
        ? const <DuplicatePair>[]
        : await pairs(file, profiles);
    return service.merge(
      file: file,
      password: backupPassword,
      backup: await inspect(file),
      decisions: ImportDecisions(
        profiles: profiles,
        records: {for (final p in found) (p.table, p.backupId): answer!},
      ),
    );
  }

  Future<ImportCounts> replace(File file) async => service.replace(
    file: file,
    password: backupPassword,
    backup: await inspect(file),
  );

  Future<List<Map<String, Object?>>> query(String sql) async =>
      (await db.customSelect(sql).get()).map((r) => r.data).toList();

  /// The values of the first column [sql] finds.
  Future<List<Object?>> column(String sql) async => [
    for (final row in await query(sql)) row.values.first,
  ];

  /// Everything in the database, in a form that can be compared.
  Future<Map<String, List<String>>> dump() => dumpOf(db);
}

/// Every row of every table of [db], sorted, as text.
Future<Map<String, List<String>>> dumpOf(
  AppDatabase db, {
  bool all = true,
}) async {
  final out = <String, List<String>>{};
  final names = [
    for (final table in BackupTable.values) table.sqlName,
    'attachment_data',
    if (all) ...['attachment_thumbs', 'settings'],
  ];
  for (final name in names) {
    final rows = await db.customSelect('SELECT * FROM $name').get();
    out[name] = [for (final row in rows) '${row.data}']..sort();
  }
  return out;
}

/// A food entry at 8:00 on 15 Nov 2026.
Future<void> addFood(
  AppDatabase db,
  String id, {
  String profile = 'p1',
  String description = 'Tea',
  String? notes,
  int created = 1000,
}) => addRow(
  db,
  'food_entries',
  id,
  profile: profile,
  extra: {
    'description': description,
    'notes': notes,
    'created_utc_ms': created,
    'start_kind': 'approx',
    'start_local_date': '2026-11-15',
    'start_minute': 480,
    'start_tz_id': 'Asia/Kolkata',
    'start_utc_offset_min': 330,
    'start_sort_utc_ms': 5000,
  },
);
