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
import 'package:health_journal/features/symptoms/data/symptoms_repository.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

PendingAttachment _pending(String id) => PendingAttachment(
  id: id,
  label: AttachmentLabel.other,
  fileName: 'rash.jpg',
  mimeType: 'image/jpeg',
  bytes: Uint8List.fromList([1, 2, 3]),
  sha256Hex: 'ab' * 32,
  thumbnailJpeg: Uint8List.fromList([9]),
  widthPx: 10,
  heightPx: 10,
);

void main() {
  late TestDb t;
  late DriftSymptomsRepository repo;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 12));

  EventTime at(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    repo = DriftSymptomsRepository(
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
              "SELECT value FROM labels WHERE label_type = 'symptom_section' "
              'ORDER BY value',
            )
            .get())
      row.read<String>('value'),
  ];

  SymptomInput full() => SymptomInput(
    description: 'Headache',
    bodyArea: 'Forehead',
    severity: 6,
    notes: 'After screen time',
    start: at('2026-11-17', 660),
    end: at('2026-11-17', 780),
    remedies: [
      SymptomEntryInput(text: 'breathing', time: at('2026-11-17', 675)),
      const SymptomEntryInput(text: 'slept'),
    ],
    relief: [
      SymptomEntryInput(text: 'a bit better', time: at('2026-11-17', 700)),
      const SymptomEntryInput(text: 'gone mostly'),
    ],
    sections: [
      SymptomSectionInput(
        name: 'Triggers',
        entries: [
          SymptomEntryInput(text: 'bright screen', time: at('2026-11-17', 650)),
        ],
      ),
      const SymptomSectionInput(
        name: 'Mood',
        entries: [SymptomEntryInput(text: 'tired')],
      ),
    ],
  );

  group('SymptomsRepository', () {
    test('UT-REPO-06 a symptom is saved and loaded with its fields, lists, '
        'sections and attachments', () async {
      final id = await repo.create(
        'p1',
        full(),
        changes: AttachmentChanges(added: [_pending('a1'), _pending('a2')]),
      );
      final record = (await repo.byId(id))!;
      expect(record.profileId, 'p1');
      expect(record.createdUtcMs, clock.now().millisecondsSinceEpoch);
      final c = record.content;
      expect(c.description, 'Headache');
      expect(c.bodyArea, 'Forehead');
      expect(c.severity, 6);
      expect(c.notes, 'After screen time');
      expect(c.isOngoing, isFalse);
      expect(c.start, at('2026-11-17', 660));
      expect(c.end, at('2026-11-17', 780));
      expect(c.remedies.map((e) => e.text), ['breathing', 'slept']);
      expect(c.remedies.first.time, at('2026-11-17', 675));
      expect(c.remedies.last.time, isNull);
      expect(c.relief.map((e) => e.text), ['a bit better', 'gone mostly']);
      expect(c.sections.map((s) => s.name), ['Triggers', 'Mood']);
      expect(c.sections.first.entries.single.text, 'bright screen');
      expect(c.sections.first.entries.single.time, at('2026-11-17', 650));
      expect(c.sections.last.entries.single.text, 'tired');

      final files = await repo.watchAttachments(id).first;
      expect(files.map((f) => f.id), ['a1', 'a2']);
      expect(await repo.watchList('p1').first, hasLength(1));
      expect((await repo.watchById(id).first)!.content.sections, hasLength(2));
    });

    test(
      'UT-REPO-06 a symptom with nothing filled in is saved (D-40)',
      () async {
        final id = await repo.create('p1', const SymptomInput());
        expect((await repo.byId(id))!.content.isEmpty, isTrue);
        expect(await count('symptom_entries'), 0);
        expect(await count('symptom_sections'), 0);
        expect(await labels(), isEmpty);
      },
    );

    test('UT-REPO-06 relief entries stay in their own list, apart from '
        'remedies and sections (no link)', () async {
      final id = await repo.create(
        'p1',
        const SymptomInput(
          remedies: [SymptomEntryInput(text: 'tea')],
          relief: [SymptomEntryInput(text: 'calm')],
        ),
      );
      final c = (await repo.byId(id))!.content;
      expect(c.remedies.single.text, 'tea');
      expect(c.relief.single.text, 'calm');
      expect(c.sections, isEmpty);
    });

    test('UT-REPO-06 section names are saved as labels of type '
        'symptom_section, once each; "Untitled section" is not', () async {
      await repo.create(
        'p1',
        const SymptomInput(
          sections: [
            SymptomSectionInput(name: 'Triggers'),
            SymptomSectionInput(name: 'Untitled section'),
          ],
        ),
      );
      await repo.create(
        'p1',
        const SymptomInput(sections: [SymptomSectionInput(name: ' triggers')]),
      );
      expect(await labels(), ['Triggers']);
    });

    test(
      'UT-REPO-06 a running symptom keeps its live start and flag',
      () async {
        final start = EventTime.liveAt(
          utcMs: DateTime.utc(2026, 11, 18, 3, 32).millisecondsSinceEpoch,
          zone: zone,
        );
        final id = await repo.create(
          'p1',
          SymptomInput(description: 'Cough', start: start, isOngoing: true),
        );
        final c = (await repo.byId(id))!.content;
        expect(c.isOngoing, isTrue);
        expect(c.start!.kind, EventTimeKind.live);
        expect(c.end, isNull);
      },
    );

    test('UT-REPO-06 an edit replaces fields, lists and sections and applies '
        'attachment changes', () async {
      final id = await repo.create(
        'p1',
        full(),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      final ok = await repo.update(
        id,
        SymptomInput(
          description: 'Cough',
          remedies: const [SymptomEntryInput(text: 'honey')],
          sections: const [
            SymptomSectionInput(
              name: 'Triggers',
              entries: [SymptomEntryInput(text: 'dust')],
            ),
          ],
          end: EventTime.bucket(
            localDate: '2026-11-17',
            bucket: TimeBucket.evening,
            zone: zone,
          ),
        ),
        changes: AttachmentChanges(
          removedIds: const {'a1'},
          added: [_pending('b1')],
        ),
      );
      expect(ok, isTrue);
      final c = (await repo.byId(id))!.content;
      expect(c.description, 'Cough');
      expect(c.bodyArea, isNull);
      expect(c.severity, isNull);
      expect(c.start, isNull);
      expect(c.end!.bucket, TimeBucket.evening);
      expect(c.remedies.map((e) => e.text), ['honey']);
      expect(c.relief, isEmpty);
      expect(c.sections.single.entries.single.text, 'dust');
      expect(await count('symptom_entries'), 2);
      expect(await count('symptom_sections'), 1);
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['b1']);
      expect(await repo.update('missing', const SymptomInput()), isFalse);
    });

    test('UT-REPO-06 setDescription sets only the description, with the '
        'form\'s rules (Q-52)', () async {
      final id = await repo.create('p1', full());
      expect(await repo.setDescription(id, '  Migraine '), isTrue);
      final c = (await repo.byId(id))!.content;
      expect(c.description, 'Migraine');
      expect(c.bodyArea, 'Forehead');
      expect(c.severity, 6);
      expect(c.remedies, hasLength(2));
      expect(c.sections, hasLength(2));
      expect(c.start, at('2026-11-17', 660));

      expect(await repo.setDescription(id, '   '), isTrue);
      expect((await repo.byId(id))!.content.description, isNull);
      expect(await repo.setDescription(id, null), isTrue);
      expect(await repo.setDescription(id, 'a' * 2000), isTrue);
      expect(
        () => repo.setDescription(id, 'a' * 2001),
        throwsA(isA<ArgumentError>()),
      );
      expect((await repo.byId(id))!.content.description, 'a' * 2000);
      expect(await repo.setDescription('missing', 'x'), isFalse);
    });

    test('UT-REPO-06 delete goes to the bin and keeps the children; restore '
        'brings it back; restore is refused for a deleted profile', () async {
      final id = await repo.create('p1', full());
      await repo.softDelete(id);
      expect(await repo.watchList('p1').first, isEmpty);
      final binned = (await repo.byId(id))!;
      expect(binned.content.remedies, hasLength(2));
      expect(await repo.restore(id), isTrue);
      expect(await repo.watchList('p1').first, hasLength(1));

      await repo.softDelete(id);
      await t.db.profilesDao.softDelete('p1', 1);
      expect(await repo.restore(id), isFalse);
      expect(await repo.restore('missing'), isFalse);
    });

    test('UT-REPO-06 the list is newest first and has only the profile\'s '
        'symptoms', () async {
      await addProfile(t.db, 'p2', name: 'Other Person');
      final older = await repo.create(
        'p1',
        SymptomInput(start: at('2026-11-16', 600)),
      );
      final newer = await repo.create(
        'p1',
        SymptomInput(start: at('2026-11-17', 600)),
      );
      await repo.create('p2', const SymptomInput());
      expect((await repo.watchList('p1').first).map((e) => e.id), [
        newer,
        older,
      ]);
    });

    test('UT-REPO-06 listInWindow returns candidates with their children, '
        'also a symptom whose timed entry is in the window', () async {
      final inside = await repo.create(
        'p1',
        SymptomInput(start: at('2026-11-17', 600)),
      );
      await repo.create('p1', SymptomInput(start: at('2026-10-01', 600)));
      final byEntry = await repo.create(
        'p1',
        SymptomInput(
          start: at('2026-11-10', 600),
          remedies: [
            SymptomEntryInput(text: 'tea', time: at('2026-11-17', 700)),
          ],
        ),
      );
      final found = await repo.listInWindow(
        'p1',
        fromUtcMs: DateTime.utc(2026, 11, 17).millisecondsSinceEpoch,
        toUtcMs: DateTime.utc(2026, 11, 18).millisecondsSinceEpoch,
        fromDate: '2026-11-17',
        toDate: '2026-11-17',
      );
      expect(found.map((e) => e.id).toSet(), {inside, byEntry});
      final withEntry = found.firstWhere((e) => e.id == byEntry);
      expect(withEntry.content.remedies.single.text, 'tea');
    });

    test('UT-REPO-06 a failing attachment rolls back the whole new symptom, '
        'its entries, sections and labels', () async {
      await expectLater(
        repo.create(
          'p1',
          full(),
          // The same attachment id twice: the second insert fails.
          changes: AttachmentChanges(added: [_pending('a1'), _pending('a1')]),
        ),
        throwsA(anything),
      );
      expect(await count('symptoms'), 0);
      expect(await count('symptom_entries'), 0);
      expect(await count('symptom_sections'), 0);
      expect(await count('attachments'), 0);
      expect(await labels(), isEmpty);
    });

    test('UT-REPO-06 a failing attachment in an edit leaves the saved symptom '
        'with its lists and attachments exactly as they were', () async {
      final id = await repo.create(
        'p1',
        full(),
        changes: AttachmentChanges(added: [_pending('a1')]),
      );
      await expectLater(
        repo.update(
          id,
          const SymptomInput(description: 'Changed'),
          changes: AttachmentChanges(
            removedIds: const {'a1'},
            added: [_pending('b1'), _pending('b1')],
          ),
        ),
        throwsA(anything),
      );
      final c = (await repo.byId(id))!.content;
      expect(c.description, 'Headache');
      expect(c.remedies, hasLength(2));
      expect(c.sections, hasLength(2));
      expect((await repo.watchAttachments(id).first).map((f) => f.id), ['a1']);
    });
  });
}
