import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'local_date.dart';

bool _databaseLoaded = false;

/// Loads the bundled time-zone database once. Safe to call many times.
void initTimeZoneDatabase() {
  if (_databaseLoaded) return;
  tz_data.initializeTimeZones();
  _databaseLoaded = true;
}

/// A wall-clock moment in one zone, with the instant it stands for.
final class LocalMoment {
  /// Creates a local moment.
  const LocalMoment({
    required this.localDate,
    required this.minute,
    required this.utcOffsetMin,
    required this.utcMs,
  });

  /// The local calendar date, `YYYY-MM-DD`.
  final String localDate;

  /// Minutes after local midnight (0–1439).
  final int minute;

  /// The zone's UTC offset in minutes at this moment.
  final int utcOffsetMin;

  /// The instant in milliseconds since the epoch (UTC), whole minutes.
  final int utcMs;
}

/// A time zone: an IANA zone from the bundled database, or the `UTC` fallback
/// with a fixed offset for a device zone the database does not know (EC-TIME-09).
final class ZoneRef {
  const ZoneRef._(this.id, this._location, this._fixedOffsetMin);

  /// The zone [id] (for example `Asia/Kolkata`).
  ///
  /// Throws [ArgumentError] when the database does not know the zone.
  factory ZoneRef.iana(String id) {
    final zone = tryIana(id);
    if (zone == null) {
      throw ArgumentError.value(id, 'id', 'unknown time zone');
    }
    return zone;
  }

  /// The fallback zone `UTC` that always has [offsetMin] (EC-TIME-09).
  factory ZoneRef.utcFallback(int offsetMin) =>
      ZoneRef._('UTC', null, offsetMin);

  /// The zone [id], or `null` when the database does not know it.
  static ZoneRef? tryIana(String id) {
    initTimeZoneDatabase();
    try {
      return ZoneRef._(id, tz.getLocation(id), null);
    } on tz.LocationNotFoundException {
      return null;
    }
  }

  /// The IANA identifier stored with every time (`UTC` for the fallback).
  final String id;

  final tz.Location? _location;
  final int? _fixedOffsetMin;

  /// True for the `UTC` fallback with a fixed device offset.
  bool get isFallback => _fixedOffsetMin != null;

  /// The UTC offset in minutes at the instant [utcMs].
  int offsetMinutesAt(int utcMs) {
    final fixed = _fixedOffsetMin;
    if (fixed != null) return fixed;
    final offset = _location!.timeZone(utcMs).offset;
    return (offset.inMilliseconds / Duration.millisecondsPerMinute).round();
  }

  /// The raw abbreviation at [utcMs] (`IST`, `EST`, `+0545`, `UTC`).
  String abbreviationAt(int utcMs) =>
      isFallback ? 'UTC' : _location!.timeZone(utcMs).abbreviation;

  /// The local date, minute and offset this zone shows at the instant [utcMs].
  LocalMoment localAt(int utcMs) {
    final whole = utcMs - (utcMs % Duration.millisecondsPerMinute);
    final offset = offsetMinutesAt(whole);
    final wall = DateTime.fromMillisecondsSinceEpoch(
      whole + offset * Duration.millisecondsPerMinute,
      isUtc: true,
    );
    return LocalMoment(
      localDate: LocalDate.fromUtc(wall),
      minute: wall.hour * 60 + wall.minute,
      utcOffsetMin: offset,
      utcMs: whole,
    );
  }

  /// The instant for the wall-clock time [minute] on [localDate] (`05` §3.2).
  ///
  /// A time that does not exist (DST gap) moves forward to the first valid
  /// minute, so the returned date and minute can differ from the input. An
  /// ambiguous time (DST overlap) uses the earlier occurrence.
  LocalMoment resolveLocal(String localDate, int minute) {
    final dayStart = LocalDate.utcMidnightMs(localDate);
    final fixed = _fixedOffsetMin;
    if (fixed != null) {
      final wall = dayStart + minute * Duration.millisecondsPerMinute;
      return _moment(
        wall,
        fixed,
        wall - fixed * Duration.millisecondsPerMinute,
      );
    }
    for (var step = 0; step <= 1440; step++) {
      final wall = dayStart + (minute + step) * Duration.millisecondsPerMinute;
      final resolved = _resolveWall(wall);
      if (resolved != null) return resolved;
    }
    throw StateError('no valid local time found for $localDate');
  }

  LocalMoment? _resolveWall(int wall) {
    const day = Duration.millisecondsPerDay;
    final candidates = <int>{
      offsetMinutesAt(wall - day),
      offsetMinutesAt(wall),
      offsetMinutesAt(wall + day),
    };
    int? bestOffset;
    int? bestUtc;
    for (final offset in candidates) {
      final utc = wall - offset * Duration.millisecondsPerMinute;
      if (offsetMinutesAt(utc) != offset) continue;
      if (bestUtc == null || utc < bestUtc) {
        bestUtc = utc;
        bestOffset = offset;
      }
    }
    if (bestUtc == null || bestOffset == null) return null;
    return _moment(wall, bestOffset, bestUtc);
  }

  LocalMoment _moment(int wall, int offset, int utcMs) {
    final fields = DateTime.fromMillisecondsSinceEpoch(wall, isUtc: true);
    return LocalMoment(
      localDate: LocalDate.fromUtc(fields),
      minute: fields.hour * 60 + fields.minute,
      utcOffsetMin: offset,
      utcMs: utcMs,
    );
  }
}
