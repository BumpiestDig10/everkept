import '../../../core/time/zone_ref.dart';
import '../../attachments/domain/attachment_label.dart';
import '../../medicines/domain/medicine.dart';
import '../../profiles/domain/profile_rules.dart';
import '../../timeline/domain/timeline_category.dart';
import '../../timeline/domain/timeline_item.dart';
import '../../timeline/domain/timeline_records.dart';
import 'report_texts.dart';

/// What the report knows about one saved attachment: enough to name it and to
/// make its slot, never its bytes.
final class ReportAttachment {
  /// Creates the value.
  const ReportAttachment({
    required this.id,
    required this.fileName,
    required this.label,
    required this.mimeType,
    required this.sizeBytes,
    this.dataMissing = false,
  });

  /// The attachment id.
  final String id;

  /// The file name shown to the user.
  final String fileName;

  /// Report, Prescription, Medicine strip, Photo or Other.
  final AttachmentLabel label;

  /// `image/jpeg`, `image/png` or `application/pdf`.
  final String mimeType;

  /// The stored size in bytes.
  final int sizeBytes;

  /// True when the data is missing (restored from a backup without them).
  final bool dataMissing;
}

/// Everything the report is planned from (`02_FEATURES.md` §13). The caller
/// has already loaded the window through the repositories and built the
/// timeline; the planner only arranges it, so it stays pure Dart.
final class ReportInput {
  /// Creates the input.
  const ReportInput({
    required this.profile,
    required this.timeline,
    required this.records,
    required this.medicines,
    required this.categories,
    required this.includeAttachments,
    required this.zone,
    this.includeTimeline = true,
    required this.generatedAtUtcMs,
    required this.texts,
    this.attachmentsByRecord = const {},
    this.visitLabels = const {},
    this.symptomNames = const {},
    this.use24Hour = false,
    this.dateLocale,
  });

  /// The profile the report is about.
  final Profile profile;

  /// The timeline of the window, built for [categories] in [zone].
  final Timeline timeline;

  /// The records the timeline was built from.
  final TimelineRecords records;

  /// The profile's medicine courses (not in the bin). Which of them the
  /// report shows is decided by the planner (`02_FEATURES.md` §13 item 4).
  final List<Medicine> medicines;

  /// The ticked categories.
  final Set<TimelineCategory> categories;

  /// True when the attachments go into an appendix (D-26); false when each
  /// record lists only the names of its attachments.
  final bool includeAttachments;

  /// True for the day-by-day timeline section (default). When false there is
  /// none, and the doses, food and activities get their own sections
  /// (`02_FEATURES.md` §13 item 2a, owner Q-55). [timeline] is still the
  /// window's timeline: it says which records are in the window.
  final bool includeTimeline;

  /// The display zone: the phone's zone at export (PD-19).
  final ZoneRef zone;

  /// When the report is made (UTC ms).
  final int generatedAtUtcMs;

  /// The words of the report.
  final ReportTexts texts;

  /// The attachments of each record or medicine course, by the record's id.
  final Map<String, List<ReportAttachment>> attachmentsByRecord;

  /// A short description (date, hospital, doctor) of doctor visits that
  /// medicines point to, by visit id; a medicine whose visit is missing here
  /// shows no "Prescribed at visit" line.
  final Map<String, String> visitLabels;

  /// The main text of symptoms that visits link to, by symptom id; a linked
  /// symptom missing here is left out.
  final Map<String, String> symptomNames;

  /// True for 24-hour times (D-21).
  final bool use24Hour;

  /// The locale of dates, or `null` for intl's default.
  final String? dateLocale;

  /// The same report as if "Include attachments" were unticked (Q-64).
  ReportInput withoutAttachments() => ReportInput(
    profile: profile,
    timeline: timeline,
    records: records,
    medicines: medicines,
    categories: categories,
    includeAttachments: false,
    includeTimeline: includeTimeline,
    zone: zone,
    generatedAtUtcMs: generatedAtUtcMs,
    texts: texts,
    attachmentsByRecord: attachmentsByRecord,
    visitLabels: visitLabels,
    symptomNames: symptomNames,
    use24Hour: use24Hour,
    dateLocale: dateLocale,
  );
}
