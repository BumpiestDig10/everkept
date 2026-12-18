/// Calendar-date helpers on `YYYY-MM-DD` strings.
///
/// Windows of N days are always computed with date arithmetic, never with
/// milliseconds (EC-TIME-11), so DST changes and leap years cannot shift them.
abstract final class LocalDate {
  static final RegExp _pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// True when [value] is a real calendar date written as `YYYY-MM-DD`.
  static bool isValid(String value) {
    if (!_pattern.hasMatch(value)) return false;
    final date = _parse(value);
    return format(date.year, date.month, date.day) == value;
  }

  /// Formats a year, month and day as `YYYY-MM-DD`.
  static String format(int year, int month, int day) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats the date fields of a UTC [DateTime] as `YYYY-MM-DD`.
  static String fromUtc(DateTime utc) => format(utc.year, utc.month, utc.day);

  /// Milliseconds since the epoch of 00:00 UTC on [date].
  ///
  /// Throws [ArgumentError] when [date] is not a valid `YYYY-MM-DD` date.
  static int utcMidnightMs(String date) {
    if (!isValid(date)) {
      throw ArgumentError.value(date, 'date', 'must be a valid YYYY-MM-DD');
    }
    return _parse(date).millisecondsSinceEpoch;
  }

  /// The date [days] calendar days after [date] (negative: before).
  static String addDays(String date, int days) {
    final base = DateTime.fromMillisecondsSinceEpoch(
      utcMidnightMs(date),
      isUtc: true,
    );
    return fromUtc(DateTime.utc(base.year, base.month, base.day + days));
  }

  /// The number of calendar days from [from] to [to] (negative if earlier).
  static int daysBetween(String from, String to) {
    final diff = utcMidnightMs(to) - utcMidnightMs(from);
    return (diff / Duration.millisecondsPerDay).round();
  }

  /// Orders two valid dates (works because the format has a fixed width).
  static int compare(String a, String b) => a.compareTo(b);

  static DateTime _parse(String value) => DateTime.utc(
    int.parse(value.substring(0, 4)),
    int.parse(value.substring(5, 7)),
    int.parse(value.substring(8, 10)),
  );
}
