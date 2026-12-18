import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';

/// What the backup holds, then [Merge] and [Replace] (D-32).
class RestoreSummaryStep extends StatelessWidget {
  /// Creates the step. Without [onMerge] only Replace is offered (the
  /// "data can't be unlocked" screen).
  const RestoreSummaryStep({
    super.key,
    required this.backup,
    required this.message,
    required this.onReplace,
    this.onMerge,
  });

  /// The file's data.
  final BackupData backup;

  /// A failure to show, or `null`.
  final String? message;

  /// Called by [Merge].
  final VoidCallback? onMerge;

  /// Called by [Replace].
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final failure = message;
    int count(BackupTable table) => backup.rows(table).length;
    final date = DateFormat('d MMM yyyy')
        .format(DateTime.fromMillisecondsSinceEpoch(backup.exportedAtUtcMs));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (failure != null)
          Text(
            failure,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Text(texts.restore_madeOn(date)),
        Text(texts.backup_profileCount(count(BackupTable.profiles))),
        for (final row in backup.rows(BackupTable.profiles))
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(row['name']! as String),
          ),
        Text(texts.restore_visitCount(count(BackupTable.doctorVisits))),
        Text(texts.restore_medicineCount(count(BackupTable.medicines))),
        Text(texts.restore_doseCount(count(BackupTable.medicineDoses))),
        Text(texts.restore_foodCount(count(BackupTable.foodEntries))),
        Text(texts.restore_activityCount(count(BackupTable.activities))),
        Text(texts.restore_symptomCount(count(BackupTable.symptoms))),
        Text(
          backup.includesAttachments
              ? texts.restore_withAttachments
              : texts.restore_withoutAttachments,
        ),
        const SizedBox(height: 24),
        if (onMerge != null) ...[
          FilledButton(onPressed: onMerge, child: Text(texts.restore_merge)),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: onReplace,
          child: Text(texts.restore_replace),
        ),
      ],
    );
  }
}
