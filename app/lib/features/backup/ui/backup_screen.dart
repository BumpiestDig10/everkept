import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../l10n/app_localizations.dart';
import '../data/backup_export_service.dart';
import '../domain/backup_error.dart';
import '../domain/backup_rules.dart';
import '../providers.dart';
import 'backup_form.dart';

/// `/more/backup` (F-21): what would be backed up, the password, then one
/// Save or one Share of the finished file (`02_FEATURES.md` §14).
class BackupScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  late final BackupExportService _service = ref.read(
    backupExportServiceProvider,
  );

  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _attachments = false;
  BackupPasswordProblem? _problem;

  /// The message of a failed backup, or `null`.
  String? _failure;

  bool _creating = false;

  /// The backup waiting for its one Save or Share.
  BackupFile? _file;
  bool _handingOver = false;

  @override
  void dispose() {
    // No temp file stays after the screen is left (`06` §4.4).
    final file = _file;
    if (file != null) unawaited(_service.delete(file));
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_creating) return;
    final problem = checkBackupPassword(_password.text, _confirm.text);
    setState(() {
      _problem = problem;
      _failure = null;
      _creating = problem == null;
    });
    if (problem != null) return;
    final texts = AppLocalizations.of(context);
    final service = _service;
    try {
      final file = await service.create(
        password: _password.text,
        includeAttachments: _attachments,
      );
      if (!mounted) {
        await service.delete(file);
        return;
      }
      setState(() {
        _creating = false;
        _file = file;
      });
    } on BackupError catch (error) {
      Log.e('backup', error.code, error);
      _failed(
        error.kind == BackupErrorKind.noSpace
            ? texts.backup_noSpace
            : '${texts.error_generic}\nE-GEN-901',
      );
    } on Object catch (error) {
      Log.e('backup', 'E-GEN-901', error);
      _failed('${texts.error_generic}\nE-GEN-901');
    }
  }

  void _failed(String message) {
    if (!mounted) return;
    setState(() {
      _creating = false;
      _failure = message;
    });
  }

  /// The one [Save] or [Share] of the file. Whatever happens, the file is
  /// deleted afterwards and the screen starts over (owner, Q-66).
  Future<void> _handOver({required bool save}) async {
    final file = _file;
    if (file == null || _handingOver) return;
    _handingOver = true;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final output = ref.read(backupOutputProvider);
    var saved = false;
    String? failedText;
    try {
      if (save) {
        saved = await output.save(file.path, file.fileName);
      } else {
        await output.share(file.path, file.fileName);
      }
    } on Object catch (error) {
      Log.e('backup', 'E-GEN-901', error);
      failedText = save ? texts.export_saveFailed : texts.export_shareFailed;
    }
    try {
      await _service.delete(file);
    } on Object catch (error) {
      // The sweep at the next start or lock removes it.
      Log.e('backup', 'E-GEN-901', error);
    }
    _handingOver = false;
    if (!mounted) return;
    setState(() {
      _file = null;
      _attachments = false;
      _password.clear();
      _confirm.clear();
    });
    ref.invalidate(backupOverviewProvider);
    if (failedText != null) {
      messenger.showSnackBar(SnackBar(content: Text(failedText)));
    } else if (saved) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(texts.backup_saved),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(texts.backup_ok),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(texts.backup_title)),
      body: _creating
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(texts.backup_creating),
                  ),
                ],
              ),
            )
          : _file != null
          ? _ready(texts)
          : BackupForm(
              overview: ref.watch(backupOverviewProvider).value,
              includeAttachments: _attachments,
              onIncludeAttachments: (on) => setState(() => _attachments = on),
              password: _password,
              confirm: _confirm,
              problem: _problem,
              failure: _failure,
              onCreate: () => unawaited(_create()),
            ),
    );
  }

  Widget _ready(AppLocalizations texts) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(texts.backup_ready),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => unawaited(_handOver(save: true)),
        child: Text(texts.export_save),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: () => unawaited(_handOver(save: false)),
        child: Text(texts.export_share),
      ),
    ],
  );
}
