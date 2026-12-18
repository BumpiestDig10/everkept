import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';

PendingAttachment _pending(
  String id, {
  bool pdf = false,
  AttachmentLabel label = AttachmentLabel.report,
}) => PendingAttachment(
  id: id,
  label: label,
  fileName: pdf ? 'letter.pdf' : 'photo.jpg',
  mimeType: pdf ? 'application/pdf' : 'image/jpeg',
  bytes: Uint8List.fromList([1, 2, 3, 4, 5]),
  sha256Hex: 'ab' * 32,
  thumbnailJpeg: pdf ? null : Uint8List.fromList([9, 8, 7]),
  widthPx: pdf ? null : 640,
  heightPx: pdf ? null : 480,
  pageCount: pdf ? 3 : null,
);

void main() {
  late TestDb t;
  late DriftAttachmentsRepository repo;

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    repo = DriftAttachmentsRepository(
      t.db,
      FakeClock(DateTime.utc(2026, 11, 18, 12)),
    );
  });

  tearDown(() => t.dispose());

  test('UT-ATT-11 savePending writes the metadata, data and thumbnail rows '
      'with a made-up owner id', () async {
    await t.db.transaction(
      () => repo.savePending(
        'p1',
        'doctor_visit',
        'made-up-visit',
        _pending('att-1'),
        sortOrder: 2,
      ),
    );
    final row = (await t.db.attachmentsDao.byId('att-1'))!;
    expect(row.profileId, 'p1');
    expect(row.ownerType, 'doctor_visit');
    expect(row.ownerId, 'made-up-visit');
    expect(row.label, 'report');
    expect(row.fileName, 'photo.jpg');
    expect(row.mimeType, 'image/jpeg');
    expect(row.sizeBytes, 5);
    expect(row.sha256Hex, 'ab' * 32);
    expect([row.widthPx, row.heightPx], [640, 480]);
    expect(row.pageCount, isNull);
    expect(row.dataMissing, isFalse);
    expect(row.sortOrder, 2);
    expect(
      row.createdUtcMs,
      DateTime.utc(2026, 11, 18, 12).millisecondsSinceEpoch,
    );
    expect(await t.db.attachmentsDao.dataOf('att-1'), [1, 2, 3, 4, 5]);
    expect(await t.db.attachmentsDao.thumbnailOf('att-1'), [9, 8, 7]);
  });

  test('UT-ATT-11 a failure after savePending in the same transaction leaves '
      'none of the rows', () async {
    await expectLater(
      t.db.transaction(() async {
        await repo.savePending('p1', 'symptom', 'made-up', _pending('att-2'));
        await repo.savePending(
          'p1',
          'symptom',
          'made-up',
          _pending('att-3', pdf: true),
        );
        throw StateError('the record could not be saved');
      }),
      throwsStateError,
    );
    for (final id in ['att-2', 'att-3']) {
      expect(await t.db.attachmentsDao.byId(id), isNull, reason: id);
      expect(await t.db.attachmentsDao.dataOf(id), isNull, reason: id);
      expect(await t.db.attachmentsDao.thumbnailOf(id), isNull, reason: id);
    }
    expect(await t.db.attachmentsDao.countForOwner('symptom', 'made-up'), 0);
  });

  test(
    'UT-ATT-11 a PDF is saved without a thumbnail and with its page count',
    () async {
      await t.db.transaction(
        () => repo.savePending(
          'p1',
          'medicine',
          'made-up-med',
          _pending('att-4', pdf: true, label: AttachmentLabel.prescription),
        ),
      );
      final row = (await t.db.attachmentsDao.byId('att-4'))!;
      expect(row.mimeType, 'application/pdf');
      expect(row.label, 'prescription');
      expect(row.pageCount, 3);
      expect(row.widthPx, isNull);
      expect(await t.db.attachmentsDao.thumbnailOf('att-4'), isNull);
    },
  );

  test(
    'UT-ATT-11 several attachments of one owner come back in their order',
    () async {
      await t.db.transaction(() async {
        await repo.savePending(
          'p1',
          'food_entry',
          'f1',
          _pending('b'),
          sortOrder: 1,
        );
        await repo.savePending(
          'p1',
          'food_entry',
          'f1',
          _pending('a'),
          sortOrder: 0,
        );
      });
      final rows = await t.db.attachmentsDao.forOwner('food_entry', 'f1');
      expect(rows.map((r) => r.id), ['a', 'b']);
    },
  );

  test('an owner type the schema does not know is refused', () async {
    await expectLater(
      t.db.transaction(
        () => repo.savePending('p1', 'nonsense', 'x', _pending('att-5')),
      ),
      throwsA(anything),
    );
    expect(await t.db.attachmentsDao.byId('att-5'), isNull);
  });

  group('UT-ATT-13 applyChanges and watchForOwner (Q-38)', () {
    Future<void> seed() => t.db.transaction(() async {
      await repo.savePending('p1', 'doctor_visit', 'v1', _pending('a1'));
      await repo.savePending(
        'p1',
        'doctor_visit',
        'v1',
        _pending('a2'),
        sortOrder: 1,
      );
      await repo.savePending(
        'p1',
        'doctor_visit',
        'v1',
        _pending('a3'),
        sortOrder: 2,
      );
      await repo.savePending('p1', 'doctor_visit', 'v2', _pending('other'));
    });

    test('adds after the saved ones, erases, renames and relabels', () async {
      await seed();
      await t.db.transaction(
        () => repo.applyChanges(
          'p1',
          'doctor_visit',
          'v1',
          AttachmentChanges(
            added: [_pending('n1'), _pending('n2', pdf: true)],
            removedIds: const {'a2'},
            labels: const {'a1': AttachmentLabel.prescription},
            names: const {'a3': 'renamed.jpg'},
          ),
        ),
      );
      final rows = await t.db.attachmentsDao.forOwner('doctor_visit', 'v1');
      expect(rows.map((r) => r.id), ['a1', 'a3', 'n1', 'n2']);
      expect(rows.map((r) => r.sortOrder), [0, 2, 3, 4]);
      expect(rows[0].label, 'prescription');
      expect(rows[1].fileName, 'renamed.jpg');
      expect(await t.db.attachmentsDao.byId('a2'), isNull);
      expect(await t.db.attachmentsDao.dataOf('a2'), isNull);
      expect(await t.db.attachmentsDao.thumbnailOf('a2'), isNull);
      expect(await t.db.attachmentsDao.dataOf('n1'), [1, 2, 3, 4, 5]);
    });

    test('ids of another owner are left untouched', () async {
      await seed();
      await t.db.transaction(
        () => repo.applyChanges(
          'p1',
          'doctor_visit',
          'v1',
          const AttachmentChanges(
            removedIds: {'other'},
            labels: {'other': AttachmentLabel.prescription},
            names: {'other': 'hacked.jpg'},
          ),
        ),
      );
      final row = (await t.db.attachmentsDao.byId('other'))!;
      expect(row.fileName, 'photo.jpg');
      expect(row.label, 'report');
      expect(await t.db.attachmentsDao.dataOf('other'), isNotNull);
    });

    test('a failure later in the same transaction leaves everything as '
        'before', () async {
      await seed();
      await expectLater(
        t.db.transaction(() async {
          await repo.applyChanges(
            'p1',
            'doctor_visit',
            'v1',
            AttachmentChanges(
              added: [_pending('n1')],
              removedIds: const {'a1'},
              names: const {'a2': 'renamed.jpg'},
            ),
          );
          throw StateError('the record could not be saved');
        }),
        throwsStateError,
      );
      final rows = await t.db.attachmentsDao.forOwner('doctor_visit', 'v1');
      expect(rows.map((r) => r.id), ['a1', 'a2', 'a3']);
      expect(rows[1].fileName, 'photo.jpg');
      expect(await t.db.attachmentsDao.dataOf('a1'), isNotNull);
      expect(await t.db.attachmentsDao.byId('n1'), isNull);
    });

    test('watchForOwner emits in order and again after applyChanges', () async {
      await seed();
      final ids = repo
          .watchForOwner('doctor_visit', 'v1')
          .map((l) => [for (final a in l) a.id])
          .asBroadcastStream();
      expect(await ids.first, ['a1', 'a2', 'a3']);
      final first =
          (await repo.watchForOwner('doctor_visit', 'v1').first).first;
      expect(first.label, AttachmentLabel.report);
      expect(first.thumbnailJpeg, isNotNull);
      expect(first.dataMissing, isFalse);

      final changed = ids.firstWhere((l) => l.contains('n1'));
      await t.db.transaction(
        () => repo.applyChanges(
          'p1',
          'doctor_visit',
          'v1',
          AttachmentChanges(added: [_pending('n1')], removedIds: const {'a1'}),
        ),
      );
      expect(await changed.timeout(const Duration(seconds: 5)), [
        'a2',
        'a3',
        'n1',
      ]);
    });
  });
}
