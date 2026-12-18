// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachments_dao.dart';

// ignore_for_file: type=lint
mixin _$AttachmentsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $AttachmentsTable get attachments => attachedDatabase.attachments;
  $AttachmentDataTable get attachmentData => attachedDatabase.attachmentData;
  $AttachmentThumbsTable get attachmentThumbs =>
      attachedDatabase.attachmentThumbs;
  AttachmentsDaoManager get managers => AttachmentsDaoManager(this);
}

class AttachmentsDaoManager {
  final _$AttachmentsDaoMixin _db;
  AttachmentsDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db.attachedDatabase, _db.attachments);
  $$AttachmentDataTableTableManager get attachmentData =>
      $$AttachmentDataTableTableManager(
        _db.attachedDatabase,
        _db.attachmentData,
      );
  $$AttachmentThumbsTableTableManager get attachmentThumbs =>
      $$AttachmentThumbsTableTableManager(
        _db.attachedDatabase,
        _db.attachmentThumbs,
      );
}
