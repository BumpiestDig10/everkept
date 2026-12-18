import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// `/onboarding/lock`: "Protect your journal". Answering the offer (the lock
/// was set up, or "Skip for now") writes `onboarding_done = 1` and goes home.
/// When the lock is already on on arrival (the app was killed right after
/// lock setup) it does the same without showing the offer.
class LockOfferScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const LockOfferScreen({super.key});

  @override
  ConsumerState<LockOfferScreen> createState() => _LockOfferScreenState();
}

class _LockOfferScreenState extends ConsumerState<LockOfferScreen> {
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(appLockProvider).lockOn) _finish();
    });
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(onboardingRepositoryProvider).markDone();
    } on Object catch (error) {
      Log.e('onboarding', 'E-GEN-901', error);
      _finishing = false;
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    if (mounted) context.go('/home');
  }

  Future<void> _setUp() async {
    await context.push<void>('/settings/lock/setup');
    if (mounted && ref.read(appLockProvider).lockOn) await _finish();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: 16),
                Text(
                  texts.onboarding_lockTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  texts.onboarding_lockExplanation,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _setUp,
                  child: Text(texts.onboarding_lockSetUp),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _finish,
                  child: Text(texts.onboarding_lockSkip),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
