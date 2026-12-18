import 'dart:convert';
import 'dart:typed_data';

/// The entry types of the plaintext stream (`05_DATA_MODEL.md` §7).
abstract final class BackupEntryType {
  /// The JSON document.
  static const int json = 1;

  /// The bytes of one attachment.
  static const int attachment = 2;

  /// The end marker.
  static const int end = 255;
}

/// The name of the JSON document.
const String backupDataEntryName = 'data.json';

/// The start of the name of an attachment entry.
const String backupAttachmentPrefix = 'att/';

/// The bytes in front of an entry's data: type, name length, name and data
/// length.
Uint8List backupEntryHeader(int type, String name, int dataLength) {
  final nameBytes = utf8.encode(name);
  final out = Uint8List(1 + 2 + nameBytes.length + 8);
  ByteData.sublistView(out)
    ..setUint8(0, type)
    ..setUint16(1, nameBytes.length)
    ..setUint64(3 + nameBytes.length, dataLength);
  out.setAll(3, nameBytes);
  return out;
}

/// The end marker.
Uint8List backupEndMarker() => backupEntryHeader(BackupEntryType.end, '', 0);
