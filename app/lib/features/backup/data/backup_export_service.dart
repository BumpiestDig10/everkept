import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/crypto/aead_stream.dart';
import '../../../core/crypto/backup_cipher.dart';
import '../../../core/files/temp_files.dart';
import '../../../core/logging/log.dart';
import '../../../core/time/clock.dart';
import '../domain/backup_error.dart';
import '../domain/backup_rules.dart';
import 'backup_serializer.dart';
import 'storage_space.dart';

/// A finished, encrypted backup in the temp folder.
final class BackupFile {
  /// Creates the value.
  const BackupFile({required this.path, required this.fileName});

  /// Where the temp file is.
  final String path;

  /// The name to save or share it under.
  final String fileName;
}

/// Makes a backup file (`06_SECURITY.md` §4.4). Only encrypted bytes reach
/// the disk.
class BackupExportService {
  /// Creates the service. [params] and [deriveKey] are replaced only by
  /// tests.
  const BackupExportService({
    required this._serializer,
    required this._space,
    required this._temp,
    required this._clock,
    required this._appVersion,
    this._params = BackupKdfParams.standard,
    this._deriveKey = deriveBackupKey,
  });

  /// The operating system's "no space left on device" (ENOSPC).
  static const int _noSpaceErrorCode = 28;

  final BackupSerializer _serializer;
  final StorageSpace _space;
  final TempFiles _temp;
  final Clock _clock;
  final String _appVersion;
  final BackupKdfParams _params;
  final BackupKeyDeriver _deriveKey;

  int get _nowUtcMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// What a backup made now would hold.
  Future<BackupOverview> overview() =>
      _serializer.overview(exportedAtUtcMs: _nowUtcMs, appVersion: _appVersion);

  /// Makes a backup locked with [password]. Throws [BackupError] E-BAK-604
  /// when there isn't enough space: checked before anything is written, and
  /// also when the storage fills up later. A failed backup leaves no file.
  Future<BackupFile> create({
    required String password,
    required bool includeAttachments,
  }) async {
    final needed = (await overview()).estimate(
      includeAttachments: includeAttachments,
    );
    await _temp.root.create(recursive: true);
    final free = await _space.allocatableBytes(_temp.root.path);
    if (!hasRoomFor(free, needed, percent: 110)) {
      throw const BackupError(BackupErrorKind.noSpace);
    }
    final now = _clock.now();
    final nowUtcMs = now.toUtc().millisecondsSinceEpoch;
    final file = File(p.join(_temp.root.path, 'backup_$nowUtcMs.everkept'));
    try {
      await _write(file, password, includeAttachments, nowUtcMs);
    } on Object catch (error) {
      await _temp.delete(file);
      if (error is FileSystemException &&
          error.osError?.errorCode == _noSpaceErrorCode) {
        Log.e('backup', 'E-BAK-604', error);
        throw const BackupError(BackupErrorKind.noSpace);
      }
      rethrow;
    }
    return BackupFile(path: file.path, fileName: backupFileName(now));
  }

  Future<void> _write(
    File file,
    String password,
    bool includeAttachments,
    int nowUtcMs,
  ) async {
    RandomAccessFile? output;
    AeadStreamWriter? writer;
    try {
      final target = output = await file.open(mode: FileMode.write);
      final encrypt = writer = await AeadStreamWriter.create(
        password: password,
        createdAtUtcMs: nowUtcMs,
        appVersion: _appVersion,
        includesAttachments: includeAttachments,
        params: _params,
        deriveKey: _deriveKey,
        write: (bytes) async {
          await target.writeFrom(bytes);
        },
      );
      await _serializer.write(
        includeAttachments: includeAttachments,
        exportedAtUtcMs: nowUtcMs,
        appVersion: _appVersion,
        add: encrypt.add,
      );
      await encrypt.close();
      await target.flush();
    } finally {
      writer?.dispose();
      await output?.close();
    }
  }

  /// Deletes the temp file of [backup].
  Future<void> delete(BackupFile backup) => _temp.delete(File(backup.path));
}
