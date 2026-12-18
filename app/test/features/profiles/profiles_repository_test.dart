import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/profiles/data/profiles_repository.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';

import '../../core/db/test_db.dart';

void main() {
  late TestDb testDb;
  late DriftProfilesRepository repo;

  setUp(() async {
    testDb = await TestDb.create();
    repo = DriftProfilesRepository(
      testDb.db,
      FakeClock(DateTime.utc(2026, 11, 17, 10)),
    );
  });
  tearDown(() => testDb.dispose());

  Future<String> add(String name) async {
    final result = await repo.create(ProfileInput(name: name));
    expect(result.outcome, ProfileSaveOutcome.saved);
    return result.id!;
  }

  test('the first profile becomes active, later ones do not', () async {
    final a = await add('Test A');
    await add('Test B');
    expect(await repo.watchActiveId().first, a);
    expect((await repo.watchActive().first).map((p) => p.name), [
      'Test A',
      'Test B',
    ]);
  });

  test('a name used by a profile that is not in the bin is refused', () async {
    await add('Test A');
    final again = await repo.create(const ProfileInput(name: 'test   a'));
    expect(again.outcome, ProfileSaveOutcome.nameTaken);
  });

  test('a name of a deleted profile can be used again', () async {
    final a = await add('Test A');
    await add('Test B');
    await repo.softDelete(a);
    final again = await repo.create(const ProfileInput(name: 'test a'));
    expect(again.outcome, ProfileSaveOutcome.saved);
  });

  test('update changes the fields and keeps its own name allowed', () async {
    final a = await add('Test A');
    final result = await repo.update(
      a,
      const ProfileInput(
        name: 'Test A',
        dateOfBirth: '1990-02-03',
        doctorNotes: 'none',
      ),
    );
    expect(result.outcome, ProfileSaveOutcome.saved);
    final stored = (await repo.byId(a))!;
    expect(stored.dateOfBirth, '1990-02-03');
    expect(stored.doctorNotes, 'none');
  });

  test('update to the name of another profile is refused', () async {
    await add('Test A');
    final b = await add('Test B');
    final result = await repo.update(b, const ProfileInput(name: 'Test A'));
    expect(result.outcome, ProfileSaveOutcome.nameTaken);
  });

  test(
    'deleting the active profile makes the oldest other one active',
    () async {
      final a = await add('Test A');
      final b = await add('Test B');
      await repo.softDelete(a);
      expect(await repo.watchActiveId().first, b);
      expect(await repo.byId(a), isNull);
    },
  );

  test('deleting the last profile leaves no active profile', () async {
    final a = await add('Test A');
    await repo.softDelete(a);
    expect(await repo.watchActiveId().first, isNull);
    expect(await repo.watchActive().first, isEmpty);
  });

  test('setActive switches and the stream follows', () async {
    await add('Test A');
    final b = await add('Test B');
    await repo.setActive(b);
    expect(await repo.watchActiveId().first, b);
  });
}
