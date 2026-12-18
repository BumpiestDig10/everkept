/// The type of a column in `data.json`: text or integer, as stored.
enum BackupColumnType {
  /// A string.
  text,

  /// A whole number.
  integer,

  /// A whole number that is 0 or 1.
  flag,
}

/// One column of a table in a backup.
final class BackupColumn {
  /// A column that always has a value.
  const BackupColumn(this.type) : nullable = false;

  /// A column that may be `null`.
  const BackupColumn.optional(this.type) : nullable = true;

  /// What the value is.
  final BackupColumnType type;

  /// Whether it may be `null` (or left out).
  final bool nullable;
}

const _text = BackupColumn(BackupColumnType.text);
const _int = BackupColumn(BackupColumnType.integer);
const _flag = BackupColumn(BackupColumnType.flag);
const _textOrNull = BackupColumn.optional(BackupColumnType.text);
const _intOrNull = BackupColumn.optional(BackupColumnType.integer);
const _flagOrNull = BackupColumn.optional(BackupColumnType.flag);

const Map<String, BackupColumn> _startTime = {
  'start_kind': _textOrNull,
  'start_local_date': _textOrNull,
  'start_minute': _intOrNull,
  'start_bucket': _textOrNull,
  'start_tz_id': _textOrNull,
  'start_utc_offset_min': _intOrNull,
  'start_sort_utc_ms': _intOrNull,
};

const Map<String, BackupColumn> _endTime = {
  'end_kind': _textOrNull,
  'end_local_date': _textOrNull,
  'end_minute': _intOrNull,
  'end_bucket': _textOrNull,
  'end_tz_id': _textOrNull,
  'end_utc_offset_min': _intOrNull,
  'end_sort_utc_ms': _intOrNull,
};

const Map<String, BackupColumn> _lifecycle = {
  'created_utc_ms': _int,
  'updated_utc_ms': _int,
  'deleted_utc_ms': _intOrNull,
};

/// The tables of `data.json` with the exact column names of `05` §2
/// (`05_DATA_MODEL.md` §7), in an order that puts parents first.
enum BackupTable {
  /// `profiles`.
  profiles('profiles', {
    'id': _text,
    'name': _text,
    'name_norm': _text,
    'date_of_birth': _textOrNull,
    'doctor_notes': _textOrNull,
    ..._lifecycle,
  }),

  /// `doctor_visits`.
  doctorVisits('doctor_visits', {
    'id': _text,
    'profile_id': _text,
    'reason_type': _textOrNull,
    'reason_text': _textOrNull,
    'hospital_name': _textOrNull,
    'hospital_norm': _textOrNull,
    'doctor_name': _textOrNull,
    'doctor_norm': _textOrNull,
    'notes': _textOrNull,
    ..._startTime,
    ..._endTime,
    ..._lifecycle,
  }),

  /// `symptoms`.
  symptoms('symptoms', {
    'id': _text,
    'profile_id': _text,
    'description': _textOrNull,
    'body_area': _textOrNull,
    'severity': _intOrNull,
    'is_ongoing': _flag,
    'notes': _textOrNull,
    ..._startTime,
    ..._endTime,
    ..._lifecycle,
  }),

  /// `doctor_visit_symptoms`.
  doctorVisitSymptoms(
    'doctor_visit_symptoms',
    {'visit_id': _text, 'symptom_id': _text},
    key: ['visit_id', 'symptom_id'],
  ),

  /// `medicines`.
  medicines('medicines', {
    'id': _text,
    'profile_id': _text,
    'name': _textOrNull,
    'name_norm': _textOrNull,
    'strength': _textOrNull,
    'form': _textOrNull,
    'dose_amount': _textOrNull,
    'is_prescribed': _flagOrNull,
    'prescribed_visit_id': _textOrNull,
    'course_start_date': _textOrNull,
    'course_end_date': _textOrNull,
    'status': _text,
    'notes': _textOrNull,
    ..._lifecycle,
  }),

  /// `medicine_schedule_times`.
  medicineScheduleTimes('medicine_schedule_times', {
    'id': _text,
    'medicine_id': _text,
    'time_kind': _textOrNull,
    'minute': _intOrNull,
    'bucket': _textOrNull,
    'food_relation': _textOrNull,
    'amount_override': _textOrNull,
    'sort_order': _int,
  }),

  /// `medicine_doses`.
  medicineDoses('medicine_doses', {
    'id': _text,
    'profile_id': _text,
    'is_substitution': _flag,
    'notes': _textOrNull,
    ..._startTime,
    ..._lifecycle,
  }),

  /// `medicine_dose_items`.
  medicineDoseItems('medicine_dose_items', {
    'id': _text,
    'dose_id': _text,
    'medicine_id': _textOrNull,
    'medicine_name_snapshot': _textOrNull,
    'amount': _textOrNull,
    'actual_food_relation': _textOrNull,
    'is_substitute': _flag,
    'sort_order': _int,
  }),

