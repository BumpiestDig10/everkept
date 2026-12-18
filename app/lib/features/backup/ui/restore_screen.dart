import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/import_plan.dart';
import 'restore_confirm_step.dart';
import 'restore_controller.dart';
import 'restore_password_step.dart';
import 'restore_profile_step.dart';
import 'restore_state.dart';
import 'restore_summary_step.dart';

/// The message of a failed restore step.
String restoreFailureText(AppLocalizations texts, RestoreFailure failure) =>
    switch (failure) {
      RestoreFailure.damaged => texts.restore_damaged,
      RestoreFailure.newerVersion => texts.restore_newerVersion,
      RestoreFailure.incomplete => texts.restore_incomplete,
      RestoreFailure.noSpace => texts.backup_noSpace,
      RestoreFailure.other => '${texts.error_generic}\nE-GEN-901',
    };

/// `/more/restore` (F-22), and with [fromUnreadable] the restore of the
/// "data can't be unlocked" screen, which only replaces and wipes the old
/// data just before (`02_FEATURES.md` §14 Import).
class RestoreScreen extends ConsumerWidget {
  /// Creates the screen.
  const RestoreScreen({super.key, this.fromUnreadable = false});

  /// True when opened from the E-KEY-201 screen.
  final bool fromUnreadable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final state = ref.watch(restoreControllerProvider);
    final controller = ref.read(restoreControllerProvider.notifier);
    final failure = state.failure;
    final message = failure == null ? null : restoreFailureText(texts, failure);

    void pick() => unawaited(controller.pick(survivesWipe: fromUnreadable));

    Future<void> replace() async {
      if (!fromUnreadable) return controller.replace();
      // A wipe that fails goes to the erase screen and its fallback.
      final router = GoRouter.of(context);
      if (!await controller.wipeAndReplace()) router.go('/wipe');
    }

    // Back goes one step back; during the import it does nothing. Once the
    // old data is wiped there is nothing to go back to.
    final holds = switch (state.step) {
      RestoreStep.working ||
      RestoreStep.confirmReplace ||
      RestoreStep.profile ||
      RestoreStep.duplicates => true,
      _ => false,
    };

    final body = switch (state.step) {
      RestoreStep.pick => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (message != null) Text(message),
          Text(texts.restore_pickText),
          const SizedBox(height: 16),
          FilledButton(onPressed: pick, child: Text(texts.restore_pickFile)),
        ],
      ),
      RestoreStep.password => RestorePasswordStep(
        message: message,
        onContinue: (password) => unawaited(controller.open(password)),
        onPickAgain: pick,
      ),
      RestoreStep.summary => RestoreSummaryStep(
        backup: state.backup!.data,
        message: message,
        onMerge: fromUnreadable
            ? null
            : () => unawaited(controller.startMerge()),
        onReplace: controller.askReplace,
      ),
      RestoreStep.confirmReplace => RestoreConfirmStep(
        message: message,
        onReplace: () => unawaited(replace()),
        onCancel: controller.cancel,
      ),
      RestoreStep.profile => RestoreProfileStep(match: controller.question!),
      RestoreStep.duplicates => _Duplicates(message: message),
      RestoreStep.working => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Semantics(liveRegion: true, child: Text(texts.restore_working)),
          ],
        ),
      ),
      RestoreStep.done => _Result(counts: state.result!),
    };

    return PopScope(
      canPop: !holds,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || state.step == RestoreStep.working) return;
        if (!state.wiped) controller.cancel();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(texts.restore_title)),
        body: body,
      ),
    );
  }
}

/// "No duplicates found. N items will be added." or the number of pairs.
class _Duplicates extends ConsumerWidget {
  const _Duplicates({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final state = ref.watch(restoreControllerProvider);
    final controller = ref.read(restoreControllerProvider.notifier);
    final pairs = state.pairs.length;
    final failure = message;
    final String line;
    if (pairs == 0) {
      final preview = state.preview;
      line = preview.attachments > 0
          ? texts.restore_noDuplicatesWithAttachments(
              preview.added,
              preview.attachments,
            )
          : texts.restore_noDuplicates(preview.added);
    } else {
      line = texts.restore_duplicatesFound(pairs);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (failure != null) ...[
          Text(
            failure,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 16),
        ],
        Text(line),
        const SizedBox(height: 16),
        if (pairs == 0)
          FilledButton(
            onPressed: () => unawaited(controller.merge()),
            child: Text(texts.restore_merge),
          )
        else ...[
          FilledButton(
            onPressed: () => unawaited(controller.keepAll()),
            child: Text(texts.restore_keepAll),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () =>
                unawaited(context.push('/more/restore/duplicates')),
            child: Text(texts.restore_reviewOneByOne),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: controller.cancel,
          child: Text(texts.restore_cancel),
        ),
      ],
    );
  }
}

/// The numbers of the finished import.
class _Result extends StatelessWidget {
  const _Result({required this.counts});

  final ImportCounts counts;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          texts.restore_result(counts.added, counts.replaced, counts.skipped),
        ),
        Text(texts.restore_resultAttachments(counts.attachments)),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => context.go('/home'),
          child: Text(texts.restore_done),
        ),
      ],
    );
  }
}
