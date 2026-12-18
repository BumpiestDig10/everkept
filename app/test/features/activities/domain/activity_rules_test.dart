import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_rules.dart';

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');
  const today = '2026-11-17';

  EventTime approx(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  EventTime live() => EventTime.liveAt(
    utcMs: DateTime.utc(2026, 11, 17, 4, 30).millisecondsSinceEpoch,
    zone: zone,
  );

  group('ActivityRules', () {
    test('UT-VAL-13 an activity with nothing filled in is valid (D-40)', () {
      final check = ActivityRules.check(const ActivityInput(), today: today);
      expect(check.isValid, isTrue);
      expect(check.value!.isEmpty, isTrue);
    });

    test('UT-VAL-08 "Other" without a custom name is valid', () {
      final check = ActivityRules.check(
        const ActivityInput(type: ActivityType.other),
        today: today,
      );
      expect(check.isValid, isTrue);
      expect(check.value!.type, ActivityType.other);
      expect(check.value!.customName, isNull);
    });

    test('UT-VAL-08 a running timer with an end time is refused', () {
      final check = ActivityRules.check(
        ActivityInput(
          type: ActivityType.run,
          start: live(),
          end: approx('2026-11-17', 700),
          isOngoing: true,
        ),
        today: today,
      );
      expect(check.isValid, isFalse);
      expect(check.has(ActivityField.end, RecordIssueKind.invalid), isTrue);
    });

    test('UT-VAL-08 a running timer needs a "Starting now" start', () {
      final noStart = ActivityRules.check(
        const ActivityInput(isOngoing: true),
        today: today,
      );
      expect(noStart.has(ActivityField.start, RecordIssueKind.invalid), isTrue);
      final approxStart = ActivityRules.check(
        ActivityInput(start: approx('2026-11-17', 500), isOngoing: true),
        today: today,
      );
      expect(
        approxStart.has(ActivityField.start, RecordIssueKind.invalid),
        isTrue,
      );
    });

    test('UT-VAL-08 a running timer with a live start and no end is valid '
        'and is not "empty"', () {
      final check = ActivityRules.check(
        ActivityInput(type: ActivityType.walk, start: live(), isOngoing: true),
        today: today,
      );
      expect(check.isValid, isTrue);
      expect(check.value!.isOngoing, isTrue);
      expect(check.value!.isEmpty, isFalse);
    });

    test('UT-VAL-08 "Starting now" is allowed for the start of an activity '
        'that has stopped', () {
      final check = ActivityRules.check(
        ActivityInput(
          type: ActivityType.walk,
          start: live(),
          end: approx('2026-11-17', 700),
        ),
        today: today,
      );
      expect(check.isValid, isTrue);
    });

    test('UT-VAL-13 texts of only spaces are saved as empty, not refused '
        '(EC-ENTRY-02)', () {
      final check = ActivityRules.check(
        const ActivityInput(
          type: ActivityType.other,
          customName: '   ',
          notes: '  ',
        ),
        today: today,
      );
      expect(check.isValid, isTrue);
      expect(check.value!.customName, isNull);
      expect(check.value!.notes, isNull);
    });

    test('UT-VAL-08 texts are trimmed', () {
      final check = ActivityRules.check(
        const ActivityInput(
          type: ActivityType.other,
          customName: '  Cycling ',
          notes: ' x ',
        ),
        today: today,
      );
      expect(check.value!.customName, 'Cycling');
      expect(check.value!.notes, 'x');
    });

    test('UT-VAL-08 the custom name is dropped when the type is not '
        '"Other"', () {
      final check = ActivityRules.check(
        const ActivityInput(type: ActivityType.walk, customName: 'Cycling'),
        today: today,
      );
      expect(check.value!.customName, isNull);
    });

    test('UT-VAL-08 limits: custom name 60 and notes 5000 characters', () {
      expect(
        ActivityRules.check(
          ActivityInput(
            type: ActivityType.other,
            customName: 'a' * 60,
            notes: 'b' * 5000,
          ),
          today: today,
        ).isValid,
        isTrue,
      );
      final tooLong = ActivityRules.check(
        ActivityInput(
          type: ActivityType.other,
          customName: 'a' * 61,
          notes: 'b' * 5001,
        ),
        today: today,
      );
      expect(
        tooLong.has(ActivityField.customName, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(tooLong.has(ActivityField.notes, RecordIssueKind.tooLong), isTrue);
    });

    test('UT-VAL-08 lengths count characters, not UTF-16 units', () {
      // 30 emoji are 60 characters (and 60 UTF-16 units each pair twice).
      expect(
        ActivityRules.check(
          ActivityInput(type: ActivityType.other, customName: '😀' * 60),
          today: today,
        ).isValid,
        isTrue,
      );
      expect(
        ActivityRules.check(
          ActivityInput(type: ActivityType.other, customName: '😀' * 61),
          today: today,
        ).isValid,
        isFalse,
      );
    });

    test('UT-VAL-08 more than 20 attachments are refused', () {
      final check = ActivityRules.check(
        const ActivityInput(),
        today: today,
        attachmentCount: 21,
      );
      expect(
        check.has(ActivityField.attachments, RecordIssueKind.tooMany),
        isTrue,
      );
      expect(
        ActivityRules.check(
          const ActivityInput(),
          today: today,
          attachmentCount: 20,
        ).isValid,
        isTrue,
      );
    });

    test('UT-VAL-08 a start or end after today is refused', () {
      expect(
        ActivityRules.check(
          ActivityInput(start: approx('2026-11-17', 1000)),
          today: today,
        ).isValid,
        isTrue,
      );
      final future = ActivityRules.check(
        ActivityInput(
          start: approx('2026-11-18', 100),
          end: approx('2026-11-19', 100),
        ),
        today: today,
      );
      expect(
        future.has(ActivityField.start, RecordIssueKind.futureDate),
        isTrue,
      );
      expect(future.has(ActivityField.end, RecordIssueKind.futureDate), isTrue);
    });

    test('UT-VAL-08 an end that is not after the start is refused; a bucket '
        'end the same morning is fine', () {
      final same = ActivityRules.check(
        ActivityInput(
          start: approx('2026-11-17', 500),
          end: approx('2026-11-17', 500),
        ),
        today: today,
      );
      expect(
        same.has(ActivityField.end, RecordIssueKind.endNotAfterStart),
        isTrue,
      );
      final bucket = ActivityRules.check(
        ActivityInput(
          start: approx('2026-11-17', 500),
          end: EventTime.bucket(
            localDate: '2026-11-17',
            bucket: TimeBucket.morning,
            zone: zone,
          ),
        ),
        today: today,
      );
      expect(bucket.isValid, isTrue);
    });

    test('UT-VAL-08 the type keys are the stored ones (PD-08)', () {
      expect(
        [for (final t in ActivityType.values) t.key],
        [
          'wake_up',
          'sleep',
          'walk',
          'run',
          'exercise',
          'yoga',
          'sitting',
          'bathroom',
          'other',
        ],
      );
      expect(ActivityType.fromKey('run'), ActivityType.run);
      expect(ActivityType.fromKey(null), isNull);
      expect(ActivityType.fromKey('swim'), isNull);
    });
  });
}
