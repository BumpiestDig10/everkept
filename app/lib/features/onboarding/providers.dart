import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart';
import 'data/onboarding_repository.dart';

/// The onboarding repository on the open database.
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => DriftOnboardingRepository(ref.watch(databaseProvider)),
);

/// Whether onboarding is done (the encrypted `onboarding_done` setting).
final onboardingDoneProvider = StreamProvider<bool>(
  (ref) => ref.watch(onboardingRepositoryProvider).watchDone(),
);

/// Whether the disclaimer was accepted in this session. It is kept in memory
/// only: a restart before the first profile shows it again (WT-ONB-04).
class DisclaimerAccepted extends Notifier<bool> {
  @override
  bool build() => false;

  /// The user pressed [I understand].
  void accept() => state = true;
}

/// See [DisclaimerAccepted].
final disclaimerAcceptedProvider = NotifierProvider<DisclaimerAccepted, bool>(
  DisclaimerAccepted.new,
);
