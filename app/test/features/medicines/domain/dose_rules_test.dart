import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/domain/record_rules.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/dose_rules.dart';
import 'package:health_journal/features/medicines/domain/food_relation_warning.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';

void main() {
  const today = '2026-11-15';
  DoseCheck check(DoseInput input, {int attachments = 0}) =>
      DoseRules.check(input, today: today, attachmentCount: attachments);

  DoseItemInput item(
    String id, {
    bool sub = false,
    List<String> instead = const [],
  }) => DoseItemInput(
    medicineId: id,
    isSubstitute: sub,
    replacedMedicineIds: instead,
  );

  group('substitution consistency (per item, owner Q-44)', () {
    test('UT-SUB-01 is_substitution is on exactly when an item is ticked', () {
      expect(
        check(DoseInput(items: [item('b', sub: true)])).value!.isSubstitution,
        isTrue,
      );
      expect(
        check(DoseInput(items: [item('a'), item('b')])).value!.isSubstitution,
        isFalse,
      );
      expect(check(const DoseInput()).value!.isSubstitution, isFalse);
    });

    test('UT-SUB-02 B instead of A is valid', () {
      final result = check(
        DoseInput(
          items: [
            item('b', sub: true, instead: ['a']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.items.single.replacedMedicineIds, ['a']);
    });

    test('UT-SUB-03 B and C both instead of A is valid', () {
      final result = check(
        DoseInput(
          items: [
            item('b', sub: true, instead: ['a']),
            item('c', sub: true, instead: ['a']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('UT-SUB-04 C instead of A and B is valid', () {
      final result = check(
        DoseInput(
          items: [
            item('c', sub: true, instead: ['a', 'b']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.items.single.replacedMedicineIds, ['a', 'b']);
    });

    test('UT-SUB-05 A normal and C instead of B is valid', () {
      final result = check(
        DoseInput(
          items: [
            item('a'),
            item('c', sub: true, instead: ['b']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.items.first.isSubstitute, isFalse);
    });

    test('UT-SUB-05 B instead of A and D instead of C keep each pair', () {
      final result = check(
        DoseInput(
          items: [
            item('b', sub: true, instead: ['a']),
            item('d', sub: true, instead: ['c']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.items[0].replacedMedicineIds, ['a']);
      expect(result.value!.items[1].replacedMedicineIds, ['c']);
    });

    test('UT-SUB-06 a ticked item with no Instead of is valid and kept', () {
      final result = check(DoseInput(items: [item('b', sub: true)]));
      expect(result.isValid, isTrue);
      expect(result.value!.items.single.replacedMedicineIds, isEmpty);
    });

    test('UT-SUB-06 an item with only the tick (no medicine) is not blank', () {
      final result = check(
        const DoseInput(items: [DoseItemInput(isSubstitute: true)]),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.items, hasLength(1));
      expect(result.value!.items.single.medicineId, isNull);
      expect(result.value!.isSubstitution, isTrue);
    });

    test('UT-SUB-07 an item whose own medicine is in its Instead of is '
        'refused', () {
      final result = check(
        DoseInput(
          items: [
            item('a', sub: true, instead: ['a']),
          ],
        ),
      );
      expect(result.has(DoseField.replaced, RecordIssueKind.invalid), isTrue);
    });

    test('UT-SUB-07 a medicine in another item\'s list is fine', () {
      final result = check(
        DoseInput(
          items: [
            item('a'),
            item('c', sub: true, instead: ['a']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('UT-SUB-07 more than 10 in one item\'s Instead of is refused', () {
      List<String> ids(int n) => [for (var i = 0; i < n; i++) 'r$i'];
      expect(
        check(DoseInput(items: [item('b', sub: true, instead: ids(10))]))
            .isValid,
        isTrue,
      );
      expect(
        check(DoseInput(items: [item('b', sub: true, instead: ids(11))]))
            .has(DoseField.replaced, RecordIssueKind.tooMany),
        isTrue,
      );
    });

    test('UT-SUB-07 Instead of on an item that is not ticked is dropped', () {
      final result = check(
        DoseInput(
          items: [
            item('b', instead: ['a']),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(result.value!.items.single.replacedMedicineIds, isEmpty);
    });

    test('repeated Instead of medicines of one item count once', () {
      final result = check(
        DoseInput(
          items: [
            item('c', sub: true, instead: ['a', 'a', 'b']),
          ],
        ),
      );
      expect(result.value!.items.single.replacedMedicineIds, ['a', 'b']);
    });
  });

  group('DoseRules', () {
    test('UT-VAL-13 a dose with every field empty is valid (D-40)', () {
      final result = check(const DoseInput());
      expect(result.isValid, isTrue);
      expect(result.value!.isEmpty, isTrue);
    });

    test('blank items are dropped, items with only an amount are kept', () {
      final result = check(
        const DoseInput(
          items: [
            DoseItemInput(),
            DoseItemInput(amount: '  '),
            DoseItemInput(amount: ' 1 tablet '),
          ],
        ),
      );
      expect(result.value!.items, hasLength(1));
      expect(result.value!.items.single.amount, '1 tablet');
    });

    test('at most 10 items', () {
      List<DoseItemInput> items(int n) => [
        for (var i = 0; i < n; i++) item('m$i'),
      ];
      expect(check(DoseInput(items: items(10))).isValid, isTrue);
      expect(check(DoseInput(items: items(11))).has(DoseField.items), isTrue);
    });

    test('item amount 40 characters valid, 41 refused', () {
      expect(
        check(DoseInput(items: [DoseItemInput(amount: 'x' * 40)])).isValid,
        isTrue,
      );
      expect(
        check(DoseInput(items: [DoseItemInput(amount: 'x' * 41)]))
            .has(DoseField.itemAmount, RecordIssueKind.tooLong),
        isTrue,
      );
    });

    test('UT-VAL-12 notes over 5000 characters are refused', () {
      expect(check(DoseInput(notes: 'n' * 5000)).isValid, isTrue);
      expect(check(DoseInput(notes: 'n' * 5001)).has(DoseField.notes), isTrue);
    });

    test('more than 20 attachments are refused', () {
      expect(
        check(const DoseInput(), attachments: 21).has(DoseField.attachments),
        isTrue,
      );
    });
  });

  group('FoodRelationWarning', () {
    const schedule = [
      ScheduleTimeInput(minute: 480, foodRelation: FoodRelation.afterFood),
      ScheduleTimeInput(
        bucket: TimeBucket.night,
        foodRelation: FoodRelation.beforeFood,
      ),
      ScheduleTimeInput(minute: 780),
    ];

    test('UT-SUB-08 lists both instructions, nothing highlighted without an '
        'actual relation', () {
      final warning = FoodRelationWarning.forSchedule(schedule);
      expect(warning, isNotNull);
      expect(warning!.instructions, [
        const FoodInstruction(relation: FoodRelation.afterFood, minute: 480),
        const FoodInstruction(
          relation: FoodRelation.beforeFood,
          bucket: TimeBucket.night,
        ),
      ]);
      expect(warning.isHighlighted, isFalse);
    });

    test(
      'UT-SUB-08 an actual relation that differs from all is highlighted',
      () {
        final warning = FoodRelationWarning.forSchedule(
          schedule,
          actual: FoodRelation.emptyStomach,
        );
        expect(warning!.isHighlighted, isTrue);
      },
    );

    test('UT-SUB-08 an actual relation equal to one instruction is not '
        'highlighted', () {
      final warning = FoodRelationWarning.forSchedule(
        schedule,
        actual: FoodRelation.beforeFood,
      );
      expect(warning!.isHighlighted, isFalse);
    });

    test('UT-SUB-08 no instruction means no warning', () {
      expect(FoodRelationWarning.forSchedule(const []), isNull);
      expect(
        FoodRelationWarning.forSchedule(const [ScheduleTimeInput(minute: 1)]),
        isNull,
      );
    });

    test('UT-SUB-08 the warning never blocks or pre-fills: a dose with a '
        'differing relation is valid and keeps exactly what was chosen', () {
      final result = check(
        const DoseInput(
          items: [
            DoseItemInput(
              medicineId: 'a',
              actualFoodRelation: FoodRelation.emptyStomach,
            ),
            DoseItemInput(medicineId: 'b'),
          ],
        ),
      );
      expect(result.isValid, isTrue);
      expect(
        result.value!.items.first.actualFoodRelation,
        FoodRelation.emptyStomach,
      );
      expect(result.value!.items.last.actualFoodRelation, isNull);
    });
  });
}
