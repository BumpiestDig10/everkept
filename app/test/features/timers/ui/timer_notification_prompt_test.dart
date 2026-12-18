import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/db/daos/settings_dao.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/features/timers/ui/timer_notification_prompt.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_notification_gateway.dart';

class _Settings extends Fake implements SettingsDao {
  final Map<String, String> values = {};

  @override
  Future<String?> get(String key) async => values[key];

  @override
  Future<void> set(String key, String value) async => values[key] = value;
}

class _Db extends Fake implements AppDatabase {
  _Db(this.settingsDao);

  @override
  final SettingsDao settingsDao;
}

void main() {
  late _Db db;
  setUp(() => db = _Db(_Settings()));

  Future<void> pump(WidgetTester tester, FakeNotificationGateway gateway) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            notificationGatewayProvider.overrideWithValue(gateway),
          ],
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => askTimerNotificationPermission(context, ref),
                child: const Text('ask'),
              ),
            ),
          ),
        ),
      );

  testWidgets('WT-NOT-01 the first timer explains the permission; [Allow] '
      'asks Android once; it is not asked again', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false);
    await pump(tester, gateway);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(
      find.text('Show running timers in the notification shade?'),
      findsOneWidget,
    );
    expect(gateway.permissionRequests, 0);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(gateway.permissionRequests, 1);

    gateway.allowed = false;
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text('Allow'), findsNothing);
    expect(gateway.permissionRequests, 1);
  });

  testWidgets('WT-NOT-01 [Not now] never opens the Android dialog and is not '
      'repeated; an allowed permission shows nothing', (tester) async {
    final gateway = FakeNotificationGateway(allowed: false);
    await pump(tester, gateway);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(gateway.permissionRequests, 0);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text('Not now'), findsNothing);

    gateway.allowed = true;
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text('Allow'), findsNothing);
  });
}
