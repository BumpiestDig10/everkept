import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';

late ZoneRef kolkata;
late ZoneRef newYork;

int utc(int y, int m, int d, [int h = 0, int min = 0]) =>
    DateTime.utc(y, m, d, h, min).millisecondsSinceEpoch;

EventTime clock(String date, int minute, [ZoneRef? zone]) =>
    EventTime.approx(localDate: date, minute: minute, zone: zone ?? kolkata);

EventTime bucket(String date, TimeBucket b, [ZoneRef? zone]) =>
    EventTime.bucket(localDate: date, bucket: b, zone: zone ?? kolkata);

EventTime dateOnly(String date) =>
    EventTime.dateOnly(localDate: date, zone: kolkata);

void main() {
  setUpAll(() {
    initTimeZoneDatabase();
    kolkata = ZoneRef.iana('Asia/Kolkata');
    newYork = ZoneRef.iana('America/New_York');
  });

  group('UT-TIME-02 approx accepts any minute', () {
    test('UT-TIME-02 any minute 0..1439 is accepted, nothing is rounded', () {
      final time = clock('2026-11-15', 493);
      expect(time.kind, EventTimeKind.approx);
      expect(time.minute, 493);
      expect(time.localDate, '2026-11-15');
      expect(clock('2026-11-15', 0).minute, 0);
      expect(clock('2026-11-15', 1439).minute, 1439);
      for (var minute = 0; minute < 1440; minute++) {
        expect(clock('2026-11-15', minute).minute, minute);
      }
    });

    test('UT-TIME-02 rejects -1 and 1440', () {
      expect(() => clock('2026-11-15', -1), throwsArgumentError);
      expect(() => clock('2026-11-15', 1440), throwsArgumentError);
    });

    test('an invalid date is rejected', () {
      expect(() => clock('2026-02-30', 10), throwsArgumentError);
      expect(() => clock('15-11-2026', 10), throwsArgumentError);
      expect(
        () => EventTime.dateOnly(localDate: '2026-13-01', zone: kolkata),
        throwsArgumentError,
      );
    });

    test('EC-TIME-08 23:58 stays on the same date', () {
      final time = clock('2026-11-15', 23 * 60 + 58);
      expect(time.localDate, '2026-11-15');
      expect(time.minute, 1438);
    });
  });

  test('UT-TIME-03 bucket sort key is the bucket start in the given zone', () {
    final morning = bucket('2026-11-15', TimeBucket.morning);
    // 08:00 IST = 02:30 UTC.
    expect(morning.sortUtcMs, utc(2026, 11, 15, 2, 30));
    expect(morning.minute, isNull);
    expect(morning.bucket, TimeBucket.morning);
    final lateNight = bucket('2026-11-15', TimeBucket.lateNight, newYork);
    // 00:00 EST = 05:00 UTC.
    expect(lateNight.sortUtcMs, utc(2026, 11, 15, 5));
    expect(lateNight.utcOffsetMin, -300);
  });

  test('UT-TIME-04 Asia/Kolkata offset is 330 on any date', () {
    for (final date in [
      '2020-01-01',
      '2026-03-08',
      '2026-07-01',
      '2026-11-15',
    ]) {
      expect(clock(date, 600).utcOffsetMin, 330, reason: date);
      expect(dateOnly(date).utcOffsetMin, 330, reason: date);
    }
  });

  test('UT-TIME-05 New York offset is -300 in January and -240 in July', () {
    expect(clock('2026-01-15', 600, newYork).utcOffsetMin, -300);
    expect(clock('2026-07-15', 600, newYork).utcOffsetMin, -240);
    expect(clock('2026-07-15', 600, newYork).tzId, 'America/New_York');
  });

  test('UT-TIME-06 DST gap: New York 2026-03-08 02:30 is saved as 03:00', () {
    final time = clock('2026-03-08', 2 * 60 + 30, newYork);
    expect(time.minute, 3 * 60);
    expect(time.localDate, '2026-03-08');
    expect(time.utcOffsetMin, -240);
    expect(time.sortUtcMs, utc(2026, 3, 8, 7));
  });

  test('UT-TIME-07 DST overlap: New York 2026-11-01 01:30 uses -240', () {
    final time = clock('2026-11-01', 90, newYork);
    expect(time.minute, 90);
    expect(time.utcOffsetMin, -240);
    // The earlier 01:30 is 05:30 UTC (EDT), not 06:30 UTC (EST).
    expect(time.sortUtcMs, utc(2026, 11, 1, 5, 30));
    // 02:30 is only EST: unambiguous.
    expect(clock('2026-11-01', 150, newYork).utcOffsetMin, -300);
  });

  group('UT-TIME-11 start and end comparison', () {
    test('UT-TIME-11 clock end equal to start is invalid, one minute later is valid', () {
      final start = clock('2026-11-15', 600);
      expect(EventTime.isValidRange(start, clock('2026-11-15', 600)), isFalse);
      expect(EventTime.isValidRange(start, clock('2026-11-15', 601)), isTrue);
      expect(EventTime.isValidRange(start, clock('2026-11-15', 599)), isFalse);
      expect(EventTime.isValidRange(start, clock('2026-11-16', 0)), isTrue);
    });

    test('UT-TIME-11 morning to morning on the same date is valid', () {
      final morning = bucket('2026-11-15', TimeBucket.morning);
      expect(EventTime.isValidRange(morning, morning), isTrue);
    });

    test(
      'UT-TIME-11 afternoon start with morning end on the same day is invalid',
      () {
        final afternoon = bucket('2026-11-15', TimeBucket.afternoon);
        final morning = bucket('2026-11-15', TimeBucket.morning);
        expect(EventTime.isValidRange(afternoon, morning), isFalse);
        expect(EventTime.isValidRange(morning, afternoon), isTrue);
      },
    );

    test('UT-TIME-11 date-only end on the same date as the start is valid', () {
      final start = clock('2026-11-15', 600);
      expect(EventTime.isValidRange(start, dateOnly('2026-11-15')), isTrue);
      expect(EventTime.isValidRange(start, dateOnly('2026-11-16')), isTrue);
      expect(EventTime.isValidRange(start, dateOnly('2026-11-14')), isFalse);
      expect(
        EventTime.isValidRange(dateOnly('2026-11-15'), clock('2026-11-15', 5)),
        isTrue,
      );
    });

    test('UT-TIME-11 start only, end only or neither need no check', () {
      expect(EventTime.isValidRange(clock('2026-11-15', 600), null), isTrue);
      expect(EventTime.isValidRange(null, clock('2026-11-15', 600)), isTrue);
      expect(EventTime.isValidRange(null, null), isTrue);
    });

    test('EC-TIME-06 clock start with a later bucket end is valid', () {
      final start = clock('2026-11-15', 10 * 60 + 15);
      final end = bucket('2026-11-15', TimeBucket.afternoon);
      expect(EventTime.isValidRange(start, end), isTrue);
    });
  });

  test('UT-TIME-12 a live time across midnight ends on the next date', () {
    // New York: 23:50 EST on 15 Nov = 04:50 UTC on 16 Nov.
    final start = EventTime.liveAt(
      utcMs: utc(2026, 11, 16, 4, 50),
      zone: newYork,
    );
    final end = EventTime.liveAt(
      utcMs: utc(2026, 11, 16, 5, 20),
      zone: newYork,
    );
    expect(start.kind, EventTimeKind.live);
    expect(start.localDate, '2026-11-15');
    expect(start.minute, 23 * 60 + 50);
    expect(end.localDate, '2026-11-16');
    expect(end.minute, 20);
    expect(EventTime.isValidRange(start, end), isTrue);
    expect(EventTime.isValidRange(end, start), isFalse);
  });

  test('liveAt drops seconds and keeps the real offset in a DST overlap', () {
    // 06:10:45 UTC on 2026-11-01 is 01:10 EST (second occurrence of 01:10).
    final time = EventTime.liveAt(
      utcMs: utc(2026, 11, 1, 6, 10) + 45000,
      zone: newYork,
    );
    expect(time.minute, 70);
    expect(time.utcOffsetMin, -300);
    expect(time.sortUtcMs, utc(2026, 11, 1, 6, 10));
  });

  test('live(date, minute) is shown like approx and asApprox changes only the kind', () {
    final live = EventTime.live(
      localDate: '2026-11-15',
      minute: 480,
      zone: kolkata,
    );
    expect(live.kind, EventTimeKind.live);
    final approx = live.asApprox();
    expect(approx.kind, EventTimeKind.approx);
    expect(approx.minute, 480);
    expect(approx.sortUtcMs, live.sortUtcMs);
    expect(approx.asApprox(), same(approx));
    expect(approx, clock('2026-11-15', 480));
    expect(approx.hashCode, clock('2026-11-15', 480).hashCode);
  });

  test('a date-only time keeps the date and has no sort key', () {
    final time = dateOnly('2026-11-15');
    expect(time.kind, EventTimeKind.dateOnly);
    expect(time.sortUtcMs, isNull);
    expect(time.lastInstantUtcMs, isNull);
    expect(time.minute, isNull);
    expect(time.utcOffsetMin, 330);
  });

  test(
    'a bucket covers 4 hours: the last instant is 239 minutes after the start',
    () {
      final time = bucket('2026-11-15', TimeBucket.morning);
      expect(time.lastInstantUtcMs, time.sortUtcMs! + 239 * 60000);
    },
  );

  group('UT-TIME-17 EventTime column group', () {
    EventTime? build({
      String? kind,
      String? localDate,
      int? minute,
      String? bucket,
      String? tzId,
      int? offset,
      int? sort,
    }) => EventTime.fromColumns(
      kind: kind,
      localDate: localDate,
      minute: minute,
      bucket: bucket,
      tzId: tzId,
      utcOffsetMin: offset,
      sortUtcMs: sort,
    );

    test('UT-TIME-17 a group that is all NULL is valid and means not set', () {
      expect(build(), isNull);
    });

    test('UT-TIME-17 a partly filled group is rejected', () {
      expect(() => build(kind: 'approx'), throwsArgumentError);
      expect(
        () => build(
          kind: 'approx',
          minute: 480,
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: utc(2026, 11, 15, 2, 30),
        ),
        throwsArgumentError,
        reason: 'local date missing',
      );
      expect(
        () => build(localDate: '2026-11-15'),
        throwsArgumentError,
        reason: 'kind missing',
      );
    });

    test('UT-TIME-17 a full valid group of every kind is read back', () {
      for (final original in [
        clock('2026-11-15', 493),
        EventTime.live(localDate: '2026-11-15', minute: 5, zone: newYork),
        bucket('2026-11-15', TimeBucket.night),
        dateOnly('2026-11-15'),
      ]) {
        final copy = build(
          kind: original.kind.key,
          localDate: original.localDate,
          minute: original.minute,
          bucket: original.bucket?.key,
          tzId: original.tzId,
          offset: original.utcOffsetMin,
          sort: original.sortUtcMs,
        );
        expect(copy, original);
      }
    });

    test('UT-TIME-17 rule breaks are rejected', () {
      final sort = utc(2026, 11, 15, 2, 30);
      // A bucket with a minute.
      expect(
        () => build(
          kind: 'bucket',
          localDate: '2026-11-15',
          minute: 480,
          bucket: 'morning',
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: sort,
        ),
        throwsArgumentError,
      );
      // A clock time with a bucket.
      expect(
        () => build(
          kind: 'approx',
          localDate: '2026-11-15',
          minute: 480,
          bucket: 'morning',
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: sort,
        ),
        throwsArgumentError,
      );
      // A clock time without a minute.
      expect(
        () => build(
          kind: 'live',
          localDate: '2026-11-15',
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: sort,
        ),
        throwsArgumentError,
      );
      // Date-only with a sort key.
      expect(
        () => build(
          kind: 'date_only',
          localDate: '2026-11-15',
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: sort,
        ),
        throwsArgumentError,
      );
      // A wrong sort key, an unknown kind, an unknown bucket, a bad date.
      expect(
        () => build(
          kind: 'approx',
          localDate: '2026-11-15',
          minute: 480,
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: sort + 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => build(
          kind: 'sometime',
          localDate: '2026-11-15',
          tzId: 'Asia/Kolkata',
          offset: 330,
        ),
        throwsArgumentError,
      );
      expect(
        () => build(
          kind: 'bucket',
          localDate: '2026-11-15',
          bucket: 'noon',
          tzId: 'Asia/Kolkata',
          offset: 330,
          sort: sort,
        ),
        throwsArgumentError,
      );
      expect(
        () => build(
          kind: 'date_only',
          localDate: '2026-02-30',
          tzId: 'Asia/Kolkata',
          offset: 330,
        ),
        throwsArgumentError,
      );
    });
  });

  test('EventTimeKind.fromKey maps the stored keys', () {
    expect(EventTimeKind.fromKey('date_only'), EventTimeKind.dateOnly);
    expect(EventTimeKind.fromKey('live'), EventTimeKind.live);
    expect(EventTimeKind.fromKey('nope'), isNull);
    expect(clock('2026-11-15', 480).toString(), contains('Asia/Kolkata'));
  });

  test('the UTC fallback zone stores the device offset (EC-TIME-09)', () {
    final zone = ZoneRef.utcFallback(345);
    final time = EventTime.approx(
      localDate: '2026-11-15',
      minute: 480,
      zone: zone,
    );
    expect(time.tzId, 'UTC');
    expect(time.utcOffsetMin, 345);
    expect(time.sortUtcMs, utc(2026, 11, 15, 2, 15));
  });
}
