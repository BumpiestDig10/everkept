import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/doctor_visits/domain/visit_rules.dart';

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');
  const today = '2026-11-15';
  EventTime clock(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  VisitCheck check(DoctorVisitInput input, {int attachments = 0}) =>
      VisitRules.check(input, today: today, attachmentCount: attachments);

  group('VisitRules', () {
    test('UT-VAL-03 a visit with no fields at all is valid (D-40)', () {
      final result = check(const DoctorVisitInput());
      expect(result.isValid, isTrue);
      expect(result.issues, isEmpty);
      expect(result.value!.isEmpty, isTrue);
    });

    test('UT-VAL-03 a visit with only a doctor name is valid', () {
      final result = check(const DoctorVisitInput(doctorName: 'Dr. Test'));
      expect(result.isValid, isTrue);
      expect(result.value!.doctorName, 'Dr. Test');
      expect(result.value!.isEmpty, isFalse);
    });

    test('UT-VAL-04 the reason text is optional for every reason type', () {
      for (final type in [null, ...VisitReasonType.values]) {
        final result = check(DoctorVisitInput(reasonType: type));
        expect(result.isValid, isTrue, reason: 'reason type $type');
        expect(result.value!.reasonText, isNull);
      }
    });

    test('UT-VAL-04 Symptoms and Other with a text are valid too', () {
      for (final type in [VisitReasonType.symptoms, VisitReasonType.other]) {
        final result = check(
          DoctorVisitInput(reasonType: type, reasonText: 'Headache for days'),
        );
        expect(result.isValid, isTrue);
        expect(result.value!.reasonText, 'Headache for days');
      }
    });

    test('UT-VAL-13 a visit with every field empty is valid and has no '
        'content (D-40, EC-ENTRY-08)', () {
      final result = check(
        const DoctorVisitInput(
          reasonText: '   ',
          hospitalName: ' ',
          doctorName: '',
          notes: '\n  ',
        ),
      );
      expect(result.isValid, isTrue);
      final v = result.value!;
      expect(v.reasonType, isNull);
      expect(v.reasonText, isNull);
      expect(v.hospitalName, isNull);
      expect(v.doctorName, isNull);
      expect(v.notes, isNull);
      expect(v.start, isNull);
      expect(v.end, isNull);
      expect(v.isEmpty, isTrue);
    });

    test('texts are trimmed and kept as typed otherwise', () {
      final result = check(
        const DoctorVisitInput(
          hospitalName: '  City Hospital ',
          doctorName: ' Dr. Test ',
          reasonText: ' sore throat ',
          notes: ' bring the report ',
        ),
      );
      final v = result.value!;
      expect(v.hospitalName, 'City Hospital');
      expect(v.doctorName, 'Dr. Test');
      expect(v.reasonText, 'sore throat');
      expect(v.notes, 'bring the report');
    });

    test('text limits: reason 2000, hospital 120, doctor 120, notes 5000', () {
      expect(
        check(
          DoctorVisitInput(
            reasonText: 'a' * 2000,
            hospitalName: 'a' * 120,
            doctorName: 'a' * 120,
            notes: 'a' * 5000,
          ),
        ).isValid,
        isTrue,
      );
      final tooLong = check(
        DoctorVisitInput(
          reasonText: 'a' * 2001,
          hospitalName: 'a' * 121,
          doctorName: 'a' * 121,
          notes: 'a' * 5001,
        ),
      );
      expect(tooLong.isValid, isFalse);
      expect(tooLong.value, isNull);
      for (final field in [
        VisitField.reasonText,
        VisitField.hospital,
        VisitField.doctor,
        VisitField.notes,
      ]) {
        expect(tooLong.has(field, RecordIssueKind.tooLong), isTrue);
      }
    });

    test('Hindi text is counted in characters', () {
      expect(check(DoctorVisitInput(notes: 'सिर' * 1666)).isValid, isTrue);
      expect(
        check(DoctorVisitInput(notes: 'सि' * 2501)).has(VisitField.notes),
        isTrue,
      );
    });

    test('more than 20 attachments are refused', () {
      expect(check(const DoctorVisitInput(), attachments: 20).isValid, isTrue);
      expect(
        check(
          const DoctorVisitInput(),
          attachments: 21,
        ).has(VisitField.attachments, RecordIssueKind.tooMany),
        isTrue,
      );
    });

    test('a visit with a start only, an end only or both is valid', () {
      expect(check(DoctorVisitInput(start: clock(today, 600))).isValid, isTrue);
      expect(check(DoctorVisitInput(end: clock(today, 600))).isValid, isTrue);
      expect(
        check(
          DoctorVisitInput(start: clock(today, 600), end: clock(today, 660)),
        ).isValid,
        isTrue,
      );
    });

    test('a bucket or date-only time is valid', () {
      expect(
        check(
          DoctorVisitInput(
            start: EventTime.bucket(
              localDate: today,
              bucket: TimeBucket.morning,
              zone: zone,
            ),
            end: EventTime.dateOnly(localDate: today, zone: zone),
          ),
        ).isValid,
        isTrue,
      );
    });

    test('a date after today is refused for the start and for the end', () {
      final result = check(
        DoctorVisitInput(
          start: clock('2026-11-16', 600),
          end: clock('2026-11-17', 600),
        ),
      );
      expect(result.has(VisitField.start, RecordIssueKind.futureDate), isTrue);
      expect(result.has(VisitField.end, RecordIssueKind.futureDate), isTrue);
    });

    test('an end at or before the start is refused', () {
      expect(
        check(
          DoctorVisitInput(start: clock(today, 600), end: clock(today, 600)),
        ).has(VisitField.end, RecordIssueKind.endNotAfterStart),
        isTrue,
      );
      expect(
        check(
          DoctorVisitInput(start: clock(today, 600), end: clock(today, 599)),
        ).has(VisitField.end, RecordIssueKind.endNotAfterStart),
        isTrue,
      );
    });

    test('"Starting now" is not offered for a visit', () {
      final live = EventTime.live(localDate: today, minute: 600, zone: zone);
      expect(
        check(DoctorVisitInput(start: live))
            .has(VisitField.start, RecordIssueKind.liveNotAllowed),
        isTrue,
      );
    });

    test('linked symptoms lose repeats and keep their order', () {
      final result = check(
        const DoctorVisitInput(linkedSymptomIds: ['s2', 's1', 's2']),
      );
      expect(result.value!.linkedSymptomIds, ['s2', 's1']);
      expect(result.value!.isEmpty, isFalse);
    });

    test('VisitReasonType.fromKey maps the stored keys', () {
      expect(
        VisitReasonType.fromKey('general_checkup'),
        VisitReasonType.generalCheckup,
      );
      expect(VisitReasonType.fromKey('symptoms'), VisitReasonType.symptoms);
      expect(VisitReasonType.fromKey('other'), VisitReasonType.other);
      expect(VisitReasonType.fromKey(null), isNull);
      expect(VisitReasonType.fromKey('x'), isNull);
    });
  });
}
