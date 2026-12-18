import 'event_time.dart';
import 'time_bucket.dart';
import 'zone_ref.dart';

/// An [EventTime] converted to the display zone (`05_DATA_MODEL.md` §3.3a).
sealed class DisplayedTime {
  const DisplayedTime();
}

/// A clock time (`approx` or `live`) as shown in the display zone.
final class DisplayedMoment extends DisplayedTime {
  /// Creates a displayed clock time.
  const DisplayedMoment(this.moment);

  /// Date, minute and offset in the display zone.
  final LocalMoment moment;
}

/// A bucket shown as its plain label: the display zone has the same offset as
/// the zone it was recorded in.
final class DisplayedBucket extends DisplayedTime {
  /// Creates a plain displayed bucket.
  const DisplayedBucket(this.bucket);

  /// The bucket.
  final TimeBucket bucket;
}

/// A bucket converted to a range in the display zone.
final class DisplayedBucketRange extends DisplayedTime {
  /// Creates a displayed bucket range.
  const DisplayedBucketRange({required this.start, required this.end});

  /// The first minute of the bucket in the display zone.
  final LocalMoment start;

  /// The last minute of the bucket in the display zone.
  final LocalMoment end;
}

/// A date-only time: never converted (UT-TIME-15).
final class DisplayedDateOnly extends DisplayedTime {
  /// Creates a displayed date-only time.
  const DisplayedDateOnly(this.localDate);

  /// The stored date, `YYYY-MM-DD`.
  final String localDate;
}

/// Converts stored times to the display zone. Display only: stored values
/// never change, so going back to the old zone shows the old times again.
class DisplayConverter {
  /// Creates a converter for the display [zone] (the phone's current zone).
  const DisplayConverter(this.zone);

  /// The display zone.
  final ZoneRef zone;

  /// Converts [time] to the display zone.
  DisplayedTime convert(EventTime time) {
    switch (time.kind) {
      case EventTimeKind.approx || EventTimeKind.live:
        return DisplayedMoment(zone.localAt(time.sortUtcMs!));
      case EventTimeKind.dateOnly:
        return DisplayedDateOnly(time.localDate);
      case EventTimeKind.bucket:
        final bucket = time.bucket!;
        final start = time.sortUtcMs!;
        if (zone.offsetMinutesAt(start) == time.utcOffsetMin) {
          return DisplayedBucket(bucket);
        }
        return DisplayedBucketRange(
          start: zone.localAt(start),
          end: zone.localAt(time.lastInstantUtcMs!),
        );
    }
  }

  /// The instant [utcMs] (for example a creation time) in the display zone.
  LocalMoment convertInstant(int utcMs) => zone.localAt(utcMs);
}
