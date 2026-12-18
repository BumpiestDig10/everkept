import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/ui/coming_soon_screen.dart';
import '../features/about/ui/about_screen.dart';
import '../features/activities/ui/activities_screen.dart';
import '../features/activities/ui/activity_detail_screen.dart';
import '../features/activities/ui/activity_form_screen.dart';
import '../features/attachments/domain/attachment_label.dart';
import '../features/attachments/domain/attachment_viewer_args.dart';
import '../features/attachments/ui/attachment_viewer_screen.dart';
import '../features/attachments/ui/scan_review_screen.dart';
import '../features/doctor_visits/ui/visit_detail_screen.dart';
import '../features/doctor_visits/ui/visit_form_screen.dart';
import '../features/doctor_visits/ui/visits_screen.dart';
import '../features/food/ui/food_detail_screen.dart';
import '../features/food/ui/food_form_screen.dart';
import '../features/food/ui/food_screen.dart';
import '../features/medicines/ui/dose_detail_screen.dart';
import '../features/medicines/ui/dose_form_screen.dart';
import '../features/medicines/ui/medicine_detail_screen.dart';
import '../features/medicines/ui/medicine_form_screen.dart';
import '../features/medicines/ui/medicines_screen.dart';
import '../features/home/ui/app_tab_scaffold.dart';
import '../features/home/ui/more_tab.dart';
import '../features/home/ui/today_tab.dart';
import '../features/labels/ui/labels_screen.dart';
import '../features/lock/ui/change_pin_screen.dart';
import '../features/lock/ui/fingerprint_offer_host.dart';
import '../features/lock/ui/forgot_pin_screen.dart';
import '../features/lock/ui/key_unreadable_screen.dart';
import '../features/lock/ui/lock_screen.dart';
import '../features/lock/ui/lock_setup_screen.dart';
import '../features/lock/ui/wipe_screen.dart';
import '../features/onboarding/providers.dart';
import '../features/onboarding/ui/disclaimer_screen.dart';
import '../features/onboarding/ui/lock_offer_screen.dart';
import '../features/onboarding/ui/onboarding_gate.dart';
import '../features/profiles/ui/profile_edit_screen.dart';
import '../features/profiles/ui/profile_form_page.dart';
import '../features/profiles/ui/profile_switcher_chip.dart';
import '../features/profiles/ui/profiles_screen.dart';
import '../features/recycle_bin/providers.dart';
import '../features/timeline/ui/timeline_screen.dart';
import '../features/timeline/ui/today_timeline.dart';
import '../features/timers/ui/running_timers_section.dart';
import '../features/recycle_bin/ui/bin_screen.dart';
import '../features/records/ui/records_tab.dart';
import '../features/settings/ui/settings_screen.dart';
import '../l10n/app_localizations.dart';
import 'backup_routes.dart';
import '../features/reminders/ui/notification_tap_host.dart';
import 'export_routes.dart';
import 'reminder_routes.dart';
import 'symptom_routes.dart';

export 'lock_redirect.dart';

