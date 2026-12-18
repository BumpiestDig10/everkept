import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/ui/attachment_strip.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../core/domain/record_rules.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/attachment_error.dart';
import '../domain/attachment_label.dart';
import '../domain/attachment_viewer_args.dart';
import '../domain/attachment_viewer_result.dart';
import '../domain/pending_attachment.dart';
import '../providers.dart';
import 'attachment_error_text.dart';
import 'starting_label.dart';
import 'attachment_label_texts.dart';
import 'attachments_editor_controller.dart';

/// The attachment strip of a record form, wired to an
/// [AttachmentsEditorController]: the add menu (camera, photo picker, file
/// picker, document scan), the viewer with Rename and Delete, the label menu,
/// and the recovery of a photo lost when the system killed the app
/// (EC-ATT-07). Nothing is written until the record is saved.
class RecordAttachmentsEditor extends ConsumerStatefulWidget {
  /// Creates the editor for the owner type [ownerType] (for example
  /// `doctor_visit`), which decides the label menu.
  const RecordAttachmentsEditor({
    super.key,
    required this.controller,
    required this.ownerType,
    this.enabled = true,
    this.includeScanMedicine = false,
  });

  /// Holds the attachments of the form.
  final AttachmentsEditorController controller;

  /// The record type, for the label choices (`AttachmentLabel.forOwner`).
  final String ownerType;

  /// False while the form is saving.
  final bool enabled;

  /// True on the medicine form: the add menu also offers "Scan medicine"
  /// (D-22), which adds the photo with the label Medicine strip (Q-41).
  final bool includeScanMedicine;

  @override
  ConsumerState<RecordAttachmentsEditor> createState() =>
      _RecordAttachmentsEditorState();
}

class _RecordAttachmentsEditorState
    extends ConsumerState<RecordAttachmentsEditor> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _recover());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  // A form calls this once when it opens (EC-ATT-07).
  Future<void> _recover() async {
    if (!mounted) return;
    final photo = await ref.read(attachmentServiceProvider).recoverLostPhoto();
    if (photo == null || !mounted) return;
    if (!RecordRules.isValidAttachmentCount(widget.controller.count + 1)) {
      return;
    }
    widget.controller.add(photo);
  }

  Future<void> _add(AttachmentSource source) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final service = ref.read(attachmentServiceProvider);
    final label = startingLabelFor(source);
    try {
      final PendingAttachment? pending = switch (source) {
        AttachmentSource.takePhoto ||
        AttachmentSource.scanMedicine => await service.addFromCamera(label),
        AttachmentSource.chooseImage => await service.addImageFromGallery(
          label: label,
        ),
        AttachmentSource.choosePdf => await service.addPdfFromFiles(
          label: label,
        ),
        AttachmentSource.scanDocument => await router.push<PendingAttachment>(
          '/attachments/scan',
          extra: label,
        ),
      };
      if (pending == null || !mounted) return;
      widget.controller.add(pending);
    } on AttachmentError catch (error) {
      Log.e('attachments', error.code ?? 'E-ATT-4xx');
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(attachmentErrorText(texts, error))),
      );
    }
  }

  Future<void> _open(AttachmentStripItem item) async {
    final router = GoRouter.of(context);
    EditableAttachment? found;
    for (final a in widget.controller.items) {
      if (a.id == item.id) found = a;
    }
    final result = await router.push<AttachmentViewerResult>(
      '/attachments/${item.id}',
      extra: AttachmentViewerArgs(fromForm: true, pending: found?.pending),
    );
    if (!mounted) return;
    widget.controller.applyViewerResult(item.id, result);
  }

  Future<void> _remove(AttachmentStripItem item) async {
    final texts = AppLocalizations.of(context);
    final ok = await ConfirmDeleteDialog.show(
      context,
      message: texts.viewer_deleteMessage,
      confirmLabel: texts.viewer_deleteConfirm,
    );
    if (ok && mounted) widget.controller.remove(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final choices = [
      for (final label in AttachmentLabel.forOwner(widget.ownerType))
        AttachmentLabelChoice(
          id: label.key,
          text: attachmentLabelText(texts, label),
        ),
    ];
    final items = widget.controller.items;
    return AttachmentStrip(
      enabled: widget.enabled,
      maxItems: RecordRules.maxAttachments,
      includeScanMedicine: widget.includeScanMedicine,
      labelChoices: choices,
      items: [
        for (final a in items)
          AttachmentStripItem(
            id: a.id,
            fileName: a.fileName,
            isPdf: a.isPdf,
            thumbnail: a.thumbnailJpeg,
            dataMissing: a.dataMissing,
            labelId: a.label.key,
          ),
      ],
      onAdd: _add,
      onOpen: _open,
      onRemove: _remove,
      onLabelChanged: (item, choiceId) => widget.controller.setLabel(
        item.id,
        AttachmentLabel.fromKey(choiceId),
      ),
    );
  }
}
