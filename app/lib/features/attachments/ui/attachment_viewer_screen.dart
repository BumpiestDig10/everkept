import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/attachment_viewer_result.dart';
import '../domain/attachment_viewer_args.dart';
import '../providers.dart';
import 'attachment_rename_dialog.dart';
import 'pdf_pages_view.dart';

/// `/attachments/:id`: shows one attachment (`03_UI_SCREENS.md` §2): an image
/// full screen with pinch zoom, a PDF page by page.
///
/// Opened from a record's form ([AttachmentViewerArgs.fromForm], or an
/// attachment that is not saved yet) the app bar has [Rename] and [Delete].
/// The viewer still writes nothing: it closes with an [AttachmentViewerResult]
/// and the form applies the change when the record is saved (`02` §10), so
/// "Discard changes" undoes it. Opened from a detail screen it is view-only:
/// no [Rename] and no [Delete] (owner, Q-36); attachments are changed through
/// [Edit].
class AttachmentViewerScreen extends ConsumerStatefulWidget {
  /// Creates the viewer for the saved attachment [attachmentId]. Without
  /// [args] it is view-only.
  const AttachmentViewerScreen({
    super.key,
    required this.attachmentId,
    this.args = const AttachmentViewerArgs(),
  });

  /// The attachment's id.
  final String attachmentId;

  /// How it was opened, and the attachment itself when it is not saved yet.
  final AttachmentViewerArgs args;

  @override
  ConsumerState<AttachmentViewerScreen> createState() =>
      _AttachmentViewerScreenState();
}

class _AttachmentViewerScreenState
    extends ConsumerState<AttachmentViewerScreen> {
  String? _newName;
  bool _leaving = false;

  AttachmentViewerResult? get _result =>
      _newName == null ? null : AttachmentViewerResult(newName: _newName);

  void _leave(AttachmentViewerResult? result) {
    setState(() => _leaving = true);
    // The back gesture is allowed again on the next frame; then close.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop(result);
    });
  }

  Future<void> _rename(String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AttachmentRenameDialog(current: current),
    );
    if (name != null && mounted) setState(() => _newName = name);
  }

  Future<void> _delete() async {
    final texts = AppLocalizations.of(context);
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      message: texts.viewer_deleteMessage,
      confirmLabel: texts.viewer_deleteConfirm,
    );
    if (confirmed && mounted) {
      _leave(const AttachmentViewerResult(deleted: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final pending = widget.args.pending;
    final canChange = widget.args.fromForm || pending != null;
    final stored = pending == null
        ? ref.watch(attachmentContentProvider(widget.attachmentId))
        : null;
    final name = _newName ?? pending?.fileName ?? stored?.value?.fileName ?? '';
    return PopScope(
      canPop: _leaving || _newName == null,
      onPopInvokedWithResult: (didPop, result) {
        // Back after a rename: close with the new name.
        if (!didPop) _leave(_result);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            if (canChange) ...[
              IconButton(
                tooltip: texts.viewer_rename,
                icon: const Icon(Icons.edit_outlined),
                onPressed: name.isEmpty ? null : () => _rename(name),
              ),
              IconButton(
                tooltip: texts.viewer_delete,
                icon: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: _delete,
              ),
            ],
          ],
        ),
        body: pending != null
            ? _Content(
                bytes: pending.bytes,
                isPdf: pending.isPdf,
                fileName: name,
              )
            : stored!.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) =>
                    Center(child: Text(texts.error_generic)),
                data: (file) {
                  final bytes = file?.bytes;
                  if (file == null || bytes == null) {
                    return Center(child: Text(texts.viewer_notAvailable));
                  }
                  return _Content(
                    bytes: bytes,
                    isPdf: file.isPdf,
                    fileName: name,
                  );
                },
              ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.bytes,
    required this.isPdf,
    required this.fileName,
  });

  final Uint8List bytes;
  final bool isPdf;
  final String fileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isPdf) {
      return PdfPagesView(
        pdf: bytes,
        rasterizer: ref.watch(pdfRasterizerProvider),
      );
    }
    return InteractiveViewer(
      minScale: 1,
      maxScale: 6,
      child: Center(
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          semanticLabel: fileName,
          errorBuilder: (context, error, stack) => Center(
            child: Text(AppLocalizations.of(context).viewer_unavailable),
          ),
        ),
      ),
    );
  }
}
