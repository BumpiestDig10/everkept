import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Argon2id parameters for turning a PIN into a key.
final class PinKdfParams {
  /// Creates parameters (memory in KiB).
  const PinKdfParams({required this.m, required this.t, required this.p});

  /// The parameters of `06_SECURITY.md` §2.3: 19456 KiB, 2 passes, 1 lane.
  static const PinKdfParams standard = PinKdfParams(m: 19456, t: 2, p: 1);

  /// Memory in KiB.
  final int m;

  /// Iterations.
  final int t;

  /// Parallelism.
  final int p;
}

/// Derives the 32-byte key-encryption key (KEK) from a PIN with Argon2id.
///
/// Runs in a background isolate so the UI stays smooth (C-10).
Future<Uint8List> derivePinKek({
  required String pin,
  required Uint8List salt,
  PinKdfParams params = PinKdfParams.standard,
}) {
  return Isolate.run(() async {
    final key = await Argon2id(
      memory: params.m,
      iterations: params.t,
      parallelism: params.p,
      hashLength: 32,
    ).deriveKeyFromPassword(password: pin, nonce: salt);
    return Uint8List.fromList(await key.extractBytes());
  });
}
