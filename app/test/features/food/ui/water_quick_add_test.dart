import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/providers.dart';
import 'package:health_journal/features/home/ui/today_tab.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_food_repository.dart';
import '../../../helpers/fake_labels_repository.dart';
import '../../../helpers/fake_profiles_repository.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);

void main() {
  Future<FakeFoodRepository> pump(
    WidgetTester tester, {
    List<Profile> profiles = const [Profile(id: 'p1', name: 'Test Person')],
  }) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeFoodRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodRepositoryProvider.overrideWithValue(repo),
          profilesRepositoryProvider.overrideWithValue(
            FakeProfilesRepository(profiles),
          ),
          labelsRepositoryProvider.overrideWithValue(FakeLabelsRepository()),
          clockProvider.overrideWithValue(FakeClock(_now)),
          displayZoneProvider.overrideWith(_FixedZone.new),
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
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
                builder: (c, s) => const Scaffold(body: TodayTab()),
              ),
              GoRoute(
                path: '/records/food/:id/edit',
                builder: (c, s) =>
                    Scaffold(body: Text('edit ${s.pathParameters['id']}')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('WT-FOOD-03 "+ Water" logs Water at the current minute with no '
      'quantity and shows "Water logged" with Edit', (tester) async {
    final repo = await pump(tester);
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();

    expect(repo.entries, hasLength(1));
    final c = repo.entries.single.content;
    expect(repo.entries.single.profileId, 'p1');
    expect(c.category, FoodCategory.water);
    expect(c.quantity, isNull);
    expect(c.description, isNull);
    expect(c.start!.kind, EventTimeKind.approx);
    expect(c.start!.localDate, '2026-11-17');
    expect(c.start!.minute, 600);
    expect(c.end, isNull);
    expect(find.text('Water logged'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('WT-FOOD-03 Edit in the snackbar opens that entry for editing', (
    tester,
  ) async {
    final repo = await pump(tester);
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('edit ${repo.entries.single.id}'), findsOneWidget);
  });

  testWidgets('WT-FOOD-03 a failing save shows the generic error and no '
      'entry', (tester) async {
    final repo = await pump(tester);
    repo.failWith = StateError('disk full');
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    expect(repo.entries, isEmpty);
    expect(find.text('Water logged'), findsNothing);
    expect(
      find.text('Something went wrong. Your data was not changed.'),
      findsOneWidget,
    );
  });
}
