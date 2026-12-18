/// UT-DB-16 (Q-85) fixture writer. **Not part of the normal suite**: its name
/// does not end in `_test.dart`, so `flutter test` never runs it on its own.
///
/// Run it once, by hand, **before** an upgrade that changes the `sqlite3`
/// package (and with it SQLite3 Multiple Ciphers, DEP-08), from `app/`:
///
///     flutter test test/core/db/fixtures/journal_fixture_writer.dart
///
/// It writes `journal_sqlite3-<version>.db` into this folder, where
/// `<version>` is the `sqlite3` version in `pubspec.lock`: an encrypted
/// journal made through the app's real open path ([AppDatabase.open]) with
/// the fake key and fake rows of `journal_fixture_data.dart`. It refuses to
/// overwrite a fixture: fixtures are never deleted or rewritten.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';

import 'journal_fixture_data.dart';

/// The `sqlite3` version resolved in `pubspec.lock`.
String lockedSqlite3Version() {
  final lock = File('pubspec.lock').readAsStringSync();
  final match = RegExp(
    r'^  sqlite3:\r?\n(?:    .*\r?\n)*?    version: "([^"]+)"',
    multiLine: true,
  ).firstMatch(lock);
  if (match == null) throw StateError('sqlite3 not found in pubspec.lock');
  return match.group(1)!;
}

void main() {
  test('UT-DB-16 fixture writer: an encrypted journal for this sqlite3 '
      'version', () async {
    final version = lockedSqlite3Version();
    final target = File('$fixturesDir/${fixtureFileName(version)}');
    expect(
      target.existsSync(),
      isFalse,
      reason: '${target.path} exists; fixtures are never rewritten',
    );

    final temp = await Directory.systemTemp.createTemp('hj_fixture_');
    try {
      final file = File('${temp.path}/db/journal.db');
      final db = await AppDatabase.open(file, fixturePassphrase);
      await writeFixtureRows(db);
      expect(await readFixtureRows(db), equals(expectedFixtureRows()));
      await db.close();

      // A closed journal is one file: no write-ahead log or rollback journal.
      final names = file.parent.listSync().map((e) => e.uri.pathSegments.last);
      expect(names, ['journal.db']);
      final header = file.readAsBytesSync().sublist(0, 16);
      expect(String.fromCharCodes(header), isNot('SQLite format 3\u0000'));

      await target.parent.create(recursive: true);
      file.copySync(target.path);
    } finally {
      temp.deleteSync(recursive: true);
    }
  });
}
