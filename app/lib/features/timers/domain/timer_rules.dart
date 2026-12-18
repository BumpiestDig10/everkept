import '../../../core/time/event_time.dart';
import '../../../core/time/zone_ref.dart';

/// The pure rules of running timers (D-18, PD-18).
abstract final class TimerRules {
  /// After this long a running timer asks "Still going?" (PD-18).
  static const Duration stillGoingAfter = Duration(hours: 6);

  /// Whole minutes between [start] and [nowMs]; 0 when [start] has no
  /// instant or lies in the future.
  static int elapsedMinutes(EventTime start, int nowMs) {
    final sort = start.sortUtcMs;
    if (sort == null || nowMs <= sort) return 0;
    return (nowMs - sort) ~/ Duration.millisecondsPerMinute;
  }

  /// True when the timer has run for more than six hours: 5 h 59 min does
  /// not count (PD-18).
  static bool isStillGoing(EventTime start, int nowMs) {
    final sort = start.sortUtcMs;
    if (sort == null) return false;
    return nowMs - sort > stillGoingAfter.inMilliseconds;
  }

  /// The live end time for Stop at [nowMs], shown in [zone]. An end must be
  /// after its start (`05` §3.5), and times have whole minutes, so a Stop in
  /// the same minute as the start (or with a clock set back) ends one minute
  /// after the start.
  static EventTime liveEnd({
    required EventTime? start,
    required int nowMs,
    required ZoneRef zone,
  }) {
    final sort = start?.sortUtcMs;
    final earliest = sort == null
        ? nowMs
        : sort + Duration.millisecondsPerMinute;
    return EventTime.liveAt(
      utcMs: nowMs < earliest ? earliest : nowMs,
      zone: zone,
    );
  }

  /// True when Stop at [nowMs] would end the timer one minute after its
  /// [start] (it is under one minute old, or the clock was set back): "Stop it
  /// and start new" then erases it instead of keeping it (Q-48).
  static bool isUnderOneMinute(EventTime start, int nowMs) {
    final sort = start.sortUtcMs;
    return sort != null && nowMs - sort < Duration.millisecondsPerMinute;
  }
}
