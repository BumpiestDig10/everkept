import '../../../core/time/time_bucket.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';
import '../domain/record_content.dart';

/// The words for the stored values of one side of a comparison.
final class RecordWords {
  /// Words for the rows of [content].
  RecordWords(this.texts, this.content);

  /// The app's texts.
  final AppLocalizations texts;

  /// The side's rows.
  final RecordContent content;

  /// The reason type of a visit.
  String? reason(String? key) => switch (key) {
    'general_checkup' => texts.visit_reasonGeneral,
    'symptoms' => texts.visit_reasonSymptoms,
    'other' => texts.visit_reasonOther,
    _ => null,
  };

  /// A medicine's form.
  String? form(String? key) => switch (key) {
    'tablet' => texts.medicine_formTablet,
    'capsule' => texts.medicine_formCapsule,
    'syrup' => texts.medicine_formSyrup,
    'injection' => texts.medicine_formInjection,
    'drops' => texts.medicine_formDrops,
    'inhaler' => texts.medicine_formInhaler,
    'cream_ointment' => texts.medicine_formCreamOintment,
    'powder' => texts.medicine_formPowder,
    'other' => texts.medicine_formOther,
    _ => null,
  };

  /// Yes, no or nothing.
  String? yesNo(Object? value) => switch (value) {
    1 => texts.medicineForm_yes,
    0 => texts.medicineForm_no,
    _ => null,
  };

  /// A medicine's status.
  String? status(String? key) => switch (key) {
    'active' => texts.medicine_statusActive,
    'stopped' => texts.medicine_statusStopped,
    _ => null,
  };

  /// A food relation.
  String? foodRelation(String? key) => switch (key) {
    'before_food' => texts.medicine_foodBefore,
    'after_food' => texts.medicine_foodAfter,
    'empty_stomach' => texts.medicine_foodEmptyStomach,
    'no_instruction' => texts.medicine_foodNoInstruction,
    _ => null,
  };

  /// A food category.
  String? category(String? key) => switch (key) {
    'meal' => texts.food_categoryMeal,
    'snack' => texts.food_categorySnack,
    'drink' => texts.food_categoryDrink,
    'water' => texts.food_categoryWater,
    _ => null,
  };

  /// An activity type.
  String? activity(String? key) => switch (key) {
    'wake_up' => texts.activity_typeWakeUp,
    'sleep' => texts.activity_typeSleep,
    'walk' => texts.activity_typeWalk,
    'run' => texts.activity_typeRun,
    'exercise' => texts.activity_typeExercise,
    'yoga' => texts.activity_typeYoga,
    'sitting' => texts.activity_typeSitting,
    'bathroom' => texts.activity_typeBathroom,
    'other' => texts.activity_typeOther,
    _ => null,
  };

  String? _bucket(String? key) =>
      switch (key == null ? null : TimeBucket.fromKey(key)) {
        TimeBucket.lateNight => texts.time_bucketLateNight,
        TimeBucket.earlyMorning => texts.time_bucketEarlyMorning,
        TimeBucket.morning => texts.time_bucketMorning,
        TimeBucket.afternoon => texts.time_bucketAfternoon,
        TimeBucket.evening => texts.time_bucketEvening,
        TimeBucket.night => texts.time_bucketNight,
        null => null,
      };

  /// One daily dose time of a medicine.
  String schedule(BackupRow row) {
    final minute = row['minute'] as int?;
    // A daily wall-clock time: it has no date or zone to convert.
    final clock = minute == null
        ? _bucket(row['bucket'] as String?)
        : '${(minute ~/ 60).toString().padLeft(2, '0')}:'
              '${(minute % 60).toString().padLeft(2, '0')}';
    return [
      clock ?? texts.restore_notSet,
      ?foodRelation(row['food_relation'] as String?),
      ?(row['amount_override'] as String?),
    ].join(', ');
  }

  /// One medicine of a dose, with what it replaced.
  String doseItem(BackupRow item, List<BackupRow> replaced) {
    final instead = [
      for (final row in replaced)
        if (row['item_id'] == item['id'])
          row['medicine_name_snapshot']! as String,
    ];
    return [
      item['medicine_name_snapshot'] as String? ??
          texts.dose_medicineNotSpecified,
      ?(item['amount'] as String?),
      ?foodRelation(item['actual_food_relation'] as String?),
      if (item['is_substitute'] == 1) texts.dose_substituteMark,
      if (instead.isNotEmpty) texts.dose_insteadOf(instead.join(', ')),
    ].join(', ');
  }

  BackupRow? _row(BackupTable table, String id) {
    for (final row in content.data.rows(table)) {
      if (row['id'] == id) return row;
    }
    return null;
  }

  /// A linked symptom by its description.
  String symptomName(String id) {
    final row = _row(BackupTable.symptoms, id);
    if (row == null) return texts.restore_linkedElsewhere;
    return row['description'] as String? ?? texts.symptom_notSpecified;
  }

  /// A linked visit by its hospital and doctor.
  String? visitName(String? id) {
    if (id == null) return null;
    final row = _row(BackupTable.doctorVisits, id);
    if (row == null) return texts.restore_linkedElsewhere;
    final name = [
      ?(row['hospital_name'] as String?),
      ?(row['doctor_name'] as String?),
    ].join(', ');
    return name.isEmpty ? texts.visit_notSpecified : name;
  }

  /// The kind of record of [table].
  String recordType(BackupTable table) => switch (table) {
    BackupTable.doctorVisits => texts.restore_typeVisit,
    BackupTable.medicines => texts.restore_typeMedicine,
    BackupTable.medicineDoses => texts.restore_typeDose,
    BackupTable.foodEntries => texts.restore_typeFood,
    BackupTable.activities => texts.restore_typeActivity,
    _ => texts.restore_typeSymptom,
  };

  /// A short line that tells one record from another.
  String summary(BackupTable table, BackupRow row) {
    String? text(String column) => row[column] as String?;
    return switch (table) {
          BackupTable.doctorVisits => visitName(row['id']! as String),
          BackupTable.medicines => text('name') ?? texts.medicine_unnamed,
          BackupTable.medicineDoses => [
            for (final item in content.doseItems(row['id']! as String))
              item['medicine_name_snapshot'] as String? ??
                  texts.dose_medicineNotSpecified,
          ].join(', '),
          BackupTable.foodEntries =>
            text('description') ?? texts.food_notSpecified,
          BackupTable.activities =>
            text('custom_name') ??
                activity(text('activity_type')) ??
                texts.activity_notSpecified,
          _ => text('description') ?? texts.symptom_notSpecified,
        } ??
        '';
  }
}
