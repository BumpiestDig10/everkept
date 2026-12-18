import 'package:drift/drift.dart';

import 'core_tables.dart';

/// `attachments`: metadata of photos and PDFs (`05` §2.9).
///
/// `owner_id` is polymorphic and has no foreign key: the repository deletes
/// the attachments whenever it hard-deletes an owner (UT-DB-08).
@DataClassName('AttachmentRow')
@TableIndex(name: 'idx_attachments_owner', columns: {#ownerType, #ownerId})
class Attachments extends Table {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// The record type that owns the attachment.
  TextColumn get ownerType => text()();

  /// The owner record's id.
  TextColumn get ownerId => text()();

  /// `report` | `prescription` | `medicine_strip` | `photo` | `other`.
  TextColumn get label => text().withDefault(const Constant('other'))();

  /// The file name shown to the user, up to 120 characters.
  TextColumn get fileName => text()();

  /// `image/jpeg` | `image/png` | `application/pdf`.
  TextColumn get mimeType => text()();

  /// Size of the stored bytes.
  IntColumn get sizeBytes => integer()();

  /// SHA-256 of the stored bytes, lowercase hex.
  TextColumn get sha256Hex => text()();

  /// Image width in pixels.
  IntColumn get widthPx => integer().nullable()();

  /// Image height in pixels.
  IntColumn get heightPx => integer().nullable()();

  /// PDF page count, if it could be read.
  IntColumn get pageCount => integer().nullable()();

  /// True when restored from a backup without the attachment data.
  BoolColumn get dataMissing => boolean().withDefault(const Constant(false))();

  /// Order within the owner.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// When the attachment was added (UTC ms).
  IntColumn get createdUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (owner_type IN ('doctor_visit', 'medicine', 'medicine_dose', 'food_entry', 'activity', 'symptom'))",
    "CHECK (label IN ('report', 'prescription', 'medicine_strip', 'photo', 'other'))",
    "CHECK (mime_type IN ('image/jpeg', 'image/png', 'application/pdf'))",
  ];
}

/// `attachment_data`: the bytes of an attachment (`05` §2.9).
@DataClassName('AttachmentBlobRow')
class AttachmentData extends Table {
  /// The attachment.
  TextColumn get attachmentId =>
      text().references(Attachments, #id, onDelete: KeyAction.cascade)();

  /// The file bytes.
  BlobColumn get bytes => blob()();

  @override
  Set<Column> get primaryKey => {attachmentId};
}

/// `attachment_thumbs`: JPEG thumbnails up to 320 px (`05` §2.9).
@DataClassName('AttachmentThumbRow')
class AttachmentThumbs extends Table {
  /// The attachment.
  TextColumn get attachmentId =>
      text().references(Attachments, #id, onDelete: KeyAction.cascade)();

  /// The thumbnail JPEG bytes.
  BlobColumn get jpeg => blob()();

  @override
  Set<Column> get primaryKey => {attachmentId};
}