  /// `medicine_dose_item_replaced`.
  medicineDoseItemReplaced('medicine_dose_item_replaced', {
    'id': _text,
    'item_id': _text,
    'medicine_id': _textOrNull,
    'medicine_name_snapshot': _text,
    'sort_order': _int,
  }),

  /// `food_entries`.
  foodEntries('food_entries', {
    'id': _text,
    'profile_id': _text,
    'description': _textOrNull,
    'category': _textOrNull,
    'quantity': _textOrNull,
    'notes': _textOrNull,
    ..._startTime,
    ..._endTime,
    ..._lifecycle,
  }),

  /// `activities`.
  activities('activities', {
    'id': _text,
    'profile_id': _text,
    'activity_type': _textOrNull,
    'custom_name': _textOrNull,
    'custom_name_norm': _textOrNull,
    'is_ongoing': _flag,
    'notes': _textOrNull,
    ..._startTime,
    ..._endTime,
    ..._lifecycle,
  }),

  /// `symptom_sections`.
  symptomSections('symptom_sections', {
    'id': _text,
    'symptom_id': _text,
    'name': _text,
    'sort_order': _int,
  }),

  /// `symptom_entries`.
  symptomEntries('symptom_entries', {
    'id': _text,
    'symptom_id': _text,
    'entry_kind': _text,
    'section_id': _textOrNull,
    'description': _textOrNull,
    'sort_order': _int,
    ..._startTime,
  }),

  /// `attachments`.
  attachments('attachments', {
    'id': _text,
    'profile_id': _text,
    'owner_type': _text,
    'owner_id': _text,
    'label': _text,
    'file_name': _text,
    'mime_type': _text,
    'size_bytes': _int,
    'sha256_hex': _text,
    'width_px': _intOrNull,
    'height_px': _intOrNull,
    'page_count': _intOrNull,
    'data_missing': _flag,
    'sort_order': _int,
    'created_utc_ms': _int,
  }),

  /// `reminders`.
  reminders('reminders', {
    'id': _text,
    'profile_id': _text,
    'reminder_type': _text,
    'schedule_time_id': _textOrNull,
    'label': _textOrNull,
    'minute': _intOrNull,
    'window_start_minute': _intOrNull,
    'window_end_minute': _intOrNull,
    'interval_hours': _intOrNull,
    'weekdays_mask': _int,
    'enabled': _flag,
    'bucket': _textOrNull,
    ..._lifecycle,
  }),

  /// `reminder_medicines` (schema 3, owner Q-86): the medicines of a medicine
  /// reminder made in Reminders.
  reminderMedicines(
    'reminder_medicines',
    {'reminder_id': _text, 'medicine_id': _text, 'sort_order': _int},
    key: ['reminder_id', 'medicine_id'],
  ),

  /// `labels`.
  labels('labels', {
    'id': _text,
    'label_type': _text,
    'value': _text,
    'value_norm': _text,
    'created_utc_ms': _int,
    'updated_utc_ms': _int,
  });

  const BackupTable(this.sqlName, this.columns, {this.key = const ['id']});

  /// The table's name, in the database and in `data.json`.
  final String sqlName;

  /// Its columns by name.
  final Map<String, BackupColumn> columns;

  /// The columns of its primary key.
  final List<String> key;

  /// The attachment `owner_type` values and the table each one points to.
  static const Map<String, BackupTable> attachmentOwners = {
    'doctor_visit': doctorVisits,
    'medicine': medicines,
    'medicine_dose': medicineDoses,
    'food_entry': foodEntries,
    'activity': activities,
    'symptom': symptoms,
  };

  /// The columns that must name a row of another table in the same file: a
  /// child row's own record and a record's profile. Optional links (a
  /// medicine's visit, a dose's medicines, a visit's symptoms) are not here:
  /// they may point outside the file (`05` §7, owner Q-66).
  Map<String, BackupTable> get requiredParents => switch (this) {
    profiles || labels => const {},
    doctorVisits ||
    symptoms ||
    medicines ||
    medicineDoses ||
    foodEntries ||
    activities ||
    attachments ||
    reminders => const {'profile_id': profiles},
    doctorVisitSymptoms => const {'visit_id': doctorVisits},
    medicineScheduleTimes => const {'medicine_id': medicines},
    medicineDoseItems => const {'dose_id': medicineDoses},
    medicineDoseItemReplaced => const {'item_id': medicineDoseItems},
    reminderMedicines => const {'reminder_id': reminders},
    symptomSections => const {'symptom_id': symptoms},
    symptomEntries => const {
      'symptom_id': symptoms,
      'section_id': symptomSections,
    },
  };
}
