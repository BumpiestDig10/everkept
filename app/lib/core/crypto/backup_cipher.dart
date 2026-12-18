import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// The length of the AES-GCM tag at the end of every chunk record.
const int backupTagLength = 16;

/// Argon2id parameters of a backup file (`06_SECURITY.md` §4.1–4.3).
final class BackupKdfParams {
  /// Creates parameters (memory in KiB).
  const BackupKdfParams({required this.m, required this.t, required this.p});

  /// The parameters a new backup uses: 65536 KiB, 3 passes, 1 lane.
  static const BackupKdfParams standard = BackupKdfParams(m: 65536, t: 3, p: 1);

  /// Memory in KiB.
  final int m;

  /// Iterations.
  final int t;

  /// Parallelism.
  final int p;

  /// Whether the values are inside the bounds of §4.3, which stop a crafted
  /// file from making the phone run out of memory or time.
  bool get inBounds =>
      m >= 19456 && m <= 262144 && t >= 1 && t <= 10 && p >= 1 && p <= 4;
}

/// The unencrypted header of a `.everkept` file (`06_SECURITY.md` §4.1). It
/// is bound into every chunk, so it is genuine once a chunk has decrypted.
final class BackupHeader {
  /// Creates a header.
  const BackupHeader({
    required this.params,
    required this.salt,
    required this.noncePrefix,
    required this.chunkSize,
    required this.createdAtUtcMs,
    required this.appVersion,
    required this.schemaVersion,
    required this.includesAttachments,
  });

  /// The smallest chunk size a file may use (§4.3).
  static const int minChunkSize = 65536;

  /// The largest chunk size a file may use (§4.3).
  static const int maxChunkSize = 8388608;

  /// Whether [size] is a chunk size §4.3 accepts.
  static bool chunkSizeInBounds(int size) =>
      size >= minChunkSize && size <= maxChunkSize;

  /// Reads the header JSON and checks the bounds of §4.3, so it is used
  /// before any key derivation. `null` when the header is not acceptable.
  /// The schema version is only checked later, by the reader.
  static BackupHeader? tryDecode(List<int> bytes) {
    try {
      final map = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      if (map['kdf'] != 'argon2id') return null;
      final header = BackupHeader(
        params: BackupKdfParams(
          m: map['m']! as int,
          t: map['t']! as int,
          p: map['p']! as int,
        ),
        salt: base64Decode(map['salt']! as String),
        noncePrefix: base64Decode(map['noncePrefix']! as String),
        chunkSize: map['chunkSize']! as int,
        createdAtUtcMs: map['createdAtUtcMs']! as int,
        appVersion: map['appVersion']! as String,
        schemaVersion: map['schemaVersion']! as int,
        includesAttachments: map['includesAttachments']! as bool,
      );
      final acceptable =
          header.params.inBounds &&
          header.salt.length == 16 &&
          header.noncePrefix.length == 8 &&
          chunkSizeInBounds(header.chunkSize);
      return acceptable ? header : null;
    } on Object {
      // Bad UTF-8, bad JSON, a missing field or a wrong type.
      return null;
    }
  }

  /// The Argon2id parameters.
  final BackupKdfParams params;

  /// 16 random bytes.
  final Uint8List salt;

  /// 8 random bytes: the start of every chunk's nonce.
  final Uint8List noncePrefix;

  /// The plaintext size of every chunk but the last.
  final int chunkSize;

  /// When the backup was made.
  final int createdAtUtcMs;

  /// The app version that made it.
  final String appVersion;

  /// The schema version of the data.
  final int schemaVersion;

  /// Whether attachment data is in the file.
  final bool includesAttachments;

  /// The header JSON as UTF-8.
  Uint8List encode() => utf8.encode(
    jsonEncode({
      'kdf': 'argon2id',
      'm': params.m,
      't': params.t,
      'p': params.p,
      'salt': base64Encode(salt),
      'noncePrefix': base64Encode(noncePrefix),
      'chunkSize': chunkSize,
      'createdAtUtcMs': createdAtUtcMs,
      'appVersion': appVersion,
      'schemaVersion': schemaVersion,
      'includesAttachments': includesAttachments,
    }),
  );
}

