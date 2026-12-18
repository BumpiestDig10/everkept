import 'zone_ref.dart';

/// The settings key that holds the last known device zone (`05` §2.11).
const String lastDeviceTzKey = 'last_device_tz';

/// The device zone changed from [from] to [to] (IANA ids).
final class ZoneChange {
  /// Creates a change.
  const ZoneChange({required this.from, required this.to});

  /// The zone stored before.
  final String from;

  /// The zone the phone is in now.
  final String to;

  @override
  bool operator ==(Object other) =>
      other is ZoneChange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// Compares the phone's zone with the stored `last_device_tz` (PD-19, F-30).
///
/// The first run writes the zone silently. Later runs and resumes return the
/// change, if there is one, and store the new zone. The caller shows the
/// banner (Phase 3) and reschedules reminders (Phase 9).
class ZoneChangeDetector {
  /// Creates a detector over two functions that read and write the setting.
  const ZoneChangeDetector({required this._readLast, required this._writeLast});

  final Future<String?> Function() _readLast;
  final Future<void> Function(String zoneId) _writeLast;

  /// Checks [current] against the stored zone. Returns the change, or `null`
  /// when this is the first run or the zone is the same.
  Future<ZoneChange?> check(ZoneRef current) async {
    final last = await _readLast();
    if (last == null) {
      await _writeLast(current.id);
      return null;
    }
    if (last == current.id) return null;
    await _writeLast(current.id);
    return ZoneChange(from: last, to: current.id);
  }
}
