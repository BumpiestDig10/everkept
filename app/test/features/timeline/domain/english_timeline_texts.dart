import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/timeline/domain/timeline_texts.dart';

import '../../../core/time/fake_time_texts.dart';

/// Plain English timeline texts for the builder tests.
class EnglishTimelineTexts implements TimelineTexts {
  /// Creates the texts.
  const EnglishTimelineTexts();

  static const _time = FakeTimeTexts();

  @override
  String bucketName(TimeBucket bucket) => _time.bucketName(bucket);

  @override
  String sometimeIn(String bucketName) => _time.sometimeIn(bucketName);

  @override
  String sometimeBetween(String from, String to) =>
      _time.sometimeBetween(from, to);

  @override
  String get timeNotKnown => _time.timeNotKnown;

  @override
  String entered(String time) => _time.entered(time);

  @override
  String get visitLabel => 'Doctor visit';

  @override
  String get medicinesLabel => 'Medicines';

  @override
  String get foodLabel => 'Food/drink';

  @override
  String get activityLabel => 'Activity';

  @override
  String get symptomLabel => 'Symptom';

  @override
  String get remedyLabel => 'Symptom remedy';

  @override
  String get reliefLabel => 'Symptom relief';

  @override
  String get continued => '(continued)';

  @override
  String get ongoing => 'ongoing';

  @override
  String get startNotRecorded => '(start not recorded)';

  @override
  String until(String time) => 'until $time';

  @override
  String untilNextDay(String time) => '→ next day $time';

  @override
  String untilLater(String time) => '→ $time';

  @override
  String get visitNotSpecified => 'Doctor visit (not specified)';

  @override
  String visitReasonName(VisitReasonType type) => switch (type) {
    VisitReasonType.generalCheckup => 'General check-up',
    VisitReasonType.symptoms => 'Symptoms',
    VisitReasonType.other => 'Other',
  };

  @override
  String get foodNotSpecified => 'Food/drink (not specified)';

  @override
  String foodCategoryName(FoodCategory category) => switch (category) {
    FoodCategory.meal => 'Meal',
    FoodCategory.snack => 'Snack',
    FoodCategory.drink => 'Drink',
    FoodCategory.water => 'Water',
  };

  @override
  String get activityNotSpecified => 'Activity (not specified)';

  @override
  String get activityOtherNoName => 'Other activity';

  @override
  String activityTypeName(ActivityType type) => switch (type) {
    ActivityType.wakeUp => 'Wake up',
    ActivityType.sleep => 'Sleep',
    ActivityType.walk => 'Walk',
    ActivityType.run => 'Run',
    ActivityType.exercise => 'Exercise',
    ActivityType.yoga => 'Yoga',
    ActivityType.sitting => 'Sitting',
    ActivityType.bathroom => 'Bathroom',
    ActivityType.other => 'Other',
  };

  @override
  String get doseNotSpecified => 'Took medicine (not specified)';

  @override
  String get doseMedicineNotSpecified => 'Medicine not specified';

  @override
  String get doseSubstitute => 'substitute';

  @override
  String doseInsteadOf(String names) => 'instead of: $names';

  @override
  String doseDeletedName(String name) => '$name (deleted)';

  @override
  String foodRelationName(FoodRelation relation) => switch (relation) {
    FoodRelation.beforeFood => 'before food',
    FoodRelation.afterFood => 'after food',
    FoodRelation.emptyStomach => 'empty stomach',
    FoodRelation.noInstruction => 'no instruction',
  };

  @override
  String get symptomNotDescribed => 'Symptom (not described)';

  @override
  String get symptomPlainName => 'Symptom';

  @override
  String symptomWentAway(String name) => '$name went away';

  @override
  String symptomFor(String name) => '(for: $name)';

  @override
  String symptomSeverity(int severity) => 'severity $severity';

  @override
  String get untitledSection => 'Untitled section';

  @override
  String get entryNoText => '(no description)';

  @override
  String get remediesHeading => 'Remedies';

  @override
  String get reliefHeading => 'Relief';
}