/// Builds the app's router. [redirect] and [refreshListenable] let the app
/// react to the lock state.
GoRouter buildRouter({
  String initialLocation = '/home',
  GoRouterRedirect? redirect,
  Listenable? refreshListenable,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: redirect,
    refreshListenable: refreshListenable,
    routes: <RouteBase>[
      // Everything shown while unlocked sits below the onboarding guard.
      ShellRoute(
        // The guard sends the user to the open onboarding step; the host
        // below offers to turn fingerprint unlock on again after an
        // invalidated fingerprint (`06_SECURITY.md` §2.4).
        builder: (context, state, child) => OnboardingGate(
          location: state.uri.path,
          child: NotificationTapHost(child: FingerprintOfferHost(child: child)),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: '/onboarding/disclaimer',
            builder: (context, state) => const DisclaimerScreen(),
          ),
          GoRoute(
            path: '/onboarding/profile',
            builder: (context, state) => const _OnboardingProfileScreen(),
          ),
          GoRoute(
            path: '/onboarding/lock',
            builder: (context, state) => const LockOfferScreen(),
          ),
          // Screens of the unlocked app. Phase 3 screens added here are
          // covered by both the guard and the fingerprint offer.
          GoRoute(
            path: '/home',
            builder: (context, state) => _tab(
              0,
              const TodayTab(
                runningTimers: RunningTimersSection(popups: true),
                todayEntries: TodayTimeline(),
              ),
            ),
          ),
          GoRoute(
            path: '/records',
            builder: (context, state) => _tab(1, const RecordsTab()),
          ),
          GoRoute(
            path: '/timeline',
            builder: (context, state) => _tab(
              2,
              const TimelineScreen(runningTimers: RunningTimersSection()),
            ),
          ),
          GoRoute(
            path: '/more',
            builder: (context, state) => _tab(3, const MoreTab()),
          ),
          // Screens of later phases and tasks: each one replaces its builder.
          GoRoute(
            path: '/coming-soon',
            builder: (context, state) => const ComingSoonScreen(),
          ),
          ...exportRoutes(),
          ...backupRoutes(),
          ...reminderRoutes(),
          GoRoute(
            path: '/more/bin',
            builder: (context, state) => const BinScreen(),
          ),
          // Attachment screens (Phase 4). The scan screen returns the PDF as a
          // `PendingAttachment`; `extra` may carry the `AttachmentLabel` it gets.
          GoRoute(
            path: '/attachments/scan',
            builder: (context, state) => ScanReviewScreen(
              label: state.extra is AttachmentLabel
                  ? state.extra! as AttachmentLabel
                  : AttachmentLabel.other,
            ),
          ),
          // The viewer. `extra` is an `AttachmentViewerArgs`: opened from a form (or
          // for an attachment that is not saved yet) it offers Rename and Delete;
          // without it the viewer is view-only (Q-36). It returns an
          // `AttachmentViewerResult` (rename or delete) or nothing.
          GoRoute(
            path: '/attachments/:id',
            builder: (context, state) => AttachmentViewerScreen(
              attachmentId: state.pathParameters['id']!,
              args: state.extra is AttachmentViewerArgs
                  ? state.extra! as AttachmentViewerArgs
                  : const AttachmentViewerArgs(),
            ),
          ),
          // Doctor visits (5A). `new` is listed before `:id`.
          GoRoute(
            path: '/records/visits',
            builder: (context, state) => const VisitsScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const VisitFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    VisitDetailScreen(visitId: state.pathParameters['id']!),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        VisitFormScreen(visitId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          // Medicines (5B). `new` is listed before `:id`; `?visit=<id>` links
          // the new medicine to a visit (PD-29).
          GoRoute(
            path: '/records/medicines',
            builder: (context, state) => const MedicinesScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => MedicineFormScreen(
                  linkVisitId: state.uri.queryParameters['visit'],
                ),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => MedicineDetailScreen(
                  medicineId: state.pathParameters['id']!,
                ),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => MedicineFormScreen(
                      medicineId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Medicine doses (5B). `?medicine=<id>&now=1` is "Log a dose now".
          GoRoute(
            path: '/records/doses/new',
            builder: (context, state) => DoseFormScreen(
              medicineIds: state.uri.queryParametersAll['medicine'] ?? const [],
              now: state.uri.queryParameters['now'] == '1',
            ),
          ),
          GoRoute(
            path: '/records/doses/:id',
            builder: (context, state) =>
                DoseDetailScreen(doseId: state.pathParameters['id']!),
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    DoseFormScreen(doseId: state.pathParameters['id']),
              ),
            ],
          ),
          // Food and drink (5C). `new` is listed before `:id`.
          GoRoute(
            path: '/records/food',
            builder: (context, state) => const FoodScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const FoodFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    FoodDetailScreen(foodId: state.pathParameters['id']!),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        FoodFormScreen(foodId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          // Activities (5D). `new` is listed before `:id`.
          GoRoute(
            path: '/records/activities',
            builder: (context, state) => const ActivitiesScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const ActivityFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => ActivityDetailScreen(
                  activityId: state.pathParameters['id']!,
                  timerBanner: (context, id) =>
                      RunningTimersSection(onlyRecordId: id),
                ),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => ActivityFormScreen(
                      activityId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Symptoms (5E), in `symptom_routes.dart`.
          ...symptomRoutes(),
          GoRoute(
            path: '/about',
            builder: (context, state) => const AboutScreen(),
          ),
          GoRoute(
            path: '/more/profiles',
            builder: (context, state) => const ProfilesScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const ProfileEditScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    ProfileEditScreen(profileId: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/settings/labels',
            builder: (context, state) => const LabelsScreen(),
          ),
          GoRoute(
            path: '/settings/lock/setup',
            builder: (context, state) => const LockSetupScreen(),
          ),
          GoRoute(
            path: '/settings/lock/change',
            builder: (context, state) => const ChangePinScreen(),
          ),
        ],
      ),
      // `/wipe` is also reachable while locked ("Forgot PIN?").
      GoRoute(path: '/wipe', builder: (context, state) => const WipeScreen()),
      GoRoute(
        path: '/key-unreadable',
        builder: (context, state) => const KeyUnreadableScreen(),
      ),
      keyRestoreRoute(),
      GoRoute(
        path: '/lock',
        builder: (context, state) => const LockScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'forgot',
            builder: (context, state) => const ForgotPinScreen(),
          ),
        ],
      ),
    ],
  );
}

/// One of the four main tabs, with the profile switcher chip in its app bar.
/// Put together here because feature folders may not import each other's
/// `ui/`.
Widget _tab(int index, Widget body) => AppTabScaffold(
  index: index,
  profileChip: const ProfileSwitcherChip(),
  body: body,
);

/// `/onboarding/profile`: the first-profile form of onboarding, and the
/// "create profile" screen when no profile is left (owner Q-29). It is put
/// together here because feature folders may not import each other's `ui/`.
class _OnboardingProfileScreen extends ConsumerWidget {
  const _OnboardingProfileScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    // Onboarding already done means every profile was deleted (Q-29).
    final noProfileLeft = ref.watch(onboardingDoneProvider).value ?? false;
    return ProfileFormPage(
      title: texts.onboarding_profileTitle,
      submitLabel: texts.onboarding_profileContinue,
      submitInAppBar: false,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          noProfileLeft
              ? texts.onboarding_createProfileText
              : texts.onboarding_profileIntro,
        ),
      ),
      onSaved: (_) => context.go(noProfileLeft ? '/home' : '/onboarding/lock'),
      // A deleted profile can be taken out of the bin from here (Q-29).
      footer:
          noProfileLeft && (ref.watch(hasDeletedProfileProvider).value ?? false)
          ? Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OutlinedButton(
                onPressed: () => context.push('/more/bin'),
                child: Text(texts.onboarding_restoreProfile),
              ),
            )
          : null,
    );
  }
}
