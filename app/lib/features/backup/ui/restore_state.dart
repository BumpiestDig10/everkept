import 'dart:io';

import '../domain/backup_parser.dart';
import '../domain/duplicate_models.dart';
import '../domain/import_plan.dart';
import '../domain/record_content.dart';

/// Where the restore is (`02_FEATURES.md` §14 Import).
enum RestoreStep {
  /// Pick a file.
  pick,

  /// Type the password.
  password,

  /// What the backup holds; Merge or Replace.
  summary,

  /// Type `REPLACE`.
  confirmReplace,

  /// A question about one profile.
  profile,

  /// "N items will be added" or "N possible duplicates found".
  duplicates,

  /// Reading or importing.
  working,

  /// The result.
  done,
}

/// Why a step failed; each has its own message.
enum RestoreFailure {
  /// E-BAK-601.
  damaged,

  /// E-BAK-602.
  newerVersion,

  /// E-BAK-603.
  incomplete,

  /// E-BAK-604.
  noSpace,

  /// Anything else (E-GEN-901).
  other,
}

/// What the restore screens show. It is never changed in place.
final class RestoreState {
  /// Creates a state.
  const RestoreState({
    this.step = RestoreStep.pick,
    this.file,
    this.password = '',
    this.backup,
    this.phone,
    this.matches = const [],
    this.profileDecisions = const {},
    this.findings = const [],
    this.answers = const {},
    this.failure,
    this.result,
    this.wiped = false,
  });

  /// The current step.
  final RestoreStep step;

  /// The picked copy.
  final File? file;

  /// The password that opened it.
  final String password;

  /// The checked content of the file.
  final ParsedBackup? backup;

  /// What was on the phone when the merge began.
  final PhoneJournal? phone;

  /// The profile matches of a merge.
  final List<ProfileMatch> matches;

  /// The answers about profiles so far.
  final Map<String, ProfileDecision> profileDecisions;

  /// Every record of a merge and what it is.
  final List<RecordFinding> findings;

  /// The answers about duplicate pairs so far.
  final Map<RecordKey, PairResolution> answers;

  /// The failure to show on the current step.
  final RestoreFailure? failure;

  /// The numbers of a finished import.
  final ImportCounts? result;

  /// True once the old data was erased (the E-KEY-201 flow).
  final bool wiped;

  /// The duplicate pairs, in order.
  List<DuplicatePair> get pairs => findings.whereType<DuplicatePair>().toList();

  /// The decisions as they are now.
  ImportDecisions get decisions =>
      ImportDecisions(profiles: profileDecisions, records: answers);

  /// What "N items will be added" counts. Only used without pairs, or when
  /// every pair has an answer.
  ImportCounts get preview {
    final content = RecordContent(backup!.data);
    return countImport(
      matches: matches,
      findings: findings,
      decisions: decisions,
      attachmentsOf: (f) => content.attachments(f.table, f.backupId).length,
    );
  }

  /// A copy with the given changes; [failure] is dropped unless given.
  RestoreState copyWith({
    RestoreStep? step,
    File? file,
    String? password,
    ParsedBackup? backup,
    PhoneJournal? phone,
    List<ProfileMatch>? matches,
    Map<String, ProfileDecision>? profileDecisions,
    List<RecordFinding>? findings,
    Map<RecordKey, PairResolution>? answers,
    RestoreFailure? failure,
    ImportCounts? result,
    bool? wiped,
  }) => RestoreState(
    step: step ?? this.step,
    file: file ?? this.file,
    password: password ?? this.password,
    backup: backup ?? this.backup,
    phone: phone ?? this.phone,
    matches: matches ?? this.matches,
    profileDecisions: profileDecisions ?? this.profileDecisions,
    findings: findings ?? this.findings,
    answers: answers ?? this.answers,
    failure: failure,
    result: result ?? this.result,
    wiped: wiped ?? this.wiped,
  );
}
