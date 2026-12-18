import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/norm.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';
import '../domain/duplicate_models.dart';
import '../domain/import_plan.dart';
import '../domain/restore_questions.dart';
import 'compare_line.dart';
import 'compare_panel.dart';
import 'new_name_dialog.dart';
import 'record_lines.dart';
import 'restore_controller.dart';

/// One question about a profile of the backup (`05` §8.2 step 1).
class RestoreProfileStep extends ConsumerWidget {
  /// Creates the step for [match].
  const RestoreProfileStep({super.key, required this.match});

  /// The profile being asked about.
  final ProfileMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final state = ref.watch(restoreControllerProvider);
    final controller = ref.read(restoreControllerProvider.notifier);
    final theirs = profileRow(state.backup!.data, match.backupId);
    final phoneId = match.phoneId;
    final mine = phoneId == null
        ? null
        : profileRow(state.phone!.visible, phoneId);
    final name = theirs['name']! as String;

    Widget button(String label, FutureOr<void> Function() onPressed) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton(
        onPressed: () => unawaited(Future.sync(onPressed)),
        child: Text(label),
      ),
    );

    /// A name for the backup's profile when its own one is used; `null` for
    /// [Cancel], and an empty record when none is needed.
    Future<({String? name})?> freeName({String? exceptPhoneId}) async {
      final taken = controller.namesInUse(
        exceptPhoneId: exceptPhoneId,
        exceptBackupId: match.backupId,
      );
      if (!taken.contains(normalize(name))) return (name: null);
      final answer = await NewNameDialog.show(
        context,
        message: texts.restore_nameUsed(name),
        check: (raw, _) => newNameProblem(raw, taken),
      );
      return answer == null ? null : (name: answer.name);
    }

    Future<void> addAsNew() async {
      final free = await freeName();
      if (free != null) {
        controller.decide(match, AddProfile(newName: free.name));
      }
    }

    Future<void> keepBackup() async {
      final free = await freeName(exceptPhoneId: phoneId);
      if (free != null) {
        controller.decide(
          match,
          MergeProfile(useBackupDetails: true, newName: free.name),
        );
      }
    }

    Future<void> keepBoth(BackupRow phone) async {
      if (phone['name_norm'] != theirs['name_norm']) return addAsNew();
      final forBackup = controller.namesInUse(exceptBackupId: match.backupId);
      final forPhone = {
        ...controller.namesInUse(
          exceptPhoneId: phoneId,
          exceptBackupId: match.backupId,
        ),
        normalize(name),
      };
      final answer = await NewNameDialog.show(
        context,
        message: texts.restore_sameName,
        chooseProfile: true,
        check: (raw, phoneChosen) =>
            newNameProblem(raw, phoneChosen ? forPhone : forBackup),
      );
      if (answer == null) return;
      controller.decide(
        match,
        answer.forPhone
            ? AddProfile(phoneNewName: answer.name)
            : AddProfile(newName: answer.name),
      );
    }

    final theirLines = profileLines(texts, theirs);
    final myLines = mine == null ? null : profileLines(texts, mine);
    List<Widget> panels(List<Widget> mineActions, List<Widget> theirActions) =>
        [
          ComparePanel(
            title: texts.restore_onThisPhone,
            lines: myLines!,
            differing: differingLines(myLines, theirLines),
            actions: mineActions,
          ),
          ComparePanel(
            title: texts.restore_fromBackup,
            lines: theirLines,
            differing: differingLines(theirLines, myLines),
            actions: theirActions,
          ),
        ];

    final children = switch (match.kind) {
      ProfileMatchKind.matchedWithDifferences => [
        Text(texts.restore_profileDiffers),
        ...panels(
          [
            button(
              texts.restore_keepVersion,
              () => controller.decide(match, const MergeProfile()),
            ),
          ],
          [button(texts.restore_keepVersion, keepBackup)],
        ),
        button(texts.restore_keepBoth, () => keepBoth(mine!)),
      ],
      ProfileMatchKind.sameContent => [
        Text(texts.restore_samePersonQuestion),
        ...panels(const [], const []),
        button(
          texts.restore_samePerson,
          () => controller.decide(match, const MergeProfile()),
        ),
        button(texts.restore_differentPerson, addAsNew),
      ],
      ProfileMatchKind.idInBin => [
        Text(texts.restore_profileInBin(name)),
        button(texts.restore_cancelRestoreFirst, controller.cancel),
        button(texts.restore_addAsNew, addAsNew),
      ],
      _ => [
        Text(texts.restore_nameUsed(name)),
        button(texts.restore_enterNewName, addAsNew),
      ],
    };
    return ListView(
      key: ValueKey(BackupTable.profiles.sqlName + match.backupId),
      padding: const EdgeInsets.all(16),
      children: [
        ...children,
        const SizedBox(height: 16),
        TextButton(
          onPressed: controller.cancel,
          child: Text(texts.restore_cancel),
        ),
      ],
    );
  }
}
