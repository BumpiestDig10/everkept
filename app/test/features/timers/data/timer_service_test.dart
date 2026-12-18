import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/data/activities_repository.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/timers/data/timer_service.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/domain/timer_rules.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

void main() {
  late TestDb t;
  late TimerService service;
  late DriftActivitiesRepository activities;
  final zone = ZoneRef.iana('Asia/Kolkata');
  // 9:00 AM on 18 Nov 2026 in Asia/Kolkata.
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 3, 30));

  setUp(() async {
    clock.set(DateTime.utc(2026, 11, 18, 3, 30));
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    await addProfile(t.db, 'p2');
    service = TimerService(t.db, clock, () async => zone);
    activities = DriftActivitiesRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
  });
  tearDown(() => t.dispose());

  Future<int> count(String table) async =>
      (await t.db.customSelect('SELECT count(*) AS c FROM $table').getSingle())
          .read<int>('c');

  group('TimerService', () {
    test('UT-TIMER-01 start creates an ongoing record with a live start '
        '(activity and symptom)', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      final entry = (await activities.byId(id))!;
      expect(entry.content.isOngoing, isTrue);
      expect(entry.content.type, ActivityType.run);
      expect(entry.content.start!.kind, EventTimeKind.live);
      expect(entry.content.start!.localDate, '2026-11-18');
      expect(entry.content.start!.minute, 540);
      expect(entry.content.start!.tzId, 'Asia/Kolkata');
      expect(entry.content.end, isNull);

      final symptomId = await service.start(
        TimerRecordType.symptom,
        const TimerInput(
          profileId: 'p1',
          description: 'Headache',
          bodyArea: 'Forehead',
        ),
      );
      final row = (await t.db.symptomsDao.byId(symptomId))!;
      expect(row.isOngoing, isTrue);
      expect(row.description, 'Headache');
      expect(row.bodyArea, 'Forehead');
      expect(row.startKind, 'live');
      expect(row.endKind, isNull);
    });

    test('UT-TIMER-01 an "Other" timer keeps its name and adds the label '
        'once', () async {
      await service.start(
        TimerRecordType.activity,
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: 'Cycling',
        ),
      );
      final rows = await t.db
          .customSelect(
            "SELECT value FROM labels WHERE label_type = 'activity'",
          )
          .get();
      expect(rows.map((r) => r.read<String>('value')), ['Cycling']);
    });

    test('UT-TIMER-02 stop sets a live end and clears ongoing', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
      );
      clock.advance(const Duration(minutes: 34));
      expect(await service.stop(TimerRecordType.activity, id), isNotNull);
      final c = (await activities.byId(id))!.content;
      expect(c.isOngoing, isFalse);
      expect(c.end!.kind, EventTimeKind.live);
      expect(c.end!.minute, 574);
      expect(c.start!.minute, 540);
    });

    test('UT-TIMER-02 stop within the start minute ends one minute later, '
        'so the record stays valid', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1'),
      );
      clock.advance(const Duration(seconds: 20));
      await service.stop(TimerRecordType.activity, id);
      final c = (await activities.byId(id))!.content;
      expect(EventTime.isValidRange(c.start, c.end), isTrue);
      expect(c.end!.minute, 541);
    });

    test(
      'UT-TIMER-02 stop with a chosen end uses it, in its own zone',
      () async {
        final id = await service.start(
          TimerRecordType.activity,
          const TimerInput(profileId: 'p1'),
        );
        clock.advance(const Duration(hours: 7));
        final end = EventTime.approx(
          localDate: '2026-11-18',
          minute: 600,
          zone: zone,
        );
        await service.stop(TimerRecordType.activity, id, end: end);
        final c = (await activities.byId(id))!.content;
        expect(c.end, end);
        expect(c.isOngoing, isFalse);
      },
    );

    test('UT-TIMER-02 stop works for a symptom ("It went away now")', () async {
      final id = await service.start(
        TimerRecordType.symptom,
        const TimerInput(profileId: 'p1'),
      );
      clock.advance(const Duration(minutes: 5));
      expect(await service.stop(TimerRecordType.symptom, id), isNotNull);
      final row = (await t.db.symptomsDao.byId(id))!;
      expect(row.isOngoing, isFalse);
      expect(row.endKind, 'live');
      expect(row.endMinute, 545);
    });

    test('UT-TIMER-03 two timers can run at once and are listed oldest '
        'first, only for their profile', () async {
      final run = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      clock.advance(const Duration(minutes: 10));
      final symptom = await service.start(
        TimerRecordType.symptom,
        const TimerInput(profileId: 'p1', description: 'Cough'),
      );
      await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p2'),
      );
      final running = await service.watchRunning('p1').first;
      expect(running.map((r) => r.id), [run, symptom]);
      expect(running.first.recordType, TimerRecordType.activity);
      expect(running.first.activityType, ActivityType.run);
      expect(running.last.description, 'Cough');
    });

    test('UT-TIMER-03 a running record in the bin is not listed '
        '(EC-TIMER-05); the list follows Stop', () async {
      final a = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      final b = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
      );
      final seen = <List<String>>[];
      final sub = service
          .watchRunning('p1')
          .listen((list) => seen.add([for (final r in list) r.id]));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await service.stop(TimerRecordType.activity, a);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await activities.softDelete(b);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(seen.first.toSet(), {a, b});
      expect(seen, anyElement(equals([b])));
      expect(seen.last, isEmpty);
    });

    test('UT-TIMER-04 running more than 6 h flags "still going"; 5 h 59 '
        'does not', () {
      final start = EventTime.liveAt(
        utcMs: DateTime.utc(2026, 11, 18, 3, 30).millisecondsSinceEpoch,
        zone: zone,
      );
      int at(Duration d) =>
          DateTime.utc(2026, 11, 18, 3, 30).add(d).millisecondsSinceEpoch;
      expect(
        TimerRules.isStillGoing(
          start,
          at(const Duration(hours: 5, minutes: 59)),
        ),
        isFalse,
      );
      expect(
        TimerRules.isStillGoing(start, at(const Duration(hours: 6))),
        isFalse,
      );
      expect(
        TimerRules.isStillGoing(
          start,
          at(const Duration(hours: 6, minutes: 1)),
        ),
        isTrue,
      );
      expect(
        TimerRules.elapsedMinutes(start, at(const Duration(minutes: 34))),
        34,
      );
      expect(
        TimerRules.elapsedMinutes(start, at(const Duration(seconds: -5))),
        0,
      );
    });

    test('UT-TIMER-05 stopping an already-stopped or missing record is a '
        'no-op', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1'),
      );
      clock.advance(const Duration(minutes: 3));
      expect(await service.stop(TimerRecordType.activity, id), isNotNull);
      final first = (await activities.byId(id))!.content.end;
      clock.advance(const Duration(minutes: 30));
      expect(await service.stop(TimerRecordType.activity, id), isNull);
      expect((await activities.byId(id))!.content.end, first);
      expect(await service.stop(TimerRecordType.activity, 'missing'), isNull);
      expect(await service.stop(TimerRecordType.symptom, 'missing'), isNull);
    });

    test('Q-49 restart drops the old start and keeps the timer running; a '
        'stopped or missing record is a no-op', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      clock.advance(const Duration(minutes: 25));
      final start = await service.restart(TimerRecordType.activity, id);
      expect(start, isNotNull);
      expect(start!.minute, 565);
      final c = (await activities.byId(id))!.content;
      expect(c.isOngoing, isTrue);
      expect(c.start, start);
      expect(c.end, isNull);

      await service.stop(TimerRecordType.activity, id);
      expect(await service.restart(TimerRecordType.activity, id), isNull);
      expect(await service.restart(TimerRecordType.symptom, 'missing'), isNull);
    });

    test('UT-TIMER-14 a second timer of a running kind is refused and '
        'creates nothing; other kinds, other profiles and the bin do not '
        'count', () async {
      final run = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      Future<void> expectRefused(TimerInput input, String runningId) async {
        final before = await count('activities');
        await expectLater(
          service.start(TimerRecordType.activity, input),
          throwsA(
            isA<ActivityAlreadyRunning>().having(
              (e) => e.runningId,
              'runningId',
              runningId,
            ),
          ),
        );
        expect(await count('activities'), before);
      }

      await expectRefused(
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
        run,
      );
      // A different type runs beside it.
      await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.exercise),
      );
      // Another profile does not count.
      await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p2', activityType: ActivityType.run),
      );
      // "Other": the same name (any case or spacing) is refused, another name
      // starts.
      final cycling = await service.start(
        TimerRecordType.activity,
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: 'Cycling',
        ),
      );
      await expectRefused(
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: ' cycling ',
        ),
        cycling,
      );
      await service.start(
        TimerRecordType.activity,
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: 'Swimming',
        ),
      );
      // A running timer in Recently deleted does not count.
      await activities.softDelete(run);
      await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      // After a Stop the kind can start again.
      await service.stop(TimerRecordType.activity, cycling);
      await service.start(
        TimerRecordType.activity,
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: 'Cycling',
        ),
      );
    });

    test('Q-49 a Stop that would make an exact duplicate ends one minute '
        'later', () async {
      // A stopped Run from 9:00 to 9:20 exists; a new timer started at 9:00 is
      // stopped at 9:20, which would be the same start and end.
      final first = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      clock.advance(const Duration(minutes: 20));
      await service.stop(TimerRecordType.activity, first);
      clock.set(DateTime.utc(2026, 11, 18, 3, 30));
      final second = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      clock.advance(const Duration(minutes: 20));
      await service.stop(TimerRecordType.activity, second);
      final a = (await activities.byId(first))!.content;
      final b = (await activities.byId(second))!.content;
      expect(a.end!.minute, 560);
      expect(b.end!.minute, 561);
    });

    test('UT-TIMER-10 "Stop it and start new" saves the stopped record and '
        'starts a new running one of the same type and name in one '
        'transaction', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: 'Cycling',
        ),
      );
      clock.advance(const Duration(minutes: 20));
      final old = (await activities.byId(id))!.content;
      final stopTime = TimerRules.liveEnd(
        start: old.start,
        nowMs: clock.now().millisecondsSinceEpoch,
        zone: zone,
      );
      final newId = await service.stopAndStartNew(
        TimerRecordType.activity,
        const TimerInput(
          profileId: 'p1',
          activityType: ActivityType.other,
          customName: 'Cycling',
        ),
        stoppedId: id,
        saveStopped: () async {
          await activities.update(
            id,
            ActivityInput(
              type: old.type,
              customName: old.customName,
              start: old.start,
              end: stopTime,
              notes: 'edited',
            ),
          );
        },
      );
      final stopped = (await activities.byId(id))!.content;
      expect(stopped.isOngoing, isFalse);
      expect(stopped.end, stopTime);
      expect(stopped.notes, 'edited');
      final fresh = (await activities.byId(newId))!.content;
      expect(fresh.isOngoing, isTrue);
      expect(fresh.type, ActivityType.other);
      expect(fresh.customName, 'Cycling');
      expect(fresh.notes, isNull);
      expect(fresh.start!.minute, 560);
      expect(newId, isNot(id));
    });

    test('UT-TIMER-10 a failure in the second write leaves the first record '
        'running and unchanged', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      clock.advance(const Duration(minutes: 20));
      final old = (await activities.byId(id))!.content;
      await expectLater(
        service.stopAndStartNew(
          TimerRecordType.activity,
          // A profile that does not exist: the second insert fails.
          const TimerInput(profileId: 'missing'),
          stoppedId: id,
          saveStopped: () async {
            await activities.update(
              id,
              ActivityInput(
                type: old.type,
                start: old.start,
                end: EventTime.approx(
                  localDate: '2026-11-18',
                  minute: 560,
                  zone: zone,
                ),
                notes: 'edited',
              ),
            );
          },
        ),
        throwsA(anything),
      );
      final after = (await activities.byId(id))!.content;
      expect(after.isOngoing, isTrue);
      expect(after.end, isNull);
      expect(after.notes, isNull);
      expect(await service.watchRunning('p1').first, hasLength(1));
    });

    test('UT-TIMER-11 a Stop in the start minute, or with the clock set '
        'back, ends one minute after the start; a later Stop ends at the '
        'current minute', () async {
      var next = 0;
      Future<int> endMinuteAfter(Duration move) async {
        // Each case is its own kind, so the one-timer-per-kind and
        // no-duplicate rules (Q-49) do not come into it.
        final id = await service.start(
          TimerRecordType.activity,
          TimerInput(
            profileId: 'p1',
            activityType: ActivityType.values[next++],
          ),
        );
        clock.advance(move);
        await service.stop(TimerRecordType.activity, id);
        clock.advance(-move);
        final c = (await activities.byId(id))!.content;
        expect(EventTime.isValidRange(c.start, c.end), isTrue);
        return c.end!.minute!;
      }

      expect(await endMinuteAfter(const Duration(seconds: 20)), 541);
      expect(await endMinuteAfter(const Duration(minutes: -5)), 541);
      expect(await endMinuteAfter(const Duration(minutes: 34)), 574);
    });

    test('UT-TIMER-12 "Stop it and start new" on a timer under one minute '
        'old erases it with its attachments (not in the bin) and starts the '
        'new one', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      await activities.update(
        id,
        ActivityInput(
          type: ActivityType.run,
          start: (await activities.byId(id))!.content.start,
          isOngoing: true,
        ),
        changes: AttachmentChanges(
          added: [
            PendingAttachment(
              id: 'x1',
              label: AttachmentLabel.other,
              fileName: 'a.jpg',
              mimeType: 'image/jpeg',
              bytes: Uint8List.fromList([1]),
              sha256Hex: 'ab' * 32,
              thumbnailJpeg: Uint8List.fromList([2]),
              widthPx: 1,
              heightPx: 1,
            ),
          ],
        ),
      );
      clock.advance(const Duration(seconds: 20));
      var saved = false;
      final newId = await service.stopAndStartNew(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
        stoppedId: id,
        saveStopped: () async => saved = true,
      );
      expect(saved, isFalse);
      expect(await activities.byId(id), isNull);
      expect(await count('attachments'), 0);
      expect(await count('attachment_data'), 0);
      expect(await count('activities'), 1);
      expect(
        await t.db
            .customSelect(
              'SELECT count(*) AS c FROM activities WHERE deleted_utc_ms IS NOT NULL',
            )
            .getSingle()
            .then((r) => r.read<int>('c')),
        0,
      );
      final fresh = (await activities.byId(newId))!.content;
      expect(fresh.isOngoing, isTrue);
      expect(fresh.type, ActivityType.run);
    });

    test('UT-TIMER-12 a failure in the second write leaves the young timer '
        'running and unchanged', () async {
      final id = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      );
      await expectLater(
        service.stopAndStartNew(
          TimerRecordType.activity,
          const TimerInput(profileId: 'missing'),
          stoppedId: id,
          saveStopped: () async {},
        ),
        throwsA(anything),
      );
      final after = (await activities.byId(id))!.content;
      expect(after.isOngoing, isTrue);
      expect(after.type, ActivityType.run);
    });

    test('UT-TIMER-13 cancelling watchRunning completes at once, with no '
        'writes and after writes (C-19)', () async {
      final quiet = service.watchRunning('p1').listen((_) {});
      await quiet.cancel().timeout(const Duration(seconds: 3));

      final busy = service.watchRunning('p1').listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await busy.cancel().timeout(const Duration(seconds: 3));
    });
  });
}
