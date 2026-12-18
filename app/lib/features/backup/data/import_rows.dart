import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';

/// Writes backup rows by their column names. Every call belongs inside the
/// import's transaction; the caller tells drift which tables changed.
final class ImportRows {
  /// Creates the writer for the open database.
  const ImportRows(this.db);

  /// The database.
  final AppDatabase db;

  /// Runs one statement.
  Future<void> run(String sql, [List<Object?> arguments = const []]) =>
      db.customStatement(sql, arguments);

  /// The first column of every row [sql] finds.
  Future<List<String>> ids(
    String sql, [
    List<String> arguments = const [],
  ]) async {
    final rows = await db
        .customSelect(sql, variables: [for (final a in arguments) _text(a)])
        .get();
    return [for (final row in rows) row.data.values.first! as String];
  }

  static Variable<String> _text(String value) => Variable<String>(value);

  /// Whether a row of [table] (also one in the bin) holds [id].
  Future<bool> exists(BackupTable table, String id) async => (await ids(
    'SELECT id FROM ${table.sqlName} WHERE id = ?',
    [id],
  )).isNotEmpty;

  /// Inserts [row].
  Future<void> insert(BackupTable table, BackupRow row) {
    final columns = table.columns.keys.toList();
    return run(
      'INSERT INTO ${table.sqlName} (${columns.join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final column in columns) row[column]],
    );
  }

  /// Overwrites the row with the id of [row]. The row stays, so links to it
  /// stay.
  Future<void> update(BackupTable table, BackupRow row) {
    final columns = [
      for (final column in table.columns.keys)
        if (column != 'id') column,
    ];
    return run(
      'UPDATE ${table.sqlName} SET '
      '${columns.map((c) => '$c = ?').join(', ')} WHERE id = ?',
      [for (final column in columns) row[column], row['id']],
    );
  }
}
