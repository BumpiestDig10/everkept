import '../../../core/time/local_date.dart';
import '../../../core/time/zone_ref.dart';

/// The bounds `listInWindow` needs for one timeline window (`09_PHASES.md`
/// P6-T2, `05_DATA_MODEL.md` §6a).
final class TimelineWindow {
  /// Creates the bounds.
  const TimelineWindow({
    required this.fromDate,
    required this.toDate,
    required this.fromUtcMs,
    required this.toUtcMs,
  });

  /// The first date of the window in the display zone, `YYYY-MM-DD`.
  final String fromDate;

  /// The last date of the window in the display zone, `YYYY-MM-DD`.
  final String toDate;

  /// The instant of 00:00 on [fromDate] in the display zone (UTC ms).
  final int fromUtcMs;

  /// The instant of 00:00 on the day after [toDate] in the display zone,
  /// minus 1 ms (UTC ms).
  final int toUtcMs;
}

/// The bounds of the window of [lengthDays] days from [startDate] in [zone].
/// Dates are worked out with date arithmetic, not milliseconds (EC-TIME-11).
TimelineWindow timelineWindow(String startDate, int lengthDays, ZoneRef zone) {
  final dayAfter = LocalDate.addDays(startDate, lengthDays);
  return TimelineWindow(
    fromDate: startDate,
    toDate: LocalDate.addDays(startDate, lengthDays - 1),
    fromUtcMs: zone.resolveLocal(startDate, 0).utcMs,
    toUtcMs: zone.resolveLocal(dayAfter, 0).utcMs - 1,
  );
}
