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
import '../domain/activity.dart';
import '../providers.dart';
import 'activity_texts.dart';

/// Builds the running-timer banner of an activity (D-18, F-18). The banner
/// lives in `features/timers/`, which this feature may not import, so the
/// router hands it in (`03_UI_SCREENS.md` §3, P5D-T2).
typedef ActivityTimerBannerBuilder = Widget Function(
  BuildContext context,
  String activityId,
);

/// `/records/activities/:id`: every field of an activity, the running-timer
/// banner while it runs, its attachments (opened view-only, Q-36), and [Edit] /
/// [Delete].
class ActivityDetailScreen extends ConsumerWidget {
  /// Creates the screen for the activity [activityId]. [timerBanner] builds
  /// the banner shown while the activity is running.
  const ActivityDetailScreen({
    super.key,
    required this.activityId,
    this.timerBanner,
  });

  /// The activity to show.
  final String activityId;

  /// Builds the banner with Stop for a running activity; `null` shows none.
  final ActivityTimerBannerBuilder? timerBanner;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await ConfirmDeleteDialog.show(context)) return;
    try {
      await ref.read(activitiesRepositoryProvider).softDelete(activityId);
    } on Object catch (error) {
      Log.e('activities', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(texts.activityDetail_deleted)),
    );
    router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final entry = ref.watch(activityByIdProvider(activityId));
    final loaded = entry.value;
    final missing = entry.hasValue && (loaded == null);
    // An activity that is not in the profile's visible list is in Recently
    // deleted: it opens read-only, without [Edit] and [Delete] (Q-42).
    final visible = loaded == null
        ? null
        : ref.watch(activityListProvider(loaded.profileId));
    final inBin =
        visible != null &&
        visible.hasValue &&
        !visible.requireValue.any((e) => e.id == activityId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.activityDetail_title),
        actions: [
          if (loaded != null && !inBin)
            TextButton(
              onPressed: () =>
                  context.push('/records/activities/$activityId/edit'),
              child: Text(texts.activityDetail_edit),
            ),
          if (loaded != null && !inBin)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              child: Text(texts.activityDetail_delete),
            ),
        ],
      ),
      body: missing
          ? Center(child: Text(texts.activityDetail_missing))
          : loaded == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(entry: loaded, inBin: inBin, timerBanner: timerBanner),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.entry,
    required this.inBin,
    required this.timerBanner,
  });

  final ActivityEntry entry;
  final bool inBin;
  final ActivityTimerBannerBuilder? timerBanner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = entry.content;
    final files =
        ref.watch(activityAttachmentsProvider(entry.id)).value ?? const [];
    final banner = timerBanner;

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
            texts.activityDetail_inBin,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        if (c.isOngoing && !inBin && banner != null) ...[
          banner(context, entry.id),
          const SizedBox(height: 12),
        ],
        Text(activityTitle(texts, c), style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (c.start == null && c.end == null)
          field('', EventTimeLabel.entered(entry.createdUtcMs)),
        if (c.start != null)
          field(texts.activityForm_startLabel, EventTimeLabel(c.start)),
        if (c.end != null)
          field(texts.activityForm_endLabel, EventTimeLabel(c.end)),
        if (c.isOngoing)
          text(texts.activityDetail_status, texts.activity_ongoing),
        text(texts.activityForm_notesLabel, c.notes),
        if (files.isNotEmpty) ...[
          Text(
            texts.activityDetail_attachments,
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

/// One attachment of the activity. Tapping it opens the viewer without Rename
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
