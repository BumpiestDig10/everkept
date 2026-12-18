import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/logging/log.dart';
import '../data/attachment_picker.dart';
import '../domain/attachment_error.dart';

/// The real [AttachmentPicker]: the system camera and photo picker through
/// `image_picker`, and the system file picker through `file_picker`. All of
/// them are system screens, so the app needs no permission (`07` §1).
///
/// The calls themselves are covered by the manual tests (MT-ATT-01..12); the
/// file handling in [XFilePickedSource] and [PlatformFilePickedSource] has host
/// tests.
class PluginAttachmentPicker implements AttachmentPicker {
  /// Creates the picker. [images] is for tests.
  PluginAttachmentPicker({ImagePicker? images})
    : _images = images ?? ImagePicker();

  final ImagePicker _images;

  @override
  Future<PickedSource?> takePhoto() async {
    try {
      final file = await _images.pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );
      return file == null ? null : XFilePickedSource(file, await _cacheRoot());
    } on PlatformException catch (error) {
      Log.e('attachments', 'camera', error);
      // No camera app, or the camera screen could not be opened (EC-ATT-01).
      throw const AttachmentError(AttachmentErrorKind.cameraUnavailable);
    }
  }

  @override
  Future<PickedSource?> pickImage() async {
    try {
      final file = await _images.pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      return file == null ? null : XFilePickedSource(file, await _cacheRoot());
    } on PlatformException catch (error) {
      Log.e('attachments', 'E-ATT-403', error);
      throw const AttachmentError(AttachmentErrorKind.readFailed);
    }
  }

  @override
  Future<PickedSource?> pickFile() async {
    try {
      final file = await FilePicker.pickFile();
      if (file == null) {
        await FilePicker.clearTemporaryFiles();
        return null;
      }
      return PlatformFilePickedSource(file, await _cacheRoot());
    } on PlatformException catch (error) {
      Log.e('attachments', 'E-ATT-403', error);
      throw const AttachmentError(AttachmentErrorKind.readFailed);
    }
  }

  @override
  Future<PickedSource?> retrieveLost() async {
    try {
      // Android only: after the system killed the app while the camera was
      // open, the photo is handed over here once (EC-ATT-07). Other platforms
      // answer with an empty response.
      final response = await _images.retrieveLostData();
      if (response.isEmpty) return null;
      if (response.exception != null) {
        Log.e('attachments', 'E-ATT-403', response.exception);
        return null;
      }
      final file = response.file ?? response.files?.firstOrNull;
      return file == null ? null : XFilePickedSource(file, await _cacheRoot());
    } on PlatformException catch (error) {
      Log.e('attachments', 'E-ATT-403', error);
      return null;
    }
  }

  /// The app's cache folder: the plugins copy picked files there.
  Future<Directory> _cacheRoot() => getTemporaryDirectory();
}

/// Deletes [path] only when it lies inside [cacheRoot], the app's cache
/// folder, so the user's own photo or file is never touched, even if a plugin
/// returned the original. A missing file is not an error.
Future<void> deleteCacheCopy(String? path, Directory cacheRoot) async {
  if (path == null || !p.isWithin(cacheRoot.path, path)) return;
  final file = File(path);
  if (await file.exists()) await file.delete();
}

/// A file from `image_picker` (camera or photo picker).
final class XFilePickedSource implements PickedSource {
  /// Wraps [_file], whose cache copy lives under [_cacheRoot].
  XFilePickedSource(this._file, this._cacheRoot);

  final XFile _file;
  final Directory _cacheRoot;

  @override
  String get name => _file.name;

  @override
  Future<int> length() => _file.length();

  @override
  Future<Uint8List> readAsBytes() => _file.readAsBytes();

  @override
  Future<void> discard() => deleteCacheCopy(_file.path, _cacheRoot);
}

/// A file from `file_picker`.
final class PlatformFilePickedSource implements PickedSource {
  /// Wraps [_file], whose cache copy lives under [_cacheRoot].
  PlatformFilePickedSource(this._file, this._cacheRoot);

  final PlatformFile _file;
  final Directory _cacheRoot;

  @override
  String get name => _file.name;

  @override
  Future<int> length() async {
    final size = await _file.length();
    if (size == null) {
      throw const AttachmentError(AttachmentErrorKind.readFailed);
    }
    return size;
  }

  @override
  Future<Uint8List> readAsBytes() => _file.readAsBytes();

  @override
  Future<void> discard() async {
    await deleteCacheCopy(_file.path, _cacheRoot);
    // file_picker's own cache folder (`06_SECURITY.md` §7).
    await FilePicker.clearTemporaryFiles();
  }
}
