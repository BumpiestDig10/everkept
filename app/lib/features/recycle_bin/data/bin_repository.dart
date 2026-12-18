import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/bin_dao.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../activities/data/activity_conflicts_check.dart';
import '../../activities/domain/activity.dart';
import '../../activities/domain/activity_conflicts.dart';
import '../domain/bin_entry.dart';

/// Reads and changes the "Recently deleted" bin (D-28, `05` §4).
abstract interface class BinRepository {
  /// Everything in the bin, newest deletion first.
  Future<List<BinEntry>> list();

  /// True when the bin holds a profile.
  Future<bool> hasDeletedProfile();

  /// Takes [entry] out of the bin. A profile whose name is used now needs
  /// [newName]. Restoring a profile makes it the active one when no profile
  /// is active.
  Future<BinRestoreResult> restore(BinEntry entry, {String? newName});

  /// Erases [entry] for good.
  Future<void> eraseNow(BinEntry entry);

  /// Erases everything in the bin.
  Future<void> emptyBin();

  /// Erases everything that has been in the bin for more than 7 days
  /// (PD-22). Returns how many items were erased.
  Future<int> purgeExpired();
}

/// The drift implementation of [BinRepository].
class DriftBinRepository implements BinRepository {
  /// Creates the repository on [_db]; [_clock] gives "now".
  DriftBinRepository(this._db, this._clock);

  static const String _activeKey = 'active_profile_id';
  static const int _summaryLength = 80;

  final AppDatabase _db;
  final Clock _clock;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  static BinItemType _type(BinKind kind) => switch (kind) {
    BinKind.profile => BinItemType.profile,
    BinKind.doctorVisit => BinItemType.doctorVisit,
    BinKind.medicine => BinItemType.medicine,
    BinKind.medicineDose => BinItemType.medicineDose,
    BinKind.foodEntry => BinItemType.foodEntry,
    BinKind.activity => BinItemType.activity,
    BinKind.symptom => BinItemType.symptom,
  };

  static BinKind _kind(BinItemType type) => switch (type) {
    BinItemType.profile => BinKind.profile,
    BinItemType.doctorVisit => BinKind.doctorVisit,
    BinItemType.medicine => BinKind.medicine,
    BinItemType.medicineDose => BinKind.medicineDose,
    BinItemType.foodEntry => BinKind.foodEntry,
    BinItemType.activity => BinKind.activity,
    BinItemType.symptom => BinKind.symptom,
  };

  @override
  Future<List<BinEntry>> list() async {
    final items = await _db.binDao.listDeleted();
    final names = <String, String>{
      for (final row
          in await _db.customSelect('SELECT id, name FROM profiles').get())
        row.read<String>('id'): row.read<String>('name'),
    };
    final now = _nowMs;
    return [
      for (final item in items)
        BinEntry(
          kind: _kind(item.type),
          id: item.id,
          profileId: item.profileId,
          profileName: names[item.profileId] ?? '',
          summary: await _summary(item, names),
          deletedUtcMs: item.deletedUtcMs,
          daysLeft: item.daysLeft(now),
          profileDeleted: item.profileDeleted,
        ),
    ];
  }

  // A short text built from the record's own fields; null when it has none.
  Future<String?> _summary(BinItem item, Map<String, String> names) async {
    if (item.type == BinItemType.profile) return names[item.id];
    final id = Variable<String>(item.id);
    Future<List<String?>> read(String sql, List<String> columns) async {
      final row = await _db
          .customSelect(sql, variables: [id])
          .getSingleOrNull();
      return [for (final c in columns) row?.read<String?>(c)];
    }

    final List<String?> parts = switch (item.type) {
      BinItemType.doctorVisit => await read(
        'SELECT hospital_name, doctor_name, reason_text FROM doctor_visits '
        'WHERE id = ?',
        ['hospital_name', 'doctor_name', 'reason_text'],
      ),
      BinItemType.medicine => await read(
        'SELECT name, strength FROM medicines WHERE id = ?',
        ['name', 'strength'],
      ),
      BinItemType.medicineDose => await read(
        "SELECT group_concat(medicine_name_snapshot, ', ') AS names "
        'FROM medicine_dose_items WHERE dose_id = ?',
        ['names'],
      ),
      BinItemType.foodEntry => await read(
        'SELECT description FROM food_entries WHERE id = ?',
        ['description'],
      ),
      BinItemType.activity => await read(
        'SELECT custom_name, activity_type FROM activities WHERE id = ?',
        ['custom_name', 'activity_type'],
      ),
      BinItemType.symptom => await read(
        'SELECT description FROM symptoms WHERE id = ?',
        ['description'],
      ),
      BinItemType.profile => const [],
    };
    final text = parts
        .whereType<String>()
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .join(', ');
    if (text.isEmpty) return null;
    final runes = text.runes.toList();
    return runes.length <= _summaryLength
        ? text
        : '${String.fromCharCodes(runes.take(_summaryLength))}…';
  }

