/// What went wrong, so the UI can pick a friendly message (`04` §8).
enum AppErrorKind {
  /// The SQLite build has no encryption (E-DB-101): the app must not run.
  cipherMissing,

  /// A schema migration failed (E-DB-102): the database keeps its old version
  /// and data. Never reported as [keyUnreadable], which offers to erase data.
  migrationFailed,

  /// The key vault could not be read (E-KEY-201).
  keyUnreadable,

  /// The key vault could not be written or a written key did not verify
  /// (E-KEY-202).
  keyWriteFailed,

  /// Something unexpected (E-GEN-901); the user sees a generic message.
  unexpected,
}

/// An error with a code from `04_ARCHITECTURE.md` §8. Its message never holds
/// user content.
final class AppError implements Exception {
  /// Creates an error with [code] and [kind].
  const AppError(this.code, this.kind);

  /// E-DB-101: the SQLite build has no cipher, so no database is created.
  const AppError.cipherMissing()
    : code = 'E-DB-101',
      kind = AppErrorKind.cipherMissing;

  /// E-DB-102: a schema migration failed and was rolled back (`05` §9).
  const AppError.migrationFailed()
    : code = 'E-DB-102',
      kind = AppErrorKind.migrationFailed;

  /// E-KEY-201: a vault read failed, for example a Keystore key was lost.
  const AppError.keyUnreadable()
    : code = 'E-KEY-201',
      kind = AppErrorKind.keyUnreadable;

  /// E-KEY-202: a vault write or its read-back check failed.
  const AppError.keyWriteFailed()
    : code = 'E-KEY-202',
      kind = AppErrorKind.keyWriteFailed;

  /// E-GEN-901: an unexpected failure that no other code describes.
  const AppError.unexpected()
    : code = 'E-GEN-901',
      kind = AppErrorKind.unexpected;

  /// The code, for example `E-KEY-201`.
  final String code;

  /// The kind, used to choose the message.
  final AppErrorKind kind;

  @override
  String toString() => 'AppError($code)';
}
