import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/aead_stream.dart';
import 'package:health_journal/core/crypto/backup_cipher.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/features/backup/data/backup_serializer.dart';
import 'package:health_journal/features/backup/domain/backup_data.dart';
import 'package:health_journal/features/backup/domain/backup_entry.dart';
import 'package:health_journal/features/backup/domain/backup_error.dart';
import 'package:health_journal/features/backup/domain/backup_parser.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';

const String backupPassword = 'test password';

/// A fast stand-in for Argon2id that still depends on password and salt.
Future<Uint8List> fastKey({
  required String password,
  required Uint8List salt,
  required BackupKdfParams params,
}) async {
  final hash = await Sha256().hash([...utf8.encode(password), ...salt]);
  return Uint8List.fromList(hash.bytes);
}

Future<void> insert(
  AppDatabase db,
  String table,
  Map<String, Object?> row,
) async {
  final values = row.values.toList();
  await db.customStatement(
    'INSERT INTO $table (${row.keys.join(', ')}) '
    'VALUES (${List.filled(values.length, '?').join(', ')})',
    values,
  );
}

const Map<String, Object?> _stamps = {
  'created_utc_ms': 1000,
  'updated_utc_ms': 2000,
};

Map<String, Object?> _time(String prefix) => {
  '${prefix}_kind': 'approx',
  '${prefix}_local_date': '2026-11-15',
  '${prefix}_minute': prefix == 'start' ? 480 : 540,
  '${prefix}_tz_id': 'Asia/Kolkata',
  '${prefix}_utc_offset_min': 330,
  '${prefix}_sort_utc_ms': prefix == 'start' ? 5000 : 6000,
};

Future<void> addProfileRow(AppDatabase db, String id, {int? deleted}) =>
    insert(db, 'profiles', {
      'id': id,
      'name': 'Test Person $id',
      'name_norm': 'test person $id',
      'date_of_birth': '1990-01-02',
      'doctor_notes': 'Fake notes',
      ..._stamps,
      'deleted_utc_ms': deleted,
    });

/// A record row of one of the six types, or a reminder.
Future<void> addRow(
  AppDatabase db,
  String table,
  String id, {
  String profile = 'p1',
  int? deleted,
  Map<String, Object?> extra = const {},
}) => insert(db, table, {
  'id': id,
  'profile_id': profile,
  ..._stamps,
  'deleted_utc_ms': deleted,
  ...extra,
});

/// The stored checksum of [bytes].
Future<String> checksum(List<int> bytes) =>
    sha256Hex(Uint8List.fromList(bytes));

Future<void> addAttachment(
  AppDatabase db,
  String id,
  String ownerType,
  String ownerId, {
  List<int>? bytes,
  String? sha,
  int? size,
  int dataMissing = 0,
  String profile = 'p1',
}) async {
  await insert(db, 'attachments', {
    'id': id,
    'profile_id': profile,
    'owner_type': ownerType,
    'owner_id': ownerId,
    'label': 'other',
    'file_name': '$id.jpg',
    'mime_type': 'image/jpeg',
    'size_bytes': size ?? bytes?.length ?? 0,
    'sha256_hex': sha ?? (bytes == null ? 'abc' : await checksum(bytes)),
    'width_px': 10,
    'height_px': 20,
    'data_missing': dataMissing,
    'sort_order': 1,
    'created_utc_ms': 1000,
  });
  if (bytes != null) {
    await db.customStatement(
      'INSERT INTO attachment_data (attachment_id, bytes) VALUES (?, ?)',
      [id, Uint8List.fromList(bytes)],
    );
  }
}

/// One visible row (at least) in every exported table, with fake data.
Future<void> seedEveryTable(AppDatabase db) async {
  await addProfileRow(db, 'p1');
  await addRow(
    db,
    'doctor_visits',
    'v1',
    extra: {
      'reason_type': 'symptoms',
      'reason_text': 'सिर दर्द 🙂',
      'hospital_name': 'City Hospital',
      'hospital_norm': 'city hospital',
      ..._time('start'),
      ..._time('end'),
    },
  );
  await addRow(db, 'symptoms', 's1', extra: {'severity': 6, ..._time('start')});
  await insert(db, 'doctor_visit_symptoms', {
    'visit_id': 'v1',
    'symptom_id': 's1',
  });
  await addRow(
    db,
    'medicines',
    'm1',
    extra: {
      'name': 'Medicine A',
      'name_norm': 'medicine a',
      'is_prescribed': 1,
      'prescribed_visit_id': 'v1',
    },
  );
  await insert(db, 'medicine_schedule_times', {
    'id': 't1',
    'medicine_id': 'm1',
    'time_kind': 'approx',
    'minute': 480,
    'food_relation': 'after_food',
    'sort_order': 0,
  });
  await addRow(
    db,
    'medicine_doses',
    'd1',
    extra: {'is_substitution': 1, ..._time('start')},
  );
  await insert(db, 'medicine_dose_items', {
    'id': 'i1',
    'dose_id': 'd1',
    'medicine_id': 'm1',
    'medicine_name_snapshot': 'Medicine A',
    'is_substitute': 1,
    'sort_order': 0,
  });
  await insert(db, 'medicine_dose_item_replaced', {
    'id': 'r1',
    'item_id': 'i1',
    'medicine_id': 'm1',
    'medicine_name_snapshot': 'Medicine A',
    'sort_order': 0,
  });
  await addRow(db, 'food_entries', 'f1', extra: {'description': 'Tea'});
  await addRow(db, 'activities', 'a1', extra: {'activity_type': 'walk'});
  await insert(db, 'symptom_sections', {
    'id': 'sec1',
    'symptom_id': 's1',
    'name': 'Triggers',
    'sort_order': 0,
  });
  await insert(db, 'symptom_entries', {
    'id': 'e1',
    'symptom_id': 's1',
    'entry_kind': 'custom',
    'section_id': 'sec1',
    'description': 'light',
    'sort_order': 0,
    ..._time('start'),
  });
  await insert(db, 'symptom_entries', {
    'id': 'e2',
    'symptom_id': 's1',
    'entry_kind': 'remedy',
    'description': 'rest',
    'sort_order': 1,
  });
  await addAttachment(
    db,
    'att1',
    'doctor_visit',
    'v1',
    bytes: List.generate(150000, (i) => i % 251),
  );
  await addAttachment(db, 'att2', 'symptom', 's1', bytes: [1, 2, 3]);
  await addRow(
    db,
    'reminders',
    'rem1',
    extra: {
      'reminder_type': 'medicine',
      'schedule_time_id': 't1',
      'weekdays_mask': 127,
      'enabled': 1,
    },
  );
  await insert(db, 'labels', {
    'id': 'l1',
    'label_type': 'hospital',
    'value': 'City Hospital',
    'value_norm': 'city hospital',
    ..._stamps,
  });
}

