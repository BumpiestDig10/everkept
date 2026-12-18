import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../data/labels_repository.dart';
import '../domain/label.dart';
import '../providers.dart';
import 'label_name_dialog.dart';

/// `/settings/labels`: "Manage labels" (F-29). One tab per kind of label, each
/// listing its labels A–Z with [Rename] and [Delete]. The lists are shared by
/// all profiles, and changing a label never changes a saved record (PD-13).
class LabelsScreen extends StatelessWidget {
  /// Creates the screen.
  const LabelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final tabs = <(LabelType, String)>[
      (LabelType.hospital, texts.labels_tabHospitals),
      (LabelType.doctor, texts.labels_tabDoctors),
      (LabelType.medicineName, texts.labels_tabMedicines),
      (LabelType.activity, texts.labels_tabActivities),
      (LabelType.symptomSection, texts.labels_tabSections),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(texts.labels_title),
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final tab in tabs) Tab(text: tab.$2)],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(texts.labels_note),
            ),
            Expanded(
              child: TabBarView(
                children: [for (final tab in tabs) _LabelList(type: tab.$1)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelList extends ConsumerWidget {
  const _LabelList({required this.type});

  final LabelType type;

  Future<void> _rename(BuildContext context, WidgetRef ref, Label label) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String? error;
    var attempt = label.value;
    while (true) {
      final name = await showDialog<String>(
        context: context,
        builder: (context) => LabelNameDialog(current: attempt, error: error),
      );
      if (name == null || !context.mounted) return;
      LabelRenameResult result;
      try {
        result = await ref
            .read(labelsRepositoryProvider)
            .rename(label.id, name);
      } on Object catch (e) {
        Log.e('labels', 'E-GEN-901', e);
        messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
        return;
      }
      switch (result) {
        case LabelRenameResult.renamed || LabelRenameResult.notFound:
          return;
        case LabelRenameResult.clash:
          error = texts.labels_exists;
        case LabelRenameResult.invalid:
          error = texts.labels_invalid;
      }
      attempt = name;
      if (!context.mounted) return;
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Label label) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ConfirmDeleteDialog.show(
      context,
      message: texts.labels_deleteConfirm,
    );
    if (!ok) return;
    try {
      await ref.read(labelsRepositoryProvider).delete(label.id);
    } on Object catch (e) {
      Log.e('labels', 'E-GEN-901', e);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final labels = ref.watch(labelsProvider(type));
    return labels.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text(texts.error_generic)),
      data: (list) => list.isEmpty
          ? Center(child: Text(texts.labels_empty))
          : ListView(
              children: [
                for (final label in list)
                  ListTile(
                    title: Text(label.value),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: texts.labels_rename,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _rename(context, ref, label),
                        ),
                        IconButton(
                          tooltip: texts.labels_delete,
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          onPressed: () => _delete(context, ref, label),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
