import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';

/// The `/wipe` screen (F-28): erases all data after the user types `ERASE`
/// exactly (capital letters). Reachable from Settings and from "Forgot PIN?".
///
/// If a step of the erase fails (for example a lost Keystore key, EC-KEY-01),
/// it offers [Clear all app data], which asks Android to clear the app's data
/// (`06_SECURITY.md` §2.4, owner Q-24).
class WipeScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const WipeScreen({super.key});

  @override
  ConsumerState<WipeScreen> createState() => _WipeScreenState();
}

enum _Phase { confirm, erasing, fallback, clearing, lastResort }

class _WipeScreenState extends ConsumerState<WipeScreen> {
  static const String _word = 'ERASE';

  final TextEditingController _text = TextEditingController();
  _Phase _phase = _Phase.confirm;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _erase() async {
    setState(() => _phase = _Phase.erasing);
    try {
      await ref.read(appLockProvider.notifier).wipeAll();
      if (mounted) context.go('/home');
    } on AppError catch (error) {
      // Any failing step leads to the fallback, never to a dead end.
      Log.e('wipe', error.code, error);
      if (mounted) setState(() => _phase = _Phase.fallback);
    }
  }

  Future<void> _clearAll() async {
    setState(() => _phase = _Phase.clearing);
    var cleared = false;
    try {
      cleared = await ref.read(appDataGatewayProvider).clearAll();
    } on Object catch (error) {
      Log.e('wipe', 'E-GEN-901', error);
    }
    // When it worked, Android closes the app and this line is not reached.
    if (mounted && !cleared) setState(() => _phase = _Phase.lastResort);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final busy = _phase == _Phase.erasing || _phase == _Phase.clearing;
    final fallback = _phase == _Phase.fallback || _phase == _Phase.lastResort;
    if (busy) {
      // A full-screen display while the erase runs; Back does nothing
      // (P9-T9, Q-86).
      return PopScope(
        canPop: false,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Text(
                    texts.wipe_erasing,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(texts.wipe_title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(texts.wipe_explanation),
              const SizedBox(height: 24),
              if (!fallback) ...[
                AppTextField(
                  controller: _text,
                  labelText: texts.wipe_confirmLabel,
                  enabled: !busy,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: !busy && _text.text == _word ? _erase : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  child: Text(texts.wipe_eraseButton),
                ),
              ],
              if (fallback) ...[
                Text(
                  texts.wipe_fallbackText,
                  style: TextStyle(color: scheme.error),
                ),
                const SizedBox(height: 16),
                if (_phase == _Phase.lastResort) ...[
                  Text(texts.wipe_lastResort),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: _clearAll,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  child: Text(texts.wipe_clearAllButton),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
