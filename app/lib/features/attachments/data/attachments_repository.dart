import 'package:drift/drift.dart' show Value;

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/attachment_label.dart';
import '../domain/pending_attachment.dart';
import '../domain/record_attachment.dart';
import '../domain/stored_attachment.dart';

/// Writes attachments (`05_DATA_MODEL.md` §2.9). The record repositories of
/// Phase 5 call it inside their own transaction, so a record and its
/// attachments are saved together or not at all.
abstract interface class AttachmentsRepository {
  /// Writes the metadata, the bytes and the thumbnail rows of [pending] for
  /// the record [ownerId] of type [ownerType] (`doctor_visit`, `medicine`,
  /// `medicine_dose`, `food_entry`, `activity` or `symptom`) of [profileId].
  /// [sortOrder] is the place among the record's attachments.
  ///
  /// **Call it inside the caller's drift transaction** (C-08). It does not
  /// start one itself: when the record's insert or a later attachment fails,
  /// the caller's transaction rolls everything back, this attachment too.
  Future<void> savePending(
    String profileId,
    String ownerType,
    String ownerId,
    PendingAttachment pending, {
    int sortOrder = 0,
  });

  /// Applies a record form's attachment [changes] to the record [ownerId] of
  /// type [ownerType] of [profileId]: erases the removed ones (with data and
  /// thumbnail), renames and relabels saved ones, then saves the added ones
  /// through [savePending] after the saved ones. Ids that do not belong to
  /// that owner are ignored.
  ///
  /// **Call it inside the caller's drift transaction** (C-08), like
  /// [savePending]: a failure rolls the record and every attachment back.
  Future<void> applyChanges(
    String profileId,
    String ownerType,
    String ownerId,
    AttachmentChanges changes,
  );

  /// Watches the attachments of the record [ownerId] of type [ownerType], in
  /// order, with their thumbnails.
  Stream<List<RecordAttachment>> watchForOwner(
    String ownerType,
    String ownerId,
  );

  /// The name, type and bytes of the saved attachment [id], or `null` when
  /// there is no such attachment. The bytes are `null` when the data is
  /// missing.
  Future<StoredAttachment?> load(String id);
}

/// The drift implementation of [AttachmentsRepository].
class DriftAttachmentsRepository implements AttachmentsRepository {
  /// Creates the repository on [_db]; [_clock] stamps the rows.
  DriftAttachmentsRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<void> savePending(
    String profileId,
    String ownerType,
    String ownerId,
    PendingAttachment pending, {
    int sortOrder = 0,
  }) => _db.attachmentsDao.insertWithData(
    AttachmentsCompanion.insert(
      id: pending.id,
      profileId: profileId,
      ownerType: ownerType,
      ownerId: ownerId,
      label: Value(pending.label.key),
      fileName: pending.fileName,
      mimeType: pending.mimeType,
      sizeBytes: pending.sizeBytes,
      sha256Hex: pending.sha256Hex,
      widthPx: Value(pending.widthPx),
      heightPx: Value(pending.heightPx),
      pageCount: Value(pending.pageCount),
      sortOrder: Value(sortOrder),
      createdUtcMs: _clock.now().toUtc().millisecondsSinceEpoch,
    ),
    pending.bytes,
    thumbnailJpeg: pending.thumbnailJpeg,
  );

  @override
  Future<void> applyChanges(
    String profileId,
    String ownerType,
    String ownerId,
    AttachmentChanges changes,
  ) async {
    final dao = _db.attachmentsDao;
    final saved = await dao.forOwner(ownerType, ownerId);
    for (final row in saved) {
      if (changes.removedIds.contains(row.id)) {
        await dao.deleteById(row.id);
        continue;
      }
      final name = changes.names[row.id];
      if (name != null) await dao.rename(row.id, name);
      final label = changes.labels[row.id];
      if (label != null) await dao.setLabel(row.id, label.key);
    }
    var order = saved.isEmpty
        ? 0
        : saved.map((r) => r.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    for (final pending in changes.added) {
      await savePending(
        profileId,
        ownerType,
        ownerId,
        pending,
        sortOrder: order++,
      );
    }
  }

  @override
  Stream<List<RecordAttachment>> watchForOwner(
    String ownerType,
    String ownerId,
  ) => _db.attachmentsDao
      .watchForOwner(ownerType, ownerId)
      .asyncMap(
        (rows) async => [
          for (final row in rows)
            RecordAttachment(
              id: row.id,
              label: AttachmentLabel.fromKey(row.label),
              fileName: row.fileName,
              mimeType: row.mimeType,
              sizeBytes: row.sizeBytes,
              dataMissing: row.dataMissing,
              thumbnailJpeg: await _db.attachmentsDao.thumbnailOf(row.id),
            ),
        ],
      );

  @override
  Future<StoredAttachment?> load(String id) async {
    final row = await _db.attachmentsDao.byId(id);
    if (row == null) return null;
    return StoredAttachment(
      id: row.id,
      fileName: row.fileName,
      mimeType: row.mimeType,
      bytes: row.dataMissing ? null : await _db.attachmentsDao.dataOf(id),
    );
  }
}
