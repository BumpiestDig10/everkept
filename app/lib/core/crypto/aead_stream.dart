import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'backup_cipher.dart';

/// The schema version a backup's data has: the database's (`05` §7, §9).
const int backupSchemaVersion = 3;

/// The oldest backup version that is still read: version 2 backups have no
/// `reminders.bucket` and no `reminder_medicines` (`05` §9, owner Q-86).
const int oldestBackupSchemaVersion = 2;

/// The plaintext size of every chunk but the last in a new backup (1 MiB).
const int backupChunkSize = 1048576;

const List<int> _magic = [0x45, 0x56, 0x45, 0x52, 0x4B, 0x45, 0x50, 0x54];
const int _formatVersion = 1;
const int _maxHeaderLength = 4096;

/// Why a backup file was refused (`06_SECURITY.md` §4.3).
enum AeadStreamFailureKind {
  /// Not a backup, a wrong password or a changed file.
  damaged('E-BAK-601'),

  /// Made by a newer version of the app.
  newerVersion('E-BAK-602'),

  /// The file ends before its final chunk.
  incomplete('E-BAK-603');

  const AeadStreamFailureKind(this.code);

  /// The error code of `04_ARCHITECTURE.md` §8.
  final String code;
}

/// Thrown when [AeadStreamReader] refuses a file. It holds no file content.
final class AeadStreamFailure implements Exception {
  /// Creates a failure of [kind].
  const AeadStreamFailure(this.kind);

  /// E-BAK-601.
  const AeadStreamFailure.damaged() : kind = AeadStreamFailureKind.damaged;

  /// E-BAK-602.
  const AeadStreamFailure.newerVersion()
    : kind = AeadStreamFailureKind.newerVersion;

  /// E-BAK-603.
  const AeadStreamFailure.incomplete()
    : kind = AeadStreamFailureKind.incomplete;

  /// Why the file was refused.
  final AeadStreamFailureKind kind;

  /// The error code, for example `E-BAK-601`.
  String get code => kind.code;

  @override
  String toString() => 'AeadStreamFailure($code)';
}

/// Receives the encrypted bytes of a backup in order. It must have used or
/// copied the bytes when its future completes.
typedef BackupByteWriter = Future<void> Function(Uint8List bytes);

/// Turns a plaintext stream into a `.everkept` file (§4.1–4.2): [add] the
/// plaintext in pieces of any size, then [close]. Nothing is written before
/// the first chunk is ready. Calls must be awaited one at a time.
final class AeadStreamWriter {
  AeadStreamWriter._(this._cipher, this._headerBytes, this.header, this._write);

  /// Starts a backup locked with [password], with a new random salt and
  /// nonce prefix.
  static Future<AeadStreamWriter> create({
    required String password,
    required int createdAtUtcMs,
    required String appVersion,
    required bool includesAttachments,
    required BackupByteWriter write,
    int schemaVersion = backupSchemaVersion,
    BackupKdfParams params = BackupKdfParams.standard,
    int chunkSize = backupChunkSize,
    BackupKeyDeriver deriveKey = deriveBackupKey,
  }) async {
    if (!params.inBounds || !BackupHeader.chunkSizeInBounds(chunkSize)) {
      throw ArgumentError('Backup parameters out of bounds');
    }
    final random = Random.secure();
    Uint8List randomBytes(int n) =>
        Uint8List.fromList(List<int>.generate(n, (_) => random.nextInt(256)));
    final header = BackupHeader(
      params: params,
      salt: randomBytes(16),
      noncePrefix: randomBytes(8),
      chunkSize: chunkSize,
      createdAtUtcMs: createdAtUtcMs,
      appVersion: appVersion,
      schemaVersion: schemaVersion,
      includesAttachments: includesAttachments,
    );
    final headerBytes = header.encode();
    if (headerBytes.length > _maxHeaderLength) {
      throw ArgumentError('Backup header too long');
    }
    final key = await deriveKey(
      password: password,
      salt: header.salt,
      params: params,
    );
    final cipher = await BackupChunkCipher.create(
      key: key,
      noncePrefix: header.noncePrefix,
      headerBytes: headerBytes,
    );
    return AeadStreamWriter._(cipher, headerBytes, header, write);
  }

  final BackupChunkCipher _cipher;
  final Uint8List _headerBytes;
  final BackupByteWriter _write;

  /// The header of this file.
  final BackupHeader header;

  late final Uint8List _buffer = Uint8List(header.chunkSize);
  int _filled = 0;
  int _index = 0;
  bool _closed = false;

  /// Adds plaintext. A full chunk is written only once more bytes follow it,
  /// because the last chunk is marked as final.
  Future<void> add(List<int> bytes) async {
    if (_closed) throw StateError('The backup is already closed');
    var offset = 0;
    while (offset < bytes.length) {
      if (_filled == _buffer.length) await _emit(isFinal: false);
      final take = min(_buffer.length - _filled, bytes.length - offset);
      _buffer.setRange(_filled, _filled + take, bytes, offset);
      _filled += take;
      offset += take;
    }
  }

  /// Writes the final chunk. Throws [StateError] when nothing was added: an
  /// empty stream is not a backup.
  Future<void> close() async {
    if (_closed) throw StateError('The backup is already closed');
    if (_filled == 0) throw StateError('A backup cannot be empty');
    await _emit(isFinal: true);
    dispose();
  }

  /// Drops the key and the buffered plaintext. Call it when giving up.
  void dispose() {
    _closed = true;
    _buffer.fillRange(0, _buffer.length, 0);
    _cipher.dispose();
  }