  @override
  Future<bool> hasDeletedProfile() async {
    final row = await _db
        .customSelect(
          'SELECT 1 AS found FROM profiles WHERE deleted_utc_ms IS NOT NULL '
          'LIMIT 1',
        )
        .getSingleOrNull();
    return row != null;
  }

  @override
  Future<BinRestoreResult> restore(BinEntry entry, {String? newName}) async {
    final result = await _db.transaction(() async {
      // An activity follows the timer rules when it comes back: one running
      // timer per kind and no exact duplicates (owner, Q-50). Both throw, and
      // nothing is restored. A profile brings its records back as they were.
      if (entry.kind == BinKind.activity) await _checkActivity(entry.id);
      return _db.binDao.restore(
        _type(entry.kind),
        entry.id,
        _nowMs,
        newName: newName,
      );
    });
    if (result == RestoreResult.restored && entry.kind == BinKind.profile) {
      await _activateIfNone(entry.id);
    }
    return switch (result) {
      RestoreResult.restored => BinRestoreResult.restored,
      RestoreResult.notFound => BinRestoreResult.notFound,
      RestoreResult.profileDeleted => BinRestoreResult.profileDeleted,
      RestoreResult.nameClash => BinRestoreResult.nameClash,
    };
  }

  /// Throws [ActivityAlreadyRunning] or [DuplicateActivity] when restoring the
  /// binned activity [id] would break the timer rules. The record's own id is
  /// left out, and nothing is checked when its profile is in the bin (the
  /// restore then answers "restore the profile first").
  Future<void> _checkActivity(String id) async {
    final row = await _db.activitiesDao.byId(id);
    if (row == null || row.deletedUtcMs == null) return;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return;
    EventTime? time(String prefix) => prefix == 'start'
        ? EventTime.fromColumns(
            kind: row.startKind,
            localDate: row.startLocalDate,
            minute: row.startMinute,
            bucket: row.startBucket,
            tzId: row.startTzId,
            utcOffsetMin: row.startUtcOffsetMin,
            sortUtcMs: row.startSortUtcMs,
          )
        : EventTime.fromColumns(
            kind: row.endKind,
            localDate: row.endLocalDate,
            minute: row.endMinute,
            bucket: row.endBucket,
            tzId: row.endTzId,
            utcOffsetMin: row.endUtcOffsetMin,
            sortUtcMs: row.endSortUtcMs,
          );
    await checkActivityConflicts(
      _db,
      profileId: row.profileId,
      excludeId: id,
      input: ActivityInput(
        type: ActivityType.fromKey(row.activityType),
        customName: row.customName,
        start: time('start'),
        end: time('end'),
        isOngoing: row.isOngoing,
      ),
    );
  }

  Future<void> _activateIfNone(String restoredId) async {
    final stored = await _db.settingsDao.get(_activeKey);
    if (stored != null && stored != restoredId) {
      final row = await _db.profilesDao.byId(stored);
      if (row != null && row.deletedUtcMs == null) return;
    }
    await _db.settingsDao.set(_activeKey, restoredId);
  }

  @override
  Future<void> eraseNow(BinEntry entry) =>
      _db.binDao.eraseNow(_type(entry.kind), entry.id);

  @override
  Future<void> emptyBin() async {
    await _db.binDao.emptyBin();
  }

  @override
  Future<int> purgeExpired() => _db.binDao.purgeExpired(_nowMs);
}
