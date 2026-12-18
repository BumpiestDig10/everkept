import '../../../core/time/time_bucket.dart';

/// The form of a medicine (PD-06). Every value is optional (D-40).
enum MedicineForm {
  /// "Tablet".
  tablet('tablet'),

  /// "Capsule".
  capsule('capsule'),

  /// "Syrup".
  syrup('syrup'),

  /// "Injection".
  injection('injection'),

  /// "Drops".
  drops('drops'),

  /// "Inhaler".
  inhaler('inhaler'),

  /// "Cream/Ointment".
  creamOintment('cream_ointment'),

  /// "Powder".
  powder('powder'),

  /// "Other".
  other('other');

  const MedicineForm(this.key);

  /// The exact lowercase key stored in the database (`05_DATA_MODEL.md` §2.4).
  final String key;

  /// The form stored under [key], or `null` when [key] is `null` or unknown.
  static MedicineForm? fromKey(String? key) {
    for (final form in MedicineForm.values) {
      if (form.key == key) return form;
    }
    return null;
  }
}

/// How a dose relates to food (PD-06): the doctor's instruction on a schedule
/// time, or the actual relation noted on a dose (PD-28).
enum FoodRelation {
  /// "Before food".
  beforeFood('before_food'),

  /// "After food".
  afterFood('after_food'),

  /// "Empty stomach".
  emptyStomach('empty_stomach'),

  /// "No instruction".
  noInstruction('no_instruction');

  const FoodRelation(this.key);

  /// The exact lowercase key stored in the database (`05_DATA_MODEL.md` §2.4).
  final String key;

  /// The relation stored under [key], or `null` when [key] is `null` or
  /// unknown.
  static FoodRelation? fromKey(String? key) {
    for (final relation in FoodRelation.values) {
      if (relation.key == key) return relation;
    }
    return null;
  }
}

/// Whether a medicine course is still going (`02_FEATURES.md` §5).
enum MedicineStatus {
  /// "Active", the default.
  active('active'),

  /// "Stopped".
  stopped('stopped');

  const MedicineStatus(this.key);

  /// The exact lowercase key stored in the database (`05_DATA_MODEL.md` §2.4).
  final String key;

  /// The status stored under [key]; [active] when [key] is `null` or unknown.
  static MedicineStatus fromKey(String? key) {
    for (final status in MedicineStatus.values) {
      if (status.key == key) return status;
    }
    return MedicineStatus.active;
  }
}

/// The fields of the medicine form that can have a problem.
enum MedicineField {
  /// The medicine name label.
  name,

  /// The strength text.
  strength,

  /// The amount per dose text.
  doseAmount,

  /// The course start date.
  courseStart,

  /// The course end date.
  courseEnd,

  /// The schedule (too many times, or a time that is not valid).
  schedule,

  /// The amount override of a schedule time.
  scheduleAmount,

  /// The notes.
  notes,

  /// The attachment list.
  attachments,
}

/// One daily dose time of a medicine's schedule (`02_FEATURES.md` §5,
/// `05_DATA_MODEL.md` §2.4). It has no date or zone: it is a wall-clock time
/// of every day. Every part is optional.
final class ScheduleTimeInput {
  /// Creates a schedule time. Give at most one of [minute] and [bucket].
  const ScheduleTimeInput({
    this.id,
    this.minute,
    this.bucket,
    this.foodRelation,
    this.amountOverride,
    this.remind = false,
  });

  /// The id of the stored row, or `null` for a new row. An edit keeps the id
  /// of every row that stays, so the row keeps its reminder (Q-79). It is
  /// only identity: two rows with the same content are equal.
  final String? id;

  /// True when "Remind me" is on: the row has a reminder that is switched on.
  /// Only a row with a clock time can have one (F-24).
  final bool remind;

  /// An approximate clock time: minutes after local midnight, 0–1439 (any
  /// minute, PD-02), or `null`.
  final int? minute;

