import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_error.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';
import 'import_fixtures.dart';

Matcher backupError(String code) =>
    throwsA(isA<BackupError>().having((e) => e.code, 'code', code));

void main() {
  late TestDb source;
  late ImportPhone phone;

  setUp(() async {
    source = await TestDb.create();
    await seedEveryTable(source.db);
    phone = await ImportPhone.create();
  });
  tearDown(() async {
    await source.dispose();
    await phone.dispose();
  });

  /// Other data on the phone, some of it in the bin.
  Future<void> ownData() async {
    await addProfileRow(phone.db, 'x');
    await addFood(phone.db, 'own', profile: 'x');
    await addRow(phone.db, 'food_entries', 'binned', profile: 'x', deleted: 5);
    await addAttachment(
      phone.db,
      'own-att',
      'food_entry',
      'own',
      profile: 'x',
      bytes: [4],
    );
    await insert(phone.db, 'labels', {
      'id': 'own-label',
      'label_type': 'doctor',
      'value': 'Dr Test',
      'value_norm': 'dr test',
      'created_utc_ms': 1,
      'updated_utc_ms': 1,
    });
    await phone.db.settingsDao.set('time_format', '24h');
    await phone.db.settingsDao.set('active_profile_id', 'x');
  }

  test('UT-BAK-09 after Replace the database equals the backup', () async {
    await ownData();
    final counts = await phone.replace(await phone.backupOf(source.db));
    expect(
      await dumpOf(phone.db, all: false),
      await dumpOf(source.db, all: false),
    );
    // One profile and six records, with their two attachments.
    expect(counts, const ImportCounts(added: 7, attachments: 2));
    // The settings stay; the active profile is one the backup has.
    expect(await phone.db.settingsDao.get('time_format'), '24h');
    expect(await phone.db.settingsDao.get('active_profile_id'), 'p1');

    // The active profile stays when the backup has it, else the oldest one.
    await addProfileRow(source.db, 'p0');
    await source.db.customStatement(
      "UPDATE profiles SET created_utc_ms = 1 WHERE id = 'p0'",
    );
    final both = await phone.backupOf(source.db, attachments: false);
    await phone.replace(both);
    expect(await phone.db.settingsDao.get('active_profile_id'), 'p1');
    await phone.db.settingsDao.set('active_profile_id', 'gone');
    await phone.replace(both);
    expect(await phone.db.settingsDao.get('active_profile_id'), 'p0');
    // Without attachment data the rows say so.
    expect(await phone.column('SELECT data_missing FROM attachments'), [1, 1]);
    expect(await phone.query('SELECT * FROM attachment_data'), isEmpty);

    // A backup with no profile leaves none active (Q-29).
    final empty = await TestDb.create();
    await phone.replace(await phone.backupOf(empty.db));
    await empty.dispose();
    expect(await phone.query('SELECT * FROM profiles'), isEmpty);
    expect(await phone.db.settingsDao.get('active_profile_id'), isNull);
  });

  test('UT-BAK-10 a Replace that fails part-way changes nothing', () async {
    await ownData();
    final before = await phone.dump();
    // A row the database refuses, after others were written.
    final bad = await phone.backupOf(
      source.db,
      change: (json) {
        (jsonRows(json, 'symptoms').single!
                as Map<String, Object?>)['severity'] =
            99;
      },
    );
    await expectLater(phone.replace(bad), throwsA(anything));
    expect(await phone.dump(), before);

    // The file ends early in the second pass, after every row was written.
    final file = await phone.backupOf(source.db);
    final parsed = await phone.inspect(file);
    final bytes = file.readAsBytesSync();
    file.writeAsBytesSync(bytes.sublist(0, bytes.length - 100));
    await expectLater(
      phone.service.replace(
        file: file,
        password: backupPassword,
        backup: parsed,
      ),
      backupError('E-BAK-603'),
    );
    expect(await phone.dump(), before);

    // Another file than the one that was shown is refused too.
    await addFood(source.db, 'later');
    final other = await phone.backupOf(source.db);
    await expectLater(
      phone.service.replace(
        file: other,
        password: backupPassword,
        backup: parsed,
      ),
      backupError('E-BAK-601'),
    );
    expect(await phone.dump(), before);
  });

  test('UT-BAK-14 thumbnails are made again after the import', () async {
    final picture = img.Image(width: 800, height: 600);
    img.fill(picture, color: img.ColorRgb8(20, 120, 200));
    await addAttachment(
      source.db,
      'photo',
      'food_entry',
      'f1',
      bytes: img.encodeJpg(picture),
    );
    await phone.replace(await phone.backupOf(source.db));
    final thumbs = await phone.query('SELECT * FROM attachment_thumbs');
    // The other two attachments are not images, so they get none, and the
    // import still succeeds.
    expect(thumbs.map((t) => t['attachment_id']), ['photo']);
    final thumb = img.decodeJpg(thumbs.single['jpeg']! as Uint8List)!;
    expect((thumb.width, thumb.height), (320, 240));
  });

  test('UT-BAK-19 too little space gives E-BAK-604 before anything is '
      'imported', () async {
    await ownData();
    final before = await phone.dump();
    final file = await phone.backupOf(source.db);
    final needed = (file.lengthSync() * 120 + 99) ~/ 100;
    phone.space.free = needed - 1;
    await expectLater(phone.replace(file), backupError('E-BAK-604'));
    await expectLater(phone.merge(file), backupError('E-BAK-604'));
    expect(await phone.dump(), before);
    // The database's folder is the one asked about.
    expect(phone.space.asked.toSet(), {p.dirname(phone.test.file.path)});
    phone.space.free = needed;
    await phone.merge(file);
    expect(await phone.dump(), isNot(before));
    // An unknown amount lets the import go on.
    phone.space.free = null;
    await phone.replace(file);
    expect(await phone.column('SELECT id FROM profiles'), ['p1']);
  });
}
