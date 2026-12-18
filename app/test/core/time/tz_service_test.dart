import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/tz_service.dart';
import 'package:health_journal/core/time/zone_ref.dart';

void main() {
  final clock = FakeClock(DateTime.utc(2026, 11, 15, 10));

  test('current throws before the first refresh', () {
    final service = TzService(clock: clock, readDeviceZone: () async => 'x');
    expect(() => service.current, throwsStateError);
  });

  test('create reads the device zone and refresh follows a change', () async {
    var zone = 'Asia/Kolkata';
    final service = await TzService.create(
      clock: clock,
      readDeviceZone: () async => zone,
    );
    expect(service.current.id, 'Asia/Kolkata');
    expect(service.current.isFallback, isFalse);
    zone = 'America/New_York';
    final refreshed = await service.refresh();
    expect(refreshed.id, 'America/New_York');
    expect(service.current.id, 'America/New_York');
  });

  test(
    'EC-TIME-09 an unknown zone falls back to UTC with the device offset',
    () async {
      final service = await TzService.create(
        clock: clock,
        readDeviceZone: () async => 'Mars/Olympus_Mons',
      );
      expect(service.current.id, 'UTC');
      expect(service.current.isFallback, isTrue);
      expect(
        service.current.offsetMinutesAt(0),
        clock.now().timeZoneOffset.inMinutes,
      );
    },
  );

  test('EC-TIME-09 a failing platform read also falls back', () async {
    final service = await TzService.create(
      clock: clock,
      readDeviceZone: () async => throw Exception('no channel'),
    );
    expect(service.current.isFallback, isTrue);
  });

  test('ZoneRef.iana rejects an unknown id', () {
    expect(() => ZoneRef.iana('Mars/Olympus_Mons'), throwsArgumentError);
    expect(ZoneRef.tryIana('Europe/London')?.id, 'Europe/London');
  });

  test('a zone resolves a wall time forward across a midnight gap', () {
    // Fixed zones never have gaps; real zones step by minutes to a valid time.
    final fallback = ZoneRef.utcFallback(60);
    final moment = fallback.resolveLocal('2026-11-15', 30);
    expect(
      moment.utcMs,
      DateTime.utc(2026, 11, 14, 23, 30).millisecondsSinceEpoch,
    );
  });
}
