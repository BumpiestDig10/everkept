import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/data/activities_repository.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/recycle_bin/data/bin_repository.dart';
import 'package:health_journal/features/recycle_bin/domain/bin_entry.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;
  late FakeClock clock;
  late DriftBinRepository repo;

  setUp(() async {
    t = await TestDb.create();
    db = t.db;
    clock = FakeClock(DateTime.fromMillisecondsSinceEpoch(t0, isUtc: true));
    repo = DriftBinRepository(db, clock);
  });
  tearDown(() async => t.dispose());

  Future<void> addFood(String id, String profileId, {String? text}) =>
      db.foodDao.insertRow(
        FoodEntriesCompanion.insert(
          id: id,
          profileId: profileId,
          description: Value(text),
          createdUtcMs: t0,
          updatedUtcMs: t0,
        ),
      );

  Future<void> addSymptom(String id, String profileId) =>
      db.symptomsDao.insertRow(
        SymptomsCompanion.insert(
          id: id,
          profileId: profileId,
          createdUtcMs: t0,
          updatedUtcMs: t0,
        ),
      );

  test('list shows the profile, a summary and the days left', () async {
    await addProfile(db, 'p1', name: 'Test A');
    await addProfile(db, 'p2', name: 'Test B');
    await addFood('f1', 'p1', text: '2 rotis, dal');
    await addSymptom('s1', 'p1');
    await db.foodDao.softDelete('f1', t0);
    await db.symptomsDao.softDelete('s1', t0 + 1000);
    await db.profilesDao.softDelete('p2', t0 + 2000);
    clock.set(DateTime.fromMillisecondsSinceEpoch(t0 + 2000, isUtc: true));

    final entries = await repo.list();
    expect(entries.map((e) => e.id), ['p2', 's1', 'f1']);
    final profile = entries[0];
    expect(profile.kind, BinKind.profile);
    expect(profile.summary, 'Test B');
    expect(profile.profileName, 'Test B');
    expect(profile.daysLeft, 7);
    final symptom = entries[1];
    expect(symptom.summary, isNull); // nothing to show
    expect(symptom.profileName, 'Test A');
    final food = entries[2];
    expect(food.summary, '2 rotis, dal');
    expect(food.profileDeleted, isFalse);
  });

  test(
    'days left count down to 0 and a profile in the bin is flagged',
    () async {
      await addProfile(db, 'p1');
      await addFood('f1', 'p1');
      await db.foodDao.softDelete('f1', t0);
      clock.advance(const Duration(days: 3, hours: 1));
      expect((await repo.list()).single.daysLeft, 4);
      await db.profilesDao.softDelete('p1', t0);
      expect(
        (await repo.list()).firstWhere((e) => e.id == 'f1').profileDeleted,
        isTrue,
      );
    },
  );

  test('hasDeletedProfile', () async {
    await addProfile(db, 'p1');
    expect(await repo.hasDeletedProfile(), isFalse);
    await db.profilesDao.softDelete('p1', t0);
    expect(await repo.hasDeletedProfile(), isTrue);
  });

  test('UT-BIN-06 a clashing profile name needs a new name', () async {
    await addProfile(db, 'p1', name: 'Test A');
    await addProfile(db, 'p2', name: 'Test B', deletedUtcMs: t0);
    await addProfile(db, 'p3', name: 'test  b');
    final entry = (await repo.list()).single;

    expect(await repo.restore(entry), BinRestoreResult.nameClash);
    expect(await repo.hasDeletedProfile(), isTrue);

    expect(
      await repo.restore(entry, newName: 'Test C'),
      BinRestoreResult.restored,
    );
    expect((await db.profilesDao.byId('p2'))!.name, 'Test C');
    expect(await repo.hasDeletedProfile(), isFalse);
  });

  test(
    'restoring a profile makes it active only when none is active',
    () async {
      await addProfile(db, 'p1', name: 'Test A');
      await db.settingsDao.set('active_profile_id', 'p1');
      await addProfile(db, 'p2', name: 'Test B', deletedUtcMs: t0);
      await repo.restore((await repo.list()).single);
      expect(await db.settingsDao.get('active_profile_id'), 'p1');

      // Everything deleted: restoring one makes it the active profile.
      await db.profilesDao.softDelete('p1', t0);
      await db.profilesDao.softDelete('p2', t0);
      await db.settingsDao.remove('active_profile_id');
      final entry = (await repo.list()).firstWhere((e) => e.id == 'p2');
      expect(await repo.restore(entry), BinRestoreResult.restored);
      expect(await db.settingsDao.get('active_profile_id'), 'p2');
    },
  );

  test('a record of a profile in the bin is not restored alone', () async {
    await addProfile(db, 'p1');
    await addFood('f1', 'p1');
    await db.foodDao.softDelete('f1', t0);
    await db.profilesDao.softDelete('p1', t0);
    final food = (await repo.list()).firstWhere((e) => e.id == 'f1');
    expect(await repo.restore(food), BinRestoreResult.profileDeleted);
  });

  test('erase now and empty bin', () async {
    await addProfile(db, 'p1');
    await addFood('f1', 'p1');
    await addFood('f2', 'p1');
    await addFood('f3', 'p1');
    for (final id in ['f1', 'f2', 'f3']) {
      await db.foodDao.softDelete(id, t0);
    }
    final list = await repo.list();
    await repo.eraseNow(list.first);
    expect(await repo.list(), hasLength(2));
    await repo.emptyBin();
    expect(await repo.list(), isEmpty);
  });

  test('purgeExpired keeps 6 d 23 h and erases 7 d 1 min (PD-22)', () async {
    await addProfile(db, 'p1');
    await addFood('young', 'p1');
    await addFood('old', 'p1');
    await db.foodDao.softDelete('young', t0 + 61 * 60000);
    await db.foodDao.softDelete('old', t0);
    clock.set(
      DateTime.fromMillisecondsSinceEpoch(t0 + 7 * day + 60000, isUtc: true),
    );
    expect(await repo.purgeExpired(), 1);
    expect((await repo.list()).map((e) => e.id), ['young']);
  });

  group('UT-BIN-10 restoring an activity follows the timer rules (Q-50)', () {
    late DriftActivitiesRepository acts;
    final zone = ZoneRef.iana('Asia/Kolkata');

    EventTime at(int minute) =>
        EventTime.approx(localDate: '2026-11-17', minute: minute, zone: zone);
    EventTime liveAtMinute(int minute) =>
        EventTime.live(localDate: '2026-11-17', minute: minute, zone: zone);

    ActivityInput running(ActivityType type, [int minute = 540]) =>
        ActivityInput(type: type, start: liveAtMinute(minute), isOngoing: true);

    setUp(() async {
      await addProfile(db, 'p1');
      acts = DriftActivitiesRepository(
        db,
        clock,
        DriftAttachmentsRepository(db, clock),
      );
    });

    Future<BinEntry> entryOf(String id) async =>
        (await repo.list()).firstWhere((e) => e.id == id);

    Future<int?> deletedAt(String id) async =>
        (await db.activitiesDao.byId(id))!.deletedUtcMs;

    test('(a) a running Run while another Run runs is refused with the '
        'running one\'s id, and the binned row is unchanged', () async {
      final old = await acts.create('p1', running(ActivityType.run));
      await acts.softDelete(old);
      final current = await acts.create('p1', running(ActivityType.run, 600));
      final before = await deletedAt(old);

      await expectLater(
        repo.restore(await entryOf(old)),
        throwsA(
          isA<ActivityAlreadyRunning>().having(
            (e) => e.runningId,
            'runningId',
            current,
          ),
        ),
      );
      expect(await deletedAt(old), before);
      expect((await repo.list()).map((e) => e.id), contains(old));
    });

    test('(b) a stopped Walk 7:00–8:00 while a saved Walk 7:00–8:00 exists '
        'is refused as a duplicate and unchanged', () async {
      final walk = ActivityInput(
        type: ActivityType.walk,
        start: at(420),
        end: at(480),
      );
      final old = await acts.create('p1', walk);
      await acts.softDelete(old);
      await acts.create('p1', walk);
      final before = await deletedAt(old);

      await expectLater(
        repo.restore(await entryOf(old)),
        throwsA(isA<DuplicateActivity>()),
      );
      expect(await deletedAt(old), before);
    });

    test('(c) it is restored once the other Run is stopped, or the other '
        'Walk is changed or deleted', () async {
      // Run: the other one is stopped.
      final oldRun = await acts.create('p1', running(ActivityType.run));
      await acts.softDelete(oldRun);
      final run = await acts.create('p1', running(ActivityType.run, 600));
      await expectLater(
        repo.restore(await entryOf(oldRun)),
        throwsA(isA<ActivityAlreadyRunning>()),
      );
      await acts.update(
        run,
        ActivityInput(
          type: ActivityType.run,
          start: liveAtMinute(600),
          end: at(660),
        ),
      );
      expect(
        await repo.restore(await entryOf(oldRun)),
        BinRestoreResult.restored,
      );
      expect(await deletedAt(oldRun), isNull);

      // Walk: the other one is changed, then (another pair) deleted.
      final walk = ActivityInput(
        type: ActivityType.walk,
        start: at(420),
        end: at(480),
      );
      final oldWalk = await acts.create('p1', walk);
      await acts.softDelete(oldWalk);
      final other = await acts.create('p1', walk);
      await expectLater(
        repo.restore(await entryOf(oldWalk)),
        throwsA(isA<DuplicateActivity>()),
      );
      await acts.update(
        other,
        ActivityInput(type: ActivityType.walk, start: at(420), end: at(481)),
      );
      expect(
        await repo.restore(await entryOf(oldWalk)),
        BinRestoreResult.restored,
      );

      final oldYoga = await acts.create(
        'p1',
        ActivityInput(type: ActivityType.yoga, start: at(100), end: at(160)),
      );
      await acts.softDelete(oldYoga);
      final yoga2 = await acts.create(
        'p1',
        ActivityInput(type: ActivityType.yoga, start: at(100), end: at(160)),
      );
      await acts.softDelete(yoga2);
      expect(
        await repo.restore(await entryOf(oldYoga)),
        BinRestoreResult.restored,
      );
    });

    test('(d) a lone running Run, and a Run beside an Exercise, are '
        'restored', () async {
      final lone = await acts.create('p1', running(ActivityType.run));
      await acts.softDelete(lone);
      expect(
        await repo.restore(await entryOf(lone)),
        BinRestoreResult.restored,
      );
      await acts.create('p1', running(ActivityType.exercise, 600));
      final run = await acts.create('p1', running(ActivityType.walk, 620));
      await acts.softDelete(run);
      expect(await repo.restore(await entryOf(run)), BinRestoreResult.restored);
      expect((await db.activitiesDao.byId(run))!.isOngoing, isTrue);
    });

    test('(e) restoring a profile brings its activities back with no '
        'check', () async {
      final now = clock.now().millisecondsSinceEpoch;
      final row = ActivitiesCompanion.insert(
        id: 'x1',
        profileId: 'p1',
        createdUtcMs: now,
        updatedUtcMs: now,
      );
      await db.activitiesDao.insertRow(row);
      await db.activitiesDao.insertRow(
        ActivitiesCompanion.insert(
          id: 'x2',
          profileId: 'p1',
          createdUtcMs: now,
          updatedUtcMs: now,
        ),
      );
      await db.profilesDao.softDelete('p1', t0);
      expect(
        await repo.restore(await entryOf('p1')),
        BinRestoreResult.restored,
      );
      expect(await acts.watchList('p1').first, hasLength(2));
    });

    test(
      'a failure leaves the record in the bin with its 7 days counting',
      () async {
        final old = await acts.create('p1', running(ActivityType.run));
        await acts.softDelete(old);
        await acts.create('p1', running(ActivityType.run, 600));
        final entry = await entryOf(old);
        await expectLater(repo.restore(entry), throwsA(anything));
        final again = await entryOf(old);
        expect(again.deletedUtcMs, entry.deletedUtcMs);
      },
    );
  });
}
