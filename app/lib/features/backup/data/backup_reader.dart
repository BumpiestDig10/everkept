import 'dart:io';

import 'package:path/path.dart' as path;

import '../../../core/crypto/aead_stream.dart';
import '../../../core/crypto/backup_cipher.dart';
import '../domain/backup_error.dart';
import '../domain/backup_parser.dart';
import '../domain/backup_rules.dart';
import 'storage_space.dart';

/// One pass over the backup file [file]: decrypts and checks all of it. With
/// no [onAttachment] nothing of the attachments is kept, and plaintext never
/// touches the disk. It needs no database, so it also works before a wipe
/// (`02` §14 Import 7). Throws [BackupError].
Future<ParsedBackup> readBackupFile(
  File file,
  String password, {
  BackupAttachmentSink? onAttachment,
  BackupKeyDeriver deriveKey = deriveBackupKey,
}) async {
  final AeadStreamReader reader;
  try {
    reader = await AeadStreamReader.open(
      input: file.openRead(),
      password: password,
      deriveKey: deriveKey,
    );
  } on AeadStreamFailure catch (failure) {
    throw BackupError.fromStream(failure);
  }
  try {
    return await BackupParser.parse(
      nextChunk: reader.nextChunk,
      headerSchemaVersion: reader.header.schemaVersion,
      onAttachment: onAttachment,
    );
  } finally {
    await reader.close();
  }
}

/// Throws E-BAK-604 unless the storage of the database has room for the size
/// of [file] x 1.2 (`06` §4.4). An unknown amount is let through. It needs no
/// open database.
Future<void> checkImportSpace(
  StorageSpace space,
  Future<File> Function() databaseFile,
  File file,
) async {
  final folder = Directory(path.dirname((await databaseFile()).path));
  await folder.create(recursive: true);
  final free = await space.allocatableBytes(folder.path);
  if (!hasRoomFor(free, await file.length(), percent: 120)) {
    throw const BackupError(BackupErrorKind.noSpace);
  }
}
