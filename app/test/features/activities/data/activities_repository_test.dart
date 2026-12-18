import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/data/activities_repository.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

PendingAttachment _pending(String id, {String name = 'run.jpg'}) =>
    PendingAttachment(
      id: id,
      label: AttachmentLabel.other,
      fileName: name,
      mimeType: 'image/jpeg',
      bytes: Uint8List.fromList([1, 2, 3]),
      sha256Hex: 'ab' * 32,
      thumbnailJpeg: Uint8List.fromList([9]),
      widthPx: 10,
      heightPx: 10,
    );

void main() {
  late TestDb t;
  late DriftActivitiesRepository repo;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 12));

  EventTime at(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    repo = DriftActivitiesRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
  });
  tearDown(() => t.dispose());

  Future<int> count(String table) async =>
      (await t.db.customSelect('SELECT count(*) AS c FROM $table').getSingle())
          .read<int>('c');

  Future<List<String>> labels() async => [
    for (final row
        in await t.db
            .customSelect(
              "SELECT value FROM labels WHERE label_type = 'activity' "
              'ORDER BY value',
            )
            .get())
      row.read<String>('value'),
  ];

  group('ActivitiesRepository', () {
    test('UT-REPO-10 an activity is saved and loaded with its fields, '
        'times and attachments', () async {
      final id = await repo.create(
        'p1',
        ActivityInput(
          type: ActivityType.run,
          notes: 'Morning run',
          start: at('2026-11-17', 540),
          end: EventTime.bucket(
            localDate: '2026-11-17',
            bucket: TimeBucket.morning,
            zone: zone,
          ),
        ),
        changes: AttachmentChanges(added: [_pending('a1'), _pending('a2')]),
      );

      final entry = (await repo.byId(id))!;
      expect(entry.profileId, 'p1');
      expect(entry.createdUtcMs, clock.now().millisecondsSinceEpoch);
      final c = entry.content;
      expect(c.type, ActivityType.run);
      expect(c.customName, isNull);
      expect(c.notes, 'Morning run');
      expect(c.isOngoing, isFalse);
      expect(c.start, at('2026-11-17', 540));
      expect(c.end!.bucket, TimeBucket.morning);

      final files = await repo.watchAttachments(id).first;
      expect(files.map((f) => f.id), ['a1', 'a2']);
      expect(files.first.thumbnailJpeg, isNotNull);
      expect(await repo.watchList('p1').first, hasLength(1));
      expect((await repo.watchById(id).first)!.id, id);
    });

    test(
      'UT-REPO-10 an activity with nothing filled in is saved (D-40)',
      () async {
        final id = await repo.create('p1', const ActivityInput());
        final entry = (await repo.byId(id))!;
        expect(entry.content.isEmpty, isTrue);
        expect(await labels(), isEmpty);
      },
    );

    test('UT-REPO-10 every type is stored and read back by key', () async {
      for (final type in ActivityType.values) {
        final id = await repo.create('p1', ActivityInput(type: type));
        expect((await repo.byId(id))!.content.type, type);
      }
    });

    test('UT-REPO-10 a running timer keeps its live start and flag; the '
        'database refuses an end while it runs', () async {
      final start = EventTime.liveAt(
        utcMs: DateTime.utc(2026, 11, 18, 3, 32).millisecondsSinceEpoch,
        zone: zone,
      );
      final id = await repo.create(
        'p1',
        ActivityInput(type: ActivityType.walk, start: start, isOngoing: true),
      );
      final c = (await repo.byId(id))!.content;
      expect(c.isOngoing, isTrue);
      expect(c.start, start);
      expect(c.start!.kind, EventTimeKind.live);
      expect(c.end, isNull);

      await expectLater(
        repo.update(
          id,
          ActivityInput(
            start: start,
            end: at('2026-11-18', 700),
            isOngoing: true,
          ),
        ),
        throwsA(anything),
      );
      expect((await repo.byId(id))!.content.end, isNull);
    });

    test('UT-REPO-10 the custom name of "Other" is saved with its '
        'normalised form and added as a shared label once', () async {
      await repo.create(
        'p1',
        const ActivityInput(
          type: ActivityType.other,
          customName: 'Cycling to work',
        ),
      );
      await repo.create(
        'p1',
        const ActivityInput(
          type: ActivityType.other,
          customName: 'cycling  to work ',
        ),
      );
      expect(await labels(), ['Cycling to work']);
      final row = await t.db
          .customSelect(
            'SELECT custom_name_norm AS n FROM activities '
            'ORDER BY created_utc_ms, id LIMIT 1',
          )
          .getSingle();
      expect(row.read<String>('n'), 'cycling to work');
    });

    test('UT-REPO-10 a custom name on another type is not stored and adds '
        'no label', () async {
      final id = await repo.create(
        'p1',
        const ActivityInput(type: ActivityType.walk, customName: 'Cycling'),
      );
      expect((await repo.byId(id))!.content.customName, isNull);
      expect(await labels(), isEmpty);
    });

    test('UT-REPO-10 an edit changes fields, clears others and applies '
        'the attachment changes', () async {
      final id = await repo.create(
        'p1',
        ActivityInput(
          type: ActivityType.yoga,
          notes: 'Calm',
          start: at('2026-11-17', 600),
        ),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      final created = (await repo.byId(id))!;

      expect(
        await repo.update(
          id,
          const ActivityInput(type: ActivityType.other, customName: 'Dance'),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1')],
          ),
        ),
        isTrue,
      );
      final c = (await repo.byId(id))!.content;
      expect(c.type, ActivityType.other);
      expect(c.customName, 'Dance');
      expect(c.notes, isNull);
      expect(c.start, isNull);
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['b1']);
      expect((await repo.byId(id))!.createdUtcMs, created.createdUtcMs);
      expect(await labels(), ['Dance']);
      expect(await repo.update('missing', const ActivityInput()), isFalse);
    });

    test(
      'UT-REPO-10 delete moves it to the bin with its attachments; '
      'restore brings it back; a deleted profile blocks the restore',
      () async {
        final id = await repo.create(
          'p1',
          const ActivityInput(type: ActivityType.sleep),
          changes: AttachmentChanges(added: [_pending('a1')]),
        );
        await repo.softDelete(id);
        expect(await repo.watchList('p1').first, isEmpty);
        expect((await repo.byId(id))!.content.type, ActivityType.sleep);
        expect(await t.db.attachmentsDao.dataOf('a1'), isNotNull);

        await t.db.profilesDao.softDelete('p1', t0);
        expect(await repo.restore(id), isFalse);
        await t.db.profilesDao.restore('p1', t0);
        expect(await repo.restore(id), isTrue);
        expect(await repo.watchList('p1').first, hasLength(1));
        expect(await repo.restore('missing'), isFalse);
      },
    );

    test('UT-REPO-10 the list is newest first and has the profile\'s '
        'activities only', () async {
      await addProfile(t.db, 'p2');
      final older = await repo.create(
        'p1',
        ActivityInput(type: ActivityType.walk, start: at('2026-11-16', 600)),
      );
      final newer = await repo.create(
        'p1',
        ActivityInput(type: ActivityType.run, start: at('2026-11-17', 600)),
      );
      await repo.create('p2', const ActivityInput(type: ActivityType.yoga));
      final list = await repo.watchList('p1').first;
      expect(list.map((e) => e.id), [newer, older]);
    });

    test('UT-REPO-10 listInWindow returns the candidates', () async {
      final inside = await repo.create(
        'p1',
        ActivityInput(start: at('2026-11-17', 600)),
      );
      await repo.create('p1', ActivityInput(start: at('2026-10-01', 600)));
      final found = await repo.listInWindow(
        'p1',
        fromUtcMs: DateTime.utc(2026, 11, 17).millisecondsSinceEpoch,
        toUtcMs: DateTime.utc(2026, 11, 18).millisecondsSinceEpoch,
        fromDate: '2026-11-17',
        toDate: '2026-11-17',
      );
      expect(found.map((e) => e.id), [inside]);
    });

    group('UT-REPO-11 no exact duplicates, one running timer per kind', () {
      Future<void> refused(
        Future<Object?> Function() action, {
        required Type error,
      }) async {
        final before = await count('activities');
        await expectLater(
          action(),
          throwsA(predicate((e) => e.runtimeType == error)),
        );
        expect(await count('activities'), before);
      }

      final run = ActivityInput(
        type: ActivityType.run,
        start: at('2026-11-17', 540),
        end: at('2026-11-17', 600),
      );

      test(
        'the same kind, start and end is refused and saves nothing',
        () async {
          await repo.create('p1', run);
          await refused(() => repo.create('p1', run), error: DuplicateActivity);
          // The kind of "Other" is its name, in any case and spacing.
          final other = ActivityInput(
            type: ActivityType.other,
            customName: 'Cycling',
            start: at('2026-11-17', 540),
            end: at('2026-11-17', 600),
          );
          await repo.create('p1', other);
          await refused(
            () => repo.create(
              'p1',
              ActivityInput(
                type: ActivityType.other,
                customName: ' cycling ',
                start: other.start,
                end: other.end,
              ),
            ),
            error: DuplicateActivity,
          );
        },
      );

      test('another end, another start, overlapping times, another type, '
          'another profile and a duplicate in the bin are allowed', () async {
        await addProfile(t.db, 'p2');
        final first = await repo.create('p1', run);
        await repo.create(
          'p1',
          ActivityInput(
            type: ActivityType.run,
            start: run.start,
            end: at('2026-11-17', 601),
          ),
        );
        await repo.create(
          'p1',
          ActivityInput(
            type: ActivityType.run,
            start: at('2026-11-17', 541),
            end: run.end,
          ),
        );
        await repo.create(
          'p1',
          ActivityInput(
            type: ActivityType.run,
            start: at('2026-11-17', 560),
            end: at('2026-11-17', 580),
          ),
        );
        await repo.create(
          'p1',
          ActivityInput(
            type: ActivityType.exercise,
            start: run.start,
            end: run.end,
          ),
        );
        await repo.create('p2', run);
        // A time not set equals only a time not set.
        await repo.create(
          'p1',
          ActivityInput(type: ActivityType.run, start: run.start),
        );
        // A duplicate of a record in Recently deleted is allowed.
        await repo.softDelete(first);
        await repo.create('p1', run);
      });

      test(
        'activities with no time at all are never duplicates (D-40)',
        () async {
          await repo.create('p1', const ActivityInput());
          await repo.create('p1', const ActivityInput());
          await repo.create('p1', const ActivityInput(type: ActivityType.run));
          await repo.create('p1', const ActivityInput(type: ActivityType.run));
        },
      );

      test('editing an activity without changing it is not a duplicate of '
          'itself, but changing it into another one is refused', () async {
        final id = await repo.create('p1', run);
        expect(await repo.update(id, run), isTrue);
        final other = await repo.create(
          'p1',
          ActivityInput(
            type: ActivityType.run,
            start: run.start,
            end: at('2026-11-17', 700),
          ),
        );
        await refused(() => repo.update(other, run), error: DuplicateActivity);
        expect((await repo.byId(other))!.content.end, at('2026-11-17', 700));
      });

      test('a second running timer of a kind is refused, in a new activity '
          'and in an edit; the running one can be edited', () async {
        final start = EventTime.liveAt(
          utcMs: DateTime.utc(2026, 11, 18, 3, 30).millisecondsSinceEpoch,
          zone: zone,
        );
        final running = ActivityInput(
          type: ActivityType.run,
          start: start,
          isOngoing: true,
        );
        final id = await repo.create('p1', running);
        expect(await repo.update(id, running), isTrue);
        await refused(
          () => repo.create(
            'p1',
            ActivityInput(
              type: ActivityType.run,
              start: EventTime.liveAt(
                utcMs: DateTime.utc(2026, 11, 18, 4).millisecondsSinceEpoch,
                zone: zone,
              ),
              isOngoing: true,
            ),
          ),
          error: ActivityAlreadyRunning,
        );
        // Another type runs beside it; a stopped Run is not running.
        await repo.create(
          'p1',
          ActivityInput(
            type: ActivityType.exercise,
            start: start,
            isOngoing: true,
          ),
        );
        // Changing a stopped Run into a running one is refused too.
        final stopped = await repo.create(
          'p1',
          ActivityInput(type: ActivityType.run, start: at('2026-11-18', 300)),
        );
        await refused(
          () => repo.update(stopped, running),
          error: ActivityAlreadyRunning,
        );
      });
    });

    test('UT-REPO-10 a failing attachment rolls back the whole new '
        'activity and its label', () async {
      await expectLater(
        repo.create(
          'p1',
          const ActivityInput(type: ActivityType.other, customName: 'Cycling'),
          // The same attachment id twice: the second insert fails.
          changes: AttachmentChanges(added: [_pending('a1'), _pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('activities'), 0);
      expect(await count('attachments'), 0);
      expect(await count('attachment_data'), 0);
      expect(await labels(), isEmpty);
    });

    test('UT-REPO-10 a failing attachment in an edit leaves the saved '
        'activity and its attachments exactly as they were', () async {
      final id = await repo.create(
        'p1',
        const ActivityInput(type: ActivityType.walk),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      await expectLater(
        repo.update(
          id,
          const ActivityInput(type: ActivityType.run),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1'), _pending('b1')],
          ),
        ),
        throwsA(anything),
      );
      expect((await repo.byId(id))!.content.type, ActivityType.walk);
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['a1']);
    });
  });
}
