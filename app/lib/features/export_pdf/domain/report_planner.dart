import '../../timeline/domain/timeline_category.dart';
import 'plan_context.dart';
import 'report_appendix_section.dart';
import 'report_header_section.dart';
import 'report_input.dart';
import 'report_medicines_section.dart';
import 'report_plan.dart';
import 'report_records_sections.dart';
import 'report_symptoms_section.dart';
import 'report_timeline_section.dart';
import 'report_visits_section.dart';

/// Step 1 of the PDF: turns the timeline and the records into an ordered
/// list of report elements (`02_FEATURES.md` §13; `09_PHASES.md` P7-T2).
/// Pure Dart: no Flutter, no PDF package, no files. The next steps
/// rasterize the unsafe text units and build the PDF from this plan.
class ReportPlanner {
  /// Creates a planner.
  const ReportPlanner();

  /// Plans the report of [input]: header; the timeline if it is included and
  /// any category is ticked; then the doctor visits and medicines sections,
  /// without the timeline also the doses, food and activities sections, then
  /// the symptoms section, each for the ticked categories; then the attachments appendix when the input asks for
  /// attachments.
  ReportPlan plan(ReportInput input) {
    final c = PlanContext(input);
    final categories = input.categories;
    writeHeaderSection(c);
    final timeline = input.includeTimeline;
    if (timeline && categories.isNotEmpty) writeTimelineSection(c);
    if (categories.contains(TimelineCategory.doctorVisits)) {
      writeVisitsSection(c);
    }
    if (categories.contains(TimelineCategory.medicines)) {
      writeMedicinesSection(c);
      if (!timeline) writeDosesSection(c);
    }
    if (!timeline && categories.contains(TimelineCategory.food)) {
      writeFoodSection(c);
    }
    if (!timeline && categories.contains(TimelineCategory.activities)) {
      writeActivitiesSection(c);
    }
    if (categories.contains(TimelineCategory.symptoms)) {
      writeSymptomsSection(c);
    }
    if (input.includeAttachments) writeAppendixSection(c);
    return ReportPlan(
      elements: List.unmodifiable(c.elements),
      footerPattern: input.texts.footer('{page}', '{pages}'),
    );
  }
}
