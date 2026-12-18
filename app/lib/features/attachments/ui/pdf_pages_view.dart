import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/pdf_rasterizer.dart';
import '../domain/pdf_protection.dart';
import 'protected_pdf_notice.dart';

/// The pages of a PDF, one under the other (`03_UI_SCREENS.md` §2). Only the
/// pages near the screen are rendered, one at a time at the screen's
/// resolution (EC-DEV-02): first every page is rendered tiny, which gives the
/// page count and shapes at almost no memory cost, then each page is rendered
/// properly when it scrolls into view. A damaged PDF shows "Preview not
/// available" (the file itself is kept); a password-protected one shows
/// [ProtectedPdfNotice] (Q-63).
class PdfPagesView extends StatefulWidget {
  /// Creates the view of [pdf], rendered by [rasterizer].
  const PdfPagesView({super.key, required this.pdf, required this.rasterizer});

  /// The PDF file.
  final Uint8List pdf;

  /// Renders the pages.
  final PdfRasterizer rasterizer;

  @override
  State<PdfPagesView> createState() => _PdfPagesViewState();
}

/// The resolution of the first pass that only counts and measures pages.
const double _probeDpi = 4;

class _PdfPagesViewState extends State<PdfPagesView> {
  List<RasterPage>? _probe;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final pages = await widget.rasterizer
          .raster(widget.pdf, dpi: _probeDpi)
          .toList();
      if (!mounted) return;
      setState(() {
        if (pages.isEmpty) {
          _failed = true;
        } else {
          _probe = pages;
        }
      });
    } on Object {
      // Password protected, damaged, or the renderer failed.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    if (_failed) {
      return isProtectedPdf(widget.pdf)
          ? ProtectedPdfNotice(pdf: widget.pdf)
          : Center(child: Text(texts.viewer_unavailable));
    }
    final probe = _probe;
    if (probe == null) return const Center(child: CircularProgressIndicator());
    return LayoutBuilder(
      builder: (context, constraints) {
        final widthPx =
            constraints.maxWidth * MediaQuery.devicePixelRatioOf(context);
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: probe.length,
          itemBuilder: (context, index) {
            final shape = probe[index];
            // The page is rendered so that it is as wide as the screen.
            final dpi = (widthPx * _probeDpi / shape.width).clamp(36.0, 200.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                label: texts.viewer_pageOf(index + 1, probe.length),
                child: AspectRatio(
                  aspectRatio: shape.width / shape.height,
                  child: _PdfPage(
                    pdf: widget.pdf,
                    rasterizer: widget.rasterizer,
                    index: index,
                    dpi: dpi,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PdfPage extends StatefulWidget {
  const _PdfPage({
    required this.pdf,
    required this.rasterizer,
    required this.index,
    required this.dpi,
  });

  final Uint8List pdf;
  final PdfRasterizer rasterizer;
  final int index;
  final double dpi;

  @override
  State<_PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<_PdfPage> {
  ui.Image? _image;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_render());
  }

  Future<void> _render() async {
    try {
      final page = await widget.rasterizer
          .raster(widget.pdf, pages: [widget.index], dpi: widget.dpi)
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
      setState(() => _image = image);
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    return ColoredBox(
      color: Colors.white,
      child: image != null
          ? RawImage(image: image, fit: BoxFit.contain)
          : _failed
          ? Center(
              child: Text(
                AppLocalizations.of(context).viewer_unavailable,
                style: const TextStyle(color: Colors.black54),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
