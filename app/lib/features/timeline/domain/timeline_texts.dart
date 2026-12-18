import '../../../core/time/time_format.dart';
import '../../activities/domain/activity.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../food/domain/food_entry.dart';
import '../../medicines/domain/medicine.dart';

/// The words of the timeline lines. The builder is pure Dart, so it gets its
/// texts through this interface: the app passes the ARB texts (P6-T3), tests
/// pass plain English ones. It also carries the time-label words, because
/// the builder formats times with the one [TimeFormat] (`05_DATA_MODEL.md`
/// §3.4).
abstract interface class TimelineTexts implements TimeLabelTexts {
  // --- Type labels: the "<type label>:" before a summary.

  /// "Doctor visit".
  String get visitLabel;

  /// "Medicines" (a dose).
  String get medicinesLabel;

  /// "Food/drink".
  String get foodLabel;

  /// "Activity".
  String get activityLabel;

  /// "Symptom".
  String get symptomLabel;

  /// "Symptom remedy".
  String get remedyLabel;

  /// "Symptom relief".
  String get reliefLabel;

  // --- Shared pieces.

  /// "(continued)" in front of a record that began on an earlier day.
  String get continued;

  /// "ongoing" for a timer that is still running (UT-TL-12).
  String get ongoing;

  /// "(start not recorded)" after a record that has only an end time.
  String get startNotRecorded;

  /// "until" followed by [time] (a record that ends the same day).
  String until(String time);

  /// "→ next day" followed by [time] (a record that ends the next day).
  String untilNextDay(String time);

  /// "→" followed by [time] (a record that ends two or more days later;
  /// [time] already carries its short date).
  String untilLater(String time);

  // --- Doctor visit.

  /// "Doctor visit (not specified)".
  String get visitNotSpecified;

  /// The name of a visit reason type (PD-05).
  String visitReasonName(VisitReasonType type);

  // --- Food and drink.

  /// "Food/drink (not specified)".
  String get foodNotSpecified;

  /// The name of a food category (PD-07).
  String foodCategoryName(FoodCategory category);

  // --- Activity.

  /// "Activity (not specified)".
  String get activityNotSpecified;

  /// "Other activity" (an Other activity without a custom name).
  String get activityOtherNoName;

  /// The name of an activity type (PD-08).
  String activityTypeName(ActivityType type);

  // --- Medicine dose.

  /// "Took medicine (not specified)".
  String get doseNotSpecified;

  /// "Medicine not specified" (a dose item with no medicine, EC-MED-10).
  String get doseMedicineNotSpecified;

  /// "substitute" (a substitute item with no "instead of" list).
  String get doseSubstitute;

  /// "instead of: " followed by [names].
  String doseInsteadOf(String names);

  /// "(deleted)" after [name]: a replaced medicine that was erased (EC-MED-02).
  String doseDeletedName(String name);

  /// The name of a food relation, for example "before food".
  String foodRelationName(FoodRelation relation);

  // --- Symptom.

  /// "Symptom (not described)".
  String get symptomNotDescribed;

  /// "Symptom": the name of a symptom the user did not describe, in a
  /// sentence such as "Symptom went away".
  String get symptomPlainName;

  /// [name] followed by "went away".
  String symptomWentAway(String name);

  /// "(for: " [name] ")": the symptom an entry belongs to.
  String symptomFor(String name);

  /// "severity " followed by [severity] (1 to 10).
  String symptomSeverity(int severity);

  /// "Untitled section" (a custom section left unnamed).
  String get untitledSection;

  /// "(no description)": a timed entry that has only a time.
  String get entryNoText;

  /// The heading of the untimed "Remedies taken" entries inside a symptom
  /// line.
  String get remediesHeading;

  /// The heading of the untimed "Relief noticed" entries inside a symptom
  /// line.
  String get reliefHeading;
}
