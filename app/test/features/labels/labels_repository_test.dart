import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/db/norm.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/labels/data/labels_repository.dart';
import 'package:health_journal/features/labels/domain/label.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;
  late DriftLabelsRepository repo;

  setUp(() async {
    t = await TestDb.create();
    db = t.db;
    repo = DriftLabelsRepository(
      db,
      FakeClock(DateTime.fromMillisecondsSinceEpoch(t0, isUtc: true)),
    );
  });
  tearDown(() async => t.dispose());

  Future<List<String>> values(LabelType type) async =>
      (await repo.watch(type).first).map((l) => l.value).toList();

  /// Saves a visit the way a record repository will: the typed hospital goes
  /// into the record as its own text and into the label list, in one
  /// transaction (PD-13).
  Future<void> saveVisit(String id, String profileId, String hospital) =>
      db.transaction(() async {
        await db.doctorVisitsDao.insertRow(
          DoctorVisitsCompanion.insert(
            id: id,
            profileId: profileId,
            hospitalName: Value(hospital),
            hospitalNorm: Value(normalize(hospital)),
            createdUtcMs: t0,
            updatedUtcMs: t0,
          ),
        );
        await repo.ensure(LabelType.hospital, hospital);
      });

  test(
    'UT-LBL-01 a new hospital adds a label, the same name adds none',
    () async {
      await addProfile(db, 'p1');
      await saveVisit('v1', 'p1', 'City Hospital');
      expect(await values(LabelType.hospital), ['City Hospital']);

      await saveVisit('v2', 'p1', 'city  hospital ');
      expect(await values(LabelType.hospital), [
        'City Hospital',
      ]); // first spelling
      expect(
        (await db.doctorVisitsDao.byId('v2'))!.hospitalName,
        'city  hospital ',
      ); // the record keeps what was typed
    },
  );

  test('UT-LBL-01 an empty or too long value adds no label', () async {
    await repo.ensure(LabelType.doctor, '   ');
    await repo.ensure(LabelType.doctor, 'x' * (maxLabelLength + 1));
    expect(await values(LabelType.doctor), isEmpty);
    await repo.ensure(LabelType.doctor, 'x' * maxLabelLength);
    expect(await values(LabelType.doctor), hasLength(1));
  });

  test('UT-LBL-02 labels are shared by all profiles', () async {
    await addProfile(db, 'pa', name: 'Test A');
    await addProfile(db, 'pb', name: 'Test B');
    await saveVisit('v1', 'pa', 'City Hospital');
    // Profile B reads the same list: labels have no profile.
    expect(await values(LabelType.hospital), ['City Hospital']);
    await saveVisit('v2', 'pb', 'Other Clinic');
    expect(await values(LabelType.hospital), ['City Hospital', 'Other Clinic']);
  });

  test('UT-LBL-03 renaming a label does not change saved records', () async {
    await addProfile(db, 'p1');
    await saveVisit('v1', 'p1', 'City Hospital');
    final label = (await repo.watch(LabelType.hospital).first).single;

    expect(
      await repo.rename(label.id, 'City General'),
      LabelRenameResult.renamed,
    );
    expect(await values(LabelType.hospital), ['City General']);
    expect(
      (await db.doctorVisitsDao.byId('v1'))!.hospitalName,
      'City Hospital',
    );
  });

  test(
    'renaming to the name of another label of the kind is refused',
    () async {
      await repo.ensure(LabelType.hospital, 'City Hospital');
      await repo.ensure(LabelType.hospital, 'Other Clinic');
      final other = (await repo.watch(LabelType.hospital).first).last;
      expect(
        await repo.rename(other.id, ' city hospital '),
        LabelRenameResult.clash,
      );
      expect(await repo.rename(other.id, '  '), LabelRenameResult.invalid);
      expect(await repo.rename('missing', 'X'), LabelRenameResult.notFound);
      // The same name in another kind is fine.
      await repo.ensure(LabelType.doctor, 'Dr Test');
      final doctor = (await repo.watch(LabelType.doctor).first).single;
      expect(
        await repo.rename(doctor.id, 'City Hospital'),
        LabelRenameResult.renamed,
      );
    },
  );

  test(
    'UT-LBL-04 deleting a label keeps records and the value can return',
    () async {
      await addProfile(db, 'p1');
      await saveVisit('v1', 'p1', 'City Hospital');
      final label = (await repo.watch(LabelType.hospital).first).single;

      await repo.delete(label.id);
      expect(await values(LabelType.hospital), isEmpty);
      expect(
        (await db.doctorVisitsDao.byId('v1'))!.hospitalName,
        'City Hospital',
      );

      await saveVisit('v2', 'p1', 'City Hospital'); // typed again
      expect(await values(LabelType.hospital), ['City Hospital']);
    },
  );

  test('UT-LBL-05 each label kind has its own list', () async {
    await repo.ensure(LabelType.hospital, 'City Hospital');
    await repo.ensure(LabelType.doctor, 'Dr Test');
    await repo.ensure(LabelType.medicineName, 'Medicine A');
    await repo.ensure(LabelType.activity, 'Cycling');
    await repo.ensure(LabelType.symptomSection, 'Triggers');
    expect(await values(LabelType.hospital), ['City Hospital']);
    expect(await values(LabelType.doctor), ['Dr Test']);
    expect(await values(LabelType.medicineName), ['Medicine A']);
    expect(await values(LabelType.activity), ['Cycling']);
    expect(await values(LabelType.symptomSection), ['Triggers']);
    // The same text in two kinds is two labels.
    await repo.ensure(LabelType.doctor, 'City Hospital');
    expect(await values(LabelType.hospital), ['City Hospital']);
    expect(await values(LabelType.doctor), ['City Hospital', 'Dr Test']);
  });

  test('the lists come back A to Z', () async {
    for (final v in ['banana', 'Apple', 'cherry']) {
      await repo.ensure(LabelType.activity, v);
    }
    expect(await values(LabelType.activity), ['Apple', 'banana', 'cherry']);
  });
}
