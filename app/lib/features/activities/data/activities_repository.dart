import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../attachments/data/attachments_repository.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../labels/domain/label.dart';
import '../domain/activity.dart';
import 'activity_conflicts_check.dart';

/// The `attachments.owner_type` of an activity.
const String activityOwnerType = 'activity';

/// Reads and writes activities (`02_FEATURES.md` §8). Inputs are checked by
/// `ActivityRules` before they get here.
abstract interface class ActivitiesRepository {
  /// Watches the activities of [profileId] that are not in the bin, newest
  /// first.
  Stream<List<ActivityEntry>> watchList(String profileId);

  /// Watches the activity [id], also when it is in the bin; `null` when
  /// erased.
  Stream<ActivityEntry?> watchById(String id);

  /// The activity [id], or `null`.
  Future<ActivityEntry?> byId(String id);

  /// Watches the attachments of the activity [id], in order.
  Stream<List<RecordAttachment>> watchAttachments(String id);

  /// Saves a new activity of [profileId], its custom-name label and
  /// [changes].added in one transaction, and returns its id. A failure
  /// anywhere saves nothing.
  Future<String> create(
    String profileId,
    ActivityInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Changes the activity [id] and applies [changes] to its attachments in
  /// one transaction. Returns false when the activity does not exist.
  Future<bool> update(
    String id,
    ActivityInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Moves the activity to the bin (its attachments go with it).
  Future<void> softDelete(String id);

  /// Takes the activity out of the bin. Returns false when it does not exist
  /// or its profile is in the bin (restore the profile first).
  Future<bool> restore(String id);

  /// The activities that may belong in a timeline window (`05` §6a).
  Future<List<ActivityEntry>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  });
}

/// The drift implementation of [ActivitiesRepository].
class DriftActivitiesRepository implements ActivitiesRepository {
  /// Creates the repository on [_db]. [_attachments] writes attachments
  /// inside this repository's transactions; [_clock] stamps the rows.
  DriftActivitiesRepository(this._db, this._clock, this._attachments);

  final AppDatabase _db;
  final Clock _clock;
  final AttachmentsRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<ActivityEntry>> watchList(String profileId) => _db.activitiesDao
      .watchList(profileId)
      .map((rows) => [for (final row in rows) _toEntry(row)]);

  @override
  Stream<ActivityEntry?> watchById(String id) => _db.activitiesDao
      .watchById(id)
      .map((row) => row == null ? null : _toEntry(row));

  @override
  Future<ActivityEntry?> byId(String id) async {
    final row = await _db.activitiesDao.byId(id);
    return row == null ? null : _toEntry(row);
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) =>
      _attachments.watchForOwner(activityOwnerType, id);

  @override
  Future<String> create(
    String profileId,
    ActivityInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) {
    final id = const Uuid().v4();
    final now = _nowMs;
    return _db.transaction(() async {
      await checkActivityConflicts(_db, profileId: profileId, input: input);
      await _db.activitiesDao.insertRow(
        _row(id, input, now, profileId: profileId, created: now),
      );
      await _ensureLabel(input);
      await _attachments.applyChanges(
        profileId,
        activityOwnerType,
        id,
        changes,
      );
      return id;
    });
  }

  @override
  Future<bool> update(
    String id,
    ActivityInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) => _db.transaction(() async {
    final existing = await _db.activitiesDao.byId(id);
    if (existing == null) return false;
    await checkActivityConflicts(
      _db,
      profileId: existing.profileId,
      input: input,
      excludeId: id,
    );
    await _db.activitiesDao.updateRow(id, _row(id, input, _nowMs));
    await _ensureLabel(input);
    await _attachments.applyChanges(
      existing.profileId,
      activityOwnerType,
      id,
      changes,
    );
    return true;
  });

  @override
  Future<void> softDelete(String id) =>
      _db.activitiesDao.softDelete(id, _nowMs);

  @override
  Future<bool> restore(String id) async {
    final row = await _db.activitiesDao.byId(id);
    if (row == null) return false;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return false;
    await _db.activitiesDao.restore(id, _nowMs);
    return true;
  }

  @override
  Future<List<ActivityEntry>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => [
    for (final row in await _db.activitiesDao.listInWindow(
      profileId,
      fromUtcMs: fromUtcMs,
      toUtcMs: toUtcMs,
      fromDate: fromDate,
      toDate: toDate,
    ))
      _toEntry(row),
  ];

  /// Remembers the custom name of an "Other" activity as a shared label
  /// (PD-08, PD-13). Runs in the caller's transaction.
  Future<void> _ensureLabel(ActivityInput input) async {
    final name = input.customName;
    if (input.type != ActivityType.other || name == null) return;
    if (name.runes.length > maxLabelLength) return;
    await _db.labelsDao.upsert(
      id: const Uuid().v4(),
      type: LabelType.activity.key,
      value: name,
      nowMs: _nowMs,
    );
  }

  static ActivitiesCompanion _row(
    String id,
    ActivityInput input,
    int now, {
    String? profileId,
    int? created,
  }) {
    final start = input.start;
    final end = input.end;
    // The custom name belongs to "Other" only (`05` §2.7).
    final name = input.type == ActivityType.other ? input.customName : null;
    return ActivitiesCompanion(
      id: Value(id),
      profileId: profileId == null ? const Value.absent() : Value(profileId),
      createdUtcMs: created == null ? const Value.absent() : Value(created),
      updatedUtcMs: Value(now),
      activityType: Value(input.type?.key),
      customName: Value(name),
      customNameNorm: Value(name == null ? null : normalize(name)),
      isOngoing: Value(input.isOngoing),
      notes: Value(input.notes),
      startKind: Value(start?.kind.key),
      startLocalDate: Value(start?.localDate),
      startMinute: Value(start?.minute),
      startBucket: Value(start?.bucket?.key),
      startTzId: Value(start?.tzId),
      startUtcOffsetMin: Value(start?.utcOffsetMin),
      startSortUtcMs: Value(start?.sortUtcMs),
      endKind: Value(end?.kind.key),
      endLocalDate: Value(end?.localDate),
      endMinute: Value(end?.minute),
      endBucket: Value(end?.bucket?.key),
      endTzId: Value(end?.tzId),
      endUtcOffsetMin: Value(end?.utcOffsetMin),
      endSortUtcMs: Value(end?.sortUtcMs),
    );
  }

  static ActivityEntry _toEntry(ActivityRow row) => ActivityEntry(
    id: row.id,
    profileId: row.profileId,
    createdUtcMs: row.createdUtcMs,
    updatedUtcMs: row.updatedUtcMs,
    content: ActivityInput(
      type: ActivityType.fromKey(row.activityType),
      customName: row.customName,
      notes: row.notes,
      isOngoing: row.isOngoing,
      start: EventTime.fromColumns(
        kind: row.startKind,
        localDate: row.startLocalDate,
        minute: row.startMinute,
        bucket: row.startBucket,
        tzId: row.startTzId,
        utcOffsetMin: row.startUtcOffsetMin,
        sortUtcMs: row.startSortUtcMs,
      ),
      end: EventTime.fromColumns(
        kind: row.endKind,
        localDate: row.endLocalDate,
        minute: row.endMinute,
        bucket: row.endBucket,
        tzId: row.endTzId,
        utcOffsetMin: row.endUtcOffsetMin,
        sortUtcMs: row.endSortUtcMs,
      ),
    ),
  );
}
