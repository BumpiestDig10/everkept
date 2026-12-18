import '../../../core/time/time_bucket.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../activities/domain/activity.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../food/domain/food_entry.dart';
import '../../medicines/domain/medicine.dart';
import '../domain/timeline_texts.dart';

/// The timeline words from the ARB file (`TimelineTexts`). Two instances for
/// the same language are equal, so a timeline is not built again for
/// nothing. It holds only the generated texts object, so it can be sent to
/// the background isolate that builds a long window.
class ArbTimelineTexts implements TimelineTexts {
  /// Creates the texts from [_t].
  const ArbTimelineTexts(this._t);

  final AppLocalizations _t;

  ArbTimeLabelTexts get _time => ArbTimeLabelTexts(_t);

  @override
  bool operator ==(Object other) =>
      other is ArbTimelineTexts && other._t.localeName == _t.localeName;

  @override
  int get hashCode => _t.localeName.hashCode;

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
  String get visitLabel => _t.timeline_visitLabel;

  @override
  String get medicinesLabel => _t.timeline_medicinesLabel;

  @override
  String get foodLabel => _t.timeline_foodLabel;

  @override
  String get activityLabel => _t.timeline_activityLabel;

  @override
  String get symptomLabel => _t.timeline_symptomLabel;

  @override
  String get remedyLabel => _t.timeline_remedyLabel;

  @override
  String get reliefLabel => _t.timeline_reliefLabel;

  @override
  String get continued => _t.timeline_continued;

  @override
  String get ongoing => _t.timeline_ongoing;

  @override
  String get startNotRecorded => _t.timeline_startNotRecorded;

  @override
  String until(String time) => _t.timeline_until(time);

  @override
  String untilNextDay(String time) => _t.timeline_untilNextDay(time);

  @override
  String untilLater(String time) => _t.timeline_untilLater(time);

  @override
  String get visitNotSpecified => _t.visit_notSpecified;

  @override
  String visitReasonName(VisitReasonType type) => switch (type) {
    VisitReasonType.generalCheckup => _t.visit_reasonGeneral,
    VisitReasonType.symptoms => _t.visit_reasonSymptoms,
    VisitReasonType.other => _t.visit_reasonOther,
  };

  @override
  String get foodNotSpecified => _t.food_notSpecified;

  @override
  String foodCategoryName(FoodCategory category) => switch (category) {
    FoodCategory.meal => _t.food_categoryMeal,
    FoodCategory.snack => _t.food_categorySnack,
    FoodCategory.drink => _t.food_categoryDrink,
    FoodCategory.water => _t.food_categoryWater,
  };

  @override
  String get activityNotSpecified => _t.activity_notSpecified;

  @override
  String get activityOtherNoName => _t.activity_otherNoName;

  @override
  String activityTypeName(ActivityType type) => switch (type) {
    ActivityType.wakeUp => _t.activity_typeWakeUp,
    ActivityType.sleep => _t.activity_typeSleep,
    ActivityType.walk => _t.activity_typeWalk,
    ActivityType.run => _t.activity_typeRun,
    ActivityType.exercise => _t.activity_typeExercise,
    ActivityType.yoga => _t.activity_typeYoga,
    ActivityType.sitting => _t.activity_typeSitting,
    ActivityType.bathroom => _t.activity_typeBathroom,
    ActivityType.other => _t.activity_typeOther,
  };

  @override
  String get doseNotSpecified => _t.dose_notSpecified;

  @override
  String get doseMedicineNotSpecified => _t.dose_medicineNotSpecified;

  @override
  String get doseSubstitute => _t.timeline_doseSubstitute;

  @override
  String doseInsteadOf(String names) => _t.dose_insteadOf(names);

  @override
  String doseDeletedName(String name) => _t.dose_deletedName(name);

  @override
  String foodRelationName(FoodRelation relation) => switch (relation) {
    FoodRelation.beforeFood => _t.medicine_foodBefore,
    FoodRelation.afterFood => _t.medicine_foodAfter,
    FoodRelation.emptyStomach => _t.medicine_foodEmptyStomach,
    FoodRelation.noInstruction => _t.medicine_foodNoInstruction,
  }.toLowerCase();

  @override
  String get symptomNotDescribed => _t.symptom_notSpecified;

  @override
  String get symptomPlainName => _t.timeline_symptomPlainName;

  @override
  String symptomWentAway(String name) => _t.timeline_symptomWentAway(name);

  @override
  String symptomFor(String name) => _t.timeline_symptomFor(name);

  @override
  String symptomSeverity(int severity) => _t.timeline_symptomSeverity(severity);

  @override
  String get untitledSection => _t.timeline_untitledSection;

  @override
  String get entryNoText => _t.timeline_entryNoText;

  @override
  String get remediesHeading => _t.timeline_remediesHeading;

  @override
  String get reliefHeading => _t.timeline_reliefHeading;
}
