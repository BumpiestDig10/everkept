import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/domain/medicine_rules.dart';

void main() {
  MedicineCheck check(MedicineInput input, {int attachments = 0}) =>
      MedicineRules.check(input, attachmentCount: attachments);

  group('MedicineRules', () {
    test('UT-VAL-13 a medicine with no fields at all is valid (D-40)', () {
      final result = check(const MedicineInput());
      expect(result.isValid, isTrue);
      expect(result.value!.isEmpty, isTrue);
      expect(result.value!.status, MedicineStatus.active);
    });

    test('UT-VAL-13 a medicine of only spaces is saved as empty', () {
      final result = check(
        const MedicineInput(
          name: '   ',
          strength: ' ',
          doseAmount: '',
          notes: '\n ',
          schedule: [ScheduleTimeInput(amountOverride: '  ')],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.isEmpty, isTrue);
    });

    test('UT-VAL-13 only a name, or only a status of Stopped, is content', () {
      expect(check(const MedicineInput(name: 'Medicine A')).isValid, isTrue);
      final stopped = check(
        const MedicineInput(status: MedicineStatus.stopped),
      );
      expect(stopped.isValid, isTrue);
      expect(stopped.value!.isEmpty, isFalse);
    });

    test('texts are trimmed and counted in characters', () {
      final result = check(
        const MedicineInput(name: '  Medicine A  ', strength: ' 650 mg '),
      );
      expect(result.value!.name, 'Medicine A');
      expect(result.value!.strength, '650 mg');
      // 120 Hindi letters are 120 characters even though they are longer in
      // UTF-16 or UTF-8 (EC-ENTRY-01).
      expect(check(MedicineInput(name: 'क' * 120)).isValid, isTrue);
      final tooLong = check(MedicineInput(name: 'क' * 121));
      expect(tooLong.has(MedicineField.name, RecordIssueKind.tooLong), isTrue);
    });

    test('limits of name 120, strength 40, amount per dose 40', () {
      expect(
        check(
          MedicineInput(
            name: 'a' * 120,
            strength: 'b' * 40,
            doseAmount: 'c' * 40,
          ),
        ).isValid,
        isTrue,
      );
      final result = check(
        MedicineInput(
          name: 'a' * 121,
          strength: 'b' * 41,
          doseAmount: 'c' * 41,
        ),
      );
      expect(result.has(MedicineField.name, RecordIssueKind.tooLong), isTrue);
      expect(
        result.has(MedicineField.strength, RecordIssueKind.tooLong),
        isTrue,
      );
      expect(
        result.has(MedicineField.doseAmount, RecordIssueKind.tooLong),
        isTrue,
      );
    });

    test('UT-VAL-12 notes of 5000 characters are valid, 5001 are refused', () {
      expect(check(MedicineInput(notes: 'n' * 5000)).isValid, isTrue);
      final result = check(MedicineInput(notes: 'n' * 5001));
      expect(result.has(MedicineField.notes, RecordIssueKind.tooLong), isTrue);
    });

    test('more than 20 attachments are refused', () {
      expect(check(const MedicineInput(), attachments: 20).isValid, isTrue);
      final result = check(const MedicineInput(), attachments: 21);
      expect(
        result.has(MedicineField.attachments, RecordIssueKind.tooMany),
        isTrue,
      );
    });

    test('the prescribing visit is kept only when prescribed is yes', () {
      final yes = check(
        const MedicineInput(isPrescribed: true, prescribedVisitId: 'visit-1'),
      );
      expect(yes.value!.prescribedVisitId, 'visit-1');
      for (final prescribed in [false, null]) {
        final result = check(
          MedicineInput(isPrescribed: prescribed, prescribedVisitId: 'visit-1'),
        );
        expect(result.isValid, isTrue);
        expect(result.value!.prescribedVisitId, isNull);
        expect(result.value!.isPrescribed, prescribed);
      }
    });
  });

  group('MedicineRules course dates', () {
    test('UT-VAL-05 an end date before the start date is refused', () {
      final result = check(
        const MedicineInput(
          courseStartDate: '2026-11-15',
          courseEndDate: '2026-11-14',
        ),
      );
      expect(
        result.has(MedicineField.courseEnd, RecordIssueKind.endNotAfterStart),
        isTrue,
      );
    });

    test('UT-VAL-05 the same day, or a later end, is valid', () {
      expect(
        check(
          const MedicineInput(
            courseStartDate: '2026-11-15',
            courseEndDate: '2026-11-15',
          ),
        ).isValid,
        isTrue,
      );
      expect(
        check(
          const MedicineInput(
            courseStartDate: '2026-11-15',
            courseEndDate: '2026-12-01',
          ),
        ).isValid,
        isTrue,
      );
    });

    test('UT-VAL-05 future dates are allowed for a course', () {
      final result = check(
        const MedicineInput(
          courseStartDate: '2999-01-01',
          courseEndDate: '2999-02-01',
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('a start only, an end only or neither is valid', () {
      expect(
        check(const MedicineInput(courseStartDate: '2026-11-15')).isValid,
        isTrue,
      );
      expect(
        check(const MedicineInput(courseEndDate: '2020-01-01')).isValid,
        isTrue,
      );
    });

    test('a date that is not a real date is refused', () {
      final result = check(
        const MedicineInput(
          courseStartDate: '2026-02-30',
          courseEndDate: 'tomorrow',
        ),
      );
      expect(
        result.has(MedicineField.courseStart, RecordIssueKind.invalid),
        isTrue,
      );
      expect(
        result.has(MedicineField.courseEnd, RecordIssueKind.invalid),
        isTrue,
      );
    });
  });

  group('MedicineRules schedule', () {
    List<ScheduleTimeInput> rows(int count) => [
      for (var i = 0; i < count; i++) ScheduleTimeInput(minute: 480 + i),
    ];

    test('UT-VAL-06 eight schedule times are valid, nine are refused', () {
      expect(check(MedicineInput(schedule: rows(8))).isValid, isTrue);
      final result = check(MedicineInput(schedule: rows(9)));
      expect(
        result.has(MedicineField.schedule, RecordIssueKind.tooMany),
        isTrue,
      );
    });

    test('UT-VAL-06 a time row with no time and no food relation is valid '
        'when it has an amount, and a completely blank row is dropped', () {
      final result = check(
        const MedicineInput(
          schedule: [
            ScheduleTimeInput(amountOverride: '2 tablets'),
            ScheduleTimeInput(),
            ScheduleTimeInput(foodRelation: FoodRelation.afterFood),
            ScheduleTimeInput(minute: 480),
            ScheduleTimeInput(bucket: TimeBucket.night),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      // EC-ENTRY-09: the blank row is gone, the four others are kept in order.
      expect(result.value!.schedule, hasLength(4));
      expect(result.value!.schedule.first.amountOverride, '2 tablets');
      expect(result.value!.schedule.every((row) => !row.isBlank), isTrue);
    });

    test(
      'blank rows are dropped before counting, so 8 kept + blanks is ok',
      () {
        final result = check(
          MedicineInput(
            schedule: [
              ...rows(8),
              const ScheduleTimeInput(),
              const ScheduleTimeInput(),
            ],
          ),
        );
        expect(result.isValid, isTrue);
        expect(result.value!.schedule, hasLength(8));
      },
    );

    test('a minute outside 0..1439, or a minute with a bucket, is refused', () {
      for (final row in [
        const ScheduleTimeInput(minute: -1),
        const ScheduleTimeInput(minute: 1440),
        const ScheduleTimeInput(minute: 480, bucket: TimeBucket.morning),
      ]) {
        final result = check(MedicineInput(schedule: [row]));
        expect(
          result.has(MedicineField.schedule, RecordIssueKind.invalid),
          isTrue,
          reason: '$row',
        );
      }
      // Any minute is fine (PD-02), including 23:59 and 00:00.
      expect(
        check(
          const MedicineInput(
            schedule: [
              ScheduleTimeInput(minute: 0),
              ScheduleTimeInput(minute: 493),
              ScheduleTimeInput(minute: 1439),
            ],
          ),
        ).isValid,
        isTrue,
      );
    });

    test('an amount override longer than 40 characters is refused', () {
      expect(
        check(
          MedicineInput(
            schedule: [ScheduleTimeInput(amountOverride: 'x' * 40)],
          ),
        ).isValid,
        isTrue,
      );
      final result = check(
        MedicineInput(schedule: [ScheduleTimeInput(amountOverride: 'x' * 41)]),
      );
      expect(
        result.has(MedicineField.scheduleAmount, RecordIssueKind.tooLong),
        isTrue,
      );
    });

    test('only a row with a clock time can have a reminder later', () {
      expect(const ScheduleTimeInput(minute: 480).hasClockTime, isTrue);
      expect(
        const ScheduleTimeInput(bucket: TimeBucket.morning).hasClockTime,
        isFalse,
      );
    });
  });

  group('keys', () {
    test('the stored keys match 05_DATA_MODEL.md §2.4', () {
      expect(MedicineForm.values.map((f) => f.key), [
        'tablet',
        'capsule',
        'syrup',
        'injection',
        'drops',
        'inhaler',
        'cream_ointment',
        'powder',
        'other',
      ]);
      expect(FoodRelation.values.map((f) => f.key), [
        'before_food',
        'after_food',
        'empty_stomach',
        'no_instruction',
      ]);
      expect(MedicineStatus.values.map((s) => s.key), ['active', 'stopped']);
    });

    test('fromKey reads every key back; unknown keys give null or active', () {
      for (final form in MedicineForm.values) {
        expect(MedicineForm.fromKey(form.key), form);
      }
      for (final relation in FoodRelation.values) {
        expect(FoodRelation.fromKey(relation.key), relation);
      }
      expect(MedicineForm.fromKey(null), isNull);
      expect(MedicineForm.fromKey('pill'), isNull);
      expect(FoodRelation.fromKey('with_food'), isNull);
      expect(MedicineStatus.fromKey('stopped'), MedicineStatus.stopped);
      expect(MedicineStatus.fromKey(null), MedicineStatus.active);
    });
  });
}
