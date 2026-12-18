import '../../../core/time/event_time.dart';

/// The fields of the symptom form that can have a problem.
enum SymptomField {
  /// "What did you notice?".
  description,

  /// "Where on the body".
  bodyArea,

  /// The severity (1 to 10).
  severity,

  /// "Noticed at".
  start,

  /// "Went away at".
  end,

  /// The notes.
  notes,

  /// The attachment list.
  attachments,

  /// The remedies list as a whole (too many entries).
  remedies,

  /// The text of a remedy entry.
  remedyText,

  /// The time of a remedy entry.
  remedyTime,

  /// The relief list as a whole (too many entries).
  relief,

  /// The text of a relief entry.
  reliefText,

  /// The time of a relief entry.
  reliefTime,

  /// The list of custom sections as a whole (too many sections).
  sections,

  /// The name of a custom section.
  sectionName,

  /// The entry list of one custom section (too many entries).
  sectionEntries,

  /// The text of an entry of a custom section.
  sectionEntryText,

  /// The time of an entry of a custom section.
  sectionEntryTime,
}

/// One entry of a symptom list (a remedy, a relief or a custom-section entry):
/// optional free text and an optional time (`02_FEATURES.md` §9, PD-09).
final class SymptomEntryInput {
  /// Creates an entry; both parts may be left out.
  const SymptomEntryInput({this.text, this.time});

  /// The entry text, up to 500 characters.
  final String? text;

  /// The time of the entry (a start only), or `null` when not set.
  final EventTime? time;

  /// True when the row has neither text nor time: such a row is dropped on
  /// save without a message (EC-ENTRY-09). Text of only spaces counts as none.
  bool get isBlank => (text == null || text!.trim().isEmpty) && time == null;
}

/// A custom, user-named section of a symptom (PD-09) with its entries.
final class SymptomSectionInput {
  /// Creates a section; the name may be left out (saved as "Untitled
  /// section" when the section has entries).
  const SymptomSectionInput({this.name, this.entries = const []});

  /// The section name, up to 60 characters; a label of type symptom section.
  final String? name;

  /// The entries of the section, up to 20.
  final List<SymptomEntryInput> entries;

  /// True when the section has no name and no usable entry: it is dropped on
  /// save without a message.
  bool get isBlank =>
      (name == null || name!.trim().isEmpty) && entries.every((e) => e.isBlank);
}

/// What the symptom form holds (`02_FEATURES.md` §9). Every field is
/// optional, so a symptom with nothing filled in is valid (D-40).
final class SymptomInput {
  /// Creates the content of a symptom; every argument may be left out.
  const SymptomInput({
    this.description,
    this.bodyArea,
    this.severity,
    this.start,
    this.end,
    this.notes,
    this.isOngoing = false,
    this.remedies = const [],
    this.relief = const [],
    this.sections = const [],
  });

  /// "What did you notice?", up to 2000 characters, in the user's own words.
  final String? description;

  /// "Where on the body", up to 120 characters.
  final String? bodyArea;

  /// The severity 1 to 10, or `null` when left blank.
  final int? severity;

  /// "Noticed at", or `null`. "Started now" gives a `live` start.
  final EventTime? start;

  /// "Went away at", or `null` (still there or unknown). Always `null` while
  /// [isOngoing].
  final EventTime? end;

  /// Free-text notes, up to 5000 characters.
  final String? notes;

  /// True while a "Started now" timer runs: a `live` start and no end until
  /// "It went away now" (D-18, `05_DATA_MODEL.md` §2.8).
  final bool isOngoing;

  /// "Remedies taken", up to 20 entries.
  final List<SymptomEntryInput> remedies;

  /// "Relief noticed", up to 20 entries. Not linked to any remedy (PD-09).
  final List<SymptomEntryInput> relief;

  /// The custom sections, up to 5.
  final List<SymptomSectionInput> sections;

  /// True when nothing at all was filled in: the record's type is then the
  /// only information, shown as "Symptom (not described)" (D-40).
  bool get isEmpty =>
      description == null &&
      bodyArea == null &&
      severity == null &&
      start == null &&
      end == null &&
      notes == null &&
      !isOngoing &&
      remedies.isEmpty &&
      relief.isEmpty &&
      sections.isEmpty;
}

/// A saved symptom as the screens see it.
final class SymptomRecord {
  /// Creates a symptom read from the database.
  const SymptomRecord({
    required this.id,
    required this.profileId,
    required this.content,
    required this.createdUtcMs,
    required this.updatedUtcMs,
  });

  /// The symptom id (UUID v4).
  final String id;

  /// The profile the symptom belongs to.
  final String profileId;

  /// The symptom's fields, lists and sections.
  final SymptomInput content;

  /// When the symptom was created (UTC ms); shown as "Recorded at …" when it has
  /// no time (D-41).
  final int createdUtcMs;

  /// When the symptom was last changed (UTC ms).
  final int updatedUtcMs;
}
