import 'package:drift/drift.dart';

import '../app_database.dart';
import '../norm.dart';
import '../tables/core_tables.dart';

part 'bin_dao.g.dart';

/// The kinds of things that can be in the bin.
enum BinItemType {
  /// A whole profile.
  profile('profile', 'profiles', null),

  /// A doctor visit.
  doctorVisit('doctor_visit', 'doctor_visits', 'doctor_visit'),

  /// A medicine course.
  medicine('medicine', 'medicines', 'medicine'),

  /// A medicine dose.
  medicineDose('medicine_dose', 'medicine_doses', 'medicine_dose'),

  /// A food or drink entry.
  foodEntry('food_entry', 'food_entries', 'food_entry'),

  /// An activity.
  activity('activity', 'activities', 'activity'),

  /// A symptom.
  symptom('symptom', 'symptoms', 'symptom');

  const BinItemType(this.key, this.table, this.attachmentOwnerType);

  /// The type name used in rows and attachment owners.
  final String key;

  /// The SQL table name.
  final String table;

  /// The `owner_type` of attachments of this type (`null` for profiles).
  final String? attachmentOwnerType;
}

/// One thing in the bin.
final class BinItem {
  /// Creates a bin item.
  const BinItem({
    required this.type,
    required this.id,
    required this.profileId,
    required this.deletedUtcMs,
    required this.profileDeleted,
  });

  /// What it is.
  final BinItemType type;

  /// Its id.
  final String id;

  /// The profile it belongs to (itself for a profile).
  final String profileId;

  /// When it was moved to the bin (UTC ms).
  final int deletedUtcMs;

  /// True when its profile is in the bin too (so it can't be restored alone).
  final bool profileDeleted;

  /// Whole days left before it is erased (PD-22): 7 right after deleting,
  /// never below 0.
  int daysLeft(int nowMs) {
    final left = deletedUtcMs + BinDao.retentionMs - nowMs;
    if (left <= 0) return 0;
    return (left / Duration.millisecondsPerDay).ceil();
  }
}

/// How a restore ended.
enum RestoreResult {
  /// The item is back.
  restored,

  /// There is no such item in the bin.
  notFound,

  /// The item's profile is in the bin: restore the profile first.
  profileDeleted,

  /// A profile's name is used now: ask for a new name.
  nameClash,
}

/// Queries for the "Recently deleted" bin (D-28, `05` §4).
@DriftAccessor(tables: [Profiles])
class BinDao extends DatabaseAccessor<AppDatabase> with _$BinDaoMixin {
  /// Creates the accessor.
  BinDao(super.attachedDatabase);

  /// How long items stay in the bin: 7 days.
  static const int retentionMs = 7 * Duration.millisecondsPerDay;

  static final List<BinItemType> _records = [
    for (final t in BinItemType.values)
      if (t != BinItemType.profile) t,
  ];

  // The drift table that belongs to a bin item type, so that a write names it
  // and live queries on it run again.
  TableInfo<Table, Object?> _tableOf(BinItemType type) => attachedDatabase
      .allTables
      .firstWhere((table) => table.actualTableName == type.table);

  /// Everything in the bin, newest deletion first.
  Future<List<BinItem>> listDeleted() async {
    final parts = <String>[
      "SELECT 'profile' AS type, id, id AS profile_id, deleted_utc_ms, "
          '1 AS profile_deleted FROM profiles WHERE deleted_utc_ms IS NOT NULL',
      for (final t in _records)
        "SELECT '${t.key}', t.id, t.profile_id, t.deleted_utc_ms, "
            '(p.deleted_utc_ms IS NOT NULL) FROM ${t.table} t '
            'JOIN profiles p ON p.id = t.profile_id '
            'WHERE t.deleted_utc_ms IS NOT NULL',
    ];
    final rows = await customSelect(
      '${parts.join(' UNION ALL ')} ORDER BY deleted_utc_ms DESC',
    ).get();
    return [
      for (final r in rows)
        BinItem(
          type: BinItemType.values.firstWhere(
            (t) => t.key == r.read<String>('type'),
          ),
          id: r.read<String>('id'),
          profileId: r.read<String>('profile_id'),
          deletedUtcMs: r.read<int>('deleted_utc_ms'),
          profileDeleted: r.read<int>('profile_deleted') == 1,
        ),
    ];
  }

