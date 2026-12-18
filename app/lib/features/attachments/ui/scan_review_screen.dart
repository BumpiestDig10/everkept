import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/unsaved_changes_guard.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/attachment_error.dart';
import '../domain/attachment_label.dart';
import '../domain/attachment_rules.dart';
import '../domain/scan_page.dart';
import '../providers.dart';
import 'attachment_error_text.dart';

/// `/attachments/scan`: the review screen of a document scan (`03` §2). The
/// first photo is taken when the screen opens; the user can add pages, turn
/// them, remove them and drag them into order, then [Save as PDF] closes the
/// screen with one `PendingAttachment` (a PDF). Closing it any other way
/// returns nothing, after asking "Discard changes?" when pages are waiting.
class ScanReviewScreen extends ConsumerStatefulWidget {
  /// Creates the screen; the PDF gets [label].
  const ScanReviewScreen({super.key, this.label = AttachmentLabel.other});

  /// The label of the PDF that is created.
  final AttachmentLabel label;

  @override
  ConsumerState<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends ConsumerState<ScanReviewScreen> {
  final List<ScanPage> _pages = [];
  bool _busy = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // Open the camera for the first page as soon as the screen is shown.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.isEmpty) _addPage();
    });
  }

  void _showError(AttachmentError error) {
    final text = attachmentErrorText(AppLocalizations.of(context), error);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addPage() async {
    if (_busy || _pages.length >= AttachmentRules.maxScanPages) return;
    setState(() => _busy = true);
    try {
      final photo = await ref
          .read(attachmentServiceProvider)
          .addFromCamera(AttachmentLabel.other);
      if (!mounted) return;
      if (photo != null) setState(() => _pages.add(ScanPage(photo: photo)));
    } on AttachmentError catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_busy || _pages.isEmpty) return;
    setState(() => _busy = true);
    try {
      final pdf = await ref
          .read(documentScanServiceProvider)
          .buildPdf(_pages, label: widget.label);
      if (!mounted) return;
      // Let the guard see that nothing is waiting any more, then leave.
      setState(() {
        _done = true;
        _busy = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pop(pdf);
      });
    } on AttachmentError catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final full = _pages.length >= AttachmentRules.maxScanPages;
    return UnsavedChangesGuard(
      hasChanges: _pages.isNotEmpty && !_done,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.scan_title)),
        body: Column(
          children: [
            if (_busy) const LinearProgressIndicator(),
            Expanded(
              child: _pages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          texts.scan_empty,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      itemCount: _pages.length,
                      onReorderItem: (oldIndex, newIndex) => setState(() {
                        _pages.insert(newIndex, _pages.removeAt(oldIndex));
                      }),
                      itemBuilder: (context, index) => _PageTile(
                        key: ValueKey(_pages[index].photo.id),
                        index: index,
                        page: _pages[index],
                        onRotate: () => setState(
                          () => _pages[index] = _pages[index].rotated(),
                        ),
                        onDelete: () => setState(() => _pages.removeAt(index)),
                      ),
                    ),
            ),
            if (full)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  texts.scan_maxPages(AttachmentRules.maxScanPages),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy || full ? null : _addPage,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: Text(texts.scan_addPage),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy || _pages.isEmpty ? null : _save,
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: Text(texts.scan_save),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    super.key,
    required this.index,
    required this.page,
    required this.onRotate,
    required this.onDelete,
  });

  final int index;
  final ScanPage page;
  final VoidCallback onRotate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final number = index + 1;
    final thumb = page.photo.thumbnailJpeg;
    return ListTile(
      leading: SizedBox(
        width: 56,
        height: 56,
        child: thumb == null
            ? const Icon(Icons.image_outlined)
            : RotatedBox(
                quarterTurns: page.quarterTurns,
                child: Image.memory(
                  thumb,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              ),
      ),
      title: Text(texts.scan_page(number)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: texts.scan_rotate(number),
            icon: const Icon(Icons.rotate_right),
            onPressed: onRotate,
          ),
          IconButton(
            tooltip: texts.scan_delete(number),
            icon: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: onDelete,
          ),
          ReorderableDragStartListener(
            index: index,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Tooltip(
                message: texts.scan_move(number),
                child: const Icon(Icons.drag_handle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
