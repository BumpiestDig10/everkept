import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/attachment_missing_tile.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../attachments/ui/attachment_label_texts.dart';
import '../../doctor_visits/providers.dart';
import '../domain/dose.dart';
import '../domain/medicine.dart';
import '../providers.dart';
import 'medicine_texts.dart';

/// `/records/medicines/:id`: every field of a medicine, its schedule, its
/// attachments (opened view-only, Q-36), its recent doses, and [Edit] /
/// [Delete].
class MedicineDetailScreen extends ConsumerWidget {
  /// Creates the screen for the medicine [medicineId].
  const MedicineDetailScreen({super.key, required this.medicineId});

  /// The medicine to show.
  final String medicineId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await ConfirmDeleteDialog.show(context)) return;
    try {
      await ref.read(medicinesRepositoryProvider).softDelete(medicineId);
    } on Object catch (error) {
      Log.e('medicines', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(texts.medicineDetail_deleted)),
    );
    router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final medicine = ref.watch(medicineByIdProvider(medicineId));
    final loaded = medicine.value;
    final missing = medicine.hasValue && loaded == null;
    // A medicine that is not in the profile's visible list is in Recently
    // deleted: it opens read-only, without [Edit] and [Delete] (Q-42).
    final visible = loaded == null
        ? null
        : ref.watch(medicineListProvider(loaded.profileId));
    final inBin =
        visible != null &&
        visible.hasValue &&
        !visible.requireValue.any((m) => m.id == medicineId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.medicineDetail_title),
        actions: [
          if (loaded != null && !inBin)
            TextButton(
              onPressed: () =>
                  context.push('/records/medicines/$medicineId/edit'),
              child: Text(texts.medicineDetail_edit),
            ),
          if (loaded != null && !inBin)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              child: Text(texts.medicineDetail_delete),
            ),
        ],
      ),
      body: missing
          ? Center(child: Text(texts.medicineDetail_missing))
          : loaded == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(medicine: loaded, inBin: inBin),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.medicine, required this.inBin});

  final Medicine medicine;
  final bool inBin;

  static String _date(String v) => LocalDate.isValid(v)
      ? DateFormat('d MMM yyyy').format(
          DateTime(
            int.parse(v.substring(0, 4)),
            int.parse(v.substring(5, 7)),
            int.parse(v.substring(8, 10)),
          ),
        )
      : v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = medicine.content;
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    final files =
        ref.watch(medicineAttachmentsProvider(medicine.id)).value ?? const [];
    final doses =
        ref.watch(dosesOfMedicineProvider(medicine.id)).value ?? const [];

    Widget field(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          Text(value),
        ],
      ),
    );
    final period = [
      if (c.courseStartDate != null) _date(c.courseStartDate!),
      if (c.courseStartDate != null || c.courseEndDate != null) '–',
      if (c.courseEndDate != null) _date(c.courseEndDate!),
    ].join(' ');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (inBin) ...[
          Text(
            texts.medicineDetail_inBin,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        Text(medicineTitle(texts, c), style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (!inBin) ...[
          FilledButton(
            onPressed: () => context.push(
              '/records/doses/new?medicine=${medicine.id}&now=1',
            ),
            child: Text(texts.medicineDetail_logDose),
          ),
          const SizedBox(height: 12),
        ],
        field(
          texts.medicineForm_statusLabel,
          medicineStatusText(texts, c.status),
        ),
        if (c.form != null)
          field(texts.medicineForm_formLabel, medicineFormText(texts, c.form!)),
        if (c.doseAmount != null)
          field(texts.medicineForm_doseAmountLabel, c.doseAmount!),
        if (c.isPrescribed != null)
          field(
            texts.medicineForm_prescribedLabel,
            c.isPrescribed! ? texts.medicineForm_yes : texts.medicineForm_no,
          ),
        if (c.prescribedVisitId != null)
          _VisitLink(
            profileId: medicine.profileId,
            visitId: c.prescribedVisitId!,
          ),
        if (period.isNotEmpty) field(texts.medicineDetail_period, period),
        if (c.notes != null) field(texts.medicineForm_notesLabel, c.notes!),
        if (c.schedule.isNotEmpty) ...[
          Text(
            texts.medicineDetail_schedule,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final row in c.schedule)
            Text(scheduleRowText(texts, row, use24Hour: use24Hour)),
          const SizedBox(height: 16),
        ],
        if (files.isNotEmpty) ...[
          Text(
            texts.medicineDetail_attachments,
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
        Text(
          texts.medicineDetail_recentDoses,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (doses.isEmpty)
          Text(texts.medicineDetail_noDoses)
        else
          for (final d in doses) _DoseLine(dose: d),
      ],
    );
  }
}

class _DoseLine extends StatelessWidget {
  const _DoseLine({required this.dose});

  final Dose dose;

  @override
  Widget build(BuildContext context) {
    final start = dose.content.start;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(
        spacing: 8,
        children: [
          start == null
              ? EventTimeLabel.entered(dose.createdUtcMs)
              : EventTimeLabel(start),
          Text(dose.itemNames.join(', ')),
        ],
      ),
    );
  }
}

/// One attachment of the medicine. Tapping it opens the viewer without Rename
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

/// The visit a medicine was prescribed at (Q-42): `date · hospital · doctor`
/// and a tap opens it; a visit that is in Recently deleted is plain text
/// "A visit in Recently deleted" that opens nothing.
class _VisitLink extends ConsumerWidget {
  const _VisitLink({required this.profileId, required this.visitId});

  final String profileId;
  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final visits = ref.watch(visitListProvider(profileId));
    if (!visits.hasValue) return const SizedBox.shrink();
    final found = visits.requireValue.where((v) => v.id == visitId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texts.medicineDetail_prescribedAt,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          if (found == null)
            Text(texts.link_visitInBin)
          else
            InkWell(
              onTap: () => context.push('/records/visits/$visitId'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    visitChoiceText(texts, found.content),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
