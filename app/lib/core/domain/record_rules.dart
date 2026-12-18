import '../time/event_time.dart';
import '../time/local_date.dart';
import '../time/time_input_rules.dart';

/// What is wrong with a value a user entered in a record form.
enum RecordIssueKind {
  /// A text is longer than its limit (counted in characters).
  tooLong,

  /// A list has more entries than allowed.
  tooMany,

  /// A date is after today (`02_FEATURES.md` §3).
  futureDate,

  /// An end time is not after its start (`05_DATA_MODEL.md` §3.5).
  endNotAfterStart,

  /// "Starting now" was used where the record type does not allow it.
  liveNotAllowed,

  /// A value is out of its range or not one of the allowed choices.
  invalid,
}

/// One problem found in a record form: which field and what kind. [F] is the
/// record type's own field enum (for example a visit's `VisitField`).
final class RecordIssue<F extends Enum> {
  /// Creates an issue for [field].
  const RecordIssue(this.field, this.kind);

  /// The form field with the problem.
  final F field;

  /// What is wrong.
  final RecordIssueKind kind;

  @override
  bool operator ==(Object other) =>
      other is RecordIssue<F> && other.field == field && other.kind == kind;

  @override
  int get hashCode => Object.hash(field, kind);

  @override
  String toString() => 'RecordIssue(${field.name}, ${kind.name})';
}

/// The result of checking a record form: either the cleaned [value] ready to
/// be saved, or the [issues] to show. Nothing is "required" (D-40), so an
/// empty form is valid; only entered values can be wrong.
final class RecordCheck<F extends Enum, T> {
  /// A valid result with the cleaned [value].
  const RecordCheck.valid(T this.value) : issues = const [];

  /// A refused result with at least one issue.
  const RecordCheck.invalid(this.issues) : value = null;

  /// The cleaned value; `null` when the form has [issues].
  final T? value;

  /// The problems found, in field order; empty when valid.
  final List<RecordIssue<F>> issues;

  /// True when the form can be saved.
  bool get isValid => issues.isEmpty;

  /// True when [field] has the issue [kind] (any kind when [kind] is null).
  bool has(F field, [RecordIssueKind? kind]) => issues.any(
    (issue) => issue.field == field && (kind == null || issue.kind == kind),
  );
}

/// The rules every record type shares (`02_FEATURES.md` §2): all fields are
/// optional (D-40), entered values must be valid, blank repeatable rows are
/// dropped, notes are at most 5000 characters, at most 20 attachments.
///
/// Lengths are counted in Unicode code points, like the profile name rules.
abstract final class RecordRules {
  /// The longest "Notes" text, in characters (`02` §2).
  static const int maxNotesLength = 5000;

  /// The most attachments one record may have (PD-10).
  static const int maxAttachments = 20;

  /// The text with spaces at both ends removed, or `null` when it is `null`
  /// or only spaces: in record fields "only spaces" means empty and is saved
  /// as empty, never as an error (EC-ENTRY-02).
  static String? cleanText(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    return text.isEmpty ? null : text;
  }

  /// The number of characters (code points) in [text]; 0 for `null`.
  static int length(String? text) => text == null ? 0 : text.runes.length;

  /// True when [text] is `null` or has at most [max] characters.
  static bool fitsLength(String? text, int max) => length(text) <= max;

  /// True when [notes] fit the limit of [maxNotesLength].
  static bool isValidNotes(String? notes) => fitsLength(notes, maxNotesLength);

  /// True when [count] attachments are allowed on one record.
  static bool isValidAttachmentCount(int count) =>
      count >= 0 && count <= maxAttachments;

  /// [rows] without the ones for which [isBlank] is true, in the same order.
  /// A repeatable row (remedy, relief entry, dose item, schedule time) that
  /// the user left completely empty is dropped without a message; a row with
  /// only text or only a time is kept (EC-ENTRY-09).
  static List<T> dropBlankRows<T>(
    Iterable<T> rows,
    bool Function(T row) isBlank,
  ) => [
    for (final row in rows)
      if (!isBlank(row)) row,
  ];

  /// [ids] without repeats, in the order first seen.
  static List<String> uniqueIds(Iterable<String> ids) => ids.toSet().toList();

  /// The issue for a text [field] that is longer than [max], or an empty
  /// list. [text] is the cleaned text.
  static List<RecordIssue<F>> textIssues<F extends Enum>(
    F field,
    String? text,
    int max,
  ) => fitsLength(text, max)
      ? const []
      : [RecordIssue<F>(field, RecordIssueKind.tooLong)];

  /// The notes issue, an attachment-count issue and nothing else: the checks
  /// that every record type has in common. [notes] is the cleaned text.
  static List<RecordIssue<F>> commonIssues<F extends Enum>({
    required F notesField,
    required F attachmentsField,
    required String? notes,
    required int attachmentCount,
  }) => [
    ...textIssues(notesField, notes, maxNotesLength),
    if (!isValidAttachmentCount(attachmentCount))
      RecordIssue<F>(attachmentsField, RecordIssueKind.tooMany),
  ];

  /// The issues of an optional [start] and [end] time (D-41, `02` §3):
  /// a date after [today] (the current date, `YYYY-MM-DD`) is refused unless
  /// [allowFuture]; "Starting now" as the start is refused unless
  /// [allowLiveStart]; an end that is not after its start is refused
  /// (`05` §3.5). Either time may be `null`: that is always valid.
  static List<RecordIssue<F>> timeIssues<F extends Enum>({
    required F startField,
    required F endField,
    required EventTime? start,
    required EventTime? end,
    required String today,
    bool allowFuture = false,
    bool allowLiveStart = true,
  }) {
    assert(LocalDate.isValid(today), 'today must be YYYY-MM-DD');
    final issues = <RecordIssue<F>>[];
    final startFuture = !TimeInputRules.isTimeAllowed(
      start,
      today,
      allowFuture: allowFuture,
    );
    final endFuture = !TimeInputRules.isTimeAllowed(
      end,
      today,
      allowFuture: allowFuture,
    );
    if (start != null && !allowLiveStart && start.kind == EventTimeKind.live) {
      issues.add(RecordIssue<F>(startField, RecordIssueKind.liveNotAllowed));
    }
    if (startFuture) {
      issues.add(RecordIssue<F>(startField, RecordIssueKind.futureDate));
    }
    if (endFuture) {
      issues.add(RecordIssue<F>(endField, RecordIssueKind.futureDate));
    }
    if (!EventTime.isValidRange(start, end)) {
      issues.add(RecordIssue<F>(endField, RecordIssueKind.endNotAfterStart));
    }
    return issues;
  }
}
