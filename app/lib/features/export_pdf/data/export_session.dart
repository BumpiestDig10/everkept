import 'dart:typed_data';

import '../../../core/logging/log.dart';
import 'export_temp_store.dart';

/// How a [ExportSession.deliver] ended.
enum DeliverResult {
  /// The dialog or sheet returned (saved, shared or cancelled).
  done,

  /// The save or share itself failed.
  failed,
}

/// One finished PDF while the export screen is open (owner, Q-61): its bytes
/// stay in memory, and every temp file is deleted when its dialog or sheet
/// returns, or when the screen is left.
class ExportSession {
  /// Creates the session for [bytes], whose first temp file [firstPath] was
  /// written at the end of "Building PDF".
  ExportSession({
    required this.bytes,
    required this.fileName,
    required this._store,
    String? firstPath,
  }) {
    if (firstPath != null) _paths.add(firstPath);
    _unused = firstPath;
  }

  /// The PDF.
  final Uint8List bytes;

  /// The name offered for it (PD-15).
  final String fileName;

  final ExportTempStore _store;
  final Set<String> _paths = {};
  String? _unused;
  bool _closed = false;

  /// Gives a temp file of the PDF to [handOver] (the save dialog or the share
  /// sheet) and deletes it when that returns, also after an error. A failure
  /// to write a new temp file is thrown (E-PDF-504 or E-PDF-505).
  Future<DeliverResult> deliver(
    Future<void> Function(String path, String fileName) handOver,
  ) async {
    var path = _unused;
    _unused = null;
    if (path == null) {
      path = await _store.write(bytes);
      _paths.add(path);
    }
    // The screen was left while the file was being written.
    if (_closed) {
      await _delete(path);
      return DeliverResult.done;
    }
    try {
      await handOver(path, fileName);
      return DeliverResult.done;
    } on Object catch (error) {
      Log.e('pdf', 'save or share failed', error);
      return DeliverResult.failed;
    } finally {
      await _delete(path);
    }
  }

  /// Deletes every temp file that is left: the screen is being left.
  Future<void> close() async {
    _closed = true;
    _unused = null;
    for (final path in [..._paths]) {
      await _delete(path);
    }
  }

  Future<void> _delete(String path) async {
    try {
      await _store.delete(path);
      _paths.remove(path);
    } on Object catch (error) {
      // The folder is also swept at every app start and lock.
      Log.e('pdf', 'temp file not deleted', error);
    }
  }
}
