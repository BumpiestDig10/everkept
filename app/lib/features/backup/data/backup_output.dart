import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/security/external_activity_guard.dart';

/// Hands the finished backup to Android: the "save as" dialog or the share
/// sheet. Both return normally when the user cancels, and throw when it
/// fails.
abstract interface class BackupOutput {
  /// Opens the "save as" dialog for the file at [path], named [fileName].
  /// True when the file was saved, false when the user cancelled.
  Future<bool> save(String path, String fileName);

  /// Opens the share sheet for the file at [path], named [fileName].
  Future<void> share(String path, String fileName);
}

/// The plugins' dialog and sheet. The time in them does not count towards
/// the auto-lock (C-16, D-10).
class PluginBackupOutput implements BackupOutput {
  /// Creates the output with the shared [_guard].
  const PluginBackupOutput(this._guard);

  static const String _mimeType = 'application/octet-stream';

  final ExternalActivityGuard _guard;

  @override
  Future<bool> save(String path, String fileName) => _guard.run(() async {
    // The saved file's path, or null when cancelled.
    final saved = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        sourceFilePath: path,
        fileName: fileName,
        mimeTypesFilter: const [_mimeType],
      ),
    );
    return saved != null;
  });

  @override
  Future<void> share(String path, String fileName) => _guard.run(() async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: _mimeType)],
        fileNameOverrides: [fileName],
      ),
    );
  });
}
