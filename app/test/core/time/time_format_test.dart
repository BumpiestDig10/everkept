import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/display_converter.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/time_format.dart';
import 'package:health_journal/core/time/zone_ref.dart';

import 'fake_time_texts.dart';

late ZoneRef kolkata;
late ZoneRef newYork;
late ZoneRef kathmandu;

const hour12 = TimeFormat(texts: FakeTimeTexts());
const hour24 = TimeFormat(texts: FakeTimeTexts(), use24Hour: true);

int utc(int y, int m, int d, [int h = 0, int min = 0]) =>
    DateTime.utc(y, m, d, h, min).millisecondsSinceEpoch;

EventTime approx(int minute, {String date = '2026-11-15', ZoneRef? zone}) =>
    EventTime.approx(localDate: date, minute: minute, zone: zone ?? kolkata);

void main() {
  setUpAll(() {
    initTimeZoneDatabase();
    kolkata = ZoneRef.iana('Asia/Kolkata');
    newYork = ZoneRef.iana('America/New_York');
    kathmandu = ZoneRef.iana('Asia/Kathmandu');
  });

  test('UT-TIME-08 12 h label is ~8:10 AM IST, 24 h label is ~08:10 IST', () {
    final time = approx(8 * 60 + 10);
    final converter = DisplayConverter(kolkata);
    expect(hour12.eventTime(time, converter), '~8:10 AM IST');
    expect(hour24.eventTime(time, converter), '~08:10 IST');
    expect(hour12.eventTime(approx(0), converter), '~12:00 AM IST');
    expect(hour12.eventTime(approx(12 * 60), converter), '~12:00 PM IST');
    expect(hour12.eventTime(approx(23 * 60 + 58), converter), '~11:58 PM IST');
  });

  test(
    'UT-TIME-09 live also has ~, bucket, date only and Recorded at labels',
    () {
      final converter = DisplayConverter(kolkata);
      final live = EventTime.live(
        localDate: '2026-11-15',
        minute: 8 * 60 + 10,
        zone: kolkata,
      );
      expect(hour12.eventTime(live, converter), '~8:10 AM IST');
      final bucket = EventTime.bucket(
        localDate: '2026-11-15',
        bucket: TimeBucket.morning,
        zone: kolkata,
      );
      expect(hour12.eventTime(bucket, converter), 'sometime in the morning');
      final dateOnly = EventTime.dateOnly(
        localDate: '2026-11-15',
        zone: kolkata,
      );
      expect(hour12.eventTime(dateOnly, converter), 'time not known');
      // 15:42 IST = 10:12 UTC.
      final created = utc(2026, 11, 15, 10, 12);
      expect(hour12.entered(created, converter), 'Recorded at 3:42 PM IST');
      expect(hour24.entered(created, converter), 'Recorded at 15:42 IST');
    },
  );

  test(
    'UT-TIME-10 a zone without a letter abbreviation renders as UTC+05:45',
    () {
      final converter = DisplayConverter(kathmandu);
      final time = approx(8 * 60, zone: kathmandu);
      expect(hour12.zoneLabel(kathmandu, time.sortUtcMs!), 'UTC+05:45');
      expect(hour12.eventTime(time, converter), '~8:00 AM UTC+05:45');
      expect(
        hour12.zoneLabel(ZoneRef.utcFallback(-210), 0),
        'UTC-03:30',
        reason: 'the EC-TIME-09 fallback is labelled with its offset',
      );
      expect(hour12.zoneLabel(ZoneRef.utcFallback(0), 0), 'UTC');
    },
  );

  test('UT-TIME-13 8:00 AM IST shows as ~9:30 PM EST on the previous date', () {
    final time = approx(8 * 60);
    final before = time;
    final inNewYork = DisplayConverter(newYork);
    expect(hour12.eventTime(time, inNewYork), '~9:30 PM EST');
    final displayed = inNewYork.convert(time) as DisplayedMoment;
    expect(displayed.moment.localDate, '2026-11-14');
    expect(displayed.moment.minute, 21 * 60 + 30);
    // The stored time is unchanged, and back in India it reads 8:00 AM IST.
    expect(time, before);
    expect(time.localDate, '2026-11-15');
    expect(time.minute, 480);
    expect(hour12.eventTime(time, DisplayConverter(kolkata)), '~8:00 AM IST');
  });

  test('UT-TIME-14 a bucket converts to a range or stays plain', () {
    final morning = EventTime.bucket(
      localDate: '2026-11-15',
      bucket: TimeBucket.morning,
      zone: kolkata,
    );
    expect(
      hour12.eventTime(morning, DisplayConverter(newYork)),
      'sometime between ~9:30 PM and ~1:29 AM EST',
    );
    expect(
      hour12.eventTime(morning, DisplayConverter(kolkata)),
      'sometime in the morning',
    );
    expect(
      hour24.eventTime(morning, DisplayConverter(newYork)),
      'sometime between ~21:30 and ~01:29 EST',
    );
  });

  test('UT-TIME-15 date-only is never converted', () {
    final dateOnly = EventTime.dateOnly(localDate: '2026-11-15', zone: kolkata);
    for (final zone in [
      kolkata,
      newYork,
      kathmandu,
      ZoneRef.iana('Pacific/Kiritimati'),
    ]) {
      final displayed = DisplayConverter(zone).convert(dateOnly);
      expect(displayed, isA<DisplayedDateOnly>());
      expect((displayed as DisplayedDateOnly).localDate, '2026-11-15');
    }
  });

  test('a time on another date than the context date gets the short date', () {
    final time = approx(8 * 60);
    final converter = DisplayConverter(newYork);
    expect(
      hour12.eventTime(time, converter, contextDate: '2026-11-14'),
      '~9:30 PM EST',
    );
    expect(
      hour12.eventTime(time, converter, contextDate: '2026-11-15'),
      '~9:30 PM EST (14 Nov)',
    );
    final morning = EventTime.bucket(
      localDate: '2026-11-15',
      bucket: TimeBucket.morning,
      zone: kolkata,
    );
    expect(
      hour12.eventTime(morning, converter, contextDate: '2026-11-15'),
      'sometime between ~9:30 PM (14 Nov) and ~1:29 AM EST',
    );
  });

  test('a DST change keeps record and display consistent in New York', () {
    final summer = approx(9 * 60, date: '2026-07-15', zone: newYork);
    final inIndia = DisplayConverter(kolkata);
    // 09:00 EDT = 13:00 UTC = 18:30 IST.
    expect(hour12.eventTime(summer, inIndia), '~6:30 PM IST');
    expect(hour12.eventTime(summer, DisplayConverter(newYork)), '~9:00 AM EDT');
  });
}
