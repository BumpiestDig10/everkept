/// UT-DB-16 (Q-85): the fake rows and the fake key of every fixture journal
/// in this folder, shared by `journal_fixture_writer.dart` (which writes a
/// new fixture before an upgrade that changes SQLite3 Multiple Ciphers) and
/// `test/core/db/old_journal_test.dart` (which opens every fixture with the current
/// version). Never change these rows: fixtures already written hold them.
library;

import 'package:drift/drift.dart';
import 'package:health_journal/core/db/app_database.dart';

/// The fake 64-hex passphrase every fixture journal is encrypted with.
const String fixturePassphrase =
    '5eedf1c7a0e1d0b2c3a4f5e6d7c8b9a05eedf1c7a0e1d0b2c3a4f5e6d7c8b9a0';

/// The folder of the fixtures, relative to `app/` (where tests run).
const String fixturesDir = 'test/core/db/fixtures';

/// The file name of the fixture written with `sqlite3` [version].
String fixtureFileName(String version) => 'journal_sqlite3-$version.db';

/// True for a fixture journal file name.
bool isFixtureFileName(String name) =>
    name.startsWith('journal_sqlite3-') && name.endsWith('.db');

const String _zone = 'Asia/Kolkata';
const String _date = '2026-11-15';
const int _created = 1794730000000;

/// Fake attachment bytes, larger than one database page.
final Uint8List _photoBytes = Uint8List.fromList(
  List<int>.generate(5000, (i) => (i * 7 + 3) % 256),
);

/// Fake thumbnail bytes.
final Uint8List _thumbBytes = Uint8List.fromList(
  List<int>.generate(300, (i) => (i * 13) % 256),
);

const ProfileRow _profile = ProfileRow(
  id: '11111111-1111-4111-8111-111111111111',
  name: 'Test Person',
  nameNorm: 'test person',
  dateOfBirth: '1990-01-02',
  doctorNotes: 'Allergy: Medicine A. सिर दर्द',
  createdUtcMs: _created,
  updatedUtcMs: _created,
);

const List<LabelRow> _labels = [
  LabelRow(
    id: '22222222-2222-4222-8222-222222222222',
    labelType: 'hospital',
    value: 'Test Clinic',
    valueNorm: 'test clinic',
    createdUtcMs: _created,
    updatedUtcMs: _created,
  ),
  LabelRow(
    id: '22222222-2222-4222-8222-222222222223',
    labelType: 'symptom_section',
    value: 'Triggers',
    valueNorm: 'triggers',
    createdUtcMs: _created,
    updatedUtcMs: _created,
  ),
];

const List<SettingRow> _settings = [
  SettingRow(
    key: 'active_profile_id',
    value: '11111111-1111-4111-8111-111111111111',
  ),
  SettingRow(key: 'time_format', value: '24h'),
];

const FoodEntryRow _food = FoodEntryRow(
  id: '33333333-3333-4333-8333-333333333333',
  profileId: '11111111-1111-4111-8111-111111111111',
  description: 'Coffee',
  category: 'drink',
  quantity: '1 cup',
  notes: 'Fake note',
  startKind: 'approx',
  startLocalDate: _date,
  startMinute: 490,
  startTzId: _zone,
  startUtcOffsetMin: 330,
  startSortUtcMs: 1794710400000,
  createdUtcMs: _created,
  updatedUtcMs: _created,
);

const ActivityRow _walk = ActivityRow(
  id: '44444444-4444-4444-8444-444444444444',
  profileId: '11111111-1111-4111-8111-111111111111',
  activityType: 'walk',
  isOngoing: false,
  startKind: 'approx',
  startLocalDate: _date,
  startMinute: 480,
  startTzId: _zone,
  startUtcOffsetMin: 330,
  startSortUtcMs: 1794709800000,
  endKind: 'bucket',
  endLocalDate: _date,
  endBucket: 'afternoon',
  endTzId: _zone,
  endUtcOffsetMin: 330,
  endSortUtcMs: 1794724200000,
  createdUtcMs: _created,
  updatedUtcMs: _created,
);

const SymptomRow _symptom = SymptomRow(
  id: '55555555-5555-4555-8555-555555555555',
  profileId: '11111111-1111-4111-8111-111111111111',
  description: 'Headache',
  bodyArea: 'Head',
  severity: 6,
  isOngoing: false,
  notes: 'सिर दर्द और बुखार',
  startKind: 'approx',
  startLocalDate: _date,
  startMinute: 660,
  startTzId: _zone,
  startUtcOffsetMin: 330,
  startSortUtcMs: 1794720600000,
  endKind: 'date_only',
  endLocalDate: _date,
  endTzId: _zone,
  endUtcOffsetMin: 330,
  createdUtcMs: _created,
  updatedUtcMs: _created,
  deletedUtcMs: _created + 1000,
);

