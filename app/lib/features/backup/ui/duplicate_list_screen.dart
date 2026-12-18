import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';
import '../domain/import_plan.dart';
import '../domain/record_content.dart';
import 'record_words.dart';
import 'restore_controller.dart';
import 'restore_state.dart';

/// The row [id] of [table].
BackupRow recordRow(BackupData data, BackupTable table, String id) =>
    data.rows(table).firstWhere((row) => row['id'] == id);

/// The answer to a pair in words.
String answerText(AppLocalizations texts, PairResolution? answer) =>
    switch (answer) {
      PairResolution.keepPhone => texts.restore_answerPhone,
      PairResolution.keepBackup => texts.restore_answerBackup,
      PairResolution.keepBoth => texts.restore_keepBoth,
      null => texts.restore_notDecided,
    };

/// `/more/restore/duplicates`: every pair with a checkbox, the bulk choices,
/// and [Merge] once each has an answer (D-33).
class DuplicateListScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const DuplicateListScreen({super.key});

  @override
  ConsumerState<DuplicateListScreen> createState() => _DuplicateListState();
}

class _DuplicateListState extends ConsumerState<DuplicateListScreen> {
  final Set<RecordKey> _ticked = {};

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final state = ref.watch(restoreControllerProvider);
    final controller = ref.read(restoreControllerProvider.notifier);
    if (state.step != RestoreStep.duplicates) {
      return Scaffold(appBar: AppBar(title: Text(texts.restore_review)));
    }
    final words = RecordWords(texts, RecordContent(state.backup!.data));
    final pairs = state.pairs;
    final keys = [for (final p in pairs) (p.table, p.backupId)];
    final allTicked = _ticked.length == keys.length;
    final allAnswered = keys.every(state.answers.containsKey);

    Widget bulk(String label, PairResolution answer) => OutlinedButton(
      onPressed: _ticked.isEmpty
          ? null
          : () {
              controller.answer(_ticked, answer);
              setState(_ticked.clear);
            },
      child: Text(label),
    );

    return Scaffold(
      appBar: AppBar(title: Text(texts.restore_review)),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          CheckboxListTile(
            title: Text(texts.restore_selectAll),
            value: allTicked,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (on) => setState(() {
              _ticked.clear();
              if (on ?? false) _ticked.addAll(keys);
            }),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              bulk(texts.restore_usePhone, PairResolution.keepPhone),
              bulk(texts.restore_useBackup, PairResolution.keepBackup),
              bulk(texts.restore_keepBoth, PairResolution.keepBoth),
            ],
          ),
          const Divider(),
          for (final (i, pair) in pairs.indexed)
            ListTile(
              leading: Checkbox(
                semanticLabel: texts.restore_select(i + 1),
                value: _ticked.contains(keys[i]),
                onChanged: (on) => setState(
                  () => (on ?? false)
                      ? _ticked.add(keys[i])
                      : _ticked.remove(keys[i]),
                ),
              ),
              title: Text(
                '${words.recordType(pair.table)}: '
                '${words.summary(pair.table, recordRow(state.backup!.data, pair.table, pair.backupId))}',
              ),
              subtitle: Text(answerText(texts, state.answers[keys[i]])),
              onTap: () =>
                  unawaited(context.push('/more/restore/duplicates/$i')),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: allAnswered
                ? () {
                    context.pop();
                    unawaited(controller.merge());
                  }
                : null,
            child: Text(texts.restore_merge),
          ),
        ],
      ),
    );
  }
}
