import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/time_providers.dart';
import '../../food/domain/food_entry.dart';
import '../../food/providers.dart';
import '../../profiles/providers.dart';
import '../../timers/domain/timer_models.dart';
import '../../timers/providers.dart';
import '../../../core/time/display_converter.dart';
import '../../../core/time/time_format.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../activities/domain/activity.dart';
import '../../activities/domain/activity_conflicts.dart';
import '../../symptoms/providers.dart';
import 'start_activity_sheet.dart';
import 'symptom_name_dialog.dart';
import 'zone_change_banner.dart';

/// The Today tab: the quick-add buttons of `03_UI_SCREENS.md` §2. The record
/// screens come in Phase 5, so every button opens the "coming soon" screen
/// until then. The running timers (5D) and today's entries (6) are added by
/// their phases.
class TodayTab extends ConsumerWidget {
  /// Creates the tab.
  const TodayTab({super.key, this.runningTimers, this.todayEntries});

  /// The banners of the running timers (F-18). They live in
  /// `features/timers/`, which this feature may not import, so the router
  /// hands them in.
  final Widget? runningTimers;

  /// Today's entries (`TimelineDayView`, F-19). They live in
  /// `features/timeline/`, which this feature may not import, so the router
  /// hands them in.
  final Widget? todayEntries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    // Keeps the active profile loaded, so "+ Water" can read it at once.
    ref.watch(activeProfileIdProvider);
    Widget add(IconData icon, String label, {String route = '/coming-soon'}) =>
        FilledButton.tonalIcon(
          onPressed: () => context.push(route),
          icon: Icon(icon),
          label: Text(label),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ZoneChangeBanner(),
        ?runningTimers,
        Text(
          texts.today_quickAddHeading,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            add(Icons.add, texts.today_visit, route: '/records/visits/new'),
            add(Icons.add, texts.today_dose, route: '/records/doses/new'),
            add(Icons.add, texts.today_food, route: '/records/food/new'),
            FilledButton.tonalIcon(
              onPressed: () => _logWater(context, ref),
              icon: const Icon(Icons.add),
              label: Text(texts.today_water),
            ),
            add(
              Icons.add,
              texts.today_activity,
              route: '/records/activities/new',
            ),
            add(Icons.add, texts.today_symptom, route: '/records/symptoms/new'),
            FilledButton.tonalIcon(
              onPressed: () => _startActivity(context, ref),
              icon: const Icon(Icons.play_arrow),
              label: Text(texts.today_startActivity),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _startSymptom(context, ref),
              icon: const Icon(Icons.play_arrow),
              label: Text(texts.today_startSymptom),
            ),
          ],
        ),
        ?todayEntries,
      ],
    );
  }

  /// "▶ Start activity now" (D-18): asks for the type, then starts the timer
  /// at once, with no form, and says so in a pop-up with [OK] (Q-49). The
  /// banner shows it on this tab.
  Future<void> _startActivity(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final router = GoRouter.of(context);
    final type = await pickActivityToStart(context);
    if (type == null) return;
    try {
      final profileId = await ref.read(activeProfileIdProvider.future);
      if (profileId == null) throw StateError('no active profile');
      final zone = await ref.read(displayZoneProvider.future);
      await ref
          .read(timerServiceProvider)
          .start(
            TimerRecordType.activity,
            TimerInput(profileId: profileId, activityType: type),
          );
      final started = EventTime.liveAt(
        utcMs: ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch,
        zone: zone,
      );
      final time = TimeFormat(
        texts: ArbTimeLabelTexts(texts),
        use24Hour: ref.read(use24HourProvider).value ?? false,
      ).eventTime(started, DisplayConverter(zone));
      await showTimerStartedPopup(
        navigator,
        texts.timer_popupStarted(activityTypeLabel(texts, type), time),
      );
    } on ActivityAlreadyRunning catch (running) {
      await showTimerAlreadyRunning(
        navigator,
        name: running.type == null
            ? texts.activity_notSpecified
            : running.type == ActivityType.other
            ? running.customName ?? texts.activity_otherNoName
            : activityTypeLabel(texts, running.type!),
        open: () =>
            unawaited(router.push('/records/activities/${running.runningId}')),
      );
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texts.error_generic)));
    }
  }

  /// "▶ Symptom started now" (D-18, `02` §9): starts a running symptom at
  /// once, with no form, then asks for a name in one dialog (Q-52). [Skip],
  /// Back, a tap outside or an empty field leave it unnamed; closing the app
  /// leaves it saved and unnamed. The banner shows it on this tab.
  Future<void> _startSymptom(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    String id;
    String time;
    try {
      final profileId = await ref.read(activeProfileIdProvider.future);
      if (profileId == null) throw StateError('no active profile');
      final zone = await ref.read(displayZoneProvider.future);
      id = await ref
          .read(timerServiceProvider)
          .start(TimerRecordType.symptom, TimerInput(profileId: profileId));
      final started = EventTime.liveAt(
        utcMs: ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch,
        zone: zone,
      );
      time = TimeFormat(
        texts: ArbTimeLabelTexts(texts),
        use24Hour: ref.read(use24HourProvider).value ?? false,
      ).eventTime(started, DisplayConverter(zone));
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    if (!navigator.mounted) return;
    final name = await askSymptomName(navigator.context, time: time);
    if (name == null) return;
    try {
      await ref.read(symptomsRepositoryProvider).setDescription(id, name);
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texts.error_generic)));
    }
  }

  /// "+ Water" (`02` §7): logs Water at once, with an empty quantity and the
  /// approximate current minute, then offers [Edit] in a snackbar.
  Future<void> _logWater(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final profileId = await ref.read(activeProfileIdProvider.future);
      final zone = await ref.read(displayZoneProvider.future);
      if (profileId == null) throw StateError('no active profile');
      final now = zone.localAt(
        ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch,
      );
      final id = await ref
          .read(foodRepositoryProvider)
          .create(
            profileId,
            FoodEntryInput(
              category: FoodCategory.water,
              start: EventTime.approx(
                localDate: now.localDate,
                minute: now.minute,
                zone: zone,
              ),
            ),
          );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(texts.today_waterLogged),
            action: SnackBarAction(
              label: texts.today_waterEdit,
              onPressed: () => router.push('/records/food/$id/edit'),
            ),
          ),
        );
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texts.error_generic)));
    }
  }
}
