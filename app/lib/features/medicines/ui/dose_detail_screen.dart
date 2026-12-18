import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/ui/attachment_missing_tile.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../attachments/ui/attachment_label_texts.dart';
import '../domain/dose.dart';
import '../providers.dart';
import 'dose_texts.dart';
import 'medicine_texts.dart';

/// `/records/doses/:id`: every field of a dose, its attachments (opened
/// view-only, Q-36) and [Edit] / [Delete]. A dose in Recently deleted opens
/// read-only with a note and no [Edit] or [Delete] (Q-42).
class DoseDetailScreen extends ConsumerWidget {
  /// Creates the screen for the dose [doseId].
  const DoseDetailScreen({super.key, required this.doseId});

  /// The dose to show.
  final String doseId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await ConfirmDeleteDialog.show(context)) return;
    try {
      await ref.read(dosesRepositoryProvider).softDelete(doseId);
    } on Object catch (error) {
      Log.e('doses', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(texts.doseDetail_deleted)));
    router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final dose = ref.watch(doseByIdProvider(doseId));
    final loaded = dose.value;
    final missing = dose.hasValue && loaded == null;
    final visible = loaded == null
        ? null
        : ref.watch(doseListProvider(loaded.profileId));
    final inBin =
        visible != null &&
        visible.hasValue &&
        !visible.requireValue.any((d) => d.id == doseId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.doseDetail_title),
        actions: [
          if (loaded != null && !inBin)
            TextButton(
              onPressed: () => context.push('/records/doses/$doseId/edit'),
              child: Text(texts.doseDetail_edit),
            ),
          if (loaded != null && !inBin)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              child: Text(texts.doseDetail_delete),
            ),
        ],
      ),
      body: missing
          ? Center(child: Text(texts.doseDetail_missing))
          : loaded == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(dose: loaded, inBin: inBin),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.dose, required this.inBin});

  final Dose dose;
  final bool inBin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = dose.content;
    final files = ref.watch(doseAttachmentsProvider(dose.id)).value ?? const [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (inBin) ...[
          Text(
            texts.doseDetail_inBin,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        Text(doseTitle(texts, dose), style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        c.start == null
            ? EventTimeLabel.entered(dose.createdUtcMs)
            : EventTimeLabel(c.start),
        const SizedBox(height: 12),
        if (c.items.isNotEmpty) ...[
          Text(texts.doseDetail_items, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < c.items.length; i++)
            _ItemLine(
              name: i < dose.itemNames.length ? dose.itemNames[i] : null,
              instead: doseItemInsteadText(texts, dose, i),
              item: c.items[i],
              profileId: dose.profileId,
            ),
          const SizedBox(height: 8),
        ],
        if (c.notes != null) ...[
          Text(texts.doseForm_notesLabel, style: theme.textTheme.labelMedium),
          Text(c.notes!),
          const SizedBox(height: 12),
        ],
        if (files.isNotEmpty) ...[
          Text(
            texts.doseDetail_attachments,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in files) _Thumb(attachment: a)],
          ),
        ],
      ],
    );
  }
}

/// One medicine of the dose: its name saved with the dose (it stays readable
/// when the medicine is in the bin or erased, EC-MED-02, EC-MED-03), amount,
/// actual food relation and the substitute mark. It opens the medicine when
/// that is still visible.
class _ItemLine extends ConsumerWidget {
  const _ItemLine({
    required this.name,
    required this.instead,
    required this.item,
    required this.profileId,
  });

  final String? name;
  final String? instead;
  final DoseItemInput item;
  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final id = item.medicineId;
    // The medicine opens only while it is visible. In Recently deleted its
    // saved name stays as plain text with that note (EC-MED-03, Q-43); an
    // erased one shows "(deleted)" (EC-MED-02). While the list loads the
    // plain name is shown.
    final visible = ref.watch(medicineListProvider(profileId)).value;
    final opens = id != null && (visible?.any((m) => m.id == id) ?? false);
    final inBin = id != null && visible != null && !opens;
    // No saved name and no link: no medicine was picked (EC-MED-10).
    final saved = name;
    final text = [
      saved == null
          ? texts.dose_medicineNotSpecified
          : id == null
          ? texts.dose_deletedName(saved)
          : (inBin ? texts.dose_inBinName(saved) : saved),
      if (item.amount != null) item.amount!,
      if (item.actualFoodRelation != null)
        foodRelationText(texts, item.actualFoodRelation!),
      if (item.isSubstitute) texts.dose_substituteMark,
      ?instead,
    ].join(' · ');
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: !opens
            ? Text(text)
            : InkWell(
                onTap: () => context.push('/records/medicines/$id'),
                child: Text(text),
              ),
      ),
    );
  }
}

/// One attachment of the dose. Tapping it opens the viewer without Rename
/// and Delete (Q-36).
class _Thumb extends StatelessWidget {
  const _Thumb({required this.attachment});

  final RecordAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final thumb = attachment.thumbnailJpeg;
    return Semantics(
      button: true,
      label: attachment.fileName,
      child: InkWell(
        onTap: () => context.push('/attachments/${attachment.id}'),
        child: SizedBox(
          width: 112,
          child: Column(
            children: [
              SizedBox(
                height: 84,
                width: 112,
                child: attachment.dataMissing
                    ? const AttachmentMissingTile()
                    : thumb == null
                    ? const Icon(Icons.picture_as_pdf_outlined, size: 40)
                    : Image.memory(thumb, fit: BoxFit.cover),
              ),
              Text(
                attachment.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                attachmentLabelText(texts, attachment.label),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
