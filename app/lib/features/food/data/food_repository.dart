import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../attachments/data/attachments_repository.dart';
import '../../attachments/domain/record_attachment.dart';
import '../domain/food_entry.dart';

/// The `attachments.owner_type` of a food or drink entry.
const String foodOwnerType = 'food_entry';

/// Reads and writes food and drink entries (`02_FEATURES.md` §7). Inputs are
/// checked by `FoodRules` before they get here.
abstract interface class FoodRepository {
  /// Watches the entries of [profileId] that are not in the bin, newest
  /// first.
  Stream<List<FoodEntry>> watchList(String profileId);

  /// Watches the entry [id], also when it is in the bin; `null` when erased.
  Stream<FoodEntry?> watchById(String id);

  /// The entry [id], or `null`.
  Future<FoodEntry?> byId(String id);

  /// Watches the attachments of the entry [id], in order.
  Stream<List<RecordAttachment>> watchAttachments(String id);

  /// Saves a new entry of [profileId] and [changes].added in one
  /// transaction, and returns its id. A failure anywhere saves nothing.
  Future<String> create(
    String profileId,
    FoodEntryInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Changes the entry [id] and applies [changes] to its attachments in one
  /// transaction. Returns false when the entry does not exist.
  Future<bool> update(
    String id,
    FoodEntryInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Moves the entry to the bin (its attachments go with it).
  Future<void> softDelete(String id);

  /// Takes the entry out of the bin. Returns false when it does not exist or
  /// its profile is in the bin (restore the profile first).
  Future<bool> restore(String id);

  /// The entries that may belong in a timeline window (`05` §6a).
  Future<List<FoodEntry>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  });
}

/// The drift implementation of [FoodRepository].
class DriftFoodRepository implements FoodRepository {
  /// Creates the repository on [_db]. [_attachments] writes attachments
  /// inside this repository's transactions; [_clock] stamps the rows.
  DriftFoodRepository(this._db, this._clock, this._attachments);

  final AppDatabase _db;
  final Clock _clock;
  final AttachmentsRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<FoodEntry>> watchList(String profileId) => _db.foodDao
      .watchList(profileId)
      .map((rows) => [for (final row in rows) _toEntry(row)]);

  @override
  Stream<FoodEntry?> watchById(String id) => _db.foodDao
      .watchById(id)
      .map((row) => row == null ? null : _toEntry(row));

  @override
  Future<FoodEntry?> byId(String id) async {
    final row = await _db.foodDao.byId(id);
    return row == null ? null : _toEntry(row);
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) =>
      _attachments.watchForOwner(foodOwnerType, id);

  @override
  Future<String> create(
    String profileId,
    FoodEntryInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) {
    final id = const Uuid().v4();
    final now = _nowMs;
    return _db.transaction(() async {
      await _db.foodDao.insertRow(
        _row(id, input, now, profileId: profileId, created: now),
      );
      await _attachments.applyChanges(profileId, foodOwnerType, id, changes);
      return id;
    });
  }

  @override
  Future<bool> update(
    String id,
    FoodEntryInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) => _db.transaction(() async {
    final existing = await _db.foodDao.byId(id);
    if (existing == null) return false;
    await _db.foodDao.updateRow(id, _row(id, input, _nowMs));
    await _attachments.applyChanges(
      existing.profileId,
      foodOwnerType,
      id,
      changes,
    );
    return true;
  });

  @override
  Future<void> softDelete(String id) => _db.foodDao.softDelete(id, _nowMs);

  @override
  Future<bool> restore(String id) async {
    final row = await _db.foodDao.byId(id);
    if (row == null) return false;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return false;
    await _db.foodDao.restore(id, _nowMs);
    return true;
  }

  @override
  Future<List<FoodEntry>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => [
    for (final row in await _db.foodDao.listInWindow(
      profileId,
      fromUtcMs: fromUtcMs,
      toUtcMs: toUtcMs,
      fromDate: fromDate,
      toDate: toDate,
    ))
      _toEntry(row),
  ];

  static FoodEntriesCompanion _row(
    String id,
    FoodEntryInput input,
    int now, {
    String? profileId,
    int? created,
  }) {
    final start = input.start;
    final end = input.end;
    return FoodEntriesCompanion(
      id: Value(id),
      profileId: profileId == null ? const Value.absent() : Value(profileId),
      createdUtcMs: created == null ? const Value.absent() : Value(created),
      updatedUtcMs: Value(now),
      description: Value(input.description),
      category: Value(input.category?.key),
      quantity: Value(input.quantity),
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

  static FoodEntry _toEntry(FoodEntryRow row) => FoodEntry(
    id: row.id,
    profileId: row.profileId,
    createdUtcMs: row.createdUtcMs,
    updatedUtcMs: row.updatedUtcMs,
    content: FoodEntryInput(
      category: FoodCategory.fromKey(row.category),
      description: row.description,
      quantity: row.quantity,
      notes: row.notes,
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
