import '../../../core/time/local_date.dart';

/// The window lengths of the free tier (D-24): the one place the presets
/// live, so a later paid range (FF-01) has one spot to change.
enum TimelineLength {
  /// 1 day.
  day(1),

  /// 1 week (7 days).
  week(7),

  /// 1 month (30 days).
  month(30);

  const TimelineLength(this.days);

  /// The number of days.
  final int days;
}

/// The latest start date a window of [lengthDays] days may have so that it
/// does not end after [today] (D-24, owner Q-6): today − (length − 1) days.
/// Both dates are `YYYY-MM-DD` in the display zone. The timeline and the PDF
/// export use this one function (`09_PHASES.md` P6-T3, P7-T7).
String latestAllowedStart(String today, int lengthDays) =>
    LocalDate.addDays(today, -(lengthDays - 1));

/// [start] moved back to [latestAllowedStart] when it is later than that, for
/// example after the user chooses a longer length; otherwise unchanged.
String clampStart(String start, String today, int lengthDays) {
  final latest = latestAllowedStart(today, lengthDays);
  return LocalDate.compare(start, latest) > 0 ? latest : start;
}