  Future<void> _emit({required bool isFinal}) async {
    final record = await _cipher.seal(
      Uint8List.fromList(Uint8List.sublistView(_buffer, 0, _filled)),
      index: _index,
      isFinal: isFinal,
    );
    if (_index == 0) await _write(_prefix());
    final length = Uint8List(4)
      ..buffer.asByteData().setUint32(0, record.length);
    await _write(length);
    await _write(record);
    _index++;
    _filled = 0;
  }

  Uint8List _prefix() {
    final numbers = ByteData(6)
      ..setUint16(0, _formatVersion)
      ..setUint32(2, _headerBytes.length);
    return Uint8List.fromList([
      ..._magic,
      ...numbers.buffer.asUint8List(),
      ..._headerBytes,
    ]);
  }
}

/// Reads a `.everkept` file chunk by chunk and refuses everything §4.3 lists
/// with an [AeadStreamFailure].
///
/// A chunk that [nextChunk] returns is genuine, but the file is only known to
/// be whole once [nextChunk] has returned `null`.
final class AeadStreamReader {
  AeadStreamReader._(this._input);

  /// Reads the header, derives the key and decrypts the first chunk. Only
  /// then is the header known to be genuine, so only then is its schema
  /// version checked (owner, Q-66).
  static Future<AeadStreamReader> open({
    required Stream<List<int>> input,
    required String password,
    BackupKeyDeriver deriveKey = deriveBackupKey,
  }) async {
    final reader = AeadStreamReader._(_ByteSource(input));
    try {
      await reader._start(password, deriveKey);
      return reader;
    } on Object {
      await reader.close();
      rethrow;
    }
  }

  final _ByteSource _input;
  BackupChunkCipher? _cipher;
  late final BackupHeader _header;
  Uint8List? _first;
  int _index = 0;
  bool _finalRead = false;
  bool _closed = false;

  /// The file's header.
  BackupHeader get header => _header;

  Future<void> _start(String password, BackupKeyDeriver deriveKey) async {
    final magic = await _input.read(_magic.length);
    for (var i = 0; i < _magic.length; i++) {
      if (i >= magic.length || magic[i] != _magic[i]) {
        throw const AeadStreamFailure.damaged();
      }
    }
    final version = (await _exactly(2)).buffer.asByteData().getUint16(0);
    if (version != _formatVersion) throw const AeadStreamFailure.damaged();
    final length = (await _exactly(4)).buffer.asByteData().getUint32(0);
    if (length > _maxHeaderLength) throw const AeadStreamFailure.damaged();
    final headerBytes = await _exactly(length);
    final header = BackupHeader.tryDecode(headerBytes);
    if (header == null) throw const AeadStreamFailure.damaged();
    _header = header;
    final key = await deriveKey(
      password: password,
      salt: _header.salt,
      params: _header.params,
    );
    _cipher = await BackupChunkCipher.create(
      key: key,
      noncePrefix: _header.noncePrefix,
      headerBytes: headerBytes,
    );
    _first = await _readChunk();
    if (_header.schemaVersion > backupSchemaVersion) {
      throw const AeadStreamFailure.newerVersion();
    }
    if (_header.schemaVersion < oldestBackupSchemaVersion) {
      throw const AeadStreamFailure.damaged();
    }
  }

  /// The next plaintext chunk, or `null` after the final one.
  Future<Uint8List?> nextChunk() async {
    if (_closed) throw StateError('The backup reader is closed');
    final first = _first;
    if (first != null) {
      _first = null;
      return first;
    }
    if (_finalRead) return null;
    return _readChunk();
  }

  /// Stops reading the file and drops the key.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _first = null;
    _cipher?.dispose();
    await _input.cancel();
  }

  /// [count] bytes; a file that ends first is incomplete.
  Future<Uint8List> _exactly(int count) async {
    final bytes = await _input.read(count);
    if (bytes.length < count) throw const AeadStreamFailure.incomplete();
    return bytes;
  }

  Future<Uint8List> _readChunk() async {
    final length = (await _exactly(4)).buffer.asByteData().getUint32(0);
    if (length <= backupTagLength ||
        length > _header.chunkSize + backupTagLength) {
      throw const AeadStreamFailure.damaged();
    }
    final record = await _exactly(length);
    final moreFollows = await _input.hasMore();
    // The expected kind of chunk: the last one in the file must be final.
    var plain = await _cipher!.open(
      record,
      index: _index,
      isFinal: !moreFollows,
    );
    if (plain != null) {
      _index++;
      _finalRead = !moreFollows;
      return plain;
    }
    plain = await _cipher!.open(record, index: _index, isFinal: moreFollows);
    // It verifies the other way round: either the final chunk is missing, or
    // there are bytes after it. Anything else is a changed file.
    if (plain != null && !moreFollows) {
      throw const AeadStreamFailure.incomplete();
    }
    throw const AeadStreamFailure.damaged();
  }
}

/// Reads exact numbers of bytes from a stream of pieces of any size.
final class _ByteSource {
  _ByteSource(Stream<List<int>> stream) : _pieces = StreamIterator(stream);

  final StreamIterator<List<int>> _pieces;
  List<int> _piece = const [];
  int _offset = 0;

  /// Whether at least one more byte can be read.
  Future<bool> hasMore() async {
    while (_offset == _piece.length) {
      if (!await _pieces.moveNext()) return false;
      _piece = _pieces.current;
      _offset = 0;
    }
    return true;
  }

  /// [count] bytes, or fewer when the stream ends first.
  Future<Uint8List> read(int count) async {
    final out = Uint8List(count);
    var filled = 0;
    while (filled < count && await hasMore()) {
      final take = min(count - filled, _piece.length - _offset);
      out.setRange(filled, filled + take, _piece, _offset);
      filled += take;
      _offset += take;
    }
    return filled == count ? out : out.sublist(0, filled);
  }

  Future<void> cancel() async {
    await _pieces.cancel();
  }
}
