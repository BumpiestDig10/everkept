import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/time_bucket.dart';

void main() {
  test('UT-TIME-01 bucket start and end minutes match 05 section 3.1', () {
    final expected = {
      TimeBucket.lateNight: (0, 239),
      TimeBucket.earlyMorning: (240, 479),
      TimeBucket.morning: (480, 719),
      TimeBucket.afternoon: (720, 959),
      TimeBucket.evening: (960, 1199),
      TimeBucket.night: (1200, 1439),
    };
    expect(TimeBucket.values.length, 6);
    for (final entry in expected.entries) {
      expect(entry.key.startMinute, entry.value.$1, reason: entry.key.key);
      expect(entry.key.endMinute, entry.value.$2, reason: entry.key.key);
    }
    expect(TimeBucket.values.map((b) => b.key), [
      'late_night',
      'early_morning',
      'morning',
      'afternoon',
      'evening',
      'night',
    ]);
  });

  test('buckets cover every minute of the day exactly once', () {
    for (var minute = 0; minute < 1440; minute++) {
      final matches = TimeBucket.values.where(
        (b) => minute >= b.startMinute && minute <= b.endMinute,
      );
      expect(matches.length, 1, reason: 'minute $minute');
      expect(TimeBucket.forMinute(minute), matches.single);
    }
  });

  test('fromKey and forMinute reject unknown input', () {
    expect(TimeBucket.fromKey('morning'), TimeBucket.morning);
    expect(TimeBucket.fromKey('noon'), isNull);
    expect(() => TimeBucket.forMinute(-1), throwsArgumentError);
    expect(() => TimeBucket.forMinute(1440), throwsArgumentError);
  });
}
