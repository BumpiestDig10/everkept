/// Why an attachment could not be added (`04_ARCHITECTURE.md` §8, E-ATT-4xx).
enum AttachmentErrorKind {
  /// The file is bigger than 50 MB (E-ATT-401, PD-10).
  tooLarge,

  /// The image is too large to be processed on this phone (E-ATT-401,
  /// EC-ATT-06).
  imageTooLarge,

  /// The file is not a JPEG, PNG, WebP or PDF (E-ATT-402, PD-10).
  unsupportedType,

  /// The file could not be read or decoded (E-ATT-403, EC-ATT-02).
  readFailed,

  /// The phone has no camera app, or its intent failed (EC-ATT-01).
  cameraUnavailable,
}

/// A failed attempt to add an attachment. It never holds file names or other
/// user content, so it can be logged by code.
///
/// It is kept in the attachments feature: `core/errors` is frozen, and its
/// `AppErrorKind` has no attachment kinds.
final class AttachmentError implements Exception {
  /// Creates an error of [kind].
  const AttachmentError(this.kind);

  /// The reason, used to choose the message shown to the user.
  final AttachmentErrorKind kind;

  /// The code of `04_ARCHITECTURE.md` §8, or `null` for the camera case, which
  /// has a message but no code in the docs.
  String? get code => switch (kind) {
    AttachmentErrorKind.tooLarge => 'E-ATT-401',
    AttachmentErrorKind.imageTooLarge => 'E-ATT-401',
    AttachmentErrorKind.unsupportedType => 'E-ATT-402',
    AttachmentErrorKind.readFailed => 'E-ATT-403',
    AttachmentErrorKind.cameraUnavailable => null,
  };

  @override
  String toString() => 'AttachmentError(${code ?? kind.name})';
}
