import '../../../core/time/time_bucket.dart';
import 'medicine.dart';

/// One food instruction the user entered for a medicine's schedule time.
final class FoodInstruction {
  /// Creates an instruction.
  const FoodInstruction({required this.relation, this.minute, this.bucket});

  /// The instruction: before food, after food, ...
  final FoodRelation relation;

  /// The schedule time as a clock minute, or `null`.
  final int? minute;

  /// The schedule time as a time-of-day bucket, or `null`.
  final TimeBucket? bucket;

  @override
  bool operator ==(Object other) =>
      other is FoodInstruction &&
      other.relation == relation &&
      other.minute == minute &&
      other.bucket == bucket;

  @override
  int get hashCode => Object.hash(relation, minute, bucket);
}

/// The non-blocking warning under a dose item (PD-28): the food instructions
/// the user entered on the medicine's schedule, and whether the actual
/// relation noted on the dose differs from all of them.
///
/// The app only shows what the user entered as the doctor's instruction; it
/// gives no advice. The warning never pre-fills the actual relation and never
/// blocks saving.
final class FoodRelationWarning {
  const FoodRelationWarning._(this.instructions, this.isHighlighted);

  /// The instructions, in schedule order; never empty.
  final List<FoodInstruction> instructions;

  /// True when an actual relation was chosen and equals none of the
  /// [instructions].
  final bool isHighlighted;

  /// The warning for a medicine with [schedule], or `null` when no schedule
  /// time has a food relation. [actual] is what the user chose for the dose,
  /// `null` when nothing was chosen (then nothing is highlighted).
  static FoodRelationWarning? forSchedule(
    List<ScheduleTimeInput> schedule, {
    FoodRelation? actual,
  }) {
    final instructions = [
      for (final row in schedule)
        if (row.foodRelation != null)
          FoodInstruction(
            relation: row.foodRelation!,
            minute: row.minute,
            bucket: row.bucket,
          ),
    ];
    if (instructions.isEmpty) return null;
    final differs =
        actual != null && !instructions.any((i) => i.relation == actual);
    return FoodRelationWarning._(instructions, differs);
  }
}
