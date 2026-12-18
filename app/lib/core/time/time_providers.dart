import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/log.dart';
import '../security/app_lock_controller.dart';
import '../security/security_providers.dart';
import 'tz_service.dart';
import 'zone_change_detector.dart';
import 'zone_ref.dart';

/// The phone's current time zone: the display zone of every time (PD-19).
///
/// The app start and every resume refresh it (P3-T10 calls [refresh]); until
/// then the zone read at start is used. Tests override this provider with a
/// fixed zone.
class DisplayZoneController extends AsyncNotifier<ZoneRef> {
  TzService? _service;

  @override
  Future<ZoneRef> build() async {
    final service = await TzService.create(clock: ref.read(clockProvider));
    _service = service;
    return service.current;
  }

  /// Reads the device zone again and publishes it.
  Future<void> refresh() async {
    final service = _service;
    if (service == null) return;
    state = AsyncData(await service.refresh());
  }
}

/// The display zone, see [DisplayZoneController].
final displayZoneProvider =
    AsyncNotifierProvider<DisplayZoneController, ZoneRef>(
      DisplayZoneController.new,
    );

/// True when times are shown as 24-hour clock text (setting `time_format` =
/// `24h`, D-21); false (12-hour) is the default. Settings (P3-T5) writes it.
final use24HourProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .settingsDao
      .watch('time_format')
      .map((value) => value == '24h'),
);

/// Tells when the phone's time zone changed (F-30, PD-19). [check] runs at
/// app start, after every unlock and on every resume (`lifecycle.dart`): it
/// reads the device zone again, compares it with the stored `last_device_tz`
/// and, on a change, holds it as the state until the user dismisses the
/// banner on Today. The first run only stores the zone.
class ZoneChangeController extends Notifier<ZoneChange?> {
  @override
  ZoneChange? build() => null;

  /// Reads the device zone, publishes it as the display zone and compares it
  /// with the stored one. Does nothing while the journal is locked.
  Future<void> check() async {
    try {
      await ref.read(displayZoneProvider.future);
      await ref.read(displayZoneProvider.notifier).refresh();
      final zone = await ref.read(displayZoneProvider.future);
      final settings = ref.read(databaseProvider).settingsDao;
      final detector = ZoneChangeDetector(
        readLast: () => settings.get(lastDeviceTzKey),
        writeLast: (id) => settings.set(lastDeviceTzKey, id),
      );
      final change = await detector.check(zone);
      if (change != null) state = change;
    } on Object catch (error) {
      Log.e('time', 'E-GEN-901', error);
    }
  }

  /// The user pressed [OK] on the banner.
  void dismiss() => state = null;
}

/// The pending time-zone change, or `null`; see [ZoneChangeController].
final zoneChangeProvider = NotifierProvider<ZoneChangeController, ZoneChange?>(
  ZoneChangeController.new,
);
