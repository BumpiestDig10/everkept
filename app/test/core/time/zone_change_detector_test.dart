import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/zone_change_detector.dart';
import 'package:health_journal/core/time/zone_ref.dart';

void main() {
  late Map<String, String> settings;
  late ZoneChangeDetector detector;
  late ZoneRef kolkata;
  late ZoneRef newYork;

  setUp(() {
    initTimeZoneDatabase();
    kolkata = ZoneRef.iana('Asia/Kolkata');
    newYork = ZoneRef.iana('America/New_York');
    settings = {};
    detector = ZoneChangeDetector(
      readLast: () async => settings[lastDeviceTzKey],
      writeLast: (id) async => settings[lastDeviceTzKey] = id,
    );
  });

  test(
    'UT-TIME-16 first run writes last_device_tz and reports no change',
    () async {
      expect(await detector.check(kolkata), isNull);
      expect(settings[lastDeviceTzKey], 'Asia/Kolkata');
    },
  );

  test('UT-TIME-16 the same zone reports no change', () async {
    await detector.check(kolkata);
    expect(await detector.check(kolkata), isNull);
    expect(settings[lastDeviceTzKey], 'Asia/Kolkata');
  });

  test(
    'UT-TIME-16 a new zone reports changed(from, to) and updates the setting',
    () async {
      await detector.check(kolkata);
      final change = await detector.check(newYork);
      expect(
        change,
        const ZoneChange(from: 'Asia/Kolkata', to: 'America/New_York'),
      );
      expect(settings[lastDeviceTzKey], 'America/New_York');
      // Going back is a change again; staying is not.
      expect(await detector.check(newYork), isNull);
      expect(
        (await detector.check(kolkata))!.hashCode,
        const ZoneChange(from: 'America/New_York', to: 'Asia/Kolkata').hashCode,
      );
    },
  );
}
