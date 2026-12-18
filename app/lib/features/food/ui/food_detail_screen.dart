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
import '../domain/food_entry.dart';
import '../providers.dart';
import 'food_texts.dart';

/// `/records/food/:id`: every field of a food or drink entry, its attachments
/// (opened view-only, Q-36), and [Edit] / [Delete].
class FoodDetailScreen extends ConsumerWidget {
  /// Creates the screen for the entry [foodId].
  const FoodDetailScreen({super.key, required this.foodId});

  /// The entry to show.
  final String foodId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await ConfirmDeleteDialog.show(context)) return;
    try {
      await ref.read(foodRepositoryProvider).softDelete(foodId);
    } on Object catch (error) {
      Log.e('food', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(texts.foodDetail_deleted)));
    router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final entry = ref.watch(foodByIdProvider(foodId));
    final loaded = entry.value;
    final missing = entry.hasValue && (loaded == null);
    // An entry that is not in the profile's visible list is in Recently
    // deleted: it opens read-only, without [Edit] and [Delete] (Q-42).
    final visible = loaded == null
        ? null
        : ref.watch(foodListProvider(loaded.profileId));
    final inBin =
        visible != null &&
        visible.hasValue &&
        !visible.requireValue.any((e) => e.id == foodId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.foodDetail_title),
        actions: [
          if (loaded != null && !inBin)
            TextButton(
              onPressed: () => context.push('/records/food/$foodId/edit'),
              child: Text(texts.foodDetail_edit),
            ),
          if (loaded != null && !inBin)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              child: Text(texts.foodDetail_delete),
            ),
        ],
      ),
      body: missing
          ? Center(child: Text(texts.foodDetail_missing))
          : loaded == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(entry: loaded, inBin: inBin),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.entry, required this.inBin});

  final FoodEntry entry;
  final bool inBin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = entry.content;
    final files =
        ref.watch(foodAttachmentsProvider(entry.id)).value ?? const [];

    Widget field(String label, Widget value) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          value,
        ],
      ),
    );
    Widget text(String label, String? value) =>
        value == null ? const SizedBox.shrink() : field(label, Text(value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (inBin) ...[
          Text(
            texts.foodDetail_inBin,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        Text(foodTitle(texts, c), style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (c.start == null && c.end == null)
          field('', EventTimeLabel.entered(entry.createdUtcMs)),
        if (c.start != null)
          field(texts.foodForm_startLabel, EventTimeLabel(c.start)),
        if (c.end != null)
          field(texts.foodForm_endLabel, EventTimeLabel(c.end)),
        if (c.category != null)
          text(
            texts.foodForm_categoryLabel,
            foodCategoryText(texts, c.category!),
          ),
        text(texts.foodForm_quantityLabel, c.quantity),
        text(texts.foodForm_notesLabel, c.notes),
        if (files.isNotEmpty) ...[
          Text(
            texts.foodDetail_attachments,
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

/// One attachment of the entry. Tapping it opens the viewer without Rename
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
