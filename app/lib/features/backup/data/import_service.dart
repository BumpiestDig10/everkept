import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/logging/log.dart';
import '../../../core/time/clock.dart';
import '../../attachments/data/attachment_processor.dart' show thumbnailFor;
import '../domain/backup_data.dart' show BackupRow;
import '../domain/backup_error.dart';
import '../domain/backup_parser.dart';
import '../domain/backup_tables.dart';
import '../domain/duplicate_detector.dart';
import '../domain/duplicate_models.dart';
import '../domain/import_plan.dart';
import '../domain/profile_plan.dart';
import '../domain/record_content.dart';
import '../domain/record_plan.dart';
import 'backup_reader.dart';
import 'backup_serializer.dart';
import 'import_rows.dart';
import 'record_writer.dart';
import 'storage_space.dart';

/// Applies a backup to the open database: Replace or Merge, each in one
/// transaction, so a failure changes nothing (`05` §8.2 step 5).
class ImportService {
  /// Creates the service. [deriveKey] and [newId] are replaced only by tests.
  ImportService({
    required this._db,
    required this._space,
    required this._databaseFile,
    required this._clock,
    this._deriveKey = deriveBackupKey,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  /// The operating system's "no space left on device" (ENOSPC).
  static const int _noSpaceErrorCode = 28;

  /// SQLite's text for SQLITE_FULL.
  static const String _sqliteFullText = 'database or disk is full';

  static const String _activeKey = 'active_profile_id';

  final AppDatabase _db;
  final StorageSpace _space;
  final Future<File> Function() _databaseFile;
  final Clock _clock;
  final BackupKeyDeriver _deriveKey;
  final String Function() _newId;

  /// The first pass: reads and checks all of [file]. Nothing changes.
  Future<ParsedBackup> inspect(File file, String password) =>
      readBackupFile(file, password, deriveKey: _deriveKey);

  /// What is on the phone, for [DuplicateDetector].
  Future<PhoneJournal> phoneJournal() => BackupSerializer(_db).phoneJournal();

  /// Throws E-BAK-604 unless there is room for [file] (`06` §4.4).
  Future<void> checkSpace(File file) =>
      checkImportSpace(_space, _databaseFile, file);

  /// Merges [file], whose first pass gave [backup], following [decisions].
  /// Throws [BackupError], or [ImportDecisionError] when a question is open
  /// or a name can't be used. After any error nothing has changed.
  Future<ImportCounts> merge({
    required File file,
    required String password,
    required ParsedBackup backup,
    required ImportDecisions decisions,
  }) => _import(file, password, backup, () async {
    return _apply(backup, decisions, await phoneJournal());
  });

  /// Replaces everything on the phone, the bin included, with the backup.
  /// The settings stay.
  Future<ImportCounts> replace({
    required File file,
    required String password,
    required ParsedBackup backup,
  }) => _import(file, password, backup, () async {
    final before = await _db.settingsDao.get(_activeKey);
    final rows = ImportRows(_db);
    // Every other table follows its profile.
    await rows.run('DELETE FROM labels');
    await rows.run('DELETE FROM profiles');
    final empty = await phoneJournal();
    final result = await _apply(
      backup,
      const ImportDecisions(),
      empty,
      keepNames: true,
    );
    await _chooseActive(backup, before);
    return result;
  });

  /// One transaction: [write] the rows, then put the file's attachment bytes
  /// in during the second pass. The thumbnails are made afterwards.
  Future<ImportCounts> _import(
    File file,
    String password,
    ParsedBackup backup,
    Future<_Applied> Function() write,
  ) async {
    await checkSpace(file);
    final _Applied applied;
    try {
      applied = await _db.transaction(() async {
        final result = await write();
        final writer = result.writer;
        final second = await readBackupFile(
          file,
          password,
          deriveKey: _deriveKey,
          onAttachment: (id, bytes) async {
            final target = writer.fileTargets[id];
            if (target == null) return;
            await _db.attachmentsDao.putData(target, bytes);
            writer.newData.add(target);
          },
        );
        // The file must still be the one that was shown to the user.
        if (!_same(second, backup)) throw const BackupError.damaged();
        _db.markTablesUpdated(_db.allTables);
        return result;
      });
    } on Object catch (error) {
      if (_isStorageFull(error)) {
        Log.e('backup', 'E-BAK-604', error);
        throw const BackupError(BackupErrorKind.noSpace);
      }
      rethrow;
    }
    await _makeThumbnails(applied.writer.newData);
    return applied.counts;
  }

  static bool _same(ParsedBackup a, ParsedBackup b) {
    final first = a.data.encode();
    final second = b.data.encode();
    if (first.length != second.length) return false;
    for (var i = 0; i < first.length; i++) {
      if (first[i] != second[i]) return false;
    }
    return a.attachmentsWithData.length == b.attachmentsWithData.length &&
        a.attachmentsWithData.containsAll(b.attachmentsWithData);
  }

  /// Whether the storage filled up. The database runs in another isolate,
  /// whose errors keep SQLite's own text.
  static bool _isStorageFull(Object error) {
    if (error is FileSystemException) {
      return error.osError?.errorCode == _noSpaceErrorCode;
    }
    return '$error'.contains(_sqliteFullText);
  }

  Future<_Applied> _apply(
    ParsedBackup backup,
    ImportDecisions decisions,
    PhoneJournal phone, {
    bool keepNames = false,
  }) async {
    final rows = ImportRows(_db);
    final data = backup.data;
    final content = RecordContent(data);
    final detector = DuplicateDetector(backup: data, phone: phone);
    final matches = detector.matchProfiles();
    final findings = detector.classifyRecords(decisions.targets(matches));
    final counts = countImport(
      matches: matches,
      findings: findings,
      decisions: decisions,
      attachmentsOf: (f) => content.attachments(f.table, f.backupId).length,
    );
    final taken = (await rows.ids('SELECT id FROM profiles')).toSet();
    // Replace takes the backup's names as they are.
    final profiles = keepNames
        ? ProfilePlan(
            profiles: {
              for (final row in data.rows(BackupTable.profiles))
                row['id']! as String: PlannedProfile(
                  backupId: row['id']! as String,
                  targetId: row['id']! as String,
                  isNew: true,
                  newIds: false,
                  insert: row,
                ),
            },
            phoneRenames: const {},
          )
        : planProfiles(
            matches: matches,
            decisions: decisions,
            backup: data,
            phoneProfiles: phone.visible.rows(BackupTable.profiles),
            idTaken: taken.contains,
            newId: _newId,
          );
    await _writeProfiles(rows, profiles);

    final ids = IdMap();
    final writes = planRecords(
      findings: findings,
      decisions: decisions,
      profiles: profiles,
      backup: content,
      ids: ids,
      newId: _newId,
    );
    final writer = RecordWriter(
      rows: rows,
      backup: content,
      ids: ids,
      withData: backup.attachmentsWithData,
      newId: _newId,
    );
    await writer.write(writes);
    await _addReminders(rows, backup, profiles, ids);
    await _mergeLabels(rows, backup);
    return _Applied(writer, counts);
  }

  Future<void> _writeProfiles(ImportRows rows, ProfilePlan plan) async {
    final now = _clock.now().toUtc().millisecondsSinceEpoch;
    for (final MapEntry(key: id, value: name) in plan.phoneRenames.entries) {
      await rows.run(
        'UPDATE profiles SET name = ?, name_norm = ?, updated_utc_ms = ? '
        'WHERE id = ?',
        [name, normalize(name), now, id],
      );
    }
    for (final profile in plan.profiles.values) {
      final insert = profile.insert;
      if (insert != null) await rows.insert(BackupTable.profiles, insert);
      final update = profile.update;
      if (update != null) {
        await rows.run(
          'UPDATE profiles SET name = ?, name_norm = ?, date_of_birth = ?, '
          'doctor_notes = ?, updated_utc_ms = ? WHERE id = ?',
          [
            update['name'],
            update['name_norm'],
            update['date_of_birth'],
            update['doctor_notes'],
            now,
            profile.targetId,
          ],
        );
      }
    }
  }

  /// A reminder is added when its id is new and its schedule time, if it has
  /// one, exists (§8.2 step 7).
  Future<void> _addReminders(
    ImportRows rows,
    ParsedBackup backup,
    ProfilePlan profiles,
    IdMap ids,
  ) async {
    for (final row in backup.data.rows(BackupTable.reminders)) {
      final profile = profiles.profiles[row['profile_id']];
      if (profile == null ||
          await rows.exists(BackupTable.reminders, row['id']! as String)) {
        continue;
      }
      var time = row['schedule_time_id'] as String?;
      if (time != null) {
        time = ids.of(BackupTable.medicineScheduleTimes, time);
        if (!await rows.exists(BackupTable.medicineScheduleTimes, time)) {
          continue;
        }
      }
      final links = await _linkedMedicines(rows, backup, row, ids);
      // A list medicine reminder whose medicines are all missing is left out,
      // as an export leaves it out (`05` §7, Q-86).
      if (time == null && row['reminder_type'] == 'medicine' && links.isEmpty) {
        continue;
      }
      await rows.insert(BackupTable.reminders, {
        ...row,
        'profile_id': profile.targetId,
        'schedule_time_id': time,
      });
      for (final link in links) {
        await rows.insert(BackupTable.reminderMedicines, link);
      }
    }
  }

  /// The `reminder_medicines` rows of [reminder] whose medicine is on the
  /// phone now (also one imported in this run), with the medicine's final id.
  Future<List<BackupRow>> _linkedMedicines(
    ImportRows rows,
    ParsedBackup backup,
    BackupRow reminder,
    IdMap ids,
  ) async {
    final links = <BackupRow>[];
    for (final link in backup.data.rows(BackupTable.reminderMedicines)) {
      if (link['reminder_id'] != reminder['id']) continue;
      final medicine = ids.of(
        BackupTable.medicines,
        link['medicine_id']! as String,
      );
      if (!await rows.exists(BackupTable.medicines, medicine)) continue;
      links.add({...link, 'medicine_id': medicine});
    }
    return links;
  }

  /// Labels merge silently by type and normalised value (§8.1).
  Future<void> _mergeLabels(ImportRows rows, ParsedBackup backup) async {
    for (final row in backup.data.rows(BackupTable.labels)) {
      final same = await rows.ids(
        'SELECT id FROM labels WHERE label_type = ? AND value_norm = ?',
        [row['label_type']! as String, row['value_norm']! as String],
      );
      if (same.isNotEmpty) continue;
      final id = row['id']! as String;
      await rows.insert(BackupTable.labels, {
        ...row,
        'id': await rows.exists(BackupTable.labels, id) ? _newId() : id,
      });
    }
  }

  /// After Replace the active profile stays if the backup has it, else the
  /// oldest one is active; without any profile none is (§8.2 step 9).
  Future<void> _chooseActive(ParsedBackup backup, String? before) async {
    final profiles = [...backup.data.rows(BackupTable.profiles)]
      ..sort((a, b) {
        final age = (a['created_utc_ms']! as int).compareTo(
          b['created_utc_ms']! as int,
        );
        return age != 0
            ? age
            : (a['id']! as String).compareTo(b['id']! as String);
      });
    final ids = [for (final row in profiles) row['id']! as String];
    if (ids.isEmpty) {
      await _db.settingsDao.remove(_activeKey);
    } else {
      await _db.settingsDao.set(
        _activeKey,
        ids.contains(before) ? before! : ids.first,
      );
    }
  }

  /// Makes the thumbnails again, one image at a time in an isolate (C-10).
  /// An image without one never fails the import.
  Future<void> _makeThumbnails(Set<String> attachmentIds) async {
    for (final id in attachmentIds) {
      try {
        final meta = await _db.attachmentsDao.byId(id);
        final bytes = await _db.attachmentsDao.dataOf(id);
        if (meta == null || bytes == null) continue;
        final thumbnail = await _thumbnail(bytes, meta.mimeType);
        if (thumbnail != null) {
          await _db.attachmentsDao.putThumbnail(id, thumbnail);
        }
      } on Object catch (error) {
        Log.e('backup', 'E-ATT-403', error);
      }
    }
  }

  static Future<Uint8List?> _thumbnail(Uint8List bytes, String mimeType) =>
      Isolate.run(() => thumbnailFor(bytes, mimeType));
}

final class _Applied {
  const _Applied(this.writer, this.counts);

  final RecordWriter writer;
  final ImportCounts counts;
}