/// The plaintext stream the serializer writes.
Future<Uint8List> plaintextOf(
  AppDatabase db, {
  bool includeAttachments = true,
}) async {
  final out = BytesBuilder();
  await BackupSerializer(db).write(
    includeAttachments: includeAttachments,
    exportedAtUtcMs: 1763190000000,
    appVersion: '1.0.0+1',
    add: (bytes) async => out.add(bytes),
  );
  return out.takeBytes();
}

/// One entry of a plaintext stream.
typedef Entry = ({int type, String name, Uint8List data});

List<Entry> entriesOf(Uint8List plain) {
  final out = <Entry>[];
  var at = 0;
  while (at < plain.length) {
    final view = ByteData.sublistView(plain);
    final nameLength = view.getUint16(at + 1);
    final name = utf8.decode(plain.sublist(at + 3, at + 3 + nameLength));
    final length = view.getUint64(at + 3 + nameLength);
    final start = at + 11 + nameLength;
    out.add((
      type: plain[at],
      name: name,
      data: plain.sublist(start, start + length),
    ));
    at = start + length;
  }
  return out;
}

Uint8List streamOf(List<Entry> entries) => Uint8List.fromList([
  for (final e in entries) ...[
    ...backupEntryHeader(e.type, e.name, e.data.length),
    ...e.data,
  ],
]);

/// [plain] with `data.json` changed by [change].
Uint8List withJson(
  Uint8List plain,
  void Function(Map<String, Object?> json) change,
) {
  final entries = entriesOf(plain);
  final json =
      jsonDecode(utf8.decode(entries.first.data)) as Map<String, Object?>;
  change(json);
  return streamOf([
    (
      type: entries.first.type,
      name: entries.first.name,
      data: utf8.encode(jsonEncode(json)),
    ),
    ...entries.skip(1),
  ]);
}

/// The rows of [table] in a decoded `data.json`.
List<Object?> jsonRows(Map<String, Object?> json, String table) =>
    (json['tables']! as Map<String, Object?>)[table]! as List<Object?>;

/// Encrypts [plain] into a backup file.
Future<Uint8List> fileOf(
  Uint8List plain, {
  int schemaVersion = backupSchemaVersion,
}) async {
  final out = BytesBuilder();
  final writer = await AeadStreamWriter.create(
    password: backupPassword,
    createdAtUtcMs: 1763190000000,
    appVersion: '1.0.0+1',
    includesAttachments: true,
    schemaVersion: schemaVersion,
    chunkSize: 65536,
    deriveKey: fastKey,
    write: (bytes) async => out.add(bytes),
  );
  await writer.add(plain);
  await writer.close();
  return out.takeBytes();
}

/// Decrypts and parses a backup file.
Future<ParsedBackup> parseFile(
  Uint8List file, {
  String password = backupPassword,
  BackupAttachmentSink? onAttachment,
}) async {
  final reader = await AeadStreamReader.open(
    input: Stream.value(file),
    password: password,
    deriveKey: fastKey,
  );
  try {
    return await BackupParser.parse(
      nextChunk: reader.nextChunk,
      headerSchemaVersion: reader.header.schemaVersion,
      onAttachment: onAttachment,
    );
  } finally {
    await reader.close();
  }
}

/// Every row of [table] as the database holds it.
Future<List<BackupRow>> databaseRows(AppDatabase db, String table) async {
  final rows = await db
      .customSelect('SELECT * FROM $table ORDER BY rowid')
      .get();
  return [for (final r in rows) r.data];
}

Matcher failsWith(String code) => throwsA(
  anyOf(
    isA<BackupError>().having((e) => e.code, 'code', code),
    isA<AeadStreamFailure>().having((e) => e.code, 'code', code),
  ),
);

/// Parses [plain] after encrypting it.
Future<ParsedBackup> parsePlain(Uint8List plain) async =>
    parseFile(await fileOf(plain));

Set<Object?> ids(ParsedBackup backup, BackupTable table) => {
  for (final row in backup.data.rows(table)) row[table.key.first],
};
