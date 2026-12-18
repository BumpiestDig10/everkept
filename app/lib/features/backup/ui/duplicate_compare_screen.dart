import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/import_plan.dart';
import '../domain/record_content.dart';
import 'compare_line.dart';
import 'compare_panel.dart';
import 'duplicate_list_screen.dart';
import 'record_lines.dart';
import 'restore_controller.dart';
import 'restore_state.dart';

/// `/more/restore/duplicates/:n`: one pair, the phone's record on top and the
/// backup's below, with the differing fields highlighted.
class DuplicateCompareScreen extends ConsumerWidget {
  /// Creates the screen for the pair at [index].
  const DuplicateCompareScreen({super.key, required this.index});

  /// The pair's position in the list.
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final state = ref.watch(restoreControllerProvider);
    final appBar = AppBar(title: Text(texts.restore_compare));
    if (state.step != RestoreStep.duplicates ||
        index < 0 ||
        index >= state.pairs.length) {
      return Scaffold(appBar: appBar);
    }
    final pair = state.pairs[index];
    final key = (pair.table, pair.backupId);
    final mine = recordLines(
      texts,
      RecordContent(state.phone!.visible),
      pair.table,
      recordRow(state.phone!.visible, pair.table, pair.phoneId),
    );
    final theirs = recordLines(
      texts,
      RecordContent(state.backup!.data),
      pair.table,
      recordRow(state.backup!.data, pair.table, pair.backupId),
    );

    Widget choose(String label, PairResolution answer) => OutlinedButton(
      onPressed: () {
        ref.read(restoreControllerProvider.notifier).answer([key], answer);
        context.pop();
      },
      child: Text(label),
    );

    return Scaffold(
      appBar: appBar,
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Text(answerText(texts, state.answers[key])),
          ComparePanel(
            title: texts.restore_onThisPhone,
            lines: mine,
            differing: differingLines(mine, theirs),
            actions: [
              choose(texts.restore_keepVersion, PairResolution.keepPhone),
            ],
          ),
          ComparePanel(
            title: texts.restore_fromBackup,
            lines: theirs,
            differing: differingLines(theirs, mine),
            actions: [
              choose(texts.restore_keepVersion, PairResolution.keepBackup),
            ],
          ),
          const SizedBox(height: 8),
          choose(texts.restore_keepBoth, PairResolution.keepBoth),
        ],
      ),
    );
  }
}
