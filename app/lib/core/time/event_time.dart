import 'local_date.dart';
import 'time_bucket.dart';
import 'zone_ref.dart';

/// How an [EventTime] was entered (`05_DATA_MODEL.md` §2.2).
enum EventTimeKind {
  /// An approximate clock time, any minute (PD-02).
  approx('approx'),

  /// Only a time-of-day bucket (D-15).
  bucket('bucket'),

  /// Captured with "Starting now" or Stop (D-18); shown like `approx`.
  live('live'),

  /// Only a date; the time is not known (D-41).
  dateOnly('date_only');

  const EventTimeKind(this.key);

  /// The exact lowercase key stored in the database.
  final String key;

  /// The kind stored under [key], or `null` when [key] is unknown.
  static EventTimeKind? fromKey(String key) {
    for (final kind in EventTimeKind.values) {
      if (kind.key == key) return kind;
    }
    return null;
  }
}

/// One start or end time of a record, in the zone it was recorded in.
///
/// A record holds an `EventTime?` for its start and one for its end: `null`
/// means "not set" (D-41). The value never changes; the display zone only
/// changes how it is shown (PD-19, `display_converter.dart`).
///
/// The constructors throw [ArgumentError] for invalid input; the callers that
/// take user input validate first (domain rules, Phase 3 and later).
final class EventTime {
  const EventTime._({
    required this.kind,
    required this.localDate,
    required this.minute,
    required this.bucket,
    required this.tzId,
    required this.utcOffsetMin,
    required this.sortUtcMs,
  });

  /// An approximate clock time; any minute 0–1439 (PD-02).
  ///
  /// A time that does not exist (DST gap) is moved forward to the first valid
  /// minute and that minute is saved; an ambiguous one takes the earlier
  /// offset (`05` §3.2).
  factory EventTime.approx({
    required String localDate,
    required int minute,
    required ZoneRef zone,
  }) => _clock(EventTimeKind.approx, localDate, minute, zone);

  /// A clock time entered by date and minute but marked as captured live.
  factory EventTime.live({
    required String localDate,
    required int minute,
    required ZoneRef zone,
  }) => _clock(EventTimeKind.live, localDate, minute, zone);

  /// A live time captured at the instant [utcMs] (whole minutes, no rounding
  /// up), shown in [zone]. The offset is the real one at that instant.
  factory EventTime.liveAt({required int utcMs, required ZoneRef zone}) {
    final moment = zone.localAt(utcMs);
    return EventTime._(
      kind: EventTimeKind.live,
      localDate: moment.localDate,
      minute: moment.minute,
      bucket: null,
      tzId: zone.id,
      utcOffsetMin: moment.utcOffsetMin,
      sortUtcMs: moment.utcMs,
    );
  }

  /// Only a time-of-day [bucket] on [localDate]. The sort key is the start of
  /// the bucket.
  factory EventTime.bucket({
    required String localDate,
    required TimeBucket bucket,
    required ZoneRef zone,
  }) {
    _requireDate(localDate);
    final start = zone.resolveLocal(localDate, bucket.startMinute);
    return EventTime._(
      kind: EventTimeKind.bucket,
      localDate: localDate,
      minute: null,
      bucket: bucket,
      tzId: zone.id,
      utcOffsetMin: start.utcOffsetMin,
      sortUtcMs: start.utcMs,
    );
  }

  /// Only a date; the time is not known. The offset is the one at local noon
  /// and there is no sort key.
  factory EventTime.dateOnly({
    required String localDate,
    required ZoneRef zone,
  }) {
    _requireDate(localDate);
    final noon = zone.resolveLocal(localDate, 720);
    return EventTime._(
      kind: EventTimeKind.dateOnly,
      localDate: localDate,
      minute: null,
      bucket: null,
      tzId: zone.id,
      utcOffsetMin: noon.utcOffsetMin,
      sortUtcMs: null,
    );
  }

  /// Rebuilds a time from the nullable column group of a table (`05` §2.2).
  ///
  /// Returns `null` when every column is `null` (time not set). Throws
  /// [ArgumentError] when the group is only partly filled, breaks a rule of
  /// §2.2, or the sort key does not match the other columns.
  static EventTime? fromColumns({
    required String? kind,
    required String? localDate,
    required int? minute,
    required String? bucket,
    required String? tzId,
    required int? utcOffsetMin,
    required int? sortUtcMs,
  }) {
    final allNull = [
      kind,
      localDate,
      minute,
      bucket,
      tzId,
      utcOffsetMin,
      sortUtcMs,
    ].every((value) => value == null);
    if (allNull) return null;

    final parsedKind = kind == null ? null : EventTimeKind.fromKey(kind);
    if (parsedKind == null) _fail('kind is missing or unknown');
    if (localDate == null || !LocalDate.isValid(localDate)) {
      _fail('local date is missing or invalid');
    }
    if (tzId == null || tzId.isEmpty) _fail('time zone id is missing');
    if (utcOffsetMin == null || utcOffsetMin.abs() > 18 * 60) {
      _fail('UTC offset is missing or out of range');
    }
    final parsedBucket = bucket == null ? null : TimeBucket.fromKey(bucket);
    if (bucket != null && parsedBucket == null) _fail('unknown bucket');

    final int? expectedSort;
    switch (parsedKind) {
      case EventTimeKind.approx || EventTimeKind.live:
        if (minute == null || minute < 0 || minute > 1439) {
          _fail('minute must be 0..1439');
        }
        if (parsedBucket != null) _fail('a clock time has no bucket');
        expectedSort = _sortKey(localDate, minute, utcOffsetMin);
      case EventTimeKind.bucket:
        if (parsedBucket == null) _fail('a bucket time needs a bucket');
        if (minute != null) _fail('a bucket time has no minute');
        expectedSort = _sortKey(
          localDate,
          parsedBucket.startMinute,
          utcOffsetMin,
        );
      case EventTimeKind.dateOnly:
        if (minute != null || parsedBucket != null) {
          _fail('a date-only time has no minute or bucket');
        }
        expectedSort = null;
    }
    if (sortUtcMs != expectedSort) _fail('sort key does not match');
    return EventTime._(
      kind: parsedKind,
      localDate: localDate,
      minute: minute,
      bucket: parsedBucket,
      tzId: tzId,
      utcOffsetMin: utcOffsetMin,
      sortUtcMs: sortUtcMs,
    );
  }

