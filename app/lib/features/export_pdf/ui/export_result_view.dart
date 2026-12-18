import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/export_rasterizer.dart';

/// The finished PDF: a picture of page 1, then [Save] and [Share].
class ExportResultView extends StatefulWidget {
  /// Creates the view of [pdf].
  const ExportResultView({
    super.key,
    required this.pdf,
    required this.rasterizer,
    required this.onSave,
    required this.onShare,
  });

  /// The PDF file.
  final Uint8List pdf;

  /// Renders page 1.
  final ExportRasterizer rasterizer;

  /// [Save] was pressed.
  final VoidCallback onSave;

  /// [Share] was pressed.
  final VoidCallback onShare;

  @override
  State<ExportResultView> createState() => _ExportResultViewState();
}

/// The resolution of the preview.
const double _previewDpi = 100;

class _ExportResultViewState extends State<ExportResultView> {
  ui.Image? _page;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_render());
  }

  Future<void> _render() async {
    try {
      final page = await widget.rasterizer
          .raster(widget.pdf, pages: [0], dpi: _previewDpi)
          .first;
      final done = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        page.rgba,
        page.width,
        page.height,
        ui.PixelFormat.rgba8888,
        done.complete,
      );
      final image = await done.future;
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() => _page = image);
    } on Object {
      // Only the preview is missing: the PDF can still be saved and shared.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _page?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final page = _page;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: page != null
                ? Semantics(
                    label: texts.export_pagePreview,
                    child: AspectRatio(
                      aspectRatio: page.width / page.height,
                      child: ColoredBox(
                        color: Colors.white,
                        child: RawImage(image: page, fit: BoxFit.contain),
                      ),
                    ),
                  )
                : Center(
                    child: _failed
                        ? Text(texts.viewer_unavailable)
                        : const CircularProgressIndicator(),
                  ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: widget.onSave,
                    icon: const Icon(Icons.save_alt),
                    label: Text(texts.export_save),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: widget.onShare,
                    icon: const Icon(Icons.share),
                    label: Text(texts.export_share),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
