import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/export_pdf/domain/report_texts.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';

import '../../timeline/domain/english_timeline_texts.dart';

/// Plain English report texts for the planner tests. The timeline words come
/// from [EnglishTimelineTexts].
class EnglishReportTexts implements ReportTexts {
  /// Creates the texts.
  const EnglishReportTexts();

  static const _t = EnglishTimelineTexts();

  @override
  String bucketName(TimeBucket bucket) => _t.bucketName(bucket);

  @override
  String sometimeIn(String bucketName) => _t.sometimeIn(bucketName);

  @override
  String sometimeBetween(String from, String to) =>
      _t.sometimeBetween(from, to);

  @override
  String get timeNotKnown => _t.timeNotKnown;

  @override
  String entered(String time) => _t.entered(time);

  @override
  String get visitLabel => _t.visitLabel;

  @override
  String get medicinesLabel => _t.medicinesLabel;

  @override
  String get foodLabel => _t.foodLabel;

  @override
  String get activityLabel => _t.activityLabel;

  @override
  String get symptomLabel => _t.symptomLabel;

  @override
  String get remedyLabel => _t.remedyLabel;

  @override
  String get reliefLabel => _t.reliefLabel;

  @override
  String get continued => _t.continued;

  @override
  String get ongoing => _t.ongoing;

  @override
  String get startNotRecorded => _t.startNotRecorded;

  @override
  String until(String time) => _t.until(time);

  @override
  String untilNextDay(String time) => _t.untilNextDay(time);

  @override
  String untilLater(String time) => _t.untilLater(time);

  @override
  String get visitNotSpecified => _t.visitNotSpecified;

  @override
  String visitReasonName(VisitReasonType type) => _t.visitReasonName(type);

  @override
  String get foodNotSpecified => _t.foodNotSpecified;

  @override
  String foodCategoryName(FoodCategory category) =>
      _t.foodCategoryName(category);

  @override
  String get activityNotSpecified => _t.activityNotSpecified;

  @override
  String get activityOtherNoName => _t.activityOtherNoName;

  @override
  String activityTypeName(ActivityType type) => _t.activityTypeName(type);

  @override
  String get doseNotSpecified => _t.doseNotSpecified;

  @override
  String get doseMedicineNotSpecified => _t.doseMedicineNotSpecified;

  @override
  String get doseSubstitute => _t.doseSubstitute;

  @override
  String doseInsteadOf(String names) => _t.doseInsteadOf(names);

  @override
  String doseDeletedName(String name) => _t.doseDeletedName(name);

  @override
  String foodRelationName(FoodRelation relation) =>
      _t.foodRelationName(relation);

  @override
  String get symptomNotDescribed => _t.symptomNotDescribed;

  @override
  String get symptomPlainName => _t.symptomPlainName;

  @override
  String symptomWentAway(String name) => _t.symptomWentAway(name);

  @override
  String symptomFor(String name) => _t.symptomFor(name);

  @override
  String symptomSeverity(int severity) => _t.symptomSeverity(severity);

  @override
  String get untitledSection => _t.untitledSection;

  @override
  String get entryNoText => _t.entryNoText;

  @override
  String get remediesHeading => _t.remediesHeading;

  @override
  String get reliefHeading => _t.reliefHeading;

  @override
  String get reportTitle => 'Everkept';

  @override
  String profileLine(String name) => 'Profile: $name';

  @override
  String dateOfBirthLine(String date) => 'Date of birth: $date';

  @override
  String doctorNotesLine(String notes) => 'Notes for doctor: $notes';

  @override
  String periodLine(String from, String to) => 'Period: $from – $to';

  @override
  String periodOneDay(String date) => 'Period: $date';

  @override
  String categoriesLine(String names) => 'Included: $names';

  @override
  String categoryName(TimelineCategory category) => switch (category) {
    TimelineCategory.doctorVisits => 'Doctor visits',
    TimelineCategory.medicines => 'Medicines',
    TimelineCategory.food => 'Food & drink',
    TimelineCategory.activities => 'Activities',
    TimelineCategory.symptoms => 'Symptoms',
  };

