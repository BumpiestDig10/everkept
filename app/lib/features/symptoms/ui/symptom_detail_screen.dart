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
import '../domain/symptom.dart';
import '../providers.dart';
import 'symptom_status_chip.dart';
import 'symptom_texts.dart';

/// Builds the running-timer banner of a symptom (D-18, F-18). The banner lives
/// in `features/timers/`, which this feature may not import, so the router
/// hands it in (`03_UI_SCREENS.md` §3).
typedef SymptomTimerBannerBuilder = Widget Function(
  BuildContext context,
  String symptomId,
);

/// `/records/symptoms/:id`: every field, list and section of a symptom, the
/// running-timer banner while it runs, its attachments (opened view-only,
/// Q-36), and [Edit] / [Delete].
class SymptomDetailScreen extends ConsumerWidget {
  /// Creates the screen for the symptom [symptomId]. [timerBanner] builds the
  /// banner shown while the symptom is running.
  const SymptomDetailScreen({
    super.key,
    required this.symptomId,
    this.timerBanner,
  });

  /// The symptom to show.
  final String symptomId;

  /// Builds the banner for a running symptom; `null` shows none.
  final SymptomTimerBannerBuilder? timerBanner;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await ConfirmDeleteDialog.show(context)) return;
    try {
      await ref.read(symptomsRepositoryProvider).softDelete(symptomId);
    } on Object catch (error) {
      Log.e('symptoms', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(texts.symptomDetail_deleted)),
    );
    router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final record = ref.watch(symptomByIdProvider(symptomId));
    final loaded = record.value;
    final missing = record.hasValue && loaded == null;
    // A symptom that is not in the profile's visible list is in Recently
    // deleted: it opens read-only, without [Edit] and [Delete] (Q-42).
    final visible = loaded == null
        ? null
        : ref.watch(symptomListProvider(loaded.profileId));
    final inBin =
        visible != null &&
        visible.hasValue &&
        !visible.requireValue.any((e) => e.id == symptomId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.symptomDetail_title),
        actions: [
          if (loaded != null && !inBin)
            TextButton(
              onPressed: () =>
                  context.push('/records/symptoms/$symptomId/edit'),
              child: Text(texts.symptomDetail_edit),
            ),
          if (loaded != null && !inBin)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              child: Text(texts.symptomDetail_delete),
            ),
        ],
      ),
      body: missing
          ? Center(child: Text(texts.symptomDetail_missing))
          : loaded == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(record: loaded, inBin: inBin, timerBanner: timerBanner),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.record,
    required this.inBin,
    required this.timerBanner,
  });

  final SymptomRecord record;
  final bool inBin;
  final SymptomTimerBannerBuilder? timerBanner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = record.content;
    final files =
        ref.watch(symptomAttachmentsProvider(record.id)).value ?? const [];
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
            texts.symptomDetail_inBin,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        if (c.isOngoing && !inBin && banner != null) ...[
          banner(context, record.id),
          const SizedBox(height: 12),
        ],
        Text(symptomTitle(texts, c), style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: SymptomStatusChip(symptom: c),
        ),
        const SizedBox(height: 12),
        text(texts.symptomForm_bodyAreaLabel, c.bodyArea),
        text(
          texts.symptomForm_severityLabel,
          c.severity == null ? null : '${c.severity}',
        ),
        if (c.start == null && c.end == null)
          field('', EventTimeLabel.entered(record.createdUtcMs)),
        if (c.start != null)
          field(texts.symptomForm_startLabel, EventTimeLabel(c.start)),
        if (c.end != null)
          field(texts.symptomForm_endLabel, EventTimeLabel(c.end)),
        _EntriesBlock(texts.symptomForm_remediesHeading, c.remedies),
        _EntriesBlock(texts.symptomForm_reliefHeading, c.relief),
        for (final section in c.sections)
          _EntriesBlock(section.name ?? '', section.entries),
        text(texts.symptomForm_notesLabel, c.notes),
        if (files.isNotEmpty) ...[
          Text(
            texts.symptomDetail_attachments,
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

/// One list of entries (remedies, relief or a custom section) with its
/// heading; nothing when it has no entry.
class _EntriesBlock extends StatelessWidget {
  const _EntriesBlock(this.heading, this.entries);

  final String heading;
  final List<SymptomEntryInput> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: theme.textTheme.titleSmall),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (entry.text != null) Text(entry.text!),
                  if (entry.time != null) EventTimeLabel(entry.time),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One attachment of the symptom. Tapping it opens the viewer without Rename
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
