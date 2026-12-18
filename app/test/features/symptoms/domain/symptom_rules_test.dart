import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/symptoms/domain/symptom_rules.dart';

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');
  const today = '2026-11-17';

  EventTime approx(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  EventTime live() => EventTime.liveAt(
    utcMs: DateTime.utc(2026, 11, 17, 4, 30).millisecondsSinceEpoch,
    zone: zone,
  );

  SymptomCheck check(SymptomInput input, {int attachmentCount = 0}) =>
      SymptomRules.check(input, today: today, attachmentCount: attachmentCount);

  group('SymptomRules severity and fields', () {
    test('UT-VAL-13 a symptom with nothing filled in is valid (D-40)', () {
      final result = check(const SymptomInput());
      expect(result.isValid, isTrue);
      expect(result.value!.isEmpty, isTrue);
    });

    test(
      'UT-VAL-09 severity 0 and 11 are refused, blank and 1..10 are fine',
      () {
        expect(
          check(const SymptomInput(severity: 0))
              .has(SymptomField.severity, RecordIssueKind.invalid),
          isTrue,
        );
        expect(
          check(const SymptomInput(severity: 11))
              .has(SymptomField.severity, RecordIssueKind.invalid),
          isTrue,
        );
        expect(check(const SymptomInput()).isValid, isTrue);
        for (final value in [1, 6, 10]) {
          expect(check(SymptomInput(severity: value)).isValid, isTrue);
        }
      },
    );

    test('UT-VAL-09 limits: description 2000, body area 120, notes 5000', () {
      expect(
        check(
          SymptomInput(
            description: 'a' * 2000,
            bodyArea: 'b' * 120,
            notes: 'c' * 5000,
          ),
        ).isValid,
        isTrue,
      );
      final tooLong = check(
        SymptomInput(
          description: 'a' * 2001,
          bodyArea: 'b' * 121,
          notes: 'c' * 5001,
        ),
      );
      expect(
        tooLong.has(SymptomField.description, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(
        tooLong.has(SymptomField.bodyArea, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(tooLong.has(SymptomField.notes, RecordIssueKind.tooLong), isTrue);
    });

    test('UT-VAL-09 texts are trimmed and only spaces are saved as empty', () {
      final result = check(
        const SymptomInput(description: '  Headache ', bodyArea: '   '),
      );
      expect(result.value!.description, 'Headache');
      expect(result.value!.bodyArea, isNull);
    });

    test('UT-VAL-09 lengths count characters, not UTF-16 units', () {
      expect(check(SymptomInput(bodyArea: '😀' * 120)).isValid, isTrue);
      expect(check(SymptomInput(bodyArea: '😀' * 121)).isValid, isFalse);
    });

    test('UT-VAL-09 more than 20 attachments are refused', () {
      expect(
        check(
          const SymptomInput(),
          attachmentCount: 21,
        ).has(SymptomField.attachments, RecordIssueKind.tooMany),
        isTrue,
      );
      expect(check(const SymptomInput(), attachmentCount: 20).isValid, isTrue);
    });

    test('UT-VAL-09 a start or end after today is refused; an end must be '
        'after the start', () {
      final future = check(
        SymptomInput(
          start: approx('2026-11-18', 100),
          end: approx('2026-11-19', 100),
        ),
      );
      expect(
        future.has(SymptomField.start, RecordIssueKind.futureDate),
        isTrue,
      );
      expect(future.has(SymptomField.end, RecordIssueKind.futureDate), isTrue);
      final same = check(
        SymptomInput(
          start: approx('2026-11-17', 500),
          end: approx('2026-11-17', 500),
        ),
      );
      expect(
        same.has(SymptomField.end, RecordIssueKind.endNotAfterStart),
        isTrue,
      );
      expect(
        check(SymptomInput(end: approx('2026-11-17', 500))).isValid,
        isTrue,
      );
    });

    test('UT-VAL-09 a running symptom needs a "Starting now" start and no '
        'end', () {
      expect(
        check(const SymptomInput(isOngoing: true))
            .has(SymptomField.start, RecordIssueKind.invalid),
        isTrue,
      );
      expect(
        check(
          SymptomInput(
            start: live(),
            end: approx('2026-11-17', 700),
            isOngoing: true,
          ),
        ).has(SymptomField.end, RecordIssueKind.invalid),
        isTrue,
      );
      final running = check(SymptomInput(start: live(), isOngoing: true));
      expect(running.isValid, isTrue);
      expect(running.value!.isEmpty, isFalse);
    });
  });

  group('SymptomRules lists and sections', () {
    test('UT-VAL-10 blank rows are dropped; text only or time only is kept '
        '(EC-ENTRY-09)', () {
      final result = check(
        SymptomInput(
          remedies: [
            const SymptomEntryInput(),
            const SymptomEntryInput(text: '   '),
            const SymptomEntryInput(text: ' tea '),
            SymptomEntryInput(time: approx('2026-11-17', 600)),
          ],
          relief: [
            const SymptomEntryInput(text: ''),
            const SymptomEntryInput(text: 'better'),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.remedies.length, 2);
      expect(result.value!.remedies.first.text, 'tea');
      expect(result.value!.remedies.first.time, isNull);
      expect(result.value!.remedies.last.text, isNull);
      expect(result.value!.remedies.last.time, isNotNull);
      expect(result.value!.relief.length, 1);
    });

    test('UT-VAL-10 more than 20 entries in one list are refused, exactly 20 '
        'are fine', () {
      List<SymptomEntryInput> rows(int n) => [
        for (var i = 0; i < n; i++) SymptomEntryInput(text: 'x$i'),
      ];
      expect(check(SymptomInput(remedies: rows(20))).isValid, isTrue);
      expect(
        check(SymptomInput(remedies: rows(21)))
            .has(SymptomField.remedies, RecordIssueKind.tooMany),
        isTrue,
      );
      expect(
        check(SymptomInput(relief: rows(21)))
            .has(SymptomField.relief, RecordIssueKind.tooMany),
        isTrue,
      );
      expect(
        check(
          SymptomInput(
            sections: [SymptomSectionInput(name: 'A', entries: rows(21))],
          ),
        ).has(SymptomField.sectionEntries, RecordIssueKind.tooMany),
        isTrue,
      );
    });

    test('UT-VAL-10 blank rows do not count toward the 20 limit', () {
      final rows = [
        for (var i = 0; i < 30; i++) const SymptomEntryInput(),
        const SymptomEntryInput(text: 'one'),
      ];
      expect(check(SymptomInput(remedies: rows)).isValid, isTrue);
    });

    test('UT-VAL-10 more than 5 custom sections are refused, exactly 5 are '
        'fine', () {
      List<SymptomSectionInput> sections(int n) => [
        for (var i = 0; i < n; i++) SymptomSectionInput(name: 'S$i'),
      ];
      expect(check(SymptomInput(sections: sections(5))).isValid, isTrue);
      expect(
        check(SymptomInput(sections: sections(6)))
            .has(SymptomField.sections, RecordIssueKind.tooMany),
        isTrue,
      );
    });

    test('UT-VAL-10 an unnamed section with entries is saved as "Untitled '
        'section"; a section with neither name nor entries is dropped', () {
      final result = check(
        const SymptomInput(
          sections: [
            SymptomSectionInput(entries: [SymptomEntryInput(text: 'noise')]),
            SymptomSectionInput(name: '  ', entries: [SymptomEntryInput()]),
            SymptomSectionInput(name: ' Triggers '),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.sections.length, 2);
      expect(result.value!.sections.first.name, 'Untitled section');
      expect(
        result.value!.sections.first.name,
        SymptomRules.untitledSectionName,
      );
      expect(result.value!.sections.first.entries.single.text, 'noise');
      expect(result.value!.sections.last.name, 'Triggers');
      expect(result.value!.sections.last.entries, isEmpty);
    });

    test('UT-VAL-10 limits: entry text 500, section name 60', () {
      expect(
        check(
          SymptomInput(
            remedies: [SymptomEntryInput(text: 'a' * 500)],
            sections: [SymptomSectionInput(name: 'n' * 60)],
          ),
        ).isValid,
        isTrue,
      );
      final tooLong = check(
        SymptomInput(
          remedies: [SymptomEntryInput(text: 'a' * 501)],
          relief: [SymptomEntryInput(text: 'a' * 501)],
          sections: [
            SymptomSectionInput(
              name: 'n' * 61,
              entries: [SymptomEntryInput(text: 'a' * 501)],
            ),
          ],
        ),
      );
      expect(
        tooLong.has(SymptomField.remedyText, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(
        tooLong.has(SymptomField.reliefText, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(
        tooLong.has(SymptomField.sectionName, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(
        tooLong.has(SymptomField.sectionEntryText, RecordIssueKind.tooLong),
        isTrue,
      );
    });

    test('UT-VAL-10 an entry time after today is refused; "Starting now" is '
        'not allowed on an entry', () {
      final future = check(
        SymptomInput(
          remedies: [SymptomEntryInput(time: approx('2026-11-18', 100))],
        ),
      );
      expect(
        future.has(SymptomField.remedyTime, RecordIssueKind.futureDate),
        isTrue,
      );
      final liveEntry = check(
        SymptomInput(relief: [SymptomEntryInput(time: live())]),
      );
      expect(
        liveEntry.has(SymptomField.reliefTime, RecordIssueKind.liveNotAllowed),
        isTrue,
      );
    });

    test('UT-VAL-10 relief entries carry no link to a remedy', () {
      // The model has no field for it: relief is a plain list (PD-09).
      const entry = SymptomEntryInput(text: 'felt better');
      final result = check(const SymptomInput(relief: [entry]));
      expect(result.value!.relief.single.text, 'felt better');
    });
  });
}