  /// A time-of-day bucket instead of a clock time, or `null`.
  final TimeBucket? bucket;

  /// The doctor's food instruction for this time, or `null`.
  final FoodRelation? foodRelation;

  /// An amount that replaces the medicine's amount per dose at this time
  /// (up to 40 characters), or `null`.
  final String? amountOverride;

  /// True when the row has no time, no food relation and no amount: such a
  /// row is dropped on save without a message (EC-ENTRY-09).
  bool get isBlank =>
      minute == null &&
      bucket == null &&
      foodRelation == null &&
      amountOverride == null;

  /// True when the row has a clock time, which a reminder (Phase 9) needs.
  bool get hasClockTime => minute != null;

  /// True when the row has a clock time or a time of day, which a reminder
  /// needs; a time of day fires at its start (Q-83, D-17).
  bool get canRemind => minute != null || bucket != null;

  @override
  bool operator ==(Object other) =>
      other is ScheduleTimeInput &&
      other.minute == minute &&
      other.bucket == bucket &&
      other.foodRelation == foodRelation &&
      other.amountOverride == amountOverride &&
      other.remind == remind;

  @override
  int get hashCode =>
      Object.hash(minute, bucket, foodRelation, amountOverride, remind);
}

/// What the medicine form holds (`02_FEATURES.md` §5). Every field is
/// optional, so a medicine with nothing filled in is valid (D-40).
final class MedicineInput {
  /// Creates the content of a medicine; every argument may be left out.
  const MedicineInput({
    this.name,
    this.strength,
    this.form,
    this.doseAmount,
    this.isPrescribed,
    this.prescribedVisitId,
    this.courseStartDate,
    this.courseEndDate,
    this.status = MedicineStatus.active,
    this.schedule = const [],
    this.notes,
  });

  /// The name as written on the strip (a label, up to 120 characters).
  final String? name;

  /// The strength, e.g. "650 mg" (up to 40 characters).
  final String? strength;

  /// The form, or `null` when not set.
  final MedicineForm? form;

  /// The amount per dose, e.g. "1 tablet" (up to 40 characters).
  final String? doseAmount;

  /// Prescribed by a doctor: yes, no, or `null` when not stated.
  final bool? isPrescribed;

  /// The doctor visit the medicine was prescribed at; only kept when
  /// [isPrescribed] is `true` (PD-29).
  final String? prescribedVisitId;

  /// The first day of the course (`YYYY-MM-DD`); may be in the future.
  final String? courseStartDate;

  /// The last day of the course (`YYYY-MM-DD`), not before the start.
  final String? courseEndDate;

  /// Active or stopped; the default is active.
  final MedicineStatus status;

  /// The daily dose times, at most 8.
  final List<ScheduleTimeInput> schedule;

  /// Free-text notes, up to 5000 characters.
  final String? notes;

  /// True when nothing at all was filled in: the record's type is then the
  /// only information, shown as "Unnamed medicine" (D-40, EC-ENTRY-08). The
  /// status counts as content only when it is not the default.
  bool get isEmpty =>
      name == null &&
      strength == null &&
      form == null &&
      doseAmount == null &&
      isPrescribed == null &&
      prescribedVisitId == null &&
      courseStartDate == null &&
      courseEndDate == null &&
      status == MedicineStatus.active &&
      schedule.isEmpty &&
      notes == null;
}

/// A saved medicine course as the screens see it.
final class Medicine {
  /// Creates a medicine read from the database.
  const Medicine({
    required this.id,
    required this.profileId,
    required this.content,
    required this.createdUtcMs,
    required this.updatedUtcMs,
  });

  /// The medicine id (UUID v4).
  final String id;

  /// The profile the medicine belongs to.
  final String profileId;

  /// The medicine's fields.
  final MedicineInput content;

  /// When the medicine was created (UTC ms).
  final int createdUtcMs;

  /// When the medicine was last changed (UTC ms).
  final int updatedUtcMs;
}
