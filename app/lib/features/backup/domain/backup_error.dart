import '../../../core/crypto/aead_stream.dart';

/// Why a backup or restore failed (`04_ARCHITECTURE.md` §8, E-BAK-6xx).
enum BackupErrorKind {
  /// A wrong password or a damaged file.
  damaged('E-BAK-601'),

  /// Made by a newer version of the app.
  newerVersion('E-BAK-602'),

  /// The file is incomplete.
  incomplete('E-BAK-603'),

  /// Not enough storage space.
  noSpace('E-BAK-604');

  const BackupErrorKind(this.code);

  /// The error code.
  final String code;
}

/// A backup or restore error. It holds no content of the file or the journal.
final class BackupError implements Exception {
  /// Creates an error of [kind].
  const BackupError(this.kind);

  /// E-BAK-601.
  const BackupError.damaged() : kind = BackupErrorKind.damaged;

  /// E-BAK-602.
  const BackupError.newerVersion() : kind = BackupErrorKind.newerVersion;

  /// The error for what the file reader refused (owner, Q-67).
  factory BackupError.fromStream(AeadStreamFailure failure) =>
      BackupError(switch (failure.kind) {
        AeadStreamFailureKind.damaged => BackupErrorKind.damaged,
        AeadStreamFailureKind.newerVersion => BackupErrorKind.newerVersion,
        AeadStreamFailureKind.incomplete => BackupErrorKind.incomplete,
      });

  /// What went wrong.
  final BackupErrorKind kind;

  /// The code, for example `E-BAK-601`.
  String get code => kind.code;

  @override
  String toString() => 'BackupError($code)';
}
