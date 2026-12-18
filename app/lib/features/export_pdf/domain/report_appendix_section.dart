import '../../timeline/domain/timeline_category.dart';
import 'plan_context.dart';
import 'report_input.dart';
import 'report_medicines_section.dart';
import 'report_plan.dart';

/// Writes the attachments appendix (`02_FEATURES.md` §13 item 6): one slot per
/// attachment of every record that is in the report, each with a caption of
/// file name, label, record and date. Nothing is written when no record in
/// the report has an attachment.
void writeAppendixSection(PlanContext c) {
  final texts = c.texts;
  final slots = <_Entry>[];
  for (final id in c.recordIds) {
    final appearance = c.appearance(id)!;
    for (final attachment in c.input.attachmentsByRecord[id] ?? const []) {
      slots.add(
        _Entry(attachment, appearance.item.text, c.date(appearance.date)),
      );
    }
  }
  if (c.input.categories.contains(TimelineCategory.medicines)) {
    for (final medicine in coursesInReport(c)) {
      for (final attachment
          in c.input.attachmentsByRecord[medicine.id] ?? const []) {
        slots.add(
          _Entry(
            attachment,
            texts.field(texts.medicineRecordLabel, c.medicineTitle(medicine)),
            // The course's start date, else "Recorded at <date>" (Q-55).
            medicine.content.courseStartDate == null
                ? texts.entered(c.createdDate(medicine.createdUtcMs))
                : c.date(medicine.content.courseStartDate!),
          ),
        );
      }
    }
  }
  if (slots.isEmpty) return;
  c.pageBreak();
  c.heading(ReportSection.appendix, 1, texts.sectionAppendix);
  for (final entry in slots) {
    final a = entry.attachment;
    c.elements.add(
      ReportAttachmentSlot(
        attachmentId: a.id,
        fileName: a.fileName,
        mimeType: a.mimeType,
        sizeBytes: a.sizeBytes,
        dataMissing: a.dataMissing,
        caption: c.unit(
          texts.attachmentCaption(
            a.fileName,
            texts.attachmentLabelName(a.label),
            entry.record,
            entry.date,
          ),
          ReportTextStyle.muted,
        ),
      ),
    );
  }
}

final class _Entry {
  const _Entry(this.attachment, this.record, this.date);

  final ReportAttachment attachment;
  final String record;
  final String date;
}
