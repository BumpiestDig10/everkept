import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../profiles/providers.dart';
import '../domain/onboarding_step.dart';
import '../providers.dart';

/// The onboarding route guard (P3-T1). It wraps every screen that is shown
/// while the journal is unlocked and sends the user to the step that is
/// still open (`onboardingRedirect`). It shows a progress indicator while it
/// reads the flag and the profiles, so no wrong screen flashes by.
class OnboardingGate extends ConsumerWidget {
  /// Creates the gate for the current [location] around [child].
  const OnboardingGate({
    super.key,
    required this.location,
    required this.child,
  });

  /// The path being shown.
  final String location;

  /// The screens below the guard.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(onboardingDoneProvider).value;
    final profiles = ref.watch(profilesProvider).value;
    final accepted = ref.watch(disclaimerAcceptedProvider);
    final step = done == null || profiles == null
        ? null
        : onboardingStep(
            done: done,
            hasProfile: profiles.isNotEmpty,
            disclaimerAccepted: accepted,
          );
    final target = step == null ? null : onboardingRedirect(step, location);
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(target);
      });
    }
    // The screens stay in the tree (hidden) while the guard waits or
    // redirects, so the navigator below is never rebuilt from scratch.
    final blocked = step == null || target != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: blocked, child: child),
        if (blocked) const _Waiting(),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
