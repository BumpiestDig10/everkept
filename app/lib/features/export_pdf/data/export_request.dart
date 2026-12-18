import '../../../core/time/zone_ref.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../timeline/domain/timeline_category.dart';
import '../domain/report_input.dart';
import '../domain/report_texts.dart';

/// What the user asked to export, with the settings of that moment.
final class ExportRequest {
  /// Creates the request.
  const ExportRequest({
    required this.profileId,
    required this.startDate,
    required this.lengthDays,
    required this.categories,
    required this.includeTimeline,
    required this.includeAttachments,
    required this.zone,
    required this.generatedAtUtcMs,
    required this.texts,
    required this.visitLabel,
    this.use24Hour = false,
  });

  /// The profile to export.
  final String profileId;

  /// The first date, `YYYY-MM-DD`, in [zone].
  final String startDate;

  /// The number of days (1, 7 or 30).
  final int lengthDays;

  /// The ticked categories.
  final Set<TimelineCategory> categories;

  /// The "Timeline" checkbox (Q-55).
  final bool includeTimeline;

  /// The "Include attachments" checkbox (PD-20).
  final bool includeAttachments;

  /// The phone's zone at export (PD-19).
  final ZoneRef zone;

  /// When the report is made (UTC ms).
  final int generatedAtUtcMs;

  /// The words of the report. They may be sent to another isolate.
  final ReportTexts texts;

  /// The short text of a doctor visit a medicine points to, as the screens
  /// show it.
  final String Function(DoctorVisitInput visit) visitLabel;

  /// True for 24-hour times (D-21).
  final bool use24Hour;
}

/// The records of one export, ready for the planner.
final class ReportData {
  /// Creates the value.
  const ReportData(this.input, {this.pageCounts = const {}});

  /// What the report is planned from.
  final ReportInput input;

  /// The stored page count of each attachment, by id (`null` when unknown),
  /// for the size estimate.
  final Map<String, int?> pageCounts;
}
