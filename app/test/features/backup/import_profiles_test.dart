import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/duplicate_models.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';
import 'import_fixtures.dart';

Matcher refused(ImportDecisionProblem problem) => throwsA(
  isA<ImportDecisionError>().having((e) => e.problem, 'problem', problem),
);

void main() {
  late TestDb source;
  late ImportPhone phone;

  setUp(() async {
    source = await TestDb.create();
    await seedEveryTable(source.db);
    await setProfile(source, name: 'Test Person');
    phone = await ImportPhone.create();
  });
  tearDown(() async {
    await source.dispose();
    await phone.dispose();
  });

  Future<List<Map<String, Object?>>> profiles() => phone.query(
    'SELECT id, name, doctor_notes FROM profiles '
    'WHERE deleted_utc_ms IS NULL ORDER BY name',
  );

  /// A phone profile with the id [id].
  Future<void> phoneProfile(String id, String name, {int? deleted}) async {
    await addProfileRow(phone.db, id, deleted: deleted);
    await phone.db.customStatement(
      'UPDATE profiles SET name = ?, name_norm = ? WHERE id = ?',
      [name, name.toLowerCase(), id],
    );
  }

  test('UT-DUP-11 a clashing profile is saved under the new name; a bad one '
      'is refused', () async {
    // Another birth date: not the same person, but the same name.
    await phoneProfile('x', 'Test Person');
    await phone.db.customStatement(
      "UPDATE profiles SET date_of_birth = '2000-01-01'",
    );
    final file = await phone.backupOf(source.db);
    final before = await phone.dump();
    Future<ImportCounts> add(String? name) =>
        phone.merge(file, profiles: {'p1': AddProfile(newName: name)});
    await expectLater(add(null), refused(ImportDecisionProblem.nameTaken));
    await expectLater(
      add('  test   PERSON '),
      refused(ImportDecisionProblem.invalidName),
    );
    await expectLater(
      add(' TEST PERSON '),
      refused(ImportDecisionProblem.nameTaken),
    );
    for (final bad in ['Test Person (2)', 'Person2', '', 'a' * 41]) {
      await expectLater(
        add(bad),
        refused(ImportDecisionProblem.invalidName),
        reason: bad,
      );
    }
    expect(await phone.dump(), before);

    await add('  Second Person ');
    expect((await profiles()).map((p) => (p['id'], p['name'])), [
      ('p1', 'Second Person'),
      ('x', 'Test Person'),
    ]);
    expect(await phone.column('SELECT profile_id FROM food_entries'), ['p1']);
  });

  test('UT-DUP-15 a matched profile with other details: keep phone, keep '
      'backup, keep both', () async {
    await phone.replace(await phone.backupOf(source.db));
    await phone.db.customStatement(
      "UPDATE profiles SET doctor_notes = 'phone notes'",
    );
    final file = await phone.backupOf(source.db);
    final match = (await phone.detector(await phone.inspect(file)))
        .matchProfiles()
        .single;
    expect(match.kind, ProfileMatchKind.matchedWithDifferences);
    // Without an answer nothing is imported.
    await expectLater(
      phone.merge(file),
      refused(ImportDecisionProblem.missingDecision),
    );

    final kept = await phone.merge(
      file,
      profiles: {'p1': const MergeProfile()},
    );
    expect(kept, const ImportCounts(skipped: 7));
    expect((await profiles()).single['doctor_notes'], 'phone notes');

    final taken = await phone.merge(
      file,
      profiles: {'p1': const MergeProfile(useBackupDetails: true)},
    );
    expect(taken, const ImportCounts(replaced: 1, skipped: 6));
    expect((await profiles()).single['doctor_notes'], 'Fake notes');

    // Keep both: the names are the same, so one of them needs another.
    await phone.db.customStatement(
      "UPDATE profiles SET doctor_notes = 'phone notes'",
    );
    await expectLater(
      phone.merge(file, profiles: {'p1': const AddProfile()}),
      refused(ImportDecisionProblem.nameTaken),
    );
    final both = await phone.merge(
      file,
      profiles: {'p1': const AddProfile(phoneNewName: 'Old Person')},
    );
    expect(both, const ImportCounts(added: 7, attachments: 2));
    final people = await profiles();
    expect(people.map((p) => (p['name'], p['doctor_notes'])), [
      ('Old Person', 'phone notes'),
      ('Test Person', 'Fake notes'),
    ]);
    expect(people.first['id'], 'p1');
    final added = people.last['id'];
    expect(added, isNot('p1'));
    // Every record of the added profile has a new id, and so do its links.
    for (final table in ['food_entries', 'medicines', 'symptoms']) {
      final rows = await phone.query(
        "SELECT id FROM $table WHERE profile_id = '$added'",
      );
      expect(rows, hasLength(1), reason: table);
      expect(rows.single['id'], isNot(anyOf('f1', 'm1', 's1')));
    }
    final link = await phone.query(
      'SELECT s.profile_id AS symptom, v.profile_id AS visit '
      'FROM doctor_visit_symptoms l '
      'JOIN symptoms s ON s.id = l.symptom_id '
      'JOIN doctor_visits v ON v.id = l.visit_id ORDER BY v.profile_id',
    );
    expect(link.map((l) => l['symptom'] == l['visit']), [true, true]);
  });

  test('UT-DUP-16 ids held by the bin get new ones; a binned profile id '
      'asks', () async {
    await phone.replace(await phone.backupOf(source.db));
    // The medicine and one dose item's dose are in the bin.
    await phone.db.customStatement('UPDATE medicines SET deleted_utc_ms = 9');
    await phone.db.customStatement(
      'UPDATE medicine_doses SET deleted_utc_ms = 9',
    );
    final file = await phone.backupOf(source.db);
    final counts = await phone.merge(file);
    expect(counts, const ImportCounts(added: 2, skipped: 5));
    final medicine = (await phone.query(
      'SELECT id FROM medicines WHERE deleted_utc_ms IS NULL',
    )).single['id'];
    expect(medicine, isNot('m1'));
    // The binned copy stays in the bin.
    expect(
      await phone.column(
        'SELECT id FROM medicines WHERE deleted_utc_ms IS NOT NULL',
      ),
      ['m1'],
    );
    // The child rows got new ids too, and the links follow the new medicine.
    final item = (await phone.query(
      'SELECT i.id, i.medicine_id FROM medicine_dose_items i '
      'JOIN medicine_doses d ON d.id = i.dose_id '
      'WHERE d.deleted_utc_ms IS NULL',
    )).single;
    expect(item['id'], isNot('i1'));
    expect(item['medicine_id'], medicine);
    expect(
      await phone.column(
        'SELECT medicine_id FROM medicine_dose_item_replaced '
        "WHERE id != 'r1'",
      ),
      [medicine],
    );
    expect(
      await phone.column('SELECT id FROM medicine_schedule_times'),
      hasLength(2),
    );

    // The whole profile is in the bin (EC-BAK-09).
    await phone.db.customStatement('UPDATE profiles SET deleted_utc_ms = 9');
    final match = (await phone.detector(await phone.inspect(file)))
        .matchProfiles()
        .single;
    expect(match.kind, ProfileMatchKind.idInBin);
    // [Cancel and restore it first] is not an import at all.
    await expectLater(
      phone.merge(file),
      refused(ImportDecisionProblem.missingDecision),
    );
    final added = await phone.merge(file, profiles: {'p1': const AddProfile()});
    expect(added, const ImportCounts(added: 7, attachments: 2));
    final live = (await profiles()).single['id'];
    expect(live, isNot('p1'));
    expect(
      await phone.column(
        "SELECT id FROM food_entries WHERE profile_id = '$live'",
      ),
      isNot(contains('f1')),
    );
  });

  test('UT-DUP-19 keeping the backup\'s details asks for a new name when its '
      'name is used', () async {
    await phone.replace(await phone.backupOf(source.db));
    final file = await phone.backupOf(source.db);
    // Since the backup, p1 was renamed and another profile took its name.
    await phone.db.customStatement(
      "UPDATE profiles SET name = 'Renamed', name_norm = 'renamed', "
      "doctor_notes = 'phone notes'",
    );
    await phoneProfile('x', 'Test Person');
    final before = await phone.dump();
    Future<ImportCounts> keepBackup(String? name) => phone.merge(
      file,
      profiles: {'p1': MergeProfile(useBackupDetails: true, newName: name)},
    );
    await expectLater(
      keepBackup(null),
      refused(ImportDecisionProblem.nameTaken),
    );
    await expectLater(
      keepBackup('test person'),
      refused(ImportDecisionProblem.nameTaken),
    );
    await expectLater(
      keepBackup('Person 2'),
      refused(ImportDecisionProblem.invalidName),
    );
    // [Cancel] makes no import: nothing has changed.
    expect(await phone.dump(), before);

    await keepBackup('Third Person');
    expect(
      (await profiles()).map((p) => (p['id'], p['name'], p['doctor_notes'])),
      [
        ('x', 'Test Person', 'Fake notes'),
        ('p1', 'Third Person', 'Fake notes'),
      ],
    );
  });
}

/// Gives the profile of the source a name that follows PD-01.
Future<void> setProfile(TestDb source, {required String name}) =>
    source.db.customStatement('UPDATE profiles SET name = ?, name_norm = ?', [
      name,
      name.toLowerCase(),
    ]);
