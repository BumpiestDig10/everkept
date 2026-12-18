import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';

import 'fixtures/journal_fixture_data.dart';

/// UT-DB-16 (Q-85): every fixture journal in `test/core/db/fixtures/`, each
/// written with an older `sqlite3` (SQLite3 Multiple Ciphers) version by
/// `fixtures/journal_fixture_writer.dart`, still opens with the current
/// version through the app's real open path and holds the same rows.
void main() {
  final fixtures =
      Directory(fixturesDir)
          .listSync()
          .whereType<File>()
          .where((f) => isFixtureFileName(f.uri.pathSegments.last))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('UT-DB-16 at least one old-journal fixture exists', () {
    expect(fixtures, isNotEmpty);
  });

  for (final fixture in fixtures) {
    final name = fixture.uri.pathSegments.last;
    test('UT-DB-16 $name opens with the current sqlite3 and reads back '
        'the same rows', () async {
      // The fixture itself is never opened: a copy in a temp folder is.
      final temp = await Directory.systemTemp.createTemp('hj_old_journal_');
      try {
        final file = File('${temp.path}/db/journal.db');
        await file.parent.create(recursive: true);
        fixture.copySync(file.path);

        final db = await AppDatabase.open(file, fixturePassphrase);
        try {
          expect(await readFixtureRows(db), equals(expectedFixtureRows()));
        } finally {
          await db.close();
        }
      } finally {
        temp.deleteSync(recursive: true);
      }
    });
  }
}
