import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/timer_models.dart';
import '../domain/timer_rules.dart';
import '../providers.dart';
import 'restart_dialog.dart';
import 'set_end_time_dialog.dart';
import 'timer_popup.dart';
import 'timer_texts.dart';

/// One running record with its elapsed time, [Stop NAME] and [Restart
/// NAME] (F-18, D-18, Q-49): `Run · started ~6:02 AM IST · 0:34`. The
/// elapsed time updates every minute. After more than six hours it asks
/// "Still going?" and offers [Stop now] or [Set end time…] (PD-18,
/// EC-TIMER-01). With [popups] (the home screen only) each Stop or Restart
/// ends with an information pop-up with [OK].
class RunningTimerBanner extends ConsumerStatefulWidget {
  /// Creates the banner for [timer].
  const RunningTimerBanner({
    super.key,
    required this.timer,
    this.popups = false,
    this.onOpen,
  });

  /// The running record to show.
  final RunningTimer timer;

  /// True on the home screen: show a pop-up after Stop or Restart.
  final bool popups;

  /// Called when the banner itself (not one of its buttons) is tapped, to open
  /// the record (Q-52); `null` on the record's own detail screen, where a tap
  /// does nothing.
  final VoidCallback? onOpen;

  @override
  ConsumerState<RunningTimerBanner> createState() => _RunningTimerBannerState();
}

class _RunningTimerBannerState extends ConsumerState<RunningTimerBanner> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int get _nowMs =>
      ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;

  Future<void> _guard(Future<void> Function() action) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on Object catch (error) {
      Log.e('timers', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
    }
  }

  Future<void> _stop({EventTime? end}) => _guard(() async {
    final texts = AppLocalizations.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final timer = widget.timer;
    final saved = await ref
        .read(timerServiceProvider)
        .stop(timer.recordType, timer.id, end: end);
    if (saved == null || !widget.popups) return;
    final start = timerTimeText(ref, texts, timer.start) ?? '';
    final stop = timerTimeText(ref, texts, saved) ?? '';
    final title = timerTitle(texts, timer);
    await showTimerPopup(
      navigator,
      timer.recordType == TimerRecordType.symptom
          ? texts.timer_popupWentAway(title, start, stop)
          : texts.timer_popupStopped(title, start, stop),
    );
  });

  Future<void> _setEnd() async {
    final end = await showSetEndTimeDialog(context, start: widget.timer.start);
    if (end == null || !mounted) return;
    await _stop(end: end);
  }

  Future<void> _restart() async {
    final texts = AppLocalizations.of(context);
    final timer = widget.timer;
    final name = timerTitle(texts, timer);
    final choice = await askRestartChoice(context, name);
    if (choice == null || !mounted) return;
    await _guard(() async {
      final navigator = Navigator.of(context, rootNavigator: true);
      final service = ref.read(timerServiceProvider);
      final zone = await ref.read(displayZoneProvider.future);
      EventTime? newStart;
      switch (choice) {
        case RestartChoice.startOver:
          newStart = await service.restart(timer.recordType, timer.id);
        case RestartChoice.stopAndStartNew:
          await service.stopAndStartNew(
            timer.recordType,
            TimerInput(
              profileId: timer.profileId,
              activityType: timer.activityType,
              customName: timer.customName,
              description: timer.description,
              bodyArea: timer.bodyArea,
            ),
            stoppedId: timer.id,
            saveStopped: () async {
              await service.stop(timer.recordType, timer.id);
            },
          );
          newStart = EventTime.liveAt(utcMs: _nowMs, zone: zone);
      }
      if (newStart == null || !widget.popups) return;
      final time = timerTimeText(ref, texts, newStart) ?? '';
      await showTimerPopup(
        navigator,
        timer.recordType == TimerRecordType.symptom
            ? texts.timer_popupSymptomRestarted(name, time)
            : texts.timer_popupRestarted(name, time),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final timer = widget.timer;
    // Watched, so the banner is drawn again once the zone and the 12/24 h
    // setting are known.
    ref.watch(displayZoneProvider);
    ref.watch(use24HourProvider);
    final nowMs = _nowMs;
    final startText = timerTimeText(ref, texts, timer.start) ?? '';
    final elapsed = timerElapsedText(
      TimerRules.elapsedMinutes(timer.start, nowMs),
    );
    final stillGoing = TimerRules.isStillGoing(timer.start, nowMs);
    final name = timerTitle(texts, timer);
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                texts.timer_bannerLine(name, startText, elapsed),
                style: theme.textTheme.titleSmall,
              ),
              if (stillGoing) ...[
                const SizedBox(height: 4),
                Text(texts.timer_stillGoing),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => _stop(),
                    child: Text(
                      timer.recordType == TimerRecordType.symptom
                          ? texts.timer_wentAway
                          : stillGoing
                          ? texts.timer_stopNow
                          : texts.timer_stopNamed(name),
                    ),
                  ),
                  if (stillGoing)
                    OutlinedButton(
                      onPressed: _setEnd,
                      child: Text(texts.timer_setEnd),
                    ),
                  OutlinedButton(
                    onPressed: _restart,
                    child: Text(texts.timer_restartNamed(name)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
