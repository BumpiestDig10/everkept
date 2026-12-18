import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../../../core/files/temp_files.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/external_activity_guard.dart';
import '../domain/backup_parser.dart';
import '../domain/duplicate_models.dart';
import '../domain/import_plan.dart';
import 'backup_reader.dart';
import 'import_service.dart';
import 'storage_space.dart';

/// Everything the restore screens do outside themselves; tests replace it.
abstract interface class RestoreGateway {
  /// Lets the user pick a file, or `null` when they cancel. With
  /// [survivesWipe] the file stays outside the app's temp folder, which a
  /// wipe deletes; otherwise it moves into it, so the sweep at the next start
  /// or lock removes it (EC-BAK-07).
  Future<File?> pick({required bool survivesWipe});

  /// Deletes the picked copy.
  Future<void> discard(File file);

  /// The first pass over [file]. It needs no database.
  Future<ParsedBackup> read(File file, String password);

  /// E-BAK-604 unless there is room for [file]. It needs no database.
  Future<void> checkSpace(File file);

  /// What is on the phone, for the duplicate check.
  Future<PhoneJournal> phoneJournal();

  /// Merges the backup.
  Future<ImportCounts> merge(
    File file,
    String password,
    ParsedBackup backup,
    ImportDecisions decisions,
  );

  /// Replaces everything with the backup.
  Future<ImportCounts> replace(File file, String password, ParsedBackup backup);
}

/// The real gateway. [_importer] is asked for each time, because a wipe
/// opens another database.
class AppRestoreGateway implements RestoreGateway {
  /// Creates the gateway.
  const AppRestoreGateway({
    required this._guard,
    required this._temp,
    required this._space,
    required this._databaseFile,
    required this._importer,
  });

  final ExternalActivityGuard _guard;
  final TempFiles _temp;
  final StorageSpace _space;
  final Future<File> Function() _databaseFile;
  final ImportService Function() _importer;

  @override
  Future<File?> pick({required bool survivesWipe}) async {
    // The time in the picker does not count towards the auto-lock (C-16).
    final picked = await _guard.run(FilePicker.pickFile);
    final path = picked?.path;
    if (path == null) {
      await FilePicker.clearTemporaryFiles();
      return null;
    }
    final copy = File(path);
    if (survivesWipe) return copy;
    final target = _temp.newFile('everkept');
    try {
      return await copy.rename(target.path);
    } on FileSystemException catch (error) {
      // Another storage: leave the picker's copy where it is.
      Log.e('backup', 'E-GEN-901', error);
      return copy;
    }
  }

  @override
  Future<void> discard(File file) async {
    await _temp.delete(file);
    await FilePicker.clearTemporaryFiles();
  }

  @override
  Future<ParsedBackup> read(File file, String password) =>
      readBackupFile(file, password);

  @override
  Future<void> checkSpace(File file) =>
      checkImportSpace(_space, _databaseFile, file);

  @override
  Future<PhoneJournal> phoneJournal() => _importer().phoneJournal();

  @override
  Future<ImportCounts> merge(
    File file,
    String password,
    ParsedBackup backup,
    ImportDecisions decisions,
  ) => _importer().merge(
    file: file,
    password: password,
    backup: backup,
    decisions: decisions,
  );

  @override
  Future<ImportCounts> replace(
    File file,
    String password,
    ParsedBackup backup,
  ) => _importer().replace(file: file, password: password, backup: backup);
}
