import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/db/daos/bin_dao.dart';

import 'seed.dart';
import 'test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;

  setUp(() async {
    t = await TestDb.create();
    db = t.db;
    await addProfile(db, 'p1');
  });
  tearDown(() async => t.dispose());

  test('UT-BIN-01 the bin lists records and profiles with days left', () async {
    await addProfile(db, 'p2', name: 'Second Person');
    await recordKinds[3].add(db, 'food-1', 'p1');
    await recordKinds[5].add(db, 'sym-1', 'p2');
    await recordKinds[3].softDelete(db, 'food-1', t0);
    await db.profilesDao.softDelete('p2', t0 + 1000);

    final items = await db.binDao.listDeleted();
    expect(items.map((i) => i.id), ['p2', 'food-1']);
    final profile = items.first;
    expect(profile.type, BinItemType.profile);
    expect(profile.profileDeleted, isTrue);
    expect(profile.daysLeft(t0 + 1000), 7);
    final food = items.last;
    expect(food.type, BinItemType.foodEntry);
    expect(food.profileId, 'p1');
    expect(food.profileDeleted, isFalse);
    expect(food.daysLeft(t0), 7);
    expect(food.daysLeft(t0 + 2 * day + 5), 5);
    expect(food.daysLeft(t0 + 6 * day + 23 * 3600000), 1);
    expect(food.daysLeft(t0 + 8 * day), 0);
    // A record that is still live is not listed, and the record of the
    // deleted profile is hidden from lists but not from the bin.
    expect(items.any((i) => i.id == 'sym-1'), isFalse);
  });

  test('UT-BIN-02 restore clears deleted_utc_ms', () async {
    await recordKinds[3].add(db, 'food-1', 'p1');
    await recordKinds[3].softDelete(db, 'food-1', t0);
    final result = await db.binDao.restore(
      BinItemType.foodEntry,
      'food-1',
      t0 + 5,
    );
    expect(result, RestoreResult.restored);
    final row = await db.foodDao.byId('food-1');
    expect(row!.deletedUtcMs, isNull);
    expect(row.updatedUtcMs, t0 + 5);
    expect(await db.binDao.listDeleted(), isEmpty);
    expect(
      await db.binDao.restore(BinItemType.foodEntry, 'food-1', t0),
      RestoreResult.notFound,
    );
  });

  test('UT-BIN-03 purge deletes items older than 7 days only', () async {
    await recordKinds[3].add(db, 'young', 'p1');
    await recordKinds[3].add(db, 'old', 'p1');
    await recordKinds[3].softDelete(db, 'young', t0 - (7 * day - 3600000));
    await recordKinds[3].softDelete(db, 'old', t0 - (7 * day + 60000));
    final erased = await db.binDao.purgeExpired(t0);
    expect(erased, 1);
    expect(await db.foodDao.byId('young'), isNotNull);
    expect(await db.foodDao.byId('old'), isNull);
    // Exactly 7 days is kept.
    await recordKinds[3].softDelete(db, 'young', t0 - 7 * day);
    expect(await db.binDao.purgeExpired(t0), 0);
  });

  test(
    'UT-BIN-04 purging a profile cascades to records and attachments',
    () async {
      for (final kind in recordKinds) {
        await kind.add(db, '${kind.ownerType}-1', 'p1');
        await addAttachment(
          db,
          'at-${kind.ownerType}',
          'p1',
          kind.ownerType,
          '${kind.ownerType}-1',
        );
      }
      await db.profilesDao.softDelete('p1', t0 - 8 * day);
      expect(await db.binDao.purgeExpired(t0), 1);
      expect(await db.profilesDao.byId('p1'), isNull);
      for (final kind in recordKinds) {
        expect(await kind.exists(db, '${kind.ownerType}-1'), isFalse);
      }
      final left = await db
          .customSelect('SELECT count(*) AS c FROM attachments')
          .getSingle();
      expect(left.read<int>('c'), 0);
      final data = await db
          .customSelect('SELECT count(*) AS c FROM attachment_data')
          .getSingle();
      expect(data.read<int>('c'), 0);
    },
  );

  test('purging an old record erases its attachments too', () async {
    await recordKinds[0].add(db, 'visit-1', 'p1');
    await addAttachment(db, 'at1', 'p1', 'doctor_visit', 'visit-1');
    await recordKinds[0].softDelete(db, 'visit-1', t0 - 9 * day);
    expect(await db.binDao.purgeExpired(t0), 1);
    expect(await db.attachmentsDao.byId('at1'), isNull);
    expect(await db.attachmentsDao.dataOf('at1'), isNull);
  });

  test(
    'UT-BIN-05 restoring a record whose profile is deleted is refused',
    () async {
      await recordKinds[3].add(db, 'food-1', 'p1');
      await recordKinds[3].softDelete(db, 'food-1', t0);
      await db.profilesDao.softDelete('p1', t0);
      expect(
        await db.binDao.restore(BinItemType.foodEntry, 'food-1', t0),
        RestoreResult.profileDeleted,
      );
      expect((await db.foodDao.byId('food-1'))!.deletedUtcMs, t0);
      // Restoring the profile first allows it.
      expect(
        await db.binDao.restore(BinItemType.profile, 'p1', t0),
        RestoreResult.restored,
      );
      expect(
        await db.binDao.restore(BinItemType.foodEntry, 'food-1', t0),
        RestoreResult.restored,
      );
    },
  );

  test('restoring a profile whose name is used asks for a new name', () async {
    await db.profilesDao.softDelete('p1', t0);
    await addProfile(db, 'p2');
    expect(
      await db.binDao.restore(BinItemType.profile, 'p1', t0),
      RestoreResult.nameClash,
    );
    expect(
      await db.binDao.restore(
        BinItemType.profile,
        'p1',
        t0,
        newName: ' TEST person',
      ),
      RestoreResult.nameClash,
    );
    expect(
      await db.binDao.restore(
        BinItemType.profile,
        'p1',
        t0,
        newName: 'Other Name',
      ),
      RestoreResult.restored,
    );
    final row = await db.profilesDao.byId('p1');
    expect(row!.name, 'Other Name');
    expect(row.nameNorm, 'other name');
    expect(row.deletedUtcMs, isNull);
  });

  test('erase now and empty bin remove items for good', () async {
    await recordKinds[3].add(db, 'food-1', 'p1');
    await recordKinds[5].add(db, 'sym-1', 'p1');
    await addAttachment(db, 'at1', 'p1', 'symptom', 'sym-1');
    await recordKinds[3].softDelete(db, 'food-1', t0);
    await recordKinds[5].softDelete(db, 'sym-1', t0);
    await db.binDao.eraseNow(BinItemType.foodEntry, 'food-1');
    expect(await db.foodDao.byId('food-1'), isNull);
    expect(await db.binDao.emptyBin(), 1);
    expect(await db.symptomsDao.byId('sym-1'), isNull);
    expect(await db.attachmentsDao.byId('at1'), isNull);
    expect(await db.binDao.listDeleted(), isEmpty);
    // A live row is never erased by "erase now".
    await recordKinds[3].add(db, 'food-2', 'p1');
    await db.binDao.eraseNow(BinItemType.foodEntry, 'food-2');
    expect(await db.foodDao.byId('food-2'), isNotNull);
  });

  group('UT-BIN-08 live queries see bin actions (REG-MT-PROF-05-1)', () {
    // Drift batches table changes; give the streams time to deliver.
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 80));

    test('restoring a profile makes the profile stream emit it', () async {
      await addProfile(db, 'p2', name: 'Second Person', deletedUtcMs: t0);
      final seen = <List<String>>[];
      final sub = db.profilesDao.watchActive().listen(
        (rows) => seen.add([for (final r in rows) r.id]),
      );
      addTearDown(sub.cancel);
      await settle();
      expect(seen.last, ['p1']);

      await db.binDao.restore(BinItemType.profile, 'p2', t0 + 1);
      await settle();
      expect(seen.last, ['p1', 'p2']);
    });

    test('restoring a record makes its own table stream emit it', () async {
      await recordKinds[3].add(db, 'food-1', 'p1');
      await recordKinds[3].softDelete(db, 'food-1', t0);
      final seen = <int>[];
      final sub = db
          .select(db.foodEntries)
          .watch()
          .listen(
            (rows) =>
                seen.add(rows.where((r) => r.deletedUtcMs == null).length),
          );
      addTearDown(sub.cancel);
      await settle();
      expect(seen.last, 0);

      await db.binDao.restore(BinItemType.foodEntry, 'food-1', t0 + 1);
      await settle();
      expect(seen.last, 1);
    });

    test(
      'erase now of a profile updates the profile and record streams',
      () async {
        await addProfile(db, 'p2', name: 'Second Person');
        await recordKinds[3].add(db, 'food-2', 'p2');
        await db.profilesDao.softDelete('p2', t0);
        final profiles = <int>[];
        final foods = <int>[];
        final a = db
            .select(db.profiles)
            .watch()
            .listen((r) => profiles.add(r.length));
        final b = db
            .select(db.foodEntries)
            .watch()
            .listen((r) => foods.add(r.length));
        addTearDown(a.cancel);
        addTearDown(b.cancel);
        await settle();
        expect(profiles.last, 2);
        expect(foods.last, 1);

        await db.binDao.eraseNow(BinItemType.profile, 'p2');
        await settle();
        expect(profiles.last, 1);
        expect(foods.last, 0); // the cascade is seen too
      },
    );

    test('the purge updates the profile and record streams', () async {
      await addProfile(db, 'p2', name: 'Second Person');
      await recordKinds[3].add(db, 'food-2', 'p2');
      await recordKinds[3].add(db, 'food-1', 'p1');
      await recordKinds[3].softDelete(db, 'food-1', t0);
      await db.profilesDao.softDelete('p2', t0);
      final profiles = <int>[];
      final foods = <int>[];
      final a = db
          .select(db.profiles)
          .watch()
          .listen((r) => profiles.add(r.length));
      final b = db
          .select(db.foodEntries)
          .watch()
          .listen((r) => foods.add(r.length));
      addTearDown(a.cancel);
      addTearDown(b.cancel);
      await settle();
      expect((profiles.last, foods.last), (2, 2));

      expect(await db.binDao.purgeDeletedBefore(t0 + 1), 2);
      await settle();
      expect((profiles.last, foods.last), (1, 0));
    });
  });

  group('UT-BIN-07 the purge erases one item per transaction (Q-32)', () {
    const old = -9 * day;

    /// Attachments whose owner record is gone.
    Future<int> orphans() async {
      final row = await db.customSelect('''
        SELECT count(*) AS c FROM attachments a WHERE
          (a.owner_type = 'doctor_visit' AND NOT EXISTS (SELECT 1 FROM doctor_visits r WHERE r.id = a.owner_id)) OR
          (a.owner_type = 'medicine' AND NOT EXISTS (SELECT 1 FROM medicines r WHERE r.id = a.owner_id)) OR
          (a.owner_type = 'food_entry' AND NOT EXISTS (SELECT 1 FROM food_entries r WHERE r.id = a.owner_id)) OR
          (a.owner_type = 'symptom' AND NOT EXISTS (SELECT 1 FROM symptoms r WHERE r.id = a.owner_id))
      ''').getSingle();
      return row.read<int>('c');
    }

    Future<void> failOn(String table, String id) => db.customStatement(
      "CREATE TRIGGER inject_failure BEFORE DELETE ON $table "
      "WHEN old.id = '$id' BEGIN SELECT RAISE(ABORT, 'injected failure'); END;",
    );

    Future<void> stopFailing() =>
        db.customStatement('DROP TRIGGER inject_failure;');

    Future<void> addFood(
      String id, {
      String profile = 'p1',
      int? deleted,
    }) async {
      await recordKinds[3].add(db, id, profile);
      await addAttachment(db, 'at-$id', profile, 'food_entry', id);
      if (deleted != null) await recordKinds[3].softDelete(db, id, deleted);
    }

    test('a failure while erasing the 3rd item leaves the first two gone '
        'completely and every other item whole in the bin', () async {
      for (final id in ['f1', 'f2', 'f3', 'f4', 'f5']) {
        await addFood(id, deleted: t0 + old);
      }
      await failOn('food_entries', 'f3');
      await expectLater(db.binDao.purgeExpired(t0), throwsA(anything));

      for (final id in ['f1', 'f2']) {
        expect(await db.foodDao.byId(id), isNull, reason: id);
        expect(await db.attachmentsDao.byId('at-$id'), isNull, reason: id);
        expect(await db.attachmentsDao.dataOf('at-$id'), isNull, reason: id);
        expect(await db.attachmentsDao.thumbnailOf('at-$id'), isNull);
      }
      for (final id in ['f3', 'f4', 'f5']) {
        final row = await db.foodDao.byId(id);
        expect(row, isNotNull, reason: id);
        expect(row!.deletedUtcMs, isNotNull, reason: 'still in the bin');
        expect(await db.attachmentsDao.byId('at-$id'), isNotNull, reason: id);
        expect(await db.attachmentsDao.dataOf('at-$id'), isNotNull, reason: id);
      }
      expect(await orphans(), 0);
      expect((await db.binDao.listDeleted()).map((i) => i.id), hasLength(3));

      // The next purge finishes the rest: the bin only got smaller.
      await stopFailing();
      expect(await db.binDao.purgeExpired(t0), 3);
      expect(await db.binDao.listDeleted(), isEmpty);
      expect(await orphans(), 0);
    });

    test(
      'items of different kinds go one by one, records before profiles',
      () async {
        await recordKinds[0].add(db, 'v1', 'p1');
        await addAttachment(db, 'at-v1', 'p1', 'doctor_visit', 'v1');
        await recordKinds[1].add(db, 'm1', 'p1');
        await addAttachment(db, 'at-m1', 'p1', 'medicine', 'm1');
        await addFood('f1');
        await addFood('f2');
        for (final (kind, id) in [(0, 'v1'), (1, 'm1'), (3, 'f1'), (3, 'f2')]) {
          await recordKinds[kind].softDelete(db, id, t0 + old);
        }
        // The 3rd item is f1: the visit and the medicine are gone, f1 and f2
        // are whole.
        await failOn('food_entries', 'f1');
        await expectLater(db.binDao.purgeExpired(t0), throwsA(anything));
        expect(await recordKinds[0].exists(db, 'v1'), isFalse);
        expect(await recordKinds[1].exists(db, 'm1'), isFalse);
        expect(await db.attachmentsDao.byId('at-v1'), isNull);
        expect(await db.attachmentsDao.byId('at-m1'), isNull);
        expect(await db.foodDao.byId('f1'), isNotNull);
        expect(await db.foodDao.byId('f2'), isNotNull);
        expect(await db.attachmentsDao.byId('at-f1'), isNotNull);
        expect(await orphans(), 0);
      },
    );

    test(
      'a deleted profile: its records one by one, the profile row last',
      () async {
        await addProfile(db, 'p2', name: 'Second Person');
        for (final id in ['a1', 'a2', 'a3']) {
          await addFood(id, profile: 'p2'); // live records of the profile
        }
        await recordKinds[5].add(db, 'sym-1', 'p2');
        await addAttachment(db, 'at-sym-1', 'p2', 'symptom', 'sym-1');
        await db.profilesDao.softDelete('p2', t0 + old);

        await failOn('food_entries', 'a2');
        await expectLater(db.binDao.purgeExpired(t0), throwsA(anything));
        // a1 is gone with its attachment, the rest and the profile are whole.
        expect(await db.foodDao.byId('a1'), isNull);
        expect(await db.attachmentsDao.byId('at-a1'), isNull);
        for (final id in ['a2', 'a3']) {
          expect(await db.foodDao.byId(id), isNotNull);
          expect(await db.attachmentsDao.byId('at-$id'), isNotNull);
        }
        expect(await db.profilesDao.byId('p2'), isNotNull);
        expect(await orphans(), 0);

        await stopFailing();
        expect(await db.binDao.purgeExpired(t0), 1);
        expect(await db.profilesDao.byId('p2'), isNull);
        expect(await db.attachmentsDao.byId('at-sym-1'), isNull);
        expect(await orphans(), 0);
        expect(await db.profilesDao.byId('p1'), isNotNull);
      },
    );

    test('a failure on the profile row itself leaves an empty profile in the '
        'bin, nothing half-erased', () async {
      await addProfile(db, 'p2', name: 'Second Person');
      await addFood('a1', profile: 'p2');
      await db.profilesDao.softDelete('p2', t0 + old);
      await failOn('profiles', 'p2');
      await expectLater(db.binDao.purgeExpired(t0), throwsA(anything));
      expect(await db.foodDao.byId('a1'), isNull);
      expect(await db.attachmentsDao.byId('at-a1'), isNull);
      final profile = await db.profilesDao.byId('p2');
      expect(profile!.deletedUtcMs, isNotNull);
      await stopFailing();
      expect(await db.binDao.purgeExpired(t0), 1);
      expect(await db.profilesDao.byId('p2'), isNull);
    });

    test('Empty bin uses the same per-item erase and keeps what is not in '
        'the bin', () async {
      await addFood('gone', deleted: t0);
      await addFood('kept');
      expect(await db.binDao.emptyBin(), 1);
      expect(await db.foodDao.byId('gone'), isNull);
      expect(await db.attachmentsDao.byId('at-gone'), isNull);
      expect(await db.foodDao.byId('kept'), isNotNull);
      expect(await db.attachmentsDao.byId('at-kept'), isNotNull);
    });
  });

  group('UT-BIN-09 a restore during the purge is never undone (Q-37)', () {
    const old = -9 * day;

    Future<void> addFood(
      String id, {
      String profile = 'p1',
      int? deleted,
    }) async {
      await recordKinds[3].add(db, id, profile);
      await addAttachment(db, 'at-$id', profile, 'food_entry', id);
      if (deleted != null) await recordKinds[3].softDelete(db, id, deleted);
    }

    /// A trigger that runs inside the transaction that erases [onDeleting] of
    /// [table]: the "user" restores something right then, before the purge
    /// reaches the next item.
    Future<void> restoreWhenErasing(
      String table,
      String onDeleting,
      String restoreSql,
    ) => db.customStatement(
      "CREATE TRIGGER user_restores AFTER DELETE ON $table "
      "WHEN old.id = '$onDeleting' BEGIN $restoreSql; END;",
    );

    test('(a) a deleted record restored before its turn stays, with its '
        'attachments, and is not counted', () async {
      for (final id in ['f1', 'f2', 'f3']) {
        await addFood(id, deleted: t0 + old);
      }
      await restoreWhenErasing(
        'food_entries',
        'f1',
        "UPDATE food_entries SET deleted_utc_ms = NULL WHERE id = 'f2'",
      );
      expect(await db.binDao.purgeExpired(t0), 2);
      expect(await db.foodDao.byId('f1'), isNull);
      expect(await db.foodDao.byId('f3'), isNull);
      final kept = await db.foodDao.byId('f2');
      expect(kept, isNotNull);
      expect(kept!.deletedUtcMs, isNull, reason: 'still restored');
      expect(await db.attachmentsDao.byId('at-f2'), isNotNull);
      expect(await db.attachmentsDao.dataOf('at-f2'), isNotNull);
      expect(await db.binDao.listDeleted(), isEmpty);
    });

    test('(b) a profile restored after some of its records were erased keeps '
        'its row and every record not yet erased', () async {
      await addProfile(db, 'p2', name: 'Second Person');
      for (final id in ['a1', 'a2', 'a3']) {
        await addFood(id, profile: 'p2');
      }
      await recordKinds[5].add(db, 'sym-1', 'p2');
      await addAttachment(db, 'at-sym-1', 'p2', 'symptom', 'sym-1');
      await db.profilesDao.softDelete('p2', t0 + old);
      await restoreWhenErasing(
        'food_entries',
        'a1',
        "UPDATE profiles SET deleted_utc_ms = NULL WHERE id = 'p2'",
      );

      expect(await db.binDao.purgeExpired(t0), 0);
      expect(await db.foodDao.byId('a1'), isNull);
      expect(await db.attachmentsDao.byId('at-a1'), isNull);
      for (final id in ['a2', 'a3']) {
        expect(await db.foodDao.byId(id), isNotNull, reason: id);
        expect(await db.attachmentsDao.byId('at-$id'), isNotNull, reason: id);
      }
      expect(await recordKinds[5].exists(db, 'sym-1'), isTrue);
      expect(await db.attachmentsDao.byId('at-sym-1'), isNotNull);
      final profile = await db.profilesDao.byId('p2');
      expect(profile, isNotNull);
      expect(profile!.deletedUtcMs, isNull);
      expect(await db.binDao.listDeleted(), isEmpty);
    });

    test('(c) a profile restored after its last record was erased keeps its '
        'row', () async {
      await addProfile(db, 'p2', name: 'Second Person');
      await addFood('a1', profile: 'p2');
      await db.profilesDao.softDelete('p2', t0 + old);
      await restoreWhenErasing(
        'food_entries',
        'a1',
        "UPDATE profiles SET deleted_utc_ms = NULL WHERE id = 'p2'",
      );
      expect(await db.binDao.purgeExpired(t0), 0);
      expect(await db.foodDao.byId('a1'), isNull);
      final profile = await db.profilesDao.byId('p2');
      expect(profile!.deletedUtcMs, isNull);
    });

    test('(d) a profile that stays deleted is still erased with everything, '
        'and counted once', () async {
      await addProfile(db, 'p2', name: 'Second Person');
      await addFood('a1', profile: 'p2');
      await addFood('a2', profile: 'p2', deleted: t0 + old);
      await db.profilesDao.softDelete('p2', t0 + old);
      // a2 (a deleted record) and the profile: two items; a1 goes with it.
      expect(await db.binDao.purgeExpired(t0), 2);
      expect(await db.profilesDao.byId('p2'), isNull);
      expect(await db.foodDao.byId('a1'), isNull);
      expect(await db.attachmentsDao.byId('at-a1'), isNull);
      expect(await db.attachmentsDao.byId('at-a2'), isNull);
    });

    test('(e) an item deleted after the cutoff is left alone', () async {
      await addFood('new', deleted: t0 - day);
      expect(await db.binDao.purgeExpired(t0), 0);
      expect(await db.foodDao.byId('new'), isNotNull);
    });
  });
}
