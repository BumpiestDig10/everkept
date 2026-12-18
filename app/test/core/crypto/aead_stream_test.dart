import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/aead_stream.dart';
import 'package:health_journal/core/crypto/backup_cipher.dart';

/// The smallest chunk size a file may use.
const int chunk = 65536;
const String password = 'test password';
const BackupKdfParams cheap = BackupKdfParams(m: 19456, t: 1, p: 1);

/// A fast stand-in for Argon2id that still depends on password and salt.
Future<Uint8List> fastKey({
  required String password,
  required Uint8List salt,
  required BackupKdfParams params,
}) async {
  final hash = await Sha256().hash([...utf8.encode(password), ...salt]);
  return Uint8List.fromList(hash.bytes);
}

Uint8List pattern(int size) =>
    Uint8List.fromList(List<int>.generate(size, (i) => (i * 31 + i ~/ 251)));

Future<Uint8List> seal(
  Uint8List plain, {
  int schemaVersion = backupSchemaVersion,
  BackupKeyDeriver deriveKey = fastKey,
  int pieceSize = 10007,
}) async {
  final out = BytesBuilder();
  final writer = await AeadStreamWriter.create(
    password: password,
    createdAtUtcMs: 1763190000000,
    appVersion: '1.0.0+1',
    includesAttachments: false,
    schemaVersion: schemaVersion,
    params: cheap,
    chunkSize: chunk,
    deriveKey: deriveKey,
    write: (bytes) async => out.add(bytes),
  );
  for (var i = 0; i < plain.length; i += pieceSize) {
    await writer.add(plain.sublist(i, min(i + pieceSize, plain.length)));
  }
  await writer.close();
  return out.takeBytes();
}

Stream<List<int>> pieces(Uint8List bytes, int size) async* {
  for (var i = 0; i < bytes.length; i += size) {
    yield bytes.sublist(i, min(i + size, bytes.length));
  }
}

/// Reads the whole file and returns its chunks.
Future<List<Uint8List>> open(
  Uint8List file, {
  String withPassword = password,
  BackupKeyDeriver deriveKey = fastKey,
  int pieceSize = 8191,
}) async {
  final reader = await AeadStreamReader.open(
    input: pieces(file, pieceSize),
    password: withPassword,
    deriveKey: deriveKey,
  );
  try {
    final chunks = <Uint8List>[];
    for (var c = await reader.nextChunk(); c != null;) {
      chunks.add(c);
      c = await reader.nextChunk();
    }
    expect(await reader.nextChunk(), isNull);
    return chunks;
  } finally {
    await reader.close();
  }
}

Matcher failsWith(String code) =>
    throwsA(isA<AeadStreamFailure>().having((f) => f.code, 'code', code));

int uint32(Uint8List bytes, int offset) =>
    ByteData.sublistView(bytes, offset, offset + 4).getUint32(0);

int headerEnd(Uint8List file) => 14 + uint32(file, 10);

/// Where each chunk record (length field included) starts and ends.
List<(int, int)> records(Uint8List file) {
  final out = <(int, int)>[];
  var at = headerEnd(file);
  while (at < file.length) {
    final end = at + 4 + uint32(file, at);
    out.add((at, end));
    at = end;
  }
  return out;
}

Uint8List flipped(Uint8List file, int offset) =>
    Uint8List.fromList(file)..[offset] ^= 1;

/// The file with [from] replaced by the equally long [to] in its header.
Uint8List withHeader(Uint8List file, String from, String to) {
  expect(to.length, from.length);
  final header = latin1.decode(file.sublist(14, headerEnd(file)));
  expect(header, contains(from));
  return Uint8List.fromList(file)
    ..setAll(14, latin1.encode(header.replaceFirst(from, to)));
}

