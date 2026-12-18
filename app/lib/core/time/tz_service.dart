import 'package:flutter_timezone/flutter_timezone.dart';

import '../logging/log.dart';
import 'clock.dart';
import 'zone_ref.dart';

/// Reads the device's IANA zone identifier.
typedef DeviceZoneReader = Future<String> Function();

Future<String> _readFromPlatform() async =>
    (await FlutterTimezone.getLocalTimezone()).identifier;

/// Knows the phone's current time zone, which is the display zone (PD-19).
///
/// Call [refresh] at app start and on every resume. A zone the bundled
/// database does not know becomes `UTC` with the device's current offset
/// (EC-TIME-09).
class TzService {
  /// Creates the service. [readDeviceZone] can be replaced in tests.
  TzService({required this._clock, DeviceZoneReader? readDeviceZone})
    : _readDeviceZone = readDeviceZone ?? _readFromPlatform;

  final Clock _clock;
  final DeviceZoneReader _readDeviceZone;
  ZoneRef? _current;

  /// Loads the time-zone database and reads the device zone.
  static Future<TzService> create({
    required Clock clock,
    DeviceZoneReader? readDeviceZone,
  }) async {
    initTimeZoneDatabase();
    final service = TzService(clock: clock, readDeviceZone: readDeviceZone);
    await service.refresh();
    return service;
  }

  /// The phone's current zone as of the last [refresh].
  ///
  /// Throws [StateError] before the first [refresh].
  ZoneRef get current {
    final zone = _current;
    if (zone == null) {
      throw StateError('TzService.refresh() has not completed yet');
    }
    return zone;
  }

  /// Reads the device zone again and returns it.
  Future<ZoneRef> refresh() async {
    initTimeZoneDatabase();
    ZoneRef? zone;
    try {
      zone = ZoneRef.tryIana(await _readDeviceZone());
    } on Exception {
      zone = null;
    }
    if (zone == null) {
      Log.d('time', 'device zone unknown, using the UTC fallback');
    }
    final resolved =
        zone ?? ZoneRef.utcFallback(_clock.now().timeZoneOffset.inMinutes);
    _current = resolved;
    return resolved;
  }
}
