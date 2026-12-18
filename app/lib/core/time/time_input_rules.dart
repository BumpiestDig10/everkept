import 'event_time.dart';
import 'local_date.dart';

/// Rules for dates and times a user enters (`02_FEATURES.md` §3).
abstract final class TimeInputRules {
  /// True when [localDate] (`YYYY-MM-DD`) may be entered when [today] is the
  /// current date. Event dates after today are refused (the end of today is
  /// allowed); [allowFuture] is true only for medicine course dates.
  static bool isDateAllowed(
    String localDate,
    String today, {
    bool allowFuture = false,
  }) => allowFuture || LocalDate.compare(localDate, today) <= 0;

  /// True when [time] is unset or its date may be entered (see
  /// [isDateAllowed]).
  static bool isTimeAllowed(
    EventTime? time,
    String today, {
    bool allowFuture = false,
  }) =>
      time == null ||
      isDateAllowed(time.localDate, today, allowFuture: allowFuture);
}