void main() {
  test(
    'UT-CRY-04 round-trip at every chunk boundary; an empty stream is refused',
    () async {
      for (final size in [1, chunk - 1, chunk, chunk + 1, 3 * chunk]) {
        final plain = pattern(size);
        final file = await seal(plain);
        final chunks = await open(file);
        expect(chunks.expand((c) => c).toList(), plain, reason: '$size');
        // Every chunk but the last is full, and the last is never empty.
        expect(chunks.length, (size + chunk - 1) ~/ chunk, reason: '$size');
        expect(records(file).length, chunks.length, reason: '$size');
        for (final c in chunks.take(chunks.length - 1)) {
          expect(c.length, chunk);
        }
        expect(chunks.last, isNotEmpty);
      }
      await expectLater(seal(Uint8List(0)), throwsStateError);

      // The layout of §4.1, with a new salt and nonce prefix every time.
      final a = await seal(pattern(10));
      final b = await seal(pattern(10));
      expect(latin1.decode(a.sublist(0, 8)), 'EVERKEPT');
      expect(a.sublist(8, 10), [0, 1]);
      BackupHeader header(Uint8List f) =>
          BackupHeader.tryDecode(f.sublist(14, headerEnd(f)))!;
      expect(header(a).salt, isNot(header(b).salt));
      expect(header(a).noncePrefix, isNot(header(b).noncePrefix));
      expect(header(a).schemaVersion, 3);

      // Once with the real Argon2id, read one byte at a time.
      final real = await seal(pattern(100), deriveKey: deriveBackupKey);
      final back = await open(real, deriveKey: deriveBackupKey, pieceSize: 1);
      expect(back.single, pattern(100));
      await expectLater(
        open(real, deriveKey: deriveBackupKey, withPassword: 'wrong one'),
        failsWith('E-BAK-601'),
      );
    },
  );

  test('UT-CRY-05 one flipped bit in any chunk gives E-BAK-601', () async {
    final file = await seal(pattern(3 * chunk));
    for (final (start, end) in records(file)) {
      for (final offset in [start + 4, (start + end) ~/ 2, end - 1]) {
        await expectLater(
          open(flipped(file, offset)),
          failsWith('E-BAK-601'),
          reason: 'offset $offset',
        );
      }
    }
    await expectLater(
      open(file, withPassword: 'wrong password'),
      failsWith('E-BAK-601'),
    );
    // Not a backup at all (EC-BAK-02).
    for (final other in [Uint8List(0), pattern(5), pattern(500)]) {
      await expectLater(open(other), failsWith('E-BAK-601'));
    }
  });

  test('UT-CRY-06 a dropped final chunk gives E-BAK-603', () async {
    final file = await seal(pattern(2 * chunk + 5));
    final last = records(file).last.$1;
    await expectLater(open(file.sublist(0, last)), failsWith('E-BAK-603'));
    // Cut anywhere: inside a record, a length field, or after the header.
    for (final cut in [file.length - 1, last + 2, headerEnd(file), 20]) {
      await expectLater(
        open(file.sublist(0, cut)),
        failsWith('E-BAK-603'),
        reason: 'cut at $cut',
      );
    }
  });

  test('UT-CRY-07 swapped chunks give E-BAK-601', () async {
    final file = await seal(pattern(2 * chunk + 5));
    final [first, second, third] = records(file);
    final swapped = Uint8List.fromList([
      ...file.sublist(0, first.$1),
      ...file.sublist(second.$1, second.$2),
      ...file.sublist(first.$1, first.$2),
      ...file.sublist(third.$1),
    ]);
    expect(swapped.length, file.length);
    await expectLater(open(swapped), failsWith('E-BAK-601'));
  });

  test('UT-CRY-08 a changed header byte gives E-BAK-601', () async {
    final file = await seal(pattern(chunk + 1));
    // Still valid JSON, so only the authentication can notice.
    for (final changed in [
      withHeader(file, '1763190000000', '1763190000001'),
      withHeader(file, '"appVersion":"1.0.0+1"', '"appVersion":"1.0.0+2"'),
      withHeader(file, '"schemaVersion":3', '"schemaVersion":4'),
    ]) {
      await expectLater(open(changed), failsWith('E-BAK-601'));
    }
    final flag = latin1.decode(file).indexOf('false}');
    await expectLater(open(flipped(file, flag)), failsWith('E-BAK-601'));
    // A genuine newer version is told apart, once its first chunk decrypts.
    final newer = await seal(pattern(10), schemaVersion: 4);
    await expectLater(open(newer), failsWith('E-BAK-602'));
    await expectLater(
      open(newer, withPassword: 'wrong password'),
      failsWith('E-BAK-601'),
    );
  });

  test('UT-CRY-09 out-of-bounds values are refused before the KDF', () async {
    final file = await seal(pattern(10));
    var derived = 0;
    Future<Uint8List> counting({
      required String password,
      required Uint8List salt,
      required BackupKdfParams params,
    }) {
      derived++;
      return fastKey(password: password, salt: salt, params: params);
    }

    // The header is rebuilt, because its length changes.
    Uint8List withValue(String name, Object value) {
      final map = jsonDecode(
        utf8.decode(file.sublist(14, headerEnd(file))),
      ) as Map<String, Object?>;
      map[name] = value;
      final header = utf8.encode(jsonEncode(map));
      final prefix = Uint8List.fromList(file.sublist(0, 14));
      ByteData.sublistView(prefix).setUint32(10, header.length);
      return Uint8List.fromList([
        ...prefix,
        ...header,
        ...file.sublist(headerEnd(file)),
      ]);
    }

    final bad = <(String, Object)>[
      ('m', 2097152), // 2 GiB
      ('m', 19455),
      ('m', 262145),
      ('t', 0),
      ('t', 11),
      ('p', 0),
      ('p', 5),
      ('chunkSize', 65535),
      ('chunkSize', 8388609),
      ('kdf', 'pbkdf2'),
      ('salt', base64Encode(Uint8List(15))),
      ('noncePrefix', base64Encode(Uint8List(7))),
      ('pad', 'x' * 4096), // H > 4096
    ];
    for (final (name, value) in bad) {
      await expectLater(
        open(withValue(name, value), deriveKey: counting),
        failsWith('E-BAK-601'),
        reason: '$name = $value',
      );
    }
    final version = Uint8List.fromList(file)..[9] = 2;
    await expectLater(
      open(version, deriveKey: counting),
      failsWith('E-BAK-601'),
    );
    expect(derived, 0);
  });

  test('UT-CRY-10 bytes after the final chunk give E-BAK-601', () async {
    for (final size in [10, chunk, chunk + 1]) {
      final file = await seal(pattern(size));
      final last = records(file).last;
      for (final extra in [
        [0],
        List<int>.filled(100, 7),
        file.sublist(last.$1, last.$2), // the final chunk again
      ]) {
        await expectLater(
          open(Uint8List.fromList([...file, ...extra])),
          failsWith('E-BAK-601'),
          reason: '$size + ${extra.length}',
        );
      }
    }
  });
}
