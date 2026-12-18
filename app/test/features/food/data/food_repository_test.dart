import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/food/data/food_repository.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

PendingAttachment _pending(String id, {String name = 'meal.jpg'}) =>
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
  late DriftFoodRepository repo;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 12));

  EventTime at(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    repo = DriftFoodRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
  });
  tearDown(() => t.dispose());

  Future<int> count(String table) async =>
      (await t.db.customSelect('SELECT count(*) AS c FROM $table').getSingle())
          .read<int>('c');

  group('FoodRepository', () {
    test('UT-REPO-09 an entry is saved and loaded with its '
        'fields, times and attachments', () async {
      final id = await repo.create(
        'p1',
        FoodEntryInput(
          category: FoodCategory.meal,
          description: '2 rotis, dal',
          quantity: '1 plate',
          notes: 'Home made',
          start: at('2026-11-17', 493),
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
      expect(c.category, FoodCategory.meal);
      expect(c.description, '2 rotis, dal');
      expect(c.quantity, '1 plate');
      expect(c.notes, 'Home made');
      expect(c.start, at('2026-11-17', 493));
      expect(c.end!.bucket, TimeBucket.morning);

      final files = await repo.watchAttachments(id).first;
      expect(files.map((f) => f.id), ['a1', 'a2']);
      expect(files.first.thumbnailJpeg, isNotNull);
      expect(await repo.watchList('p1').first, hasLength(1));
      expect((await repo.watchById(id).first)!.id, id);
    });

    test('UT-REPO-09 an entry with nothing filled in is saved '
        '(D-40)', () async {
      final id = await repo.create('p1', const FoodEntryInput());
      final entry = (await repo.byId(id))!;
      expect(entry.content.isEmpty, isTrue);
      expect(await count('labels'), 0);
    });

    test('UT-REPO-09 every category is stored and read back '
        'by key', () async {
      for (final category in FoodCategory.values) {
        final id = await repo.create('p1', FoodEntryInput(category: category));
        expect((await repo.byId(id))!.content.category, category);
      }
    });

    test('UT-REPO-09 an edit changes fields, clears others and '
        'applies the attachment changes', () async {
      final id = await repo.create(
        'p1',
        FoodEntryInput(
          category: FoodCategory.snack,
          description: 'Biscuits',
          quantity: '3',
          start: at('2026-11-17', 600),
        ),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      final created = (await repo.byId(id))!;

      expect(
        await repo.update(
          id,
          const FoodEntryInput(description: 'Tea'),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1')],
          ),
        ),
        isTrue,
      );
      final c = (await repo.byId(id))!.content;
      expect(c.description, 'Tea');
      expect(c.category, isNull);
      expect(c.quantity, isNull);
      expect(c.start, isNull);
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['b1']);
      expect((await repo.byId(id))!.createdUtcMs, created.createdUtcMs);
      expect(await repo.update('missing', const FoodEntryInput()), isFalse);
    });

    test('UT-REPO-09 delete moves it to the bin with its '
        'attachments; restore brings it back; a deleted profile blocks the '
        'restore', () async {
      final id = await repo.create(
        'p1',
        const FoodEntryInput(description: 'Soup'),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      await repo.softDelete(id);
      expect(await repo.watchList('p1').first, isEmpty);
      expect((await repo.byId(id))!.content.description, 'Soup');
      expect(await t.db.attachmentsDao.dataOf('a1'), isNotNull);

      await t.db.profilesDao.softDelete('p1', t0);
      expect(await repo.restore(id), isFalse);
      await t.db.profilesDao.restore('p1', t0);
      expect(await repo.restore(id), isTrue);
      expect(await repo.watchList('p1').first, hasLength(1));
      expect(await repo.restore('missing'), isFalse);
    });

    test('UT-REPO-09 the list is newest first and has the '
        'profile\'s entries only', () async {
      await addProfile(t.db, 'p2');
      final older = await repo.create(
        'p1',
        FoodEntryInput(description: 'Older', start: at('2026-11-16', 600)),
      );
      final newer = await repo.create(
        'p1',
        FoodEntryInput(description: 'Newer', start: at('2026-11-17', 600)),
      );
      await repo.create('p2', const FoodEntryInput(description: 'Other'));
      final list = await repo.watchList('p1').first;
      expect(list.map((e) => e.id), [newer, older]);
    });

    test('UT-REPO-09 listInWindow returns the candidates', () async {
      final inside = await repo.create(
        'p1',
        FoodEntryInput(start: at('2026-11-17', 600)),
      );
      await repo.create('p1', FoodEntryInput(start: at('2026-10-01', 600)));
      final found = await repo.listInWindow(
        'p1',
        fromUtcMs: DateTime.utc(2026, 11, 17).millisecondsSinceEpoch,
        toUtcMs: DateTime.utc(2026, 11, 18).millisecondsSinceEpoch,
        fromDate: '2026-11-17',
        toDate: '2026-11-17',
      );
      expect(found.map((e) => e.id), [inside]);
    });

    test('UT-REPO-09 a failing attachment rolls back the whole '
        'new entry', () async {
      await expectLater(
        repo.create(
          'p1',
          const FoodEntryInput(description: 'Rice'),
          // The same attachment id twice: the second insert fails.
          changes: AttachmentChanges(added: [_pending('a1'), _pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('food_entries'), 0);
      expect(await count('attachments'), 0);
      expect(await count('attachment_data'), 0);
    });

    test('UT-REPO-09 a failing attachment in an edit leaves the '
        'saved entry and its attachments exactly as they were', () async {
      final id = await repo.create(
        'p1',
        const FoodEntryInput(description: 'Before'),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      await expectLater(
        repo.update(
          id,
          const FoodEntryInput(description: 'After'),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1'), _pending('b1')],
          ),
        ),
        throwsA(anything),
      );
      expect((await repo.byId(id))!.content.description, 'Before');
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['a1']);
    });
  });
}
