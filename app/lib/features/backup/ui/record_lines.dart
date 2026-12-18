import '../../../core/time/event_time.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';
import '../domain/record_content.dart';
import 'compare_line.dart';
import 'record_words.dart';

/// The lines of a profile in a comparison.
List<CompareLine> profileLines(AppLocalizations texts, BackupRow row) => [
  CompareLine(texts.restore_profileName, text: row['name']! as String),
  CompareLine(
    texts.restore_profileBirthDate,
    text: row['date_of_birth'] as String? ?? texts.restore_notSet,
  ),
  CompareLine(
    texts.restore_profileNotes,
    text: row['doctor_notes'] as String? ?? texts.restore_notSet,
  ),
];

EventTime? _time(BackupRow row, String prefix) {
  try {
    return EventTime.fromColumns(
      kind: row['${prefix}_kind'] as String?,
      localDate: row['${prefix}_local_date'] as String?,
      minute: row['${prefix}_minute'] as int?,
      bucket: row['${prefix}_bucket'] as String?,
      tzId: row['${prefix}_tz_id'] as String?,
      utcOffsetMin: row['${prefix}_utc_offset_min'] as int?,
      sortUtcMs: row['${prefix}_sort_utc_ms'] as int?,
    );
  } on Object {
    return null;
  }
}

/// Every line of the record [row] of [table], with its child rows and
/// attachments (`02` §14: differing fields are highlighted).
List<CompareLine> recordLines(
  AppLocalizations texts,
  RecordContent content,
  BackupTable table,
  BackupRow row,
) {
  final words = RecordWords(texts, content);
  final id = row['id']! as String;
  final lines = <CompareLine>[];
  void add(String label, String? value) {
    if (value != null && value.isNotEmpty) {
      lines.add(CompareLine(label, text: value));
    }
  }

  final start = _time(row, 'start');
  final end = _time(row, 'end');
  if (start != null) {
    lines.add(CompareLine(texts.restore_fieldStart, time: start));
  }
  if (end != null) lines.add(CompareLine(texts.restore_fieldEnd, time: end));
  if (start == null && end == null && table != BackupTable.medicines) {
    lines.add(
      CompareLine(
        texts.restore_fieldRecorded,
        createdUtcMs: row['created_utc_ms']! as int,
      ),
    );
  }
  String? text(String column) => row[column] as String?;
  final children = content.children(table, id);
  switch (table) {
    case BackupTable.doctorVisits:
      add(texts.visitForm_reasonTypeLabel, words.reason(text('reason_type')));
      add(texts.visitForm_reasonTextLabel, text('reason_text'));
      add(texts.visitForm_hospitalLabel, text('hospital_name'));
      add(texts.visitForm_doctorLabel, text('doctor_name'));
      for (final link in children[BackupTable.doctorVisitSymptoms]!) {
        add(
          texts.visitForm_linkedSymptomsHeading,
          words.symptomName(link['symptom_id']! as String),
        );
      }
    case BackupTable.medicines:
      add(texts.medicineForm_nameLabel, text('name'));
      add(texts.medicineForm_strengthLabel, text('strength'));
      add(texts.medicineForm_formLabel, words.form(text('form')));
      add(texts.medicineForm_doseAmountLabel, text('dose_amount'));
      add(
        texts.medicineForm_prescribedLabel,
        words.yesNo(row['is_prescribed']),
      );
      add(
        texts.medicineForm_visitLabel,
        words.visitName(text('prescribed_visit_id')),
      );
      add(texts.medicineForm_courseStartLabel, text('course_start_date'));
      add(texts.medicineForm_courseEndLabel, text('course_end_date'));
      add(texts.medicineForm_statusLabel, words.status(text('status')));
      for (final time in children[BackupTable.medicineScheduleTimes]!) {
        add(texts.medicineForm_scheduleHeading, words.schedule(time));
      }
    case BackupTable.medicineDoses:
      for (final item in children[BackupTable.medicineDoseItems]!) {
        add(
          texts.restore_fieldMedicine,
          words.doseItem(item, children[BackupTable.medicineDoseItemReplaced]!),
        );
      }
    case BackupTable.foodEntries:
      add(texts.restore_fieldWhat, text('description'));
      add(texts.foodForm_categoryLabel, words.category(text('category')));
      add(texts.foodForm_quantityLabel, text('quantity'));
    case BackupTable.activities:
      add(texts.restore_fieldActivity, words.activity(text('activity_type')));
      add(texts.restore_fieldCustomName, text('custom_name'));
    case BackupTable.symptoms:
      add(texts.restore_fieldWhat, text('description'));
      add(texts.restore_fieldBodyArea, text('body_area'));
      add(texts.restore_fieldSeverity, row['severity']?.toString());
      final sections = {
        for (final s in children[BackupTable.symptomSections]!)
          s['id']! as String: s['name']! as String,
      };
      for (final entry in children[BackupTable.symptomEntries]!) {
        final label = switch (entry['entry_kind']) {
          'remedy' => texts.restore_fieldRemedy,
          'relief' => texts.restore_fieldRelief,
          _ => sections[entry['section_id']] ?? texts.restore_fieldSection,
        };
        add(label, entry['description'] as String?);
        final at = _time(entry, 'start');
        if (at != null) lines.add(CompareLine(label, time: at));
      }
    default:
  }
  add(texts.visitForm_notesLabel, text('notes'));
  for (final file in children[BackupTable.attachments]!) {
    final name = file['file_name']! as String;
    // The empty checksum mark and "data missing" are not differences.
    lines.add(
      CompareLine(
        texts.restore_fieldAttachment,
        text: name,
        signature: '$name|${file['label']}|${file['size_bytes']}',
      ),
    );
  }
  return lines;
}