  @override
  String generatedLine(String dateTime) => 'Generated: $dateTime';

  @override
  String timesShownIn(String abbreviation, String zoneId) =>
      'Times shown in $abbreviation ($zoneId)';

  @override
  String get disclaimer =>
      'All information was entered by the patient. Times are the '
      "patient's estimates. This is not a medical document.";

  @override
  String footer(String page, String pages) =>
      'Page $page of $pages · Generated by Everkept';

  @override
  String get sectionTimeline => 'Timeline';

  @override
  String get sectionVisits => 'Doctor visits';

  @override
  String get sectionMedicines => 'Medicines';

  @override
  String get sectionDoses => 'Medicine doses';

  @override
  String get sectionFood => 'Food & drink';

  @override
  String get sectionActivities => 'Activities';

  @override
  String get sectionSymptoms => 'Symptoms';

  @override
  String get sectionAppendix => 'Attachments';

  @override
  String get nothingRecorded => 'Nothing recorded';

  @override
  String field(String label, String value) => '$label: $value';

  @override
  String get fieldReason => 'Reason';

  @override
  String get fieldHospital => 'Hospital / clinic';

  @override
  String get fieldDoctor => 'Doctor';

  @override
  String get fieldVisitTime => 'Visit time';

  @override
  String get fieldLinkedSymptoms => 'Linked symptoms';

  @override
  String get fieldMedicinesPrescribed => 'Medicines prescribed';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldAttachments => 'Attachments';

  @override
  String get fieldForm => 'Form';

  @override
  String get fieldAmountPerDose => 'Amount per dose';

  @override
  String get fieldPrescribed => 'Prescribed by a doctor';

  @override
  String get fieldPrescribedAtVisit => 'Prescribed at visit';

  @override
  String get fieldCourse => 'Course';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldSchedule => 'Schedule';

  @override
  String get fieldBodyArea => 'Where on the body';

  @override
  String get fieldSeverity => 'Severity';

  @override
  String get fieldNoticed => 'Noticed at';

  @override
  String get fieldWentAway => 'Went away at';

  @override
  String get fieldRemedies => 'Remedies taken';

  @override
  String get fieldRelief => 'Relief noticed';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get unnamedMedicine => 'Unnamed medicine';

  @override
  String medicineFormName(MedicineForm form) => switch (form) {
    MedicineForm.tablet => 'Tablet',
    MedicineForm.capsule => 'Capsule',
    MedicineForm.syrup => 'Syrup',
    MedicineForm.injection => 'Injection',
    MedicineForm.drops => 'Drops',
    MedicineForm.inhaler => 'Inhaler',
    MedicineForm.creamOintment => 'Cream/Ointment',
    MedicineForm.powder => 'Powder',
    MedicineForm.other => 'Other',
  };

  @override
  String medicineStatusName(MedicineStatus status) => switch (status) {
    MedicineStatus.active => 'Active',
    MedicineStatus.stopped => 'Stopped',
  };

  @override
  String attachmentLabelName(AttachmentLabel label) => switch (label) {
    AttachmentLabel.report => 'Report',
    AttachmentLabel.prescription => 'Prescription',
    AttachmentLabel.medicineStrip => 'Medicine strip',
    AttachmentLabel.photo => 'Photo',
    AttachmentLabel.other => 'Other',
  };

  @override
  String dateRange(String from, String to) => '$from – $to';

  @override
  String dateFrom(String date) => 'from $date';

  @override
  String timeRange(String from, String to) => '$from – $to';

  @override
  String get medicineRecordLabel => 'Medicine';

  @override
  String attachmentPageCaption(String caption, int page, int pages) =>
      '$caption · Page $page of $pages';

  @override
  String get attachmentProtected =>
      'Password-protected PDF, not included. View it in the Everkept app.';

  @override
  String get attachmentUnreadable =>
      "Attachment could not be included (file can't be read)";

  @override
  String attachmentCaption(
    String fileName,
    String label,
    String record,
    String date,
  ) => '$fileName · $label · $record · $date';
}
