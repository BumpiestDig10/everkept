import 'dart:convert';
import 'dart:typed_data';

import '../../../core/crypto/aead_stream.dart';
import 'backup_error.dart';
import 'backup_tables.dart';

/// The `format` value of `data.json`.
const String backupDataFormat = 'hj-backup-data';

/// One row: the exact column names of `05` §2 with strings, integers and
/// `null` as values.
typedef BackupRow = Map<String, Object?>;

/// The content of `data.json` (`05_DATA_MODEL.md` §7).
final class BackupData {
  /// Creates the value. [tables] holds every [BackupTable].
  const BackupData({
    required this.schemaVersion,
    required this.appVersion,
    required this.exportedAtUtcMs,
    required this.includesAttachments,
    required this.tables,
  });

  /// Reads and validates the JSON bytes. Throws [BackupError]: E-BAK-602 for
  /// a schema version above the supported one; E-BAK-601 for anything else
  /// that is wrong: another version than [headerSchemaVersion], an unknown or
  /// missing table, an unknown column, a missing required column, a wrong
  /// type, a repeated key or a missing required parent.
  factory BackupData.decode(
    Uint8List bytes, {
    required int headerSchemaVersion,
  }) {
    try {
      final json = _object(jsonDecode(utf8.decode(bytes)));
      final version = json['schemaVersion'];
      if (version is int && version > backupSchemaVersion) {
        throw const BackupError.newerVersion();
      }
      if (version is int && version < backupSchemaVersion) {
        _mapFromVersion2(json);
      }
      const keys = {
        'format',
        'schemaVersion',
        'appVersion',
        'exportedAtUtcMs',
        'includesAttachments',
        'tables',
      };
      if (json.length != keys.length || !json.keys.every(keys.contains)) {
        throw const BackupError.damaged();
      }
      if (json['format'] != backupDataFormat ||
          version != headerSchemaVersion) {
        throw const BackupError.damaged();
      }
      final data = BackupData(
        schemaVersion: version! as int,
        appVersion: json['appVersion']! as String,
        exportedAtUtcMs: json['exportedAtUtcMs']! as int,
        includesAttachments: json['includesAttachments']! as bool,
        tables: _tables(_object(json['tables'])),
      );
      _checkParents(data);
      return data;
    } on BackupError {
      rethrow;
    } on Object {
      // Bad UTF-8, bad JSON or a value of the wrong type.
      throw const BackupError.damaged();
    }
  }

  /// The version-2 mapper (`05` §9, owner Q-86): a reminder has no `bucket`
  /// (NULL) and there is no `reminder_medicines` table (no rows). A table that
  /// is missing in any other way is still damaged.
  static void _mapFromVersion2(Map<String, Object?> json) {
    if (json['schemaVersion'] != oldestBackupSchemaVersion) {
      throw const BackupError.damaged();
    }
    final tables = _object(json['tables']);
    final reminders = tables['reminders'];
    if (reminders is! List<Object?>) throw const BackupError.damaged();
    tables['reminders'] = [
      for (final row in reminders) {..._object(row), 'bucket': null},
    ];
    tables['reminder_medicines'] = <Object?>[];
  }

  /// The data's schema version.
  final int schemaVersion;

  /// The app version that wrote it.
  final String appVersion;

  /// When it was written.
  final int exportedAtUtcMs;

  /// Whether attachment data was asked for.
  final bool includesAttachments;

  /// The rows of every table.
  final Map<BackupTable, List<BackupRow>> tables;

  /// The rows of [table].
  List<BackupRow> rows(BackupTable table) => tables[table]!;

  /// The JSON bytes.
  Uint8List encode() => utf8.encode(
    jsonEncode({
      'format': backupDataFormat,
      'schemaVersion': schemaVersion,
      'appVersion': appVersion,
      'exportedAtUtcMs': exportedAtUtcMs,
      'includesAttachments': includesAttachments,
      'tables': {for (final t in BackupTable.values) t.sqlName: rows(t)},
    }),
  );

  static Map<String, Object?> _object(Object? value) {
    if (value is Map<String, Object?>) return value;
    throw const BackupError.damaged();
  }

  static Map<BackupTable, List<BackupRow>> _tables(Map<String, Object?> json) {
    final known = {for (final t in BackupTable.values) t.sqlName};
    if (json.length != known.length || !json.keys.every(known.contains)) {
      throw const BackupError.damaged();
    }
    return {
      for (final table in BackupTable.values)
        table: [
          for (final row in json[table.sqlName]! as List<Object?>)
            _row(table, _object(row)),
        ],
    };
  }

  static BackupRow _row(BackupTable table, Map<String, Object?> json) {
    if (!json.keys.every(table.columns.containsKey)) {
      throw const BackupError.damaged();
    }
    final row = <String, Object?>{};
    for (final MapEntry(key: name, value: column) in table.columns.entries) {
      final value = json[name];
      final valid = value == null
          ? column.nullable
          : switch (column.type) {
              BackupColumnType.text => value is String,
              BackupColumnType.integer => value is int,
              BackupColumnType.flag =>
                value is int && (value == 0 || value == 1),
            };
      if (!valid) throw const BackupError.damaged();
      row[name] = value;
    }
    return row;
  }

  static void _checkParents(BackupData data) {
    final ids = <BackupTable, Set<String>>{};
    for (final table in BackupTable.values) {
      final seen = <String>{};
      for (final row in data.rows(table)) {
        final key = jsonEncode([for (final name in table.key) row[name]]);
        if (!seen.add(key)) throw const BackupError.damaged();
      }
      if (table.key.length == 1) {
        ids[table] = {
          for (final row in data.rows(table)) row[table.key.single]! as String,
        };
      }
    }
    bool exists(BackupTable table, Object? id) => ids[table]!.contains(id);
    for (final table in BackupTable.values) {
      for (final row in data.rows(table)) {
        for (final MapEntry(key: name, value: parent)
            in table.requiredParents.entries) {
          // A remedy or relief entry has no section.
          if (row[name] != null && !exists(parent, row[name])) {
            throw const BackupError.damaged();
          }
        }
      }
    }
    for (final row in data.rows(BackupTable.attachments)) {
      final owner = BackupTable.attachmentOwners[row['owner_type']];
      if (owner == null || !exists(owner, row['owner_id'])) {
        throw const BackupError.damaged();
      }
    }
  }
}
