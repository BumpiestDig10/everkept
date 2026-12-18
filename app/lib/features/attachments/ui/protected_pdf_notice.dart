import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/files/temp_files.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/security_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../data/open_pdf_gateway.dart';
import '../providers.dart';

/// What the viewer shows for a password-protected PDF (`02_FEATURES.md` §10,
/// Q-63): "This PDF is password-protected." and [Open in another app].
///
/// The button writes the stored bytes to one temp file (`06_SECURITY.md` §7),
/// hands only that file to the phone's PDF viewer inside the external-activity
/// guard (C-16, D-10), and deletes the file when the user comes back to the
/// app, and when this widget goes away. Nothing leaves the app before the
/// button is tapped, and the PDF keeps its own password.
class ProtectedPdfNotice extends ConsumerStatefulWidget {
  /// Creates the notice for the PDF [pdf].
  const ProtectedPdfNotice({super.key, required this.pdf});

  /// The stored PDF bytes.
  final Uint8List pdf;

  @override
  ConsumerState<ProtectedPdfNotice> createState() => _ProtectedPdfNoticeState();
}

class _ProtectedPdfNoticeState extends ConsumerState<ProtectedPdfNotice>
    with WidgetsBindingObserver {
  late final TempFiles _temp = ref.read(tempFilesProvider);
  File? _file;
  bool _busy = false;
  bool _left = false;
  bool _noApp = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_file == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _left = true;
    } else if (state == AppLifecycleState.resumed && _left) {
      unawaited(_cleanUp());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cleanUp());
    super.dispose();
  }

  Future<void> _cleanUp() async {
    final file = _file;
    _file = null;
    _left = false;
    if (file == null) return;
    try {
      await _temp.delete(file);
    } on Object catch (error) {
      // The sweep at the next start or lock removes it (06 §7).
      Log.e('attachments', 'E-ATT-403', error);
    }
  }

  Future<void> _open() async {
    setState(() {
      _busy = true;
      _noApp = false;
      _failed = false;
    });
    final gateway = ref.read(openPdfGatewayProvider);
    final guard = ref.read(externalActivityGuardProvider);
    final file = _temp.newFile('pdf');
    _file = file;
    var result = OpenPdfResult.opened;
    var failed = false;
    try {
      await file.writeAsBytes(widget.pdf, flush: true);
      result = await guard.run(() => gateway.open(file.path));
    } on Object catch (error) {
      Log.e('attachments', 'E-ATT-403', error);
      failed = true;
    }
    if (failed || result == OpenPdfResult.noApp) await _cleanUp();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _noApp = result == OpenPdfResult.noApp;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              texts.viewer_protectedPdf,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _open,
              child: Text(texts.viewer_openInOtherApp),
            ),
            if (_noApp || _failed) ...[
              const SizedBox(height: 16),
              Text(
                _noApp ? texts.viewer_noPdfApp : texts.error_generic,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
