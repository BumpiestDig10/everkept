import '../../../core/domain/record_rules.dart';
import 'food_entry.dart';

/// The result of checking the food form.
typedef FoodCheck = RecordCheck<FoodField, FoodEntryInput>;

/// The validation of a food or drink entry (`02_FEATURES.md` §7, PD-07,
/// D-40).
///
/// Nothing is required: an entry with no field filled in is valid. Only
/// values that were entered can be refused: a text over its limit, a date
/// after today, an end that is not after its start, "Starting now" (food has
/// none).
abstract final class FoodRules {
  /// The longest description, in characters.
  static const int maxDescriptionLength = 500;

  /// The longest quantity, in characters.
  static const int maxQuantityLength = 60;

  /// Checks [input] on the date [today] (`YYYY-MM-DD`, the current date in
  /// the display zone) with [attachmentCount] attachments in the form.
  ///
  /// A valid result holds the cleaned input: texts trimmed, texts of only
  /// spaces saved as empty (EC-ENTRY-02).
  static FoodCheck check(
    FoodEntryInput input, {
    required String today,
    int attachmentCount = 0,
  }) {
    final cleaned = FoodEntryInput(
      category: input.category,
      description: RecordRules.cleanText(input.description),
      quantity: RecordRules.cleanText(input.quantity),
      start: input.start,
      end: input.end,
      notes: RecordRules.cleanText(input.notes),
    );
    final issues = [
      ...RecordRules.textIssues(
        FoodField.description,
        cleaned.description,
        maxDescriptionLength,
      ),
      ...RecordRules.textIssues(
        FoodField.quantity,
        cleaned.quantity,
        maxQuantityLength,
      ),
      ...RecordRules.timeIssues(
        startField: FoodField.start,
        endField: FoodField.end,
        start: cleaned.start,
        end: cleaned.end,
        today: today,
        allowLiveStart: false,
      ),
      ...RecordRules.commonIssues(
        notesField: FoodField.notes,
        attachmentsField: FoodField.attachments,
        notes: cleaned.notes,
        attachmentCount: attachmentCount,
      ),
    ];
    return issues.isEmpty
        ? FoodCheck.valid(cleaned)
        : FoodCheck.invalid(issues);
  }
}
