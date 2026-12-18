import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'pin_kdf.dart';

/// Thrown when a PIN does not open a [PinSealedKey] (or it was modified).
class WrongPin implements Exception {
  /// Creates the exception.
  const WrongPin();
}

/// Thrown when stored sealed-key JSON is malformed or uses unknown parameters.
class InvalidSealedKey implements Exception {
  /// Creates the exception.
  const InvalidSealedKey();
}

/// The master key sealed with a PIN-derived key (`06_SECURITY.md` §2.3).
///
/// Verification is decryption: an AES-GCM failure means the PIN is wrong. No
/// PIN hash is stored.
final class PinSealedKey {
  /// Creates a sealed key from its parts.
  const PinSealedKey({
    required this.params,
    required this.salt,
    required this.nonce,
    required this.ct,
  });

  /// Reads the JSON text stored in the vault. Throws [InvalidSealedKey].
  factory PinSealedKey.decode(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      if (map['v'] != 1 || map['kdf'] != 'argon2id') {
        throw const InvalidSealedKey();
      }
      final key = PinSealedKey(
        params: PinKdfParams(
          m: map['m'] as int,
          t: map['t'] as int,
          p: map['p'] as int,
        ),
        salt: base64Decode(map['salt'] as String),
        nonce: base64Decode(map['nonce'] as String),
        ct: base64Decode(map['ct'] as String),
      );
      if (key.salt.length != 16 ||
          key.nonce.length != 12 ||
          key.ct.length != 48 ||
          key.params.m < 8 ||
          key.params.m > 262144 ||
          key.params.t < 1 ||
          key.params.t > 10 ||
          key.params.p < 1 ||
          key.params.p > 4) {
        throw const InvalidSealedKey();
      }
      return key;
    } on InvalidSealedKey {
      rethrow;
    } on Object {
      throw const InvalidSealedKey();
    }
  }

  /// Seals [mk] (32 bytes) with [pin], using a new random salt and nonce.
  static Future<PinSealedKey> seal({
    required Uint8List mk,
    required String pin,
    PinKdfParams params = PinKdfParams.standard,
    Random? random,
  }) async {
    final rng = random ?? Random.secure();
    final salt = _randomBytes(rng, 16);
    final nonce = _randomBytes(rng, 12);
    final kek = await derivePinKek(pin: pin, salt: salt, params: params);
    final box = await AesGcm.with256bits().encrypt(
      mk,
      secretKey: SecretKey(kek),
      nonce: nonce,
      aad: _aad,
    );
    return PinSealedKey(
      params: params,
      salt: salt,
      nonce: nonce,
      ct: Uint8List.fromList([...box.cipherText, ...box.mac.bytes]),
    );
  }

  static final List<int> _aad = utf8.encode('hj-mk-pin-v1');

  /// The Argon2id parameters used.
  final PinKdfParams params;

  /// 16 random bytes.
  final Uint8List salt;

  /// 12 random bytes.
  final Uint8List nonce;

  /// 32 bytes of ciphertext followed by the 16-byte tag.
  final Uint8List ct;

  /// Opens the sealed master key with [pin]. Throws [WrongPin] on failure.
  Future<Uint8List> unseal(String pin) async {
    final kek = await derivePinKek(pin: pin, salt: salt, params: params);
    final box = SecretBox(
      ct.sublist(0, ct.length - 16),
      nonce: nonce,
      mac: Mac(ct.sublist(ct.length - 16)),
    );
    try {
      final clear = await AesGcm.with256bits().decrypt(
        box,
        secretKey: SecretKey(kek),
        aad: _aad,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const WrongPin();
    }
  }

  /// The JSON text stored in the vault.
  String encode() => jsonEncode({
    'v': 1,
    'kdf': 'argon2id',
    'm': params.m,
    't': params.t,
    'p': params.p,
    'salt': base64Encode(salt),
    'nonce': base64Encode(nonce),
    'ct': base64Encode(ct),
  });

  static Uint8List _randomBytes(Random rng, int n) =>
      Uint8List.fromList(List<int>.generate(n, (_) => rng.nextInt(256)));
}