const SymptomSectionRow _section = SymptomSectionRow(
  id: '66666666-6666-4666-8666-666666666666',
  symptomId: '55555555-5555-4555-8555-555555555555',
  name: 'Triggers',
  sortOrder: 0,
);

const List<SymptomEntryRow> _entries = [
  SymptomEntryRow(
    id: '77777777-7777-4777-8777-777777777771',
    symptomId: '55555555-5555-4555-8555-555555555555',
    entryKind: 'remedy',
    description: 'Breathing exercise',
    sortOrder: 0,
    startKind: 'approx',
    startLocalDate: _date,
    startMinute: 675,
    startTzId: _zone,
    startUtcOffsetMin: 330,
    startSortUtcMs: 1794721500000,
  ),
  SymptomEntryRow(
    id: '77777777-7777-4777-8777-777777777772',
    symptomId: '55555555-5555-4555-8555-555555555555',
    entryKind: 'relief',
    description: 'A little better',
    sortOrder: 0,
  ),
  SymptomEntryRow(
    id: '77777777-7777-4777-8777-777777777773',
    symptomId: '55555555-5555-4555-8555-555555555555',
    entryKind: 'custom',
    sectionId: '66666666-6666-4666-8666-666666666666',
    description: 'Bright screen',
    sortOrder: 0,
    startKind: 'bucket',
    startLocalDate: _date,
    startBucket: 'morning',
    startTzId: _zone,
    startUtcOffsetMin: 330,
    startSortUtcMs: 1794709800000,
  ),
];

const AttachmentRow _attachment = AttachmentRow(
  id: '88888888-8888-4888-8888-888888888888',
  profileId: '11111111-1111-4111-8111-111111111111',
  ownerType: 'symptom',
  ownerId: '55555555-5555-4555-8555-555555555555',
  label: 'other',
  fileName: 'photo.jpg',
  mimeType: 'image/jpeg',
  sizeBytes: 5000,
  sha256Hex: '0000000000000000000000000000000000000000000000000000000000000000',
  widthPx: 40,
  heightPx: 30,
  dataMissing: false,
  sortOrder: 0,
  createdUtcMs: _created,
);

/// Writes the fixture rows into [db] in one transaction.
Future<void> writeFixtureRows(AppDatabase db) => db.transaction(() async {
  await db.into(db.profiles).insert(_profile);
  for (final row in _labels) {
    await db.into(db.labels).insert(row);
  }
  for (final row in _settings) {
    await db.into(db.settings).insert(row);
  }
  await db.into(db.foodEntries).insert(_food);
  await db.into(db.activities).insert(_walk);
  await db.into(db.symptoms).insert(_symptom);
  await db.into(db.symptomSections).insert(_section);
  for (final row in _entries) {
    await db.into(db.symptomEntries).insert(row);
  }
  await db.into(db.attachments).insert(_attachment);
  await db
      .into(db.attachmentData)
      .insert(
        AttachmentBlobRow(attachmentId: _attachment.id, bytes: _photoBytes),
      );
  await db
      .into(db.attachmentThumbs)
      .insert(
        AttachmentThumbRow(attachmentId: _attachment.id, jpeg: _thumbBytes),
      );
});

/// The rows every fixture holds, by table name, each list ordered by its key.
Map<String, List<Object>> expectedFixtureRows() => {
  'profiles': [_profile],
  'labels': _labels,
  'settings': _settings,
  'food_entries': [_food],
  'activities': [_walk],
  'symptoms': [_symptom],
  'symptom_sections': [_section],
  'symptom_entries': _entries,
  'attachments': [_attachment],
  'attachment_data': [
    AttachmentBlobRow(attachmentId: _attachment.id, bytes: _photoBytes),
  ],
  'attachment_thumbs': [
    AttachmentThumbRow(attachmentId: _attachment.id, jpeg: _thumbBytes),
  ],
};

/// Reads the fixture tables of [db] back, in the order of
/// [expectedFixtureRows] (every row of each table, ordered by its key).
Future<Map<String, List<Object>>> readFixtureRows(AppDatabase db) async => {
  'profiles': await (db.select(
    db.profiles,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'labels': await (db.select(
    db.labels,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'settings': await (db.select(
    db.settings,
  )..orderBy([(t) => OrderingTerm(expression: t.key)])).get(),
  'food_entries': await (db.select(
    db.foodEntries,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'activities': await (db.select(
    db.activities,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'symptoms': await (db.select(
    db.symptoms,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'symptom_sections': await (db.select(
    db.symptomSections,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'symptom_entries': await (db.select(
    db.symptomEntries,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'attachments': await (db.select(
    db.attachments,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get(),
  'attachment_data': await (db.select(
    db.attachmentData,
  )..orderBy([(t) => OrderingTerm(expression: t.attachmentId)])).get(),
  'attachment_thumbs': await (db.select(
    db.attachmentThumbs,
  )..orderBy([(t) => OrderingTerm(expression: t.attachmentId)])).get(),
};
