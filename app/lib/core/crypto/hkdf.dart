import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// HKDF-SHA256 of [ikm] with [salt] and [info], giving [length] bytes.
Future<Uint8List> hkdfSha256({
  required List<int> ikm,
  required List<int> salt,
  required List<int> info,
  int length = 32,
}) async {
  final key = await Hkdf(
    hmac: Hmac.sha256(),
    outputLength: length,
  ).deriveKey(secretKey: SecretKey(ikm), nonce: salt, info: info);
  return Uint8List.fromList(await key.extractBytes());
}

/// The database key DBK from the master key [mk] (`06_SECURITY.md` §2):
/// salt = 32 zero bytes, info = "hj-db-key-v1", 32 bytes.
Future<Uint8List> deriveDbKey(List<int> mk) =>
    hkdfSha256(ikm: mk, salt: Uint8List(32), info: 'hj-db-key-v1'.codeUnits);

/// The SQLite passphrase: the lowercase hex of the database key (64 chars).
String dbPassphraseHex(List<int> dbKey) =>
    dbKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
