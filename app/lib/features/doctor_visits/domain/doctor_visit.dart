import '../../../core/time/event_time.dart';

/// Why the user went to the doctor (PD-05). Every value is optional (D-40).
enum VisitReasonType {
  /// "General check-up".
  generalCheckup('general_checkup'),

  /// "Symptoms".
  symptoms('symptoms'),

  /// "Other".
  other('other');

  const VisitReasonType(this.key);

  /// The exact lowercase key stored in the database.
  final String key;

  /// The reason type stored under [key], or `null` when [key] is `null` or
  /// unknown.
  static VisitReasonType? fromKey(String? key) {
    for (final type in VisitReasonType.values) {
      if (type.key == key) return type;
    }
    return null;
  }
}

/// The fields of the visit form that can have a problem.
enum VisitField {
  /// The reason description.
  reasonText,

  /// The hospital or clinic label.
  hospital,

  /// The doctor label.
  doctor,

  /// The visit start time.
  start,

  /// The visit end time.
  end,

  /// The notes.
  notes,

  /// The attachment list.
  attachments,
}

/// What the visit form holds (`02_FEATURES.md` §4). Every field is optional,
/// so a visit with nothing filled in is valid (D-40).
final class DoctorVisitInput {
  /// Creates the content of a visit; every argument may be left out.
  const DoctorVisitInput({
    this.reasonType,
    this.reasonText,
    this.hospitalName,
    this.doctorName,
    this.start,
    this.end,
    this.notes,
    this.linkedSymptomIds = const [],
  });

  /// The reason type, or `null` when not set.
  final VisitReasonType? reasonType;

  /// The reason in the user's own words, up to 2000 characters.
  final String? reasonText;

  /// The hospital or clinic (a label, up to 120 characters).
  final String? hospitalName;

  /// The doctor (a label, up to 120 characters).
  final String? doctorName;

  /// The visit start, or `null` when not set. "Starting now" is not offered
  /// for visits.
  final EventTime? start;

  /// The visit end, or `null` when not set.
  final EventTime? end;

  /// Free-text notes, up to 5000 characters.
  final String? notes;

  /// The symptom records of this profile linked to the visit (PD-29).
  final List<String> linkedSymptomIds;

  /// True when nothing at all was filled in: the record's type is then the
  /// only information, shown as "not specified" (D-40, EC-ENTRY-08). The
  /// linked symptoms count as content.
  bool get isEmpty =>
      reasonType == null &&
      reasonText == null &&
      hospitalName == null &&
      doctorName == null &&
      start == null &&
      end == null &&
      notes == null &&
      linkedSymptomIds.isEmpty;
}

/// A saved doctor visit as the screens see it.
final class DoctorVisit {
  /// Creates a visit read from the database.
  const DoctorVisit({
    required this.id,
    required this.profileId,
    required this.content,
    required this.createdUtcMs,
    required this.updatedUtcMs,
  });

  /// The visit id (UUID v4).
  final String id;

  /// The profile the visit belongs to.
  final String profileId;

  /// The visit's fields.
  final DoctorVisitInput content;

  /// When the visit was created (UTC ms); shown as "Recorded at …" when the
  /// visit has no time (D-41).
  final int createdUtcMs;

  /// When the visit was last changed (UTC ms).
  final int updatedUtcMs;
}
