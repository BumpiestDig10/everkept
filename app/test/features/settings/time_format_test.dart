import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/biometric_support.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/core/ui/event_time_label.dart';
import 'package:health_journal/features/settings/providers.dart';
import 'package:health_journal/features/settings/ui/settings_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/test_db.dart';
import '../../helpers/fake_platform.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _NoBiometrics implements BiometricSupport {
  @override
  Future<FingerprintAvailability> availability() async =>
      FingerprintAvailability.none;
}

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

void main() {
  testWidgets('WT-SET-02 the 12/24 h toggle changes the labels everywhere', (
    tester,
  ) async {
    // The setting lives in the (encrypted) settings table; here a stream and
    // a setter stand in for it, as the real database is tested below.
    final changes = StreamController<bool>.broadcast(sync: true);
    final saved = <bool>[];
    var use24 = false;
    final sample = EventTime.approx(
      localDate: '2026-11-15',
      minute: 493,
      zone: ZoneRef.iana('Asia/Kolkata'),
    );
    final dir = Directory.systemTemp.createTempSync('hj_timefmt_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final overrides = <Override>[
      bootResultProvider.overrideWithValue(BootReady(_FakeDb())),
      smallPrefsProvider.overrideWithValue(FakePrefs()),
      secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
      biometricSupportProvider.overrideWithValue(_NoBiometrics()),
      displayZoneProvider.overrideWith(_FixedZone.new),
      use24HourProvider.overrideWith((ref) async* {
        yield use24;
        yield* changes.stream;
      }),
      setUse24HourProvider.overrideWithValue((value) async {
        saved.add(value);
        use24 = value;
        changes.add(value);
      }),
      clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 11, 17))),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                EventTimeLabel(sample),
                const Expanded(child: SettingsScreen()),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 12-hour is the default.
    expect(find.text('~8:13 AM IST'), findsOneWidget);
    SegmentedButton<bool> segments() => tester.widget<SegmentedButton<bool>>(
      find.byType(SegmentedButton<bool>),
    );
    expect(segments().selected, {false});

    await tester.scrollUntilVisible(find.text('24-hour'), 200);
    await tester.tap(find.text('24-hour'));
    await tester.pumpAndSettle();
    expect(saved, [true]);
    expect(find.text('~08:13 IST'), findsOneWidget);
    expect(segments().selected, {true});

    await tester.tap(find.text('12-hour'));
    await tester.pumpAndSettle();
    expect(saved, [true, false]);
    expect(find.text('~8:13 AM IST'), findsOneWidget);
    await changes.close();
  });

  test(
    'the setting is stored encrypted as time_format and read back',
    () async {
      final testDb = await TestDb.create();
      addTearDown(testDb.dispose);
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(testDb.db)],
      );
      addTearDown(container.dispose);
      final seen = <bool>[];
      container.listen(use24HourProvider, (previous, next) {
        final value = next.value;
        if (value != null) seen.add(value);
      }, fireImmediately: true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await container.read(setUse24HourProvider)(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await testDb.db.settingsDao.get('time_format'), '24h');

      await container.read(setUse24HourProvider)(false);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await testDb.db.settingsDao.get('time_format'), '12h');
      expect(seen, [false, true, false]);
    },
  );
}
