import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/notifications/pending_timer_stops.dart';
import 'package:health_journal/core/notifications/plugin_notification_gateway.dart';
import 'package:health_journal/core/notifications/timer_stop_recorder.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/data/timer_notification_sync.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/notification_providers.dart';
import 'package:health_journal/features/timers/providers.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:integration_test/integration_test.dart';

import '../test/core/db/seed.dart';

/// IT-08 (`10_TEST_PLAN.md`): on the device, a timer is started and its
/// notification is posted; the Stop button's handler records the stop (the
/// real button press is MT-NOT-03); the stop is applied on the next open and
/// the notification is gone. Needs the notification permission to be granted
/// on the phone before the run.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-08 timer start, notification, Stop recorded, applied on the '
      'next open', (tester) async {
    final vaultStore = PluginKeyValueStore.vault();
    final vault = MasterKeyVault(
      vault: vaultStore,
      bio: PluginKeyValueStore.bio(promptTitle: 'T', promptCancel: 'C'),
    );
    await vault.wipe();
    final temp = await TempFiles.create();
    final boot = await bootApp(
      vault: vault,
      temp: temp,
      databaseFile: defaultDatabaseFile,
    );
    final db = (boot as BootReady).database;
    await addProfile(db, 'it08');

    final texts = lookupAppLocalizations(const Locale('en'));
    final gateway = PluginNotificationGateway(
      texts: NotificationTexts.from(texts),
    );
    await gateway.initialize(onTap: (_) {});
    expect(
      await gateway.areNotificationsAllowed(),
      isTrue,
      reason: 'allow notifications for the app on the phone first',
    );

    ProviderContainer open() => ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationGatewayProvider.overrideWithValue(gateway),
      ],
    );

    var container = open();
    final id = await container
        .read(timerServiceProvider)
        .start(
          TimerRecordType.activity,
          const TimerInput(profileId: 'it08', activityType: ActivityType.walk),
        );
    container.read(pendingStopApplierProvider);
    final nid = timerNotificationId(id);
    await _until(() async => (await gateway.activeIds()).contains(nid));

    // What the Stop button's handler does, with the app closed.
    await recordTimerStop(
      store: PrefsPendingStopStore(),
      payload: TimerPayload(recordType: 'activity', recordId: id),
      clock: const SystemClock(),
      readZoneId: () async => 'UTC',
    );
    container.dispose();

    // The next open applies it.
    container = open();
    addTearDown(container.dispose);
    await container.read(pendingStopApplierProvider).run();
    final row = (await db.activitiesDao.byId(id))!;
    expect(row.isOngoing, isFalse);
    await _until(() async => !(await gateway.activeIds()).contains(nid));
  });
}

Future<void> _until(Future<bool> Function() condition) async {
  final clock = Stopwatch()..start();
  while (!await condition()) {
    if (clock.elapsed > const Duration(seconds: 20)) fail('Timed out.');
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
