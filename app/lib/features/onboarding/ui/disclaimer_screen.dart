import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// `/onboarding/disclaimer`: the first screen of a new journal (PD-27). It
/// has no skip; [I understand] is the only way on.
class DisclaimerScreen extends ConsumerWidget {
  /// Creates the screen.
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  texts.onboarding_disclaimerTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  texts.onboarding_disclaimerText,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    ref.read(disclaimerAcceptedProvider.notifier).accept();
                    context.go('/onboarding/profile');
                  },
                  child: Text(texts.onboarding_disclaimerButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
