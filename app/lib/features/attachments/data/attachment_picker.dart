import 'dart:typed_data';

/// One file that the camera, the photo picker or the file picker returned.
/// The picker keeps its own cache copy of it; [discard] removes that copy
/// (`06_SECURITY.md` §7).
abstract interface class PickedSource {
  /// The file name the picker reported.
  String get name;

  /// The size in bytes, read without loading the file.
  Future<int> length();

  /// The whole file.
  Future<Uint8List> readAsBytes();

  /// Deletes the picker's cache copy. It must be safe to call more than once.
  Future<void> discard();
}

/// The system camera, photo picker and file picker (all just in time, with no
/// permission, `07_PERMISSIONS.md`). Every method returns `null` when the user
/// closes the picker. [AttachmentService] wraps each call in
/// `ExternalActivityGuard.run` (C-16).
abstract interface class AttachmentPicker {
  /// Opens the system camera app and returns the photo it took.
  Future<PickedSource?> takePhoto();

  /// Opens the system photo picker.
  Future<PickedSource?> pickImage();

  /// Opens the system file picker (Storage Access Framework) for one file.
  Future<PickedSource?> pickFile();

  /// The photo that the camera took while the system killed the app
  /// (EC-ATT-07), or `null` when there is none. It is handed over only once.
  /// No screen opens, so it is not wrapped in the external-activity guard.
  Future<PickedSource?> retrieveLost();
}
