import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/attachment_tables.dart';

part 'attachments_dao.g.dart';

/// Queries for `attachments`, `attachment_data` and `attachment_thumbs`.
@DriftAccessor(tables: [Attachments, AttachmentData, AttachmentThumbs])
class AttachmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentsDaoMixin {
  /// Creates the accessor.
  AttachmentsDao(super.attachedDatabase);

  /// Inserts the metadata, bytes and thumbnail of one attachment. The thumbnail
  /// can be left out. Call inside the repository's transaction.
  Future<void> insertWithData(
    AttachmentsCompanion meta,
    Uint8List bytes, {
    Uint8List? thumbnailJpeg,
  }) => transaction(() async {
    await into(attachments).insert(meta);
    final id = meta.id.value;
    await into(attachmentData)
        .insert(AttachmentDataCompanion.insert(attachmentId: id, bytes: bytes));
    if (thumbnailJpeg != null) {
      await into(attachmentThumbs).insert(
        AttachmentThumbsCompanion.insert(attachmentId: id, jpeg: thumbnailJpeg),
      );
    }
  });

  /// Inserts metadata only (a backup restored without data, `data_missing`).
  Future<void> insertMeta(AttachmentsCompanion meta) =>
      into(attachments).insert(meta);

  /// Stores or replaces the thumbnail of [attachmentId].
  Future<void> putThumbnail(String attachmentId, Uint8List jpeg) =>
      into(attachmentThumbs).insertOnConflictUpdate(
        AttachmentThumbsCompanion.insert(
          attachmentId: attachmentId,
          jpeg: jpeg,
        ),
      );

  /// Stores or replaces the bytes of [attachmentId] and clears `data_missing`.
  Future<void> putData(String attachmentId, Uint8List bytes) =>
      transaction(() async {
        await into(attachmentData).insertOnConflictUpdate(
          AttachmentDataCompanion.insert(
            attachmentId: attachmentId,
            bytes: bytes,
          ),
        );
        await (update(attachments)..where((t) => t.id.equals(attachmentId)))
            .write(const AttachmentsCompanion(dataMissing: Value(false)));
      });

  /// The metadata of attachment [id].
  Future<AttachmentRow?> byId(String id) =>
      (select(attachments)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The metadata of the attachments of one owner record, in order.
  Future<List<AttachmentRow>> forOwner(String ownerType, String ownerId) =>
      (select(attachments)
            ..where(
              (t) => t.ownerType.equals(ownerType) & t.ownerId.equals(ownerId),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdUtcMs),
            ]))
          .get();

  /// Watches the metadata of the attachments of one owner record.
  Stream<List<AttachmentRow>> watchForOwner(String ownerType, String ownerId) =>
      (select(attachments)
            ..where(
              (t) => t.ownerType.equals(ownerType) & t.ownerId.equals(ownerId),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdUtcMs),
            ]))
          .watch();

  /// How many attachments one owner record has.
  Future<int> countForOwner(String ownerType, String ownerId) async =>
      (await forOwner(ownerType, ownerId)).length;

  /// The bytes of attachment [id], or `null` when there are none.
  Future<Uint8List?> dataOf(String id) async {
    final row = await (select(
      attachmentData,
    )..where((t) => t.attachmentId.equals(id))).getSingleOrNull();
    return row?.bytes;
  }

  /// The thumbnail JPEG of attachment [id], or `null`.
  Future<Uint8List?> thumbnailOf(String id) async {
    final row = await (select(
      attachmentThumbs,
    )..where((t) => t.attachmentId.equals(id))).getSingleOrNull();
    return row?.jpeg;
  }

  /// Changes the file name shown to the user.
  Future<void> rename(String id, String fileName) =>
      (update(attachments)..where((t) => t.id.equals(id))).write(
        AttachmentsCompanion(fileName: Value(fileName)),
      );

  /// Changes the label (report, prescription, …).
  Future<void> setLabel(String id, String label) =>
      (update(attachments)..where((t) => t.id.equals(id))).write(
        AttachmentsCompanion(label: Value(label)),
      );

  /// Erases one attachment with its bytes and thumbnail.
  Future<void> deleteById(String id) =>
      (delete(attachments)..where((t) => t.id.equals(id))).go();

  /// Erases every attachment of one owner record (the repository must call
  /// this whenever it hard-deletes an owner, `05` §2.9).
  Future<void> deleteForOwner(String ownerType, String ownerId) =>
      (delete(attachments)..where(
            (t) => t.ownerType.equals(ownerType) & t.ownerId.equals(ownerId),
          ))
          .go();
}
