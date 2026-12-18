import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/attachment_label.dart';
import '../../medicines/domain/medicine.dart';
import '../../timeline/domain/timeline_category.dart';
import '../../timeline/domain/timeline_texts.dart';
import '../domain/report_texts.dart';
import 'delegating_timeline_texts.dart';

/// The report's words from the ARB file. The timeline words are the screens'
/// ones, except that the PDF says "until …" where they show "→ …" (owner,
/// Q-58). It holds only the generated texts object, so it can be sent to the
/// isolate that builds a long timeline.
class ArbReportTexts extends DelegatingTimelineTexts implements ReportTexts {
  /// Creates the texts from the ARB file, the screens' timeline words
  /// [base] and the names of the attachment labels.
  const ArbReportTexts(
    this._texts, {
    required TimelineTexts base,
    required this._labelNames,
  }) : super(base);

  final AppLocalizations _texts;
  final Map<AttachmentLabel, String> _labelNames;

  @override
  String untilNextDay(String time) => _texts.pdf_untilNextDay(time);

  @override
  String untilLater(String time) => _texts.pdf_untilLater(time);

  @override
  String get reportTitle => _texts.pdf_title;

  @override
  String profileLine(String name) => _texts.pdf_profile(name);

  @override
  String dateOfBirthLine(String date) => _texts.pdf_dateOfBirth(date);

  @override
  String doctorNotesLine(String notes) => _texts.pdf_doctorNotes(notes);

  @override
  String periodLine(String from, String to) => _texts.pdf_period(from, to);

  @override
  String periodOneDay(String date) => _texts.pdf_periodOneDay(date);

  @override
  String categoriesLine(String names) => _texts.pdf_categories(names);

  @override
  String categoryName(TimelineCategory category) => switch (category) {
    TimelineCategory.doctorVisits => _texts.records_visits,
    TimelineCategory.medicines => _texts.records_medicines,
    TimelineCategory.food => _texts.records_food,
    TimelineCategory.activities => _texts.records_activities,
    TimelineCategory.symptoms => _texts.records_symptoms,
  };

  @override
  String generatedLine(String dateTime) => _texts.pdf_generated(dateTime);

  @override
  String timesShownIn(String abbreviation, String zoneId) =>
      _texts.pdf_timesShownIn(abbreviation, zoneId);

  @override
  String get disclaimer => _texts.pdf_disclaimer;

  @override
  String footer(String page, String pages) => _texts.pdf_footer(page, pages);

  @override
  String get sectionTimeline => _texts.export_timeline;

  @override
  String get sectionVisits => _texts.records_visits;

  @override
  String get sectionMedicines => _texts.records_medicines;

  @override
  String get sectionDoses => _texts.pdf_sectionMedicineDoses;

  @override
  String get sectionFood => _texts.records_food;

  @override
  String get sectionActivities => _texts.records_activities;

  @override
  String get sectionSymptoms => _texts.records_symptoms;

  @override
  String get sectionAppendix => _texts.pdf_sectionAttachments;

  @override
  String get nothingRecorded => _texts.timeline_nothingRecorded;

  @override
  String field(String label, String value) => _texts.pdf_field(label, value);

  @override
  String get fieldReason => _texts.pdf_fieldReason;

  @override
  String get fieldHospital => _texts.pdf_fieldHospital;

  @override
  String get fieldDoctor => _texts.pdf_fieldDoctor;

  @override
  String get fieldVisitTime => _texts.pdf_fieldVisitTime;

  @override
  String get fieldLinkedSymptoms => _texts.pdf_fieldLinkedSymptoms;

  @override
  String get fieldMedicinesPrescribed => _texts.pdf_fieldMedicinesPrescribed;

  @override
  String get fieldNotes => _texts.pdf_fieldNotes;

  @override
  String get fieldAttachments => _texts.pdf_sectionAttachments;

  @override
  String get fieldForm => _texts.pdf_fieldForm;

  @override
  String get fieldAmountPerDose => _texts.pdf_fieldAmountPerDose;

  @override
  String get fieldPrescribed => _texts.pdf_fieldPrescribed;

  @override
  String get fieldPrescribedAtVisit => _texts.pdf_fieldPrescribedAtVisit;

  @override
  String get fieldCourse => _texts.pdf_fieldCourse;

  @override
  String get fieldStatus => _texts.pdf_fieldStatus;

  @override
  String get fieldSchedule => _texts.pdf_fieldSchedule;

  @override
  String get fieldBodyArea => _texts.pdf_fieldBodyArea;

  @override
  String get fieldSeverity => _texts.pdf_fieldSeverity;

  @override
  String get fieldNoticed => _texts.pdf_fieldNoticed;

  @override
  String get fieldWentAway => _texts.pdf_fieldWentAway;

  @override
  String get fieldRemedies => _texts.pdf_fieldRemedies;

  @override
  String get fieldRelief => _texts.pdf_fieldRelief;

  @override
  String get yes => _texts.medicineForm_yes;

  @override
  String get no => _texts.medicineForm_no;

  @override
  String get unnamedMedicine => _texts.medicine_unnamed;

  @override
  String medicineFormName(MedicineForm form) => switch (form) {
    MedicineForm.tablet => _texts.medicine_formTablet,
    MedicineForm.capsule => _texts.medicine_formCapsule,
    MedicineForm.syrup => _texts.medicine_formSyrup,
    MedicineForm.injection => _texts.medicine_formInjection,
    MedicineForm.drops => _texts.medicine_formDrops,
    MedicineForm.inhaler => _texts.medicine_formInhaler,
    MedicineForm.creamOintment => _texts.medicine_formCreamOintment,
    MedicineForm.powder => _texts.medicine_formPowder,
    MedicineForm.other => _texts.medicine_formOther,
  };

  @override
  String medicineStatusName(MedicineStatus status) => switch (status) {
    MedicineStatus.active => _texts.medicine_statusActive,
    MedicineStatus.stopped => _texts.medicine_statusStopped,
  };

  @override
  String attachmentLabelName(AttachmentLabel label) => _labelNames[label]!;

  @override
  String dateRange(String from, String to) => _texts.pdf_dateRange(from, to);

  @override
  String dateFrom(String date) => _texts.pdf_dateFrom(date);

  @override
  String timeRange(String from, String to) => _texts.pdf_timeRange(from, to);

  @override
  String get medicineRecordLabel => _texts.pdf_medicineRecord;

  @override
  String attachmentPageCaption(String caption, int page, int pages) =>
      _texts.pdf_captionPage(caption, page, pages);

  @override
  String get attachmentProtected => _texts.pdf_attachmentProtected;

  @override
  String get attachmentUnreadable => _texts.pdf_attachmentUnreadable;

  @override
  String attachmentCaption(
    String fileName,
    String label,
    String record,
    String date,
  ) => _texts.pdf_caption(fileName, label, record, date);
}
