import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../../core/crypto/aead_stream.dart';
import 'backup_data.dart';
import 'backup_entry.dart';
import 'backup_error.dart';
import 'backup_tables.dart';

/// A backup whose whole plaintext stream was read and found valid.
final class ParsedBackup {
  /// Creates the value.
  const ParsedBackup({required this.data, required this.attachmentsWithData});

  /// The rows, as the file holds them.
  final BackupData data;

  /// The ids of the attachments whose bytes are in the file. Every other
  /// attachment is imported with `data_missing` = 1.
  final Set<String> attachmentsWithData;
}

/// Receives the checked bytes of one attachment.
typedef BackupAttachmentSink = Future<void> Function(
  String attachmentId,
  Uint8List bytes,
);

/// Reads the plaintext stream of a backup (`05_DATA_MODEL.md` §7,
/// `06_SECURITY.md` §4.3). At most one attachment is held at a time.
///
/// An attachment is handed to the sink before the rest of the file has been
/// read: the file is only known to be good once [parse] has returned.
final class BackupParser {
  BackupParser._(this._nextChunk);

  /// Reads everything [nextChunk] gives until it returns `null`.
  /// [headerSchemaVersion] is the schema version of the file's header. With
  /// no [onAttachment] nothing of the attachments is kept. Throws
  /// [BackupError].
  static Future<ParsedBackup> parse({
    required Future<Uint8List?> Function() nextChunk,
    required int headerSchemaVersion,
    BackupAttachmentSink? onAttachment,
  }) async {
    try {
      return await BackupParser._(nextChunk)
          ._parse(headerSchemaVersion, onAttachment);
    } on AeadStreamFailure catch (failure) {
      throw BackupError.fromStream(failure);
    }
  }

  final Future<Uint8List?> Function() _nextChunk;
  Uint8List _chunk = Uint8List(0);
  int _offset = 0;

  Future<ParsedBackup> _parse(
    int headerSchemaVersion,
    BackupAttachmentSink? onAttachment,
  ) async {
    final first = await _entry();
    if (first.type != BackupEntryType.json ||
        first.name != backupDataEntryName) {
      throw const BackupError.damaged();
    }
    final data = await _decode(await _read(first.length), headerSchemaVersion);
    final rows = {
      for (final row in data.rows(BackupTable.attachments))
        row['id']! as String: row,
    };
    final withData = <String>{};
    while (true) {
      final entry = await _entry();
      if (entry.type == BackupEntryType.end) {
        if (entry.name.isNotEmpty || entry.length != 0 || await _hasMore()) {
          throw const BackupError.damaged();
        }
        return ParsedBackup(data: data, attachmentsWithData: withData);
      }
      if (entry.type != BackupEntryType.attachment ||
          !data.includesAttachments ||
          !entry.name.startsWith(backupAttachmentPrefix)) {
        throw const BackupError.damaged();
      }
      final id = entry.name.substring(backupAttachmentPrefix.length);
      final row = rows[id];
      if (row == null ||
          !withData.add(id) ||
          entry.length != row['size_bytes']) {
        throw const BackupError.damaged();
      }
      final bytes = await _read(entry.length);
      // An empty checksum is the export's mark for a mismatch (`06` §11.8).
      final expected = row['sha256_hex']! as String;
      if (expected.isNotEmpty && await sha256Hex(bytes) != expected) {
        throw const BackupError.damaged();
      }
      await onAttachment?.call(id, bytes);
    }
  }

  static Future<BackupData> _decode(Uint8List bytes, int headerVersion) =>
      Isolate.run(
        () => BackupData.decode(bytes, headerSchemaVersion: headerVersion),
      );

  Future<({int type, String name, int length})> _entry() async {
    final start = await _read(3);
    final type = start[0];
    final nameLength = (start[1] << 8) | start[2];
    final String name;
    try {
      name = utf8.decode(await _read(nameLength));
    } on FormatException {
      throw const BackupError.damaged();
    }
    final length = ByteData.sublistView(await _read(8)).getUint64(0);
    return (type: type, name: name, length: length);
  }

  Future<bool> _hasMore() async {
    while (_offset == _chunk.length) {
      final next = await _nextChunk();
      if (next == null) return false;
      _chunk = next;
      _offset = 0;
    }
    return true;
  }

  /// [count] bytes of the plaintext. A stream that ends first is damaged.
  /// Nothing is reserved in advance, so a wrong length can't use up memory.
  Future<Uint8List> _read(int count) async {
    if (count < 0) throw const BackupError.damaged();
    final out = BytesBuilder();
    while (out.length < count) {
      if (!await _hasMore()) throw const BackupError.damaged();
      final take = min(count - out.length, _chunk.length - _offset);
      out.add(Uint8List.sublistView(_chunk, _offset, _offset + take));
      _offset += take;
    }
    return out.takeBytes();
  }
}

/// The lowercase hex SHA-256 of [bytes], computed in a background isolate
/// (C-10).
Future<String> sha256Hex(Uint8List bytes) => Isolate.run(() async {
  final hash = await Sha256().hash(bytes);
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
});
