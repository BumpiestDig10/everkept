import '../../../core/time/time_bucket.dart';
import '../../activities/domain/activity.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../food/domain/food_entry.dart';
import '../../medicines/domain/medicine.dart';
import '../../timeline/domain/timeline_texts.dart';

/// The timeline words taken from [base], the screens' own texts, so the PDF's
/// timeline cannot drift from them. This feature may not import the timeline's
/// screens (`04_ARCHITECTURE.md` §3 rule 6), so the router hands [base] in.
abstract class DelegatingTimelineTexts implements TimelineTexts {
  /// Creates the texts on [base].
  const DelegatingTimelineTexts(this.base);

  /// The screens' timeline texts.
  final TimelineTexts base;

  @override
  String bucketName(TimeBucket bucket) => base.bucketName(bucket);

  @override
  String sometimeIn(String bucketName) => base.sometimeIn(bucketName);

  @override
  String sometimeBetween(String from, String to) =>
      base.sometimeBetween(from, to);

  @override
  String get timeNotKnown => base.timeNotKnown;

  @override
  String entered(String time) => base.entered(time);

  @override
  String get visitLabel => base.visitLabel;

  @override
  String get medicinesLabel => base.medicinesLabel;

  @override
  String get foodLabel => base.foodLabel;

  @override
  String get activityLabel => base.activityLabel;

  @override
  String get symptomLabel => base.symptomLabel;

  @override
  String get remedyLabel => base.remedyLabel;

  @override
  String get reliefLabel => base.reliefLabel;

  @override
  String get continued => base.continued;

  @override
  String get ongoing => base.ongoing;

  @override
  String get startNotRecorded => base.startNotRecorded;

  @override
  String until(String time) => base.until(time);

  @override
  String untilNextDay(String time) => base.untilNextDay(time);

  @override
  String untilLater(String time) => base.untilLater(time);

  @override
  String get visitNotSpecified => base.visitNotSpecified;

  @override
  String visitReasonName(VisitReasonType type) => base.visitReasonName(type);

  @override
  String get foodNotSpecified => base.foodNotSpecified;

  @override
  String foodCategoryName(FoodCategory category) =>
      base.foodCategoryName(category);

  @override
  String get activityNotSpecified => base.activityNotSpecified;

  @override
  String get activityOtherNoName => base.activityOtherNoName;

  @override
  String activityTypeName(ActivityType type) => base.activityTypeName(type);

  @override
  String get doseNotSpecified => base.doseNotSpecified;

  @override
  String get doseMedicineNotSpecified => base.doseMedicineNotSpecified;

  @override
  String get doseSubstitute => base.doseSubstitute;

  @override
  String doseInsteadOf(String names) => base.doseInsteadOf(names);

  @override
  String doseDeletedName(String name) => base.doseDeletedName(name);

  @override
  String foodRelationName(FoodRelation relation) =>
      base.foodRelationName(relation);

  @override
  String get symptomNotDescribed => base.symptomNotDescribed;

  @override
  String get symptomPlainName => base.symptomPlainName;

  @override
  String symptomWentAway(String name) => base.symptomWentAway(name);

  @override
  String symptomFor(String name) => base.symptomFor(name);

  @override
  String symptomSeverity(int severity) => base.symptomSeverity(severity);

  @override
  String get untitledSection => base.untitledSection;

  @override
  String get entryNoText => base.entryNoText;

  @override
  String get remediesHeading => base.remediesHeading;

  @override
  String get reliefHeading => base.reliefHeading;
}
