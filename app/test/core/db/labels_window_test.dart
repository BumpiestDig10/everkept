import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/db/norm.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';

import 'seed.dart';
import 'test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;

  setUpAll(initTimeZoneDatabase);
  setUp(() async {
    t = await TestDb.create();
    db = t.db;
    await addProfile(db, 'p1');
  });
  tearDown(() async => t.dispose());

  test('normalize trims, lower-cases and collapses spaces', () {
    expect(normalize('  City   HOSPITAL '), 'city hospital');
    expect(normalize(''), '');
  });

  test('labels: same normalised value keeps the first spelling', () async {
    final first = await db.labelsDao.upsert(
      id: 'l1',
      type: 'hospital',
      value: 'City Hospital',
      nowMs: t0,
    );
    final second = await db.labelsDao.upsert(
      id: 'l2',
      type: 'hospital',
      value: 'city  hospital ',
      nowMs: t0,
    );
    expect(second!.id, first!.id);
    expect(second.value, 'City Hospital');
    expect(
      await db.labelsDao.upsert(
        id: 'l3',
        type: 'doctor',
        value: '  ',
        nowMs: t0,
      ),
      isNull,
    );
    // The same text can exist under another type.
    final doctor = await db.labelsDao.upsert(
      id: 'l4',
      type: 'doctor',
      value: 'City Hospital',
      nowMs: t0,
    );
    expect(doctor!.id, 'l4');
    expect((await db.labelsDao.listByType('hospital')).length, 1);
    expect((await db.labelsDao.listByType('doctor')).length, 1);
  });

  test(
    'labels: list is A-Z, rename refuses a clash, delete is for good',
    () async {
      for (final (i, v) in ['b clinic', 'A Clinic', 'c clinic'].indexed) {
        await db.labelsDao.upsert(
          id: 'l$i',
          type: 'hospital',
          value: v,
          nowMs: t0,
        );
      }
      expect((await db.labelsDao.listByType('hospital')).map((l) => l.value), [
        'A Clinic',
        'b clinic',
        'c clinic',
      ]);
      expect(await db.labelsDao.rename('l0', ' A  CLINIC', t0), isFalse);
      expect(await db.labelsDao.rename('l0', 'Z Clinic', t0), isTrue);
      expect(await db.labelsDao.rename('l0', '  ', t0), isFalse);
      expect(await db.labelsDao.rename('nope', 'x', t0), isFalse);
      await db.labelsDao.deleteById('l0');
      expect((await db.labelsDao.listByType('hospital')).length, 2);
    },
  );

  test('UT-DB-13 listInWindow: one case per rule (activities)', () async {
    final zone = ZoneRef.iana('Asia/Kolkata');
    EventTime at(String date, int minute) =>
        EventTime.approx(localDate: date, minute: minute, zone: zone);

    Future<void> add(
      String id, {
      EventTime? start,
      EventTime? end,
      int created = t0,
      int? deleted,
    }) => db.activitiesDao.insertRow(
      ActivitiesCompanion.insert(
        id: id,
        profileId: 'p1',
        createdUtcMs: created,
        updatedUtcMs: created,
        deletedUtcMs: Value(deleted),
        startKind: Value(start?.kind.key),
        startLocalDate: Value(start?.localDate),
        startMinute: Value(start?.minute),
        startBucket: Value(start?.bucket?.key),
        startTzId: Value(start?.tzId),
        startUtcOffsetMin: Value(start?.utcOffsetMin),
        startSortUtcMs: Value(start?.sortUtcMs),
        endKind: Value(end?.kind.key),
        endLocalDate: Value(end?.localDate),
        endMinute: Value(end?.minute),
        endBucket: Value(end?.bucket?.key),
        endTzId: Value(end?.tzId),
        endUtcOffsetMin: Value(end?.utcOffsetMin),
        endSortUtcMs: Value(end?.sortUtcMs),
      ),
    );

    final dayStart = at('2026-11-15', 0).sortUtcMs!;
    final dayEnd = at('2026-11-15', 1439).sortUtcMs!;
    await add('inside', start: at('2026-11-15', 600));
    await add('before', start: at('2026-11-10', 600));
    await add('end-only', end: at('2026-11-15', 900));
    await add(
      'spans',
      start: at('2026-11-14', 600),
      end: at('2026-11-16', 600),
    );
    await add(
      'date-only',
      start: EventTime.dateOnly(localDate: '2026-11-15', zone: zone),
    );
    await add('untimed-in', created: dayStart + 1000);
    await add('untimed-out', created: dayStart - 10 * day);
    await add('in-bin', start: at('2026-11-15', 700), deleted: t0);

    final ids = (await db.activitiesDao.listInWindow(
      'p1',
      fromUtcMs: dayStart,
      toUtcMs: dayEnd,
      fromDate: '2026-11-15',
      toDate: '2026-11-15',
    )).map((r) => r.id).toSet();
    expect(ids, {'inside', 'end-only', 'spans', 'date-only', 'untimed-in'});
  });

  test('the EventTime columns round-trip through the database', () async {
    final zone = ZoneRef.iana('America/New_York');
    final start = EventTime.approx(
      localDate: '2026-11-01',
      minute: 90,
      zone: zone,
    );
    await db.symptomsDao.insertRow(
      SymptomsCompanion.insert(
        id: 's1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
        startKind: Value(start.kind.key),
        startLocalDate: Value(start.localDate),
        startMinute: Value(start.minute),
        startTzId: Value(start.tzId),
        startUtcOffsetMin: Value(start.utcOffsetMin),
        startSortUtcMs: Value(start.sortUtcMs),
      ),
    );
    final row = (await db.symptomsDao.byId('s1'))!;
    final back = EventTime.fromColumns(
      kind: row.startKind,
      localDate: row.startLocalDate,
      minute: row.startMinute,
      bucket: row.startBucket,
      tzId: row.startTzId,
      utcOffsetMin: row.startUtcOffsetMin,
      sortUtcMs: row.startSortUtcMs,
    );
    expect(back, start);
    expect(
      EventTime.fromColumns(
        kind: row.endKind,
        localDate: row.endLocalDate,
        minute: row.endMinute,
        bucket: row.endBucket,
        tzId: row.endTzId,
        utcOffsetMin: row.endUtcOffsetMin,
        sortUtcMs: row.endSortUtcMs,
      ),
      isNull,
    );
  });

  test('UT-DB-13 listInWindow: a deleted profile and the other DAOs', () async {
    await addProfile(db, 'p2', name: 'Second Person');
    await db.foodDao.insertRow(
      FoodEntriesCompanion.insert(
        id: 'f-p1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    );
    await db.dosesDao.insertRow(
      MedicineDosesCompanion.insert(
        id: 'd-p1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    );
    await db.doctorVisitsDao.insertRow(
      DoctorVisitsCompanion.insert(
        id: 'v-p1',
        profileId: 'p1',
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    );
    Future<List<String>> ids() async {
      Future<List<String>> run(
        Future<List<dynamic>> Function(String, int, int, String, String) f,
      ) async => (await f(
        'p1',
        t0 - 1,
        t0 + 1,
        '2026-11-15',
        '2026-11-15',
      )).map((r) => r.id as String).toList();
      return [
        ...await run(
          (p, a, b, c, d) => db.foodDao.listInWindow(
            p,
            fromUtcMs: a,
            toUtcMs: b,
            fromDate: c,
            toDate: d,
          ),
        ),
        ...await run(
          (p, a, b, c, d) => db.dosesDao.listInWindow(
            p,
            fromUtcMs: a,
            toUtcMs: b,
            fromDate: c,
            toDate: d,
          ),
        ),
        ...await run(
          (p, a, b, c, d) => db.doctorVisitsDao.listInWindow(
            p,
            fromUtcMs: a,
            toUtcMs: b,
            fromDate: c,
            toDate: d,
          ),
        ),
      ];
    }

    expect(await ids(), ['f-p1', 'd-p1', 'v-p1']);
    await db.profilesDao.softDelete('p1', t0);
    expect(await ids(), isEmpty);
  });

  group('UT-DB-13 symptoms with timed entries', () {
    final zone = ZoneRef.iana('Asia/Kolkata');
    EventTime at(String date, int minute) =>
        EventTime.approx(localDate: date, minute: minute, zone: zone);

    Future<void> symptom(String id, {EventTime? start, int? created}) =>
        db.symptomsDao.insertRow(
          SymptomsCompanion.insert(
            id: id,
            profileId: 'p1',
            createdUtcMs: created ?? t0 - 30 * day,
            updatedUtcMs: t0,
            startKind: Value(start?.kind.key),
            startLocalDate: Value(start?.localDate),
            startMinute: Value(start?.minute),
            startTzId: Value(start?.tzId),
            startUtcOffsetMin: Value(start?.utcOffsetMin),
            startSortUtcMs: Value(start?.sortUtcMs),
          ),
        );

    Future<void> entry(String id, String symptomId, EventTime? time) =>
        db.symptomsDao.replaceChildren(
          symptomId,
          sections: const [],
          entries: [
            SymptomEntriesCompanion.insert(
              id: id,
              symptomId: symptomId,
              entryKind: 'remedy',
              description: const Value('rest'),
              startKind: Value(time?.kind.key),
              startLocalDate: Value(time?.localDate),
              startMinute: Value(time?.minute),
              startTzId: Value(time?.tzId),
              startUtcOffsetMin: Value(time?.utcOffsetMin),
              startSortUtcMs: Value(time?.sortUtcMs),
            ),
          ],
        );

    Future<Set<String>> window() async => (await db.symptomsDao.listInWindow(
      'p1',
      fromUtcMs: at('2026-11-15', 0).sortUtcMs!,
      toUtcMs: at('2026-11-15', 1439).sortUtcMs!,
      fromDate: '2026-11-15',
      toDate: '2026-11-15',
    )).map((r) => r.id).toSet();

    test(
      'started 3 days before with no end: returned for a timed entry inside',
      () async {
        await symptom('early', start: at('2026-11-12', 600));
        await entry('e1', 'early', at('2026-11-15', 700));
        await symptom('early-out', start: at('2026-11-12', 600));
        await entry('e2', 'early-out', at('2026-11-12', 700));
        await symptom('early-untimed-entry', start: at('2026-11-12', 600));
        await entry('e3', 'early-untimed-entry', null);
        expect(await window(), {'early'});
      },
    );

    test(
      'a symptom with no times at all is returned for a timed entry inside',
      () async {
        await symptom('untimed');
        await entry('e1', 'untimed', at('2026-11-15', 700));
        await symptom('untimed-out');
        await entry('e2', 'untimed-out', at('2026-10-01', 700));
        expect(await window(), {'untimed'});
      },
    );

    test('an entry with only a date in the date range counts', () async {
      await symptom('s');
      await entry(
        'e1',
        's',
        EventTime.dateOnly(localDate: '2026-11-15', zone: zone),
      );
      expect(await window(), {'s'});
    });
  });
}
