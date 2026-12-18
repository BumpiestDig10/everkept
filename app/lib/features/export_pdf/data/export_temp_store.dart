import 'dart:io';
import 'dart:typed_data';

import '../../../core/files/temp_files.dart';

/// The temp files of an export (`06_SECURITY.md` §7).
abstract interface class ExportTempStore {
  /// Writes [bytes] into a new temp file and returns its path. When writing
  /// fails nothing is left behind and the error is passed on.
  Future<String> write(Uint8List bytes);

  /// Deletes the temp file at [path], if it is still there.
  Future<void> delete(String path);
}

/// The temp files in the app's one temp folder.
class AppExportTempStore implements ExportTempStore {
  /// Creates the store on [_files]. [writeBytes] is replaced only by tests.
  const AppExportTempStore(this._files, {this._writeBytes = _write});

  final TempFiles _files;
  final Future<void> Function(File file, Uint8List bytes) _writeBytes;

  static Future<void> _write(File file, Uint8List bytes) =>
      file.writeAsBytes(bytes, flush: true);

  @override
  Future<String> write(Uint8List bytes) async {
    final file = _files.newFile('pdf');
    try {
      await _writeBytes(file, bytes);
    } catch (_) {
      // A half-written file is not kept (E-PDF-504, EC-EXP-12).
      await _files.delete(file);
      rethrow;
    }
    return file.path;
  }

  @override
  Future<void> delete(String path) => _files.delete(File(path));
}
