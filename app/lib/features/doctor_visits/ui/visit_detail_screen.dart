import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/ui/attachment_missing_tile.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../domain/doctor_visit.dart';
import '../domain/visit_medicine.dart';
import '../providers.dart';
import '../../attachments/ui/attachment_label_texts.dart';
import 'visit_detail_symptoms.dart';
import 'visit_texts.dart';

/// `/records/visits/:id`: every field of a visit, its attachments (opened
/// view-only, Q-36), the medicines prescribed at it, and [Edit] / [Delete].
class VisitDetailScreen extends ConsumerWidget {
  /// Creates the screen for the visit [visitId].
  const VisitDetailScreen({super.key, required this.visitId});

  /// The visit to show.
  final String visitId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await ConfirmDeleteDialog.show(context)) return;
    try {
      await ref.read(doctorVisitsRepositoryProvider).softDelete(visitId);
    } on Object catch (error) {
      Log.e('visits', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(texts.visitDetail_deleted)));
    router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final visit = ref.watch(visitByIdProvider(visitId));
    final loaded = visit.value;
    final missing = visit.hasValue && (loaded == null);
    // A visit that is not in the profile's visible list is in Recently
    // deleted: it opens read-only, without [Edit] and [Delete] (Q-42).
    final visible = loaded == null
        ? null
        : ref.watch(visitListProvider(loaded.profileId));
    final inBin =
        visible != null &&
        visible.hasValue &&
        !visible.requireValue.any((v) => v.id == visitId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.visitDetail_title),
        actions: [
          if (loaded != null && !inBin)
            TextButton(
              onPressed: () => context.push('/records/visits/$visitId/edit'),
              child: Text(texts.visitDetail_edit),
            ),
          if (loaded != null && !inBin)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              child: Text(texts.visitDetail_delete),
            ),
        ],
      ),
      body: missing
          ? Center(child: Text(texts.visitDetail_missing))
          : loaded == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(visit: loaded, inBin: inBin),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.visit, required this.inBin});

  final DoctorVisit visit;
  final bool inBin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = visit.content;
    final files =
        ref.watch(visitAttachmentsProvider(visit.id)).value ?? const [];
    final medicines =
        ref.watch(visitMedicinesProvider(visit.id)).value ?? const [];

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
            texts.visitDetail_inBin,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        Text(visitTitle(texts, c), style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (c.start == null && c.end == null)
          field('', EventTimeLabel.entered(visit.createdUtcMs)),
        if (c.start != null)
          field(texts.visitForm_startLabel, EventTimeLabel(c.start)),
        if (c.end != null)
          field(texts.visitForm_endLabel, EventTimeLabel(c.end)),
        if (c.reasonType != null)
          text(
            texts.visitForm_reasonTypeLabel,
            visitReasonText(texts, c.reasonType!),
          ),
        text(texts.visitForm_reasonTextLabel, c.reasonText),
        text(texts.visitForm_hospitalLabel, c.hospitalName),
        text(texts.visitForm_doctorLabel, c.doctorName),
        text(texts.visitForm_notesLabel, c.notes),
        if (files.isNotEmpty) ...[
          Text(
            texts.visitDetail_attachments,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in files) _Thumb(attachment: a)],
          ),
          const SizedBox(height: 16),
        ],
        VisitLinkedSymptoms(
          profileId: visit.profileId,
          symptomIds: c.linkedSymptomIds,
        ),
        Text(texts.visitDetail_medicines, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (medicines.isEmpty)
          Text(texts.visitDetail_noMedicines)
        else
          for (final m in medicines)
            InkWell(
              onTap: () => context.push('/records/medicines/${m.id}'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(_medicineText(texts, m)),
                ),
              ),
            ),
        const SizedBox(height: 8),
        if (!inBin)
          OutlinedButton(
            onPressed: () =>
                context.push('/records/medicines/new?visit=${visit.id}'),
            child: Text(texts.visitDetail_addMedicine),
          ),
      ],
    );
  }

  static String _medicineText(AppLocalizations texts, VisitMedicine m) {
    final parts = [m.name, m.strength].whereType<String>();
    return parts.isEmpty ? texts.visitDetail_unnamedMedicine : parts.join(' ');
  }
}

/// One attachment of the visit. Tapping it opens the viewer without Rename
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
