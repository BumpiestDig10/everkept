import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_change_detector.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/home/ui/today_tab.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/test_db.dart';
import '../../helpers/onboarding_overrides.dart';

/// A display zone that follows [zones].last when it is refreshed.
class _MovingZone extends DisplayZoneController {
  _MovingZone(this.zones);

  final List<ZoneRef> zones;

  @override
  Future<ZoneRef> build() async => zones.last;

  @override
  Future<void> refresh() async => state = AsyncData(zones.last);
}

void main() {
  group('WT-TIME-08 the banner on Today', () {
    Future<ProviderContainer> pumpToday(
      WidgetTester tester, {
      ZoneChange? change,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            zoneChangeProvider.overrideWith(() => FakeZoneChange(change)),
            clockProvider.overrideWithValue(
              FakeClock(DateTime.utc(2026, 11, 17, 4, 30)),
            ),
          ],
          child: MaterialApp.router(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const Scaffold(body: TodayTab()),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(tester.element(find.byType(TodayTab)));
    }

    testWidgets('shows "Times are now shown in …" and [OK] dismisses it', (
      tester,
    ) async {
      final container = await pumpToday(
        tester,
        change: const ZoneChange(from: 'Asia/Kolkata', to: 'America/New_York'),
      );
      expect(
        find.text('Times are now shown in EST (America/New_York)'),
        findsOneWidget,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Times are now shown in'), findsNothing);
      expect(container.read(zoneChangeProvider), isNull);
    });

    testWidgets('no banner without a change', (tester) async {
      await pumpToday(tester);
      expect(find.textContaining('Times are now shown in'), findsNothing);
      expect(find.text('Quick add'), findsOneWidget);
    });
  });

  group('the zone check', () {
    late TestDb t;
    late ProviderContainer container;
    late List<ZoneRef> zones;

    setUp(() async {
      initTimeZoneDatabase();
      t = await TestDb.create();
      zones = [ZoneRef.iana('Asia/Kolkata')];
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          displayZoneProvider.overrideWith(() => _MovingZone(zones)),
        ],
      );
    });
    tearDown(() async {
      container.dispose();
      await t.dispose();
    });

    Future<void> check() => container.read(zoneChangeProvider.notifier).check();

    test('the first run stores the zone and shows no banner', () async {
      await check();
      expect(container.read(zoneChangeProvider), isNull);
      expect(await t.db.settingsDao.get(lastDeviceTzKey), 'Asia/Kolkata');
    });

    test('the same zone shows no banner', () async {
      await check();
      await check();
      expect(container.read(zoneChangeProvider), isNull);
    });

    test('a new zone shows the banner once and is stored', () async {
      await check();
      zones.add(ZoneRef.iana('America/New_York'));
      await check();
      expect(
        container.read(zoneChangeProvider),
        const ZoneChange(from: 'Asia/Kolkata', to: 'America/New_York'),
      );
      expect(await t.db.settingsDao.get(lastDeviceTzKey), 'America/New_York');
      // The display zone follows the phone.
      expect(
        (await container.read(displayZoneProvider.future)).id,
        'America/New_York',
      );

      // Dismissed: the same zone on the next resume brings nothing back.
      container.read(zoneChangeProvider.notifier).dismiss();
      await check();
      expect(container.read(zoneChangeProvider), isNull);

      // Back home is a new change.
      zones.add(ZoneRef.iana('Asia/Kolkata'));
      await check();
      expect(
        container.read(zoneChangeProvider),
        const ZoneChange(from: 'America/New_York', to: 'Asia/Kolkata'),
      );
    });

    test(
      'while the journal is locked nothing happens and nothing throws',
      () async {
        final locked = ProviderContainer(
          overrides: [
            displayZoneProvider.overrideWith(() => _MovingZone(zones)),
          ],
        );
        addTearDown(locked.dispose);
        await locked.read(zoneChangeProvider.notifier).check();
        expect(locked.read(zoneChangeProvider), isNull);
      },
    );
  });
}
