import '../../../core/domain/record_rules.dart';
import 'dose.dart';

/// The result of checking the dose form.
typedef DoseCheck = RecordCheck<DoseField, DoseInput>;

/// The validation of a medicine dose (`02_FEATURES.md` §6, D-23, D-40,
/// `05_DATA_MODEL.md` §2.5).
///
/// Only consistency is checked, never completeness: a ticked item with no
/// "Instead of" or with no medicine is valid ("substitute, not specified").
/// An item's own medicine may not be in its own "Instead of" (EC-MED-04,
/// owner Q-44).
abstract final class DoseRules {
  /// The most medicines one dose may list.
  static const int maxItems = 10;

  /// The most "Instead of" medicines one item may list.
  static const int maxReplaced = 10;

  /// The longest item amount, in characters.
  static const int maxAmountLength = 40;

  /// Checks [input] on the date [today] (`YYYY-MM-DD`) with
  /// [attachmentCount] attachments in the form.
  ///
  /// A valid result holds the cleaned input: texts trimmed, blank items
  /// dropped (EC-ENTRY-09), repeated "Instead of" medicines removed, and the
  /// "Instead of" of an item that is not ticked dropped (UT-SUB-07).
  static DoseCheck check(
    DoseInput input, {
    required String today,
    int attachmentCount = 0,
  }) {
    final items = RecordRules.dropBlankRows([
      for (final item in input.items)
        DoseItemInput(
          medicineId: item.medicineId,
          amount: RecordRules.cleanText(item.amount),
          actualFoodRelation: item.actualFoodRelation,
          isSubstitute: item.isSubstitute,
          nameSnapshot: item.nameSnapshot,
          // "Instead of" belongs to a ticked item only; unticking drops it.
          replacedMedicineIds: item.isSubstitute
              ? RecordRules.uniqueIds(item.replacedMedicineIds)
              : const [],
          erasedReplacedNames: item.isSubstitute
              ? item.erasedReplacedNames
              : const [],
        ),
    ], (item) => item.isBlank);
    final cleaned = DoseInput(
      start: input.start,
      items: items,
      newMedicines: input.newMedicines,
      notes: RecordRules.cleanText(input.notes),
    );
    final issues = [
      ...RecordRules.timeIssues(
        startField: DoseField.start,
        endField: DoseField.start,
        start: cleaned.start,
        end: null,
        today: today,
        allowLiveStart: false,
      ),
      if (items.length > maxItems)
        const RecordIssue(DoseField.items, RecordIssueKind.tooMany),
      if (items.any(
        (item) => !RecordRules.fitsLength(item.amount, maxAmountLength),
      ))
        const RecordIssue(DoseField.itemAmount, RecordIssueKind.tooLong),
      if (items.any(
        (item) =>
            item.replacedMedicineIds.length + item.erasedReplacedNames.length >
            maxReplaced,
      ))
        const RecordIssue(DoseField.replaced, RecordIssueKind.tooMany),
      // EC-MED-04: "A medicine can't replace itself".
      if (items.any(
        (item) =>
            item.medicineId != null &&
            item.replacedMedicineIds.contains(item.medicineId),
      ))
        const RecordIssue(DoseField.replaced, RecordIssueKind.invalid),
      ...RecordRules.commonIssues(
        notesField: DoseField.notes,
        attachmentsField: DoseField.attachments,
        notes: cleaned.notes,
        attachmentCount: attachmentCount,
      ),
    ];
    return issues.isEmpty
        ? DoseCheck.valid(cleaned)
        : DoseCheck.invalid(issues);
  }
}