  /// Takes an item out of the bin. A record whose profile is in the bin is
  /// refused ([RestoreResult.profileDeleted]). A profile whose name is used
  /// now needs [newName] ([RestoreResult.nameClash] otherwise).
  Future<RestoreResult> restore(
    BinItemType type,
    String id,
    int nowMs, {
    String? newName,
  }) => transaction(() async {
    final rows = await customSelect(
      'SELECT * FROM ${type.table} WHERE id = ? AND deleted_utc_ms IS NOT NULL',
      variables: [Variable<String>(id)],
    ).get();
    if (rows.isEmpty) return RestoreResult.notFound;
    if (type == BinItemType.profile) {
      final name = newName?.trim() ?? rows.first.read<String>('name');
      final norm = newName == null
          ? rows.first.read<String>('name_norm')
          : normalize(name);
      if (await attachedDatabase.profilesDao.isNameTaken(norm, excludeId: id)) {
        return RestoreResult.nameClash;
      }
      await customUpdate(
        'UPDATE profiles SET deleted_utc_ms = NULL, updated_utc_ms = ?, '
        'name = ?, name_norm = ? WHERE id = ?',
        variables: [
          Variable<int>(nowMs),
          Variable<String>(name),
          Variable<String>(norm),
          Variable<String>(id),
        ],
        updates: {_tableOf(type)},
        updateKind: UpdateKind.update,
      );
      return RestoreResult.restored;
    }
    final profile = await attachedDatabase.profilesDao.byId(
      rows.first.read<String>('profile_id'),
    );
    if (profile == null || profile.deletedUtcMs != null) {
      return RestoreResult.profileDeleted;
    }
    await customUpdate(
      'UPDATE ${type.table} SET deleted_utc_ms = NULL, updated_utc_ms = ? '
      'WHERE id = ?',
      variables: [Variable<int>(nowMs), Variable<String>(id)],
      updates: {_tableOf(type)},
      updateKind: UpdateKind.update,
    );
    return RestoreResult.restored;
  });

  /// Erases one item from the bin now ("Erase now"). A profile cascades to all
  /// its records and attachments.
  Future<void> eraseNow(BinItemType type, String id) => transaction(() async {
    final owner = type.attachmentOwnerType;
    if (owner != null) {
      await attachedDatabase.attachmentsDao.deleteForOwner(owner, id);
    }
    // A profile erase cascades to every record table and the attachment
    // tables, so every table is named for the live queries.
    await customUpdate(
      'DELETE FROM ${type.table} WHERE id = ? AND deleted_utc_ms IS NOT NULL',
      variables: [Variable<String>(id)],
      updates: attachedDatabase.allTables.toSet(),
      updateKind: UpdateKind.delete,
    );
  });

  /// Erases every item that was deleted before [cutoffUtcMs], then compacts
  /// the file. Returns how many items were really erased (deleted records and
  /// deleted profiles; the live records of a deleted profile go with it and
  /// are not counted).
  ///
  /// **One item per transaction** (owner, Q-32, EC-BIN-04). With `secure_delete`
  /// on (`06_SECURITY.md` §8), erasing a photo overwrites its pages, and in
  /// one big transaction all of that would go through the write-ahead log at
  /// once, so a big bin could briefly need about as much free space again.
  /// The items are:
  /// - each deleted record, together with its attachments;
  /// - each deleted profile: first its records one by one (each with its
  ///   attachments, deleted or not), then the profile row.
  ///
  /// An interruption (or an error) leaves a smaller bin, never a half-erased
  /// item.
  ///
  /// **A restore wins (owner, Q-37, EC-BIN-06).** The ids are read first and
  /// erased later, and the user can restore an item in between (the 7-day
  /// purge runs in the background while the bin screen still lists expired
  /// items). So every transaction checks again that its item is still deleted
  /// before [cutoffUtcMs]: a record by its own `deleted_utc_ms`, a record of a
  /// deleted profile by the profile's, and the profile row by `deleted_utc_ms <
  /// cutoff` in the delete statement itself. Once a profile is found restored,
  /// nothing more of it is erased.
  Future<int> purgeDeletedBefore(int cutoffUtcMs) async {
    var count = 0;
    // Deleted records first, each in its own transaction.
    for (final t in _records) {
      for (final id in await _ids(
        'SELECT id FROM ${t.table} WHERE deleted_utc_ms < ? ORDER BY id',
        [Variable<int>(cutoffUtcMs)],
      )) {
        if (await _eraseRecord(t, id, cutoffUtcMs) == _Erased.yes) count++;
      }
    }
    // Then the deleted profiles: their records one by one, the profile last.
    for (final profileId in await _ids(
      'SELECT id FROM profiles WHERE deleted_utc_ms < ? ORDER BY id',
      [Variable<int>(cutoffUtcMs)],
    )) {
      var restored = false;
      for (final t in _records) {
        if (restored) break;
        for (final id in await _ids(
          'SELECT id FROM ${t.table} WHERE profile_id = ? ORDER BY id',
          [Variable<String>(profileId)],
        )) {
          final result = await _eraseRecord(
            t,
            id,
            cutoffUtcMs,
            profileId: profileId,
          );
          if (result == _Erased.profileRestored) {
            restored = true;
            break;
          }
        }
      }
      if (restored) continue;
      // The profile row cascades to whatever is left (child rows, attachments
      // of this profile). It goes only if it is still deleted before the
      // cutoff, checked by the statement itself.
      final deleted = await transaction(
        () => customUpdate(
          'DELETE FROM profiles WHERE id = ? AND deleted_utc_ms < ?',
          variables: [Variable<String>(profileId), Variable<int>(cutoffUtcMs)],
          updates: attachedDatabase.allTables.toSet(),
          updateKind: UpdateKind.delete,
        ),
      );
      count += deleted;
    }
    await customStatement('PRAGMA incremental_vacuum;');
    return count;
  }

