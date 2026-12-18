import '../../../core/domain/record_rules.dart';
import '../../../core/time/event_time.dart';
import 'symptom.dart';

/// The result of checking the symptom form.
typedef SymptomCheck = RecordCheck<SymptomField, SymptomInput>;

/// The validation of a symptom (`02_FEATURES.md` §9, PD-09, D-40).
///
/// Nothing is required: a symptom with no field filled in is valid. Only
/// values that were entered can be refused: a text over its limit, a severity
/// outside 1 to 10, a date after today, an end that is not after its start, a
/// list with too many entries, and a running timer that has an end or no
/// "Starting now" start. Blank rows of the lists are dropped; a section that
/// has entries but no name is saved as [untitledSectionName].
abstract final class SymptomRules {
  /// The longest "What did you notice?" text, in characters.
  static const int maxDescriptionLength = 2000;

  /// The longest "Where on the body" text, in characters.
  static const int maxBodyAreaLength = 120;

  /// The longest text of one list entry, in characters.
  static const int maxEntryTextLength = 500;

  /// The longest custom section name, in characters.
  static const int maxSectionNameLength = 60;

  /// The most entries in one list (remedies, relief, one section).
  static const int maxEntriesPerList = 20;

  /// The most custom sections on one symptom.
  static const int maxSections = 5;

  /// The lowest severity.
  static const int minSeverity = 1;

  /// The highest severity.
  static const int maxSeverity = 10;

  /// The name saved for a section that has entries but was left unnamed
  /// (`09_PHASES.md` P5E-T1).
  static const String untitledSectionName = 'Untitled section';

  /// Checks [input] on the date [today] (`YYYY-MM-DD`, the current date in
  /// the display zone) with [attachmentCount] attachments in the form.
  ///
  /// A valid result holds the cleaned input: texts trimmed, texts of only
  /// spaces saved as empty (EC-ENTRY-02), blank list rows and blank sections
  /// dropped (EC-ENTRY-09) and unnamed sections named.
  static SymptomCheck check(
    SymptomInput input, {
    required String today,
    int attachmentCount = 0,
  }) {
    final cleaned = SymptomInput(
      description: RecordRules.cleanText(input.description),
      bodyArea: RecordRules.cleanText(input.bodyArea),
      severity: input.severity,
      start: input.start,
      end: input.end,
      notes: RecordRules.cleanText(input.notes),
      isOngoing: input.isOngoing,
      remedies: _cleanEntries(input.remedies),
      relief: _cleanEntries(input.relief),
      sections: _cleanSections(input.sections),
    );
    final issues = [
      ...RecordRules.textIssues(
        SymptomField.description,
        cleaned.description,
        maxDescriptionLength,
      ),
      ...RecordRules.textIssues(
        SymptomField.bodyArea,
        cleaned.bodyArea,
        maxBodyAreaLength,
      ),
      if (cleaned.severity != null &&
          (cleaned.severity! < minSeverity || cleaned.severity! > maxSeverity))
        const RecordIssue<SymptomField>(
          SymptomField.severity,
          RecordIssueKind.invalid,
        ),
      ...RecordRules.timeIssues(
        startField: SymptomField.start,
        endField: SymptomField.end,
        start: cleaned.start,
        end: cleaned.end,
        today: today,
      ),
      // A running timer has a "Starting now" start and no end (`05` §2.8).
      if (cleaned.isOngoing && cleaned.end != null)
        const RecordIssue<SymptomField>(
          SymptomField.end,
          RecordIssueKind.invalid,
        ),
      if (cleaned.isOngoing && cleaned.start?.kind != EventTimeKind.live)
        const RecordIssue<SymptomField>(
          SymptomField.start,
          RecordIssueKind.invalid,
        ),
      ..._listIssues(
        cleaned.remedies,
        listField: SymptomField.remedies,
        textField: SymptomField.remedyText,
        timeField: SymptomField.remedyTime,
        today: today,
      ),
      ..._listIssues(
        cleaned.relief,
        listField: SymptomField.relief,
        textField: SymptomField.reliefText,
        timeField: SymptomField.reliefTime,
        today: today,
      ),
      if (cleaned.sections.length > maxSections)
        const RecordIssue<SymptomField>(
          SymptomField.sections,
          RecordIssueKind.tooMany,
        ),
      for (final section in cleaned.sections) ...[
        ...RecordRules.textIssues(
          SymptomField.sectionName,
          section.name,
          maxSectionNameLength,
        ),
        ..._listIssues(
          section.entries,
          listField: SymptomField.sectionEntries,
          textField: SymptomField.sectionEntryText,
          timeField: SymptomField.sectionEntryTime,
          today: today,
        ),
      ],
      ...RecordRules.commonIssues(
        notesField: SymptomField.notes,
        attachmentsField: SymptomField.attachments,
        notes: cleaned.notes,
        attachmentCount: attachmentCount,
      ),
    ];
    return issues.isEmpty
        ? SymptomCheck.valid(cleaned)
        : SymptomCheck.invalid(_withoutRepeats(issues));
  }

  static List<SymptomEntryInput> _cleanEntries(
    List<SymptomEntryInput> entries,
  ) => [
    for (final entry in RecordRules.dropBlankRows(entries, (e) => e.isBlank))
      SymptomEntryInput(
        text: RecordRules.cleanText(entry.text),
        time: entry.time,
      ),
  ];

  static List<SymptomSectionInput> _cleanSections(
    List<SymptomSectionInput> sections,
  ) => [
    for (final section in RecordRules.dropBlankRows(sections, (s) => s.isBlank))
      SymptomSectionInput(
        name: RecordRules.cleanText(section.name) ?? untitledSectionName,
        entries: _cleanEntries(section.entries),
      ),
  ];

  // The issues of one entry list: too many entries, an entry text over its
  // limit, an entry time after today, and "Starting now" on an entry (only
  // the symptom's own start may use it).
  static List<RecordIssue<SymptomField>> _listIssues(
    List<SymptomEntryInput> entries, {
    required SymptomField listField,
    required SymptomField textField,
    required SymptomField timeField,
    required String today,
  }) => [
    if (entries.length > maxEntriesPerList)
      RecordIssue<SymptomField>(listField, RecordIssueKind.tooMany),
    for (final entry in entries) ...[
      ...RecordRules.textIssues(textField, entry.text, maxEntryTextLength),
      ...RecordRules.timeIssues(
        startField: timeField,
        endField: timeField,
        start: entry.time,
        end: null,
        today: today,
        allowLiveStart: false,
      ),
    ],
  ];

  // Many entries can have the same problem; the form shows each once.
  static List<RecordIssue<SymptomField>> _withoutRepeats(
    List<RecordIssue<SymptomField>> issues,
  ) => issues.toSet().toList();
}
