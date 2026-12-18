/// The six time-of-day buckets (D-17, `05_DATA_MODEL.md` §3.1).
///
/// The user-visible name of a bucket is not stored here: it comes from the
/// localisation texts (`TimeLabelTexts` in `time_format.dart`).
enum TimeBucket {
  /// 00:00–03:59.
  lateNight('late_night', 0, 239),

  /// 04:00–07:59.
  earlyMorning('early_morning', 240, 479),

  /// 08:00–11:59.
  morning('morning', 480, 719),

  /// 12:00–15:59.
  afternoon('afternoon', 720, 959),

  /// 16:00–19:59.
  evening('evening', 960, 1199),

  /// 20:00–23:59.
  night('night', 1200, 1439);

  const TimeBucket(this.key, this.startMinute, this.endMinute);

  /// The exact lowercase key stored in the database.
  final String key;

  /// First minute of the bucket, counted from local midnight.
  final int startMinute;

  /// Last minute of the bucket (inclusive), counted from local midnight.
  final int endMinute;

  /// The bucket stored under [key], or `null` when [key] is unknown.
  static TimeBucket? fromKey(String key) {
    for (final bucket in TimeBucket.values) {
      if (bucket.key == key) return bucket;
    }
    return null;
  }

  /// The bucket that contains [minute] (0–1439).
  static TimeBucket forMinute(int minute) {
    if (minute < 0 || minute > 1439) {
      throw ArgumentError.value(minute, 'minute', 'must be 0..1439');
    }
    return TimeBucket.values.firstWhere(
      (bucket) => minute >= bucket.startMinute && minute <= bucket.endMinute,
    );
  }
}
