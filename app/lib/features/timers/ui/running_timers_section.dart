import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/timer_models.dart';
import '../providers.dart';
import 'running_timer_banner.dart';
import 'timer_notification_prompt.dart';

/// The banners of the running records of the active profile: all of them on
/// the Today tab, or only [onlyRecordId] on that record's detail screen
/// (F-18). Shows nothing when none is running. With [popups] (the Today tab)
/// Stop and Restart end with an information pop-up (Q-49). On the Today tab a
/// tap on a banner (not on its buttons) opens that record's detail; on a
/// record's own detail screen ([onlyRecordId]) a tap does nothing (Q-52).
class RunningTimersSection extends ConsumerWidget {
  /// Creates the section.
  const RunningTimersSection({
    super.key,
    this.onlyRecordId,
    this.popups = false,
  });

  /// When set, only the timer of this record id is shown.
  final String? onlyRecordId;

  /// True on the home screen.
  final bool popups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The first running timer asks for the notification permission (P9-T2).
    ref.listen(runningTimersProvider, (previous, next) {
      final running = next.value ?? const [];
      if (!popups || running.isEmpty) return;
      // A start is a timer that was not there at the last look; the first
      // load, when the app opens, is not one.
      final before = previous?.value;
      askTimerNotificationPermission(
        context,
        ref,
        started:
            before != null &&
            running.any((timer) => !before.any((old) => old.id == timer.id)),
      );
    });
    final timers = ref.watch(runningTimersProvider).value ?? const [];
    final shown = [
      for (final timer in timers)
        if (onlyRecordId == null || timer.id == onlyRecordId) timer,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final timer in shown)
          RunningTimerBanner(
            key: ValueKey('${timer.recordType.name}-${timer.id}'),
            timer: timer,
            popups: popups,
            onOpen: onlyRecordId != null
                ? null
                : () => context.push(_detailRoute(timer)),
          ),
      ],
    );
  }

  static String _detailRoute(RunningTimer timer) => switch (timer.recordType) {
    TimerRecordType.activity => '/records/activities/${timer.id}',
    TimerRecordType.symptom => '/records/symptoms/${timer.id}',
  };
}
