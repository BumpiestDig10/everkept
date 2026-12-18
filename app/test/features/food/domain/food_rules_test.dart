import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/domain/food_rules.dart';

void main() {
  final zone = ZoneRef.iana('Asia/Kolkata');
  const today = '2026-11-17';

  EventTime approx(String date, int minute) =>
      EventTime.approx(localDate: date, minute: minute, zone: zone);

  group('FoodRules', () {
    test('UT-VAL-07 food with no description, no category and no time is '
        'valid (D-40)', () {
      final check = FoodRules.check(const FoodEntryInput(), today: today);
      expect(check.isValid, isTrue);
      expect(check.value!.isEmpty, isTrue);
    });

    test('UT-VAL-07 only a category, or only a quantity, is content', () {
      final category = FoodRules.check(
        const FoodEntryInput(category: FoodCategory.water),
        today: today,
      );
      expect(category.isValid, isTrue);
      expect(category.value!.isEmpty, isFalse);
      final quantity = FoodRules.check(
        const FoodEntryInput(quantity: '250 ml'),
        today: today,
      );
      expect(quantity.value!.isEmpty, isFalse);
    });

    test('UT-VAL-13 texts of only spaces are saved as empty, not refused '
        '(EC-ENTRY-02)', () {
      final check = FoodRules.check(
        const FoodEntryInput(description: '   ', quantity: ' ', notes: '  '),
        today: today,
      );
      expect(check.isValid, isTrue);
      expect(check.value!.description, isNull);
      expect(check.value!.quantity, isNull);
      expect(check.value!.notes, isNull);
      expect(check.value!.isEmpty, isTrue);
    });

    test('UT-VAL-07 texts are trimmed', () {
      final check = FoodRules.check(
        const FoodEntryInput(description: '  2 rotis, dal  ', quantity: ' 1 '),
        today: today,
      );
      expect(check.value!.description, '2 rotis, dal');
      expect(check.value!.quantity, '1');
    });

    test('UT-VAL-07 limits: 500, 60 and 5000 characters', () {
      expect(
        FoodRules.check(
          FoodEntryInput(
            description: 'a' * 500,
            quantity: 'b' * 60,
            notes: 'c' * 5000,
          ),
          today: today,
        ).isValid,
        isTrue,
      );
      final check = FoodRules.check(
        FoodEntryInput(
          description: 'a' * 501,
          quantity: 'b' * 61,
          notes: 'c' * 5001,
        ),
        today: today,
      );
      expect(check.isValid, isFalse);
      expect(check.has(FoodField.description, RecordIssueKind.tooLong), isTrue);
      expect(check.has(FoodField.quantity, RecordIssueKind.tooLong), isTrue);
      expect(check.has(FoodField.notes, RecordIssueKind.tooLong), isTrue);
    });

    test('UT-VAL-07 lengths count characters, not UTF-16 units', () {
      // 500 emoji are 500 characters, although each is two UTF-16 units.
      expect(
        FoodRules.check(
          FoodEntryInput(description: '🙂' * 500),
          today: today,
        ).isValid,
        isTrue,
      );
      expect(
        FoodRules.check(
          FoodEntryInput(description: '🙂' * 501),
          today: today,
        ).isValid,
        isFalse,
      );
    });

    test('UT-VAL-07 more than 20 attachments are refused', () {
      expect(
        FoodRules.check(
          const FoodEntryInput(),
          today: today,
          attachmentCount: 20,
        ).isValid,
        isTrue,
      );
      final check = FoodRules.check(
        const FoodEntryInput(),
        today: today,
        attachmentCount: 21,
      );
      expect(check.has(FoodField.attachments, RecordIssueKind.tooMany), isTrue);
    });

    test('UT-VAL-07 a start or end after today is refused, today and earlier '
        'are accepted', () {
      expect(
        FoodRules.check(
          FoodEntryInput(start: approx(today, 1100)),
          today: today,
        ).isValid,
        isTrue,
      );
      final check = FoodRules.check(
        FoodEntryInput(
          start: approx('2026-11-18', 480),
          end: approx('2026-11-19', 480),
        ),
        today: today,
      );
      expect(check.has(FoodField.start, RecordIssueKind.futureDate), isTrue);
      expect(check.has(FoodField.end, RecordIssueKind.futureDate), isTrue);
    });

    test('UT-VAL-07 an end that is not after the start is refused; a start '
        'only or an end only is valid (D-41)', () {
      final same = FoodRules.check(
        FoodEntryInput(start: approx(today, 600), end: approx(today, 600)),
        today: today,
      );
      expect(same.has(FoodField.end, RecordIssueKind.endNotAfterStart), isTrue);
      expect(
        FoodRules.check(
          FoodEntryInput(start: approx(today, 600), end: approx(today, 601)),
          today: today,
        ).isValid,
        isTrue,
      );
      expect(
        FoodRules.check(
          FoodEntryInput(end: approx(today, 600)),
          today: today,
        ).isValid,
        isTrue,
      );
      expect(
        FoodRules.check(
          FoodEntryInput(
            start: EventTime.bucket(
              localDate: today,
              bucket: TimeBucket.morning,
              zone: zone,
            ),
          ),
          today: today,
        ).isValid,
        isTrue,
      );
    });

    test('UT-VAL-07 "Starting now" is not allowed for food', () {
      final live = EventTime.live(localDate: today, minute: 600, zone: zone);
      final check = FoodRules.check(FoodEntryInput(start: live), today: today);
      expect(
        check.has(FoodField.start, RecordIssueKind.liveNotAllowed),
        isTrue,
      );
    });

    test('UT-VAL-07 the category keys are the stored ones (PD-07)', () {
      expect(FoodCategory.values.map((c) => c.key), [
        'meal',
        'snack',
        'drink',
        'water',
      ]);
      expect(FoodCategory.fromKey('drink'), FoodCategory.drink);
      expect(FoodCategory.fromKey('nope'), isNull);
      expect(FoodCategory.fromKey(null), isNull);
    });
  });
}