  /// Whether [end] is a valid end for [start] (`05` §3.5).
  ///
  /// Only checked when both are set. Two clock times: the end must be after
  /// the start. If either side is a bucket, the end side counts as the bucket's
  /// last minute and the start side as its first, with "equal or later" being
  /// valid. If either side is date-only, only the dates are compared, with
  /// "equal or later" valid.
  static bool isValidRange(EventTime? start, EventTime? end) {
    if (start == null || end == null) return true;
    if (start.kind == EventTimeKind.dateOnly ||
        end.kind == EventTimeKind.dateOnly) {
      return LocalDate.compare(end.localDate, start.localDate) >= 0;
    }
    final endInstant = end.lastInstantUtcMs!;
    final startInstant = start.sortUtcMs!;
    if (start.isClock && end.isClock) return endInstant > startInstant;
    return endInstant >= startInstant;
  }

  /// How the time was entered.
  final EventTimeKind kind;

  /// The local calendar date where the user was, `YYYY-MM-DD`.
  final String localDate;

  /// Minutes after local midnight; set for `approx` and `live` only.
  final int? minute;

  /// The bucket; set for `bucket` only.
  final TimeBucket? bucket;

  /// The IANA zone the time was recorded in (`UTC` for the EC-TIME-09 fallback).
  final String tzId;

  /// The zone's UTC offset in minutes when the time was recorded.
  final int utcOffsetMin;

  /// The instant used for ordering (UTC ms); `null` for `dateOnly`.
  final int? sortUtcMs;

  /// True for `approx` and `live` times.
  bool get isClock =>
      kind == EventTimeKind.approx || kind == EventTimeKind.live;

  /// The last instant covered by this time: its [sortUtcMs] for a clock time,
  /// the end of the bucket for a bucket, `null` for a date-only time.
  int? get lastInstantUtcMs {
    final sort = sortUtcMs;
    final b = bucket;
    if (sort == null) return null;
    if (b == null) return sort;
    return sort +
        (b.endMinute - b.startMinute) * Duration.millisecondsPerMinute;
  }

  /// This time with `live` changed to `approx` (editing a live time, `05`
  /// §3.2). Any other time is returned unchanged.
  EventTime asApprox() {
    if (kind != EventTimeKind.live) return this;
    return EventTime._(
      kind: EventTimeKind.approx,
      localDate: localDate,
      minute: minute,
      bucket: null,
      tzId: tzId,
      utcOffsetMin: utcOffsetMin,
      sortUtcMs: sortUtcMs,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EventTime &&
      other.kind == kind &&
      other.localDate == localDate &&
      other.minute == minute &&
      other.bucket == bucket &&
      other.tzId == tzId &&
      other.utcOffsetMin == utcOffsetMin &&
      other.sortUtcMs == sortUtcMs;

  @override
  int get hashCode => Object.hash(
    kind,
    localDate,
    minute,
    bucket,
    tzId,
    utcOffsetMin,
    sortUtcMs,
  );

  @override
  String toString() =>
      'EventTime(${kind.key} $localDate ${minute ?? bucket?.key ?? ''} '
      '$tzId $utcOffsetMin)';

  static EventTime _clock(
    EventTimeKind kind,
    String localDate,
    int minute,
    ZoneRef zone,
  ) {
    _requireDate(localDate);
    if (minute < 0 || minute > 1439) {
      throw ArgumentError.value(minute, 'minute', 'must be 0..1439');
    }
    final moment = zone.resolveLocal(localDate, minute);
    return EventTime._(
      kind: kind,
      localDate: moment.localDate,
      minute: moment.minute,
      bucket: null,
      tzId: zone.id,
      utcOffsetMin: moment.utcOffsetMin,
      sortUtcMs: moment.utcMs,
    );
  }

  static void _requireDate(String localDate) {
    if (!LocalDate.isValid(localDate)) {
      throw ArgumentError.value(
        localDate,
        'localDate',
        'must be a valid YYYY-MM-DD',
      );
    }
  }

  static int _sortKey(String localDate, int minute, int utcOffsetMin) =>
      LocalDate.utcMidnightMs(localDate) +
      (minute - utcOffsetMin) * Duration.millisecondsPerMinute;

  static Never _fail(String reason) =>
      throw ArgumentError('Invalid EventTime columns: $reason');
}
