import 'dart:io';

import 'package:health_journal/core/db/app_database.dart';

/// A 64-character hex passphrase for tests.
const String testPassphrase =
    '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';

/// Another passphrase, to test wrong-key opens.
const String otherPassphrase =
    'ffeeddccbbaa99887766554433221100ffeeddccbbaa99887766554433221100';

/// A temporary encrypted database and its folder, deleted by [dispose].
class TestDb {
  TestDb._(this.dir, this.file, this.db);

  /// The temp folder.
  final Directory dir;

  /// The database file.
  final File file;

  /// The open database.
  AppDatabase db;

  /// Creates a new encrypted database in a temp folder.
  static Future<TestDb> create({String passphrase = testPassphrase}) async {
    final dir = await Directory.systemTemp.createTemp('hj_db_test_');
    final file = File('${dir.path}/db/journal.db');
    final db = await AppDatabase.open(file, passphrase);
    return TestDb._(dir, file, db);
  }

  /// Closes the database and reopens the same file with [passphrase].
  Future<void> reopen({String passphrase = testPassphrase}) async {
    await db.close();
    db = await AppDatabase.open(file, passphrase);
  }

  /// Closes the database and deletes the folder.
  Future<void> dispose() async {
    await db.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}