  /// The ids that [sql] selects (one `id` column).
  Future<List<String>> _ids(String sql, List<Variable> variables) async {
    final rows = await customSelect(sql, variables: variables).get();
    return [for (final row in rows) row.read<String>('id')];
  }

  /// Erases one record with its attachments in one transaction, if it is
  /// still to be erased: [profileId] `null` means the record itself must still
  /// be deleted before [cutoffUtcMs]; otherwise the record belongs to that
  /// deleted profile, which must still be deleted before the cutoff (the
  /// record may be live). A failure rolls the attachments and the record back
  /// together. Live queries are told that any table may have changed (Q-33).
  Future<_Erased> _eraseRecord(
    BinItemType type,
    String id,
    int cutoffUtcMs, {
    String? profileId,
  }) {
    final everything = attachedDatabase.allTables.toSet();
    return transaction(() async {
      if (profileId == null) {
        final still = await customSelect(
          'SELECT 1 FROM ${type.table} WHERE id = ? AND deleted_utc_ms < ?',
          variables: [Variable<String>(id), Variable<int>(cutoffUtcMs)],
        ).get();
        if (still.isEmpty) return _Erased.no;
      } else {
        final profile = await customSelect(
          'SELECT 1 FROM profiles WHERE id = ? AND deleted_utc_ms < ?',
          variables: [Variable<String>(profileId), Variable<int>(cutoffUtcMs)],
        ).get();
        if (profile.isEmpty) return _Erased.profileRestored;
        final there = await customSelect(
          'SELECT 1 FROM ${type.table} WHERE id = ? AND profile_id = ?',
          variables: [Variable<String>(id), Variable<String>(profileId)],
        ).get();
        if (there.isEmpty) return _Erased.no;
      }
      await customUpdate(
        'DELETE FROM attachments WHERE owner_type = ? AND owner_id = ?',
        variables: [
          Variable<String>(type.attachmentOwnerType),
          Variable<String>(id),
        ],
        updates: everything,
        updateKind: UpdateKind.delete,
      );
      await customUpdate(
        'DELETE FROM ${type.table} WHERE id = ?',
        variables: [Variable<String>(id)],
        updates: everything,
        updateKind: UpdateKind.delete,
      );
      // A record of a deleted profile that was erased by this purge counts as
      // part of its profile, not as an item of its own.
      return profileId == null ? _Erased.yes : _Erased.no;
    });
  }

  /// Erases everything that has been in the bin longer than 7 days (PD-22).
  Future<int> purgeExpired(int nowMs) =>
      purgeDeletedBefore(nowMs - retentionMs);

  /// Erases everything in the bin ("Empty bin").
  Future<int> emptyBin() => purgeDeletedBefore(1 << 62);
}

/// What [BinDao._eraseRecord] did.
enum _Erased {
  /// A deleted record was erased (counted).
  yes,

  /// Nothing to erase: it was restored or is gone already.
  no,

  /// The record's deleted profile was restored meanwhile: stop erasing it.
  profileRestored,
}