/// A function that turns a backup password into the 32-byte file key.
typedef BackupKeyDeriver = Future<Uint8List> Function({
  required String password,
  required Uint8List salt,
  required BackupKdfParams params,
});

/// Derives the 32-byte backup key from [password] with Argon2id, in a
/// background isolate (C-10).
Future<Uint8List> deriveBackupKey({
  required String password,
  required Uint8List salt,
  required BackupKdfParams params,
}) {
  final m = params.m;
  final t = params.t;
  final p = params.p;
  return Isolate.run(() async {
    final key = await Argon2id(
      memory: m,
      iterations: t,
      parallelism: p,
      hashLength: 32,
    ).deriveKeyFromPassword(password: password, nonce: salt);
    return Uint8List.fromList(await key.extractBytes());
  });
}

/// Encrypts and decrypts the numbered chunks of one backup file
/// (`06_SECURITY.md` §4.2). Each chunk is bound to the header, to its number
/// and to whether it is the last one.
final class BackupChunkCipher {
  BackupChunkCipher._(this._key, this._noncePrefix, this._headerHash);

  /// Creates the cipher for a file with this [key], 8-byte [noncePrefix] and
  /// exact [headerBytes].
  static Future<BackupChunkCipher> create({
    required Uint8List key,
    required Uint8List noncePrefix,
    required Uint8List headerBytes,
  }) async {
    final hash = await Sha256().hash(headerBytes);
    return BackupChunkCipher._(
      key,
      noncePrefix,
      Uint8List.fromList(hash.bytes),
    );
  }

  final Uint8List _key;
  final Uint8List _noncePrefix;
  final Uint8List _headerHash;

  /// Chunk [index] encrypted: the ciphertext followed by the tag. Runs in a
  /// background isolate (C-10).
  Future<Uint8List> seal(
    Uint8List plain, {
    required int index,
    required bool isFinal,
  }) => _sealInIsolate(_key, _nonce(index), _aad(index, isFinal), plain);

  /// The plaintext of [record], or `null` when it does not verify as chunk
  /// [index] with this [isFinal] flag. Runs in a background isolate (C-10).
  Future<Uint8List?> open(
    Uint8List record, {
    required int index,
    required bool isFinal,
  }) => _openInIsolate(_key, _nonce(index), _aad(index, isFinal), record);

  /// Overwrites the key with zeros (best effort, §11.5).
  void dispose() => _key.fillRange(0, _key.length, 0);

  Uint8List _nonce(int index) =>
      Uint8List.fromList([..._noncePrefix, ..._u32(index)]);

  Uint8List _aad(int index, bool isFinal) => Uint8List.fromList([
    ..._headerHash,
    ..._u32(index),
    if (isFinal) 1 else 0,
  ]);

  static Uint8List _u32(int value) =>
      Uint8List(4)..buffer.asByteData().setUint32(0, value);
}

Future<Uint8List> _sealInIsolate(
  Uint8List key,
  Uint8List nonce,
  Uint8List aad,
  Uint8List plain,
) {
  return Isolate.run(() async {
    final box = await AesGcm.with256bits().encrypt(
      plain,
      secretKey: SecretKey(key),
      nonce: nonce,
      aad: aad,
    );
    return Uint8List(box.cipherText.length + box.mac.bytes.length)
      ..setAll(0, box.cipherText)
      ..setAll(box.cipherText.length, box.mac.bytes);
  });
}

Future<Uint8List?> _openInIsolate(
  Uint8List key,
  Uint8List nonce,
  Uint8List aad,
  Uint8List record,
) {
  return Isolate.run(() async {
    final split = record.length - backupTagLength;
    try {
      final clear = await AesGcm.with256bits().decrypt(
        SecretBox(
          Uint8List.sublistView(record, 0, split),
          nonce: nonce,
          mac: Mac(record.sublist(split)),
        ),
        secretKey: SecretKey(key),
        aad: aad,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      return null;
    }
  });
}
