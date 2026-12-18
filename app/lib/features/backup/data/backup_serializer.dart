import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../../core/crypto/aead_stream.dart';
import '../../../core/db/app_database.dart';
import '../../../core/logging/log.dart';
import '../domain/backup_data.dart';
import '../domain/backup_entry.dart';
import '../domain/backup_parser.dart';
import '../domain/backup_rules.dart';
import '../domain/backup_tables.dart';
import '../domain/duplicate_models.dart';

/// Receives the plaintext of a backup piece by piece. It must only pass it on
/// to the encryption: plaintext never touches the disk (`06` §4.4).
typedef BackupPlaintextSink = Future<void> Function(Uint8List bytes);

/// Turns the database into the plaintext stream of a backup
/// (`05_DATA_MODEL.md` §7). Nothing in "Recently deleted" is included
/// (PD-14).
final class BackupSerializer {
  /// Creates a serializer for the open database.
  const BackupSerializer(this._db);

  final AppDatabase _db;

  static const String _liveProfiles =
      'SELECT id FROM profiles WHERE deleted_utc_ms IS NULL';

  /// The condition for a visible row of a table with a profile and a bin.
  static const String _visible =
      'deleted_utc_ms IS NULL AND profile_id IN ($_liveProfiles)';

  static final String _exportedReminders =
      '$_visible AND (schedule_time_id IN '
      '(SELECT id FROM medicine_schedule_times '
      'WHERE medicine_id IN (${_ids('medicines')})) '
      "OR (schedule_time_id IS NULL AND (reminder_type != 'medicine' "
      'OR id IN (SELECT reminder_id FROM reminder_medicines '
      'WHERE medicine_id IN (${_ids('medicines')})))))';

  static String _ids(String table) => 'SELECT id FROM $table WHERE $_visible';

  /// Which rows of [table] go into a backup.
  static String? _where(BackupTable table) => switch (table) {
    BackupTable.profiles => 'deleted_utc_ms IS NULL',
    BackupTable.doctorVisits ||
    BackupTable.symptoms ||
    BackupTable.medicines ||
    BackupTable.medicineDoses ||
    BackupTable.foodEntries ||
    BackupTable.activities => _visible,
    BackupTable.doctorVisitSymptoms => 'visit_id IN (${_ids('doctor_visits')})',
    BackupTable.medicineScheduleTimes =>
      'medicine_id IN (${_ids('medicines')})',
    BackupTable.medicineDoseItems => 'dose_id IN (${_ids('medicine_doses')})',
    BackupTable.medicineDoseItemReplaced =>
      'item_id IN (SELECT id FROM medicine_dose_items '
          'WHERE dose_id IN (${_ids('medicine_doses')}))',
    BackupTable.symptomSections ||
    BackupTable.symptomEntries => 'symptom_id IN (${_ids('symptoms')})',
    // An attachment goes where its owner goes.
    BackupTable.attachments => [
      for (final owner in BackupTable.attachmentOwners.entries)
        "(owner_type = '${owner.key}' AND "
            'owner_id IN (${_ids(owner.value.sqlName)}))',
    ].join(' OR '),
    // A reminder of a medicine that is not exported is left out (Q-66). A
    // list medicine reminder (no schedule time) needs at least one exported
    // medicine (Q-86).
    BackupTable.reminders => _exportedReminders,
    // A link goes where its reminder and its medicine go (Q-86).
    BackupTable.reminderMedicines =>
      'medicine_id IN (${_ids('medicines')}) AND reminder_id IN '
          '(SELECT id FROM reminders WHERE $_exportedReminders)',
    BackupTable.labels => null,
  };

  /// What a backup made now would hold, with the sizes of `02` §14. No
  /// attachment is loaded.
  Future<BackupOverview> overview({
    required int exportedAtUtcMs,
    required String appVersion,
  }) {
    return _db.transaction(() async {
      final tables = {
        for (final table in BackupTable.values) table: await _rows(table),
      };
      final lengths = await _db
          .customSelect(
            'SELECT d.attachment_id AS id, length(d.bytes) AS size '
            'FROM attachment_data d '
            'JOIN attachments a ON a.id = d.attachment_id '
            'WHERE a.data_missing = 0',
          )
          .get();
      final exported = {
        for (final row in tables[BackupTable.attachments]!) row['id'],
      };
      final json = await _encode(
        BackupData(
          schemaVersion: backupSchemaVersion,
          appVersion: appVersion,
          exportedAtUtcMs: exportedAtUtcMs,
          includesAttachments: false,
          tables: tables,
        ),
      );
      return BackupOverview(
        profiles: tables[BackupTable.profiles]!.length,
        records: [
          for (final table in BackupTable.attachmentOwners.values)
            tables[table]!.length,
        ].fold(0, (a, b) => a + b),
        attachments: exported.length,
        jsonBytes: json.length,
        attachmentBytes: lengths
            .where((row) => exported.contains(row.read<String>('id')))
            .fold(0, (sum, row) => sum + row.read<int>('size')),
      );
    });
  }

