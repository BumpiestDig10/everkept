import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/app_lock_controller.dart';
import '../data/restore_gateway.dart';
import '../domain/backup_error.dart';
import '../domain/backup_tables.dart';
import '../domain/duplicate_detector.dart';
import '../domain/duplicate_models.dart';
import '../domain/import_plan.dart';
import '../domain/restore_questions.dart';
import '../providers.dart';
import 'restore_state.dart';

/// Runs one restore. It lives while a restore screen is open; leaving it
/// deletes the picked copy.
class RestoreController extends Notifier<RestoreState> {
  late RestoreGateway _gateway;
  bool _busy = false;

  /// Deletes the picked copy, or `null` when there is none.
  Future<void> Function()? _discard;

  @override
  RestoreState build() {
    _gateway = ref.watch(restoreGatewayProvider);
    ref.onDispose(() {
      final discard = _discard;
      if (discard != null) unawaited(discard());
    });
    _discard = null;
    return const RestoreState();
  }

  /// Picks a file. With [survivesWipe] it is kept where a wipe can't reach.
  Future<void> pick({required bool survivesWipe}) => _run(() async {
    final file = await _gateway.pick(survivesWipe: survivesWipe);
    if (file == null || !ref.mounted) return;
    final gateway = _gateway;
    _discard = () => gateway.discard(file);
    state = RestoreState(step: RestoreStep.password, file: file);
  });

  /// The first pass with [password]. A failure stays on the password step,
  /// with unlimited retries.
  Future<void> open(String password) => _run(() async {
    final file = state.file!;
    state = state.copyWith(step: RestoreStep.working);
    try {
      final backup = await _gateway.read(file, password);
      if (!ref.mounted) return;
      state = state.copyWith(
        step: RestoreStep.summary,
        password: password,
        backup: backup,
      );
    } on Object catch (error) {
      _fail(RestoreStep.password, error);
    }
  });

  /// Back to the summary; every answer is dropped and nothing was imported.
  void cancel() => state = RestoreState(
    step: RestoreStep.summary,
    file: state.file,
    password: state.password,
    backup: state.backup,
    wiped: state.wiped,
  );

  /// [Replace]: asks to type `REPLACE`.
  void askReplace() => state = state.copyWith(step: RestoreStep.confirmReplace);

  /// Replaces everything.
  Future<void> replace() => _run(() async {
    state = state.copyWith(step: RestoreStep.working);
    try {
      final result = await _gateway.replace(
        state.file!,
        state.password,
        state.backup!,
      );
      _finish(result);
    } on Object catch (error) {
      _fail(RestoreStep.confirmReplace, error);
    }
  });

  /// The restore from the "data can't be unlocked" screen, once `REPLACE` is
  /// typed: the space is checked, then the old data is wiped and the backup
  /// imported. False when the wipe failed, so `/wipe` must take over.
  Future<bool> wipeAndReplace() async {
    if (_busy) return true;
    if (state.wiped) {
      await replace();
      return true;
    }
    state = state.copyWith(step: RestoreStep.working);
    try {
      await _gateway.checkSpace(state.file!);
    } on Object catch (error) {
      _fail(RestoreStep.confirmReplace, error);
      return true;
    }
    try {
      await ref.read(appLockProvider.notifier).wipeAll();
    } on AppError catch (error) {
      Log.e('backup', error.code, error);
      return false;
    }
    if (!ref.mounted) return true;
    state = state.copyWith(step: RestoreStep.working, wiped: true);
    await replace();
    return true;
  }

  /// [Merge]: compares with the phone and asks about profiles first.
  Future<void> startMerge() => _run(() async {
    state = state.copyWith(step: RestoreStep.working);
    try {
      final phone = await _gateway.phoneJournal();
      if (!ref.mounted) return;
      final matches = DuplicateDetector(
        backup: state.backup!.data,
        phone: phone,
      ).matchProfiles();
      state = state.copyWith(
        phone: phone,
        matches: matches,
        profileDecisions: const {},
        answers: const {},
      );
      _nextStep();
    } on Object catch (error) {
      _fail(RestoreStep.summary, error);
    }
  });

  /// The profile that is being asked about, or `null`.
  ProfileMatch? get question {
    for (final match in state.matches) {
      if (needsQuestion(match) &&
          !state.profileDecisions.containsKey(match.backupId)) {
        return match;
      }
    }
    return null;
  }

  /// The names that are in use, leaving out the profile being named.
  Set<String> namesInUse({String? exceptPhoneId, String? exceptBackupId}) =>
      takenNames(
        backup: state.backup!.data,
        phoneProfiles: state.phone!.visible.rows(BackupTable.profiles),
        matches: state.matches,
        decisions: state.profileDecisions,
        exceptPhoneId: exceptPhoneId,
        exceptBackupId: exceptBackupId,
      );

  /// Stores the answer for [match] and goes on.
  void decide(ProfileMatch match, ProfileDecision decision) {
    state = state.copyWith(
      profileDecisions: {...state.profileDecisions, match.backupId: decision},
    );
    _nextStep();
  }

  void _nextStep() {
    if (question != null) {
      state = state.copyWith(step: RestoreStep.profile);
      return;
    }
    final findings = DuplicateDetector(
      backup: state.backup!.data,
      phone: state.phone!,
    ).classifyRecords(state.decisions.targets(state.matches));
    state = state.copyWith(step: RestoreStep.duplicates, findings: findings);
  }

  /// Answers the pairs [keys] (bulk or one).
  void answer(Iterable<RecordKey> keys, PairResolution resolution) {
    state = state.copyWith(
      answers: {...state.answers, for (final key in keys) key: resolution},
    );
  }

  /// [Keep all (both copies)].
  Future<void> keepAll() {
    answer([
      for (final pair in state.pairs) (pair.table, pair.backupId),
    ], PairResolution.keepBoth);
    return merge();
  }

  /// Applies the merge.
  Future<void> merge() => _run(() async {
    final decisions = state.decisions;
    state = state.copyWith(step: RestoreStep.working);
    try {
      final result = await _gateway.merge(
        state.file!,
        state.password,
        state.backup!,
        decisions,
      );
      _finish(result);
    } on Object catch (error) {
      _fail(RestoreStep.duplicates, error);
    }
  });

  void _finish(ImportCounts result) {
    final discard = _discard;
    _discard = null;
    if (discard != null) unawaited(discard());
    if (!ref.mounted) return;
    state = state.copyWith(step: RestoreStep.done, result: result);
  }

  void _fail(RestoreStep step, Object error) {
    final failure = switch (error) {
      BackupError(:final kind) => switch (kind) {
        BackupErrorKind.damaged => RestoreFailure.damaged,
        BackupErrorKind.newerVersion => RestoreFailure.newerVersion,
        BackupErrorKind.incomplete => RestoreFailure.incomplete,
        BackupErrorKind.noSpace => RestoreFailure.noSpace,
      },
      _ => RestoreFailure.other,
    };
    Log.e('backup', error is BackupError ? error.code : 'E-GEN-901', error);
    if (!ref.mounted) return;
    state = state.copyWith(step: step, failure: failure);
  }

  /// One thing at a time; a second tap does nothing.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } on Object catch (error) {
      _fail(state.step, error);
    } finally {
      _busy = false;
    }
  }
}

/// The running restore.
final restoreControllerProvider =
    NotifierProvider.autoDispose<RestoreController, RestoreState>(
      RestoreController.new,
    );
