import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';

enum _F { text, notes, files, start, end }

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');
  const today = '2026-11-15';
  EventTime clock(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  group('RecordRules', () {
    test('UT-VAL-12 notes of 5000 characters are valid, 5001 are refused', () {
      expect(RecordRules.isValidNotes('a' * 5000), isTrue);
      expect(RecordRules.isValidNotes('a' * 5001), isFalse);
      expect(RecordRules.isValidNotes(null), isTrue);
      expect(RecordRules.isValidNotes(''), isTrue);
    });

    test('UT-VAL-12 notes are counted in characters, not UTF-16 units', () {
      // One emoji is one character but two UTF-16 units.
      expect(RecordRules.isValidNotes('😀' * 5000), isTrue);
      expect(RecordRules.isValidNotes('😀' * 5001), isFalse);
      expect(RecordRules.length('सिर दर्द'), 8);
    });

    test('UT-VAL-12 the common issues flag long notes and 21 attachments', () {
      expect(
        RecordRules.commonIssues<_F>(
          notesField: _F.notes,
          attachmentsField: _F.files,
          notes: 'a' * 5001,
          attachmentCount: 21,
        ),
        const [
          RecordIssue<_F>(_F.notes, RecordIssueKind.tooLong),
          RecordIssue<_F>(_F.files, RecordIssueKind.tooMany),
        ],
      );
      expect(
        RecordRules.commonIssues<_F>(
          notesField: _F.notes,
          attachmentsField: _F.files,
          notes: 'a' * 5000,
          attachmentCount: 20,
        ),
        isEmpty,
      );
    });

    test('cleanText removes spaces; only spaces means empty (EC-ENTRY-02)', () {
      expect(RecordRules.cleanText('  Test  '), 'Test');
      expect(RecordRules.cleanText('   '), isNull);
      expect(RecordRules.cleanText(''), isNull);
      expect(RecordRules.cleanText(null), isNull);
    });

    test('dropBlankRows drops only completely blank rows (EC-ENTRY-09)', () {
      final rows = [
        (text: '', time: false),
        (text: 'only text', time: false),
        (text: '', time: true),
        (text: '', time: false),
      ];
      final kept = RecordRules.dropBlankRows(
        rows,
        (r) => r.text.isEmpty && !r.time,
      );
      expect(kept, [rows[1], rows[2]]);
    });

    test('uniqueIds keeps the first occurrence in order', () {
      expect(RecordRules.uniqueIds(['b', 'a', 'b', 'c', 'a']), ['b', 'a', 'c']);
    });

    test('textIssues flags only a text over its limit', () {
      expect(RecordRules.textIssues<_F>(_F.text, 'abc', 3), isEmpty);
      expect(RecordRules.textIssues<_F>(_F.text, null, 3), isEmpty);
      expect(RecordRules.textIssues<_F>(_F.text, 'abcd', 3), const [
        RecordIssue<_F>(_F.text, RecordIssueKind.tooLong),
      ]);
    });

    group('timeIssues', () {
      List<RecordIssue<_F>> issues(
        EventTime? start,
        EventTime? end, {
        bool allowFuture = false,
        bool allowLiveStart = true,
      }) => RecordRules.timeIssues<_F>(
        startField: _F.start,
        endField: _F.end,
        start: start,
        end: end,
        today: today,
        allowFuture: allowFuture,
        allowLiveStart: allowLiveStart,
      );

      test('no times, start only, end only are all valid (D-41)', () {
        expect(issues(null, null), isEmpty);
        expect(issues(clock(today, 600), null), isEmpty);
        expect(issues(null, clock(today, 600)), isEmpty);
      });

      test('a date after today is refused; the end of today is allowed', () {
        expect(issues(clock(today, 1439), null), isEmpty);
        expect(issues(clock('2026-11-16', 0), null), const [
          RecordIssue<_F>(_F.start, RecordIssueKind.futureDate),
        ]);
        expect(issues(null, clock('2026-11-16', 0)), const [
          RecordIssue<_F>(_F.end, RecordIssueKind.futureDate),
        ]);
        expect(
          issues(clock('2026-11-16', 0), null, allowFuture: true),
          isEmpty,
        );
      });

      test('an end at or before the start is refused', () {
        expect(issues(clock(today, 600), clock(today, 600)), const [
          RecordIssue<_F>(_F.end, RecordIssueKind.endNotAfterStart),
        ]);
        expect(issues(clock(today, 600), clock(today, 601)), isEmpty);
      });

      test('a live start is refused only when not allowed', () {
        final live = EventTime.live(localDate: today, minute: 600, zone: zone);
        expect(issues(live, null), isEmpty);
        expect(issues(live, null, allowLiveStart: false), const [
          RecordIssue<_F>(_F.start, RecordIssueKind.liveNotAllowed),
        ]);
      });
    });
  });

  group('RecordCheck', () {
    test('has() finds a field with or without a kind', () {
      const check = RecordCheck<_F, String>.invalid([
        RecordIssue<_F>(_F.notes, RecordIssueKind.tooLong),
      ]);
      expect(check.isValid, isFalse);
      expect(check.value, isNull);
      expect(check.has(_F.notes), isTrue);
      expect(check.has(_F.notes, RecordIssueKind.tooLong), isTrue);
      expect(check.has(_F.notes, RecordIssueKind.tooMany), isFalse);
      expect(check.has(_F.text), isFalse);
      expect(const RecordCheck<_F, String>.valid('x').isValid, isTrue);
    });
  });
}
