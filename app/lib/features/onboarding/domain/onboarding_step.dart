/// The step of the first-run flow the app must show (P3-T1, owner Q-9, Q-29).
enum OnboardingStep {
  /// No profile yet and the disclaimer was not accepted in this session.
  disclaimer,

  /// No profile yet; the disclaimer was accepted: the first-profile form.
  profile,

  /// A profile exists but the lock offer was not answered yet.
  lockOffer,

  /// Onboarding is done but no profile is left (all were deleted).
  createProfile,

  /// Onboarding is done and a profile exists: the normal app.
  ready,
}

/// Decides the step from what is stored. The only stored flag is the
/// encrypted setting `onboarding_done` (`05` §2.11); whether the disclaimer
/// was accepted is remembered in memory only, so a restart before the first
/// profile shows the disclaimer again.
OnboardingStep onboardingStep({
  required bool done,
  required bool hasProfile,
  required bool disclaimerAccepted,
}) {
  if (done) {
    return hasProfile ? OnboardingStep.ready : OnboardingStep.createProfile;
  }
  if (hasProfile) return OnboardingStep.lockOffer;
  return disclaimerAccepted
      ? OnboardingStep.profile
      : OnboardingStep.disclaimer;
}

/// The location the route guard sends the user to from [location], or null
/// when [location] is fine for [step]. Lock screens, `/wipe` and
/// `/key-unreadable` are outside the guard.
String? onboardingRedirect(OnboardingStep step, String location) {
  bool at(String path) => location == path || location.startsWith('$path/');
  switch (step) {
    case OnboardingStep.disclaimer:
      return at('/onboarding/disclaimer') ? null : '/onboarding/disclaimer';
    case OnboardingStep.profile:
      return at('/onboarding/profile') ? null : '/onboarding/profile';
    case OnboardingStep.lockOffer:
      return at('/onboarding/lock') || at('/settings/lock')
          ? null
          : '/onboarding/lock';
    case OnboardingStep.createProfile:
      return at('/onboarding/profile') || at('/more/bin')
          ? null
          : '/onboarding/profile';
    case OnboardingStep.ready:
      return at('/onboarding') ? '/home' : null;
  }
}