  /// What is on the phone, for a merge: the visible rows as an export reads
  /// them (with the stored bytes' real length), and the ids that rows outside
  /// an export hold (the bin and everything below it).
  Future<PhoneJournal> phoneJournal() {
    return _db.transaction(() async {
      final tables = {
        for (final table in BackupTable.values) table: await _rows(table),
      };
      final lengths = {
        for (final row
            in await _db
                .customSelect(
                  'SELECT attachment_id AS id, length(bytes) AS size '
                  'FROM attachment_data',
                )
                .get())
          row.read<String>('id'): row.read<int>('size'),
      };
      for (final row in tables[BackupTable.attachments]!) {
        final length = lengths[row['id']];
        if (row['data_missing'] == 0 && length != null) {
          row['size_bytes'] = length;
        }
      }
      final binned = <BackupTable, Set<String>>{};
      for (final table in BackupTable.values) {
        if (table.key.length != 1) continue;
        final all = await _db
            .customSelect('SELECT id FROM ${table.sqlName}')
            .get();
        binned[table] = {
          for (final row in all) row.read<String>('id'),
        }.difference({for (final row in tables[table]!) row['id']! as String});
      }
      return PhoneJournal(
        visible: BackupData(
          schemaVersion: backupSchemaVersion,
          appVersion: '',
          exportedAtUtcMs: 0,
          includesAttachments: false,
          tables: tables,
        ),
        binnedIds: binned,
      );
    });
  }

  /// Writes the whole stream to [add]: `data.json`, then the attachment bytes
  /// when [includeAttachments], then the end marker. Everything is read in one
  /// transaction, so the backup shows one moment.
  Future<void> write({
    required bool includeAttachments,
    required int exportedAtUtcMs,
    required String appVersion,
    required BackupPlaintextSink add,
  }) {
    return _db.transaction(() async {
      final tables = {
        for (final table in BackupTable.values) table: await _rows(table),
      };
      final withData = await _checkAttachments(
        tables[BackupTable.attachments]!,
      );
      final json = await _encode(
        BackupData(
          schemaVersion: backupSchemaVersion,
          appVersion: appVersion,
          exportedAtUtcMs: exportedAtUtcMs,
          includesAttachments: includeAttachments,
          tables: tables,
        ),
      );
      await add(
        backupEntryHeader(
          BackupEntryType.json,
          backupDataEntryName,
          json.length,
        ),
      );
      await add(json);
      if (includeAttachments) {
        for (final id in withData) {
          final bytes = (await _db.attachmentsDao.dataOf(id))!;
          await add(
            backupEntryHeader(
              BackupEntryType.attachment,
              '$backupAttachmentPrefix$id',
              bytes.length,
            ),
          );
          await add(bytes);
        }
      }
      await add(backupEndMarker());
    });
  }

  static Future<Uint8List> _encode(BackupData data) => Isolate.run(data.encode);

  Future<List<BackupRow>> _rows(BackupTable table) async {
    final where = _where(table);
    final result = await _db
        .customSelect(
          'SELECT ${table.columns.keys.join(', ')} FROM ${table.sqlName}'
          '${where == null ? '' : ' WHERE $where'} ORDER BY rowid',
        )
        .get();
    return [for (final row in result) Map<String, Object?>.of(row.data)];
  }

  /// Checks every attachment's stored bytes, one at a time, and returns the
  /// ids that have some. A row gets the real length, and an empty checksum
  /// when the bytes don't match it (`06` §11.8); the phone's own row is not
  /// changed. A row without data is exported as it is (Q-66).
  Future<List<String>> _checkAttachments(List<BackupRow> rows) async {
    final withData = <String>[];
    for (final row in rows) {
      if (row['data_missing'] == 1) continue;
      final id = row['id']! as String;
      final bytes = await _db.attachmentsDao.dataOf(id);
      if (bytes == null) continue;
      withData.add(id);
      row['size_bytes'] = bytes.length;
      if (await sha256Hex(bytes) != row['sha256_hex']) {
        row['sha256_hex'] = '';
        Log.e('backup', 'E-ATT-403');
      }
    }
    return withData;
  }
}
