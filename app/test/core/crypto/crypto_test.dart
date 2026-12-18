import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/hkdf.dart';
import 'package:health_journal/core/crypto/pin_sealed_key.dart';

void main() {
  final mk = Uint8List.fromList(List<int>.generate(32, (i) => i));

  test(
    'UT-CRY-01 HKDF output for a fixed MK matches a stable vector',
    () async {
      final dbk = await deriveDbKey(mk);
      expect(dbk.length, 32);
      expect(
        dbPassphraseHex(dbk),
        '5e8f0ae6ad4a95f1ac08b1cf9040314363785c0b91891ff63ed5f3a622c5ce11',
      );
      expect(dbPassphraseHex(dbk).length, 64);
      expect(await deriveDbKey(mk), dbk);
      final other = Uint8List.fromList(List<int>.filled(32, 7));
      expect(await deriveDbKey(other), isNot(dbk));
    },
  );

  test('UT-CRY-02 seal then unseal returns the MK; salt and nonce are new each time', () async {
    final a = await PinSealedKey.seal(mk: mk, pin: '1234');
    final b = await PinSealedKey.seal(mk: mk, pin: '1234');
    expect(await a.unseal('1234'), mk);
    expect(a.salt, isNot(b.salt));
    expect(a.nonce, isNot(b.nonce));
    expect(a.ct.length, 48);
    final decoded = PinSealedKey.decode(a.encode());
    expect(await decoded.unseal('1234'), mk);
    expect(decoded.params.m, 19456);
  });

  test('UT-CRY-03 a wrong PIN or a modified ct throws WrongPin', () async {
    final sealed = await PinSealedKey.seal(mk: mk, pin: '1234');
    await expectLater(sealed.unseal('1235'), throwsA(isA<WrongPin>()));
    final ct = Uint8List.fromList(sealed.ct)..[0] ^= 1;
    final tampered = PinSealedKey(
      params: sealed.params,
      salt: sealed.salt,
      nonce: sealed.nonce,
      ct: ct,
    );
    await expectLater(tampered.unseal('1234'), throwsA(isA<WrongPin>()));
  });

  test('decode rejects malformed or out-of-bounds JSON', () {
    expect(() => PinSealedKey.decode('nope'), throwsA(isA<InvalidSealedKey>()));
    expect(
      () => PinSealedKey.decode('{"v":2}'),
      throwsA(isA<InvalidSealedKey>()),
    );
  });
}
