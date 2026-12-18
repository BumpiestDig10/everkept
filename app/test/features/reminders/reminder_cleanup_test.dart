import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/medicines/data/medicines_repository.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/profiles/data/profiles_repository.dart';
import 'package:health_journal/features/reminders/data/reminder_scheduler.dart';
import 'package:health_journal/features/reminders/data/reminders_repository.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/l10n/app_localizations.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';
import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/wait_until.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _Vault extends Fake implements MasterKeyVault {
  @override
  Future<void> wipe() async {}

  @override
  Future<VaultStatus> state() async =>
      const VaultStatus(VaultState.uninitialised);

  @override
  Future<Uint8List> createInitial() async =>
      Uint8List.fromList(List<int>.filled(32, 1));
}

/// Records whether the database file still existed when [cancelAll] ran.
class _WipeGateway extends FakeNotificationGateway {
  _WipeGateway(this.dbFile, {this.fail = false});

  final File dbFile;
  final bool fail;
  final List<String> order = [];

  @override
  Future<void> cancelAll() async {
    order.add(
      dbFile.existsSync() ? 'cancelAll:db-exists' : 'cancelAll:db-gone',
    );
    if (fail) throw StateError('the plugin failed');
    await super.cancelAll();
  }
}

void main() {
  late TestDb t;
  late FakeNotificationGateway gateway;
  late FakeClock clock;
  late ReminderScheduler scheduler;
  late RemindersRepository reminders;
  late DriftMedicinesRepository meds;
  late DriftProfilesRepository profiles;
  StreamSubscription<void>? watching;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final texts = NotificationTexts.from(
    lookupAppLocalizations(const Locale('en')),
  );

  ReminderScheduler schedulerOn(TestDb db) => ReminderScheduler(
    db: db.db,
    gateway: gateway,
    clock: clock,
    zone: () async => zone,
    texts: texts,
  );

  setUp(() async {
    clock = FakeClock(DateTime.utc(2026, 11, 18, 1, 30));
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    await addProfile(t.db, 'p2');
    gateway = FakeNotificationGateway();
    scheduler = schedulerOn(t);
    // What the app does while unlocked: plan again at every change.
    watching = scheduler.watchChanges().listen(
      (_) => scheduler.rescheduleAll(),
    );
    reminders = RemindersRepository(t.db, clock, scheduler);
    meds = DriftMedicinesRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
    profiles = DriftProfilesRepository(t.db, clock);
  });
  tearDown(() async {
    await watching?.cancel();
    await t.dispose();
  });

  ReminderInput water(String profile) => ReminderInput(
    profileId: profile,
    type: ReminderType.water,
    windowStartMinute: 8 * 60,
    windowEndMinute: 10 * 60,
    intervalMinutes: 30,
  );

  test(
    'UT-REM-09 a medicine moved to the bin switches its reminders off and '
    'cancels the alarms at once; restoring does not switch them on',
    () async {
      final id = await meds.create(
        'p1',
        const MedicineInput(
          schedule: [ScheduleTimeInput(minute: 480, remind: true)],
        ),
      );
      await scheduler.rescheduleAll();
      expect(gateway.scheduled, hasLength(1));

      await meds.softDelete(id);
      await waitUntil(() => gateway.scheduled.isEmpty, what: 'the cancel');
      final rows = await t.db.select(t.db.reminders).get();
      expect(rows.single.enabled, isFalse);
      expect(await t.db.remindersDao.allNotifications(), isEmpty);

      await meds.restore(id);
      await scheduler.rescheduleAll();
      expect(gateway.scheduled, isEmpty);
      expect((await t.db.select(t.db.reminders).get()).single.enabled, isFalse);
    },
  );

  test('UT-REM-09 a profile moved to the bin cancels all its alarms and '
      'leaves the other profile\'s', () async {
    await reminders.create(water('p1'));
    await reminders.create(water('p2'));
    final both = gateway.scheduled.length;
    expect(both, greaterThan(0));
    await profiles.softDelete('p1');
    await waitUntil(
      () => gateway.scheduled.length == both ~/ 2,
      what: 'the alarms of p1 to go',
    );
    final byProfile = {
      for (final r in await t.db.select(t.db.reminders).get())
        r.profileId: r.enabled,
    };
    expect(byProfile, {'p1': false, 'p2': true});
  });

  test(
    'UT-REM-09 a purged profile (its rows are erased) cancels its alarms',
    () async {
      await reminders.create(water('p1'));
      expect(gateway.scheduled, isNotEmpty);
      await t.db.customUpdate(
        'DELETE FROM profiles WHERE id = ?',
        variables: [const Variable<String>('p1')],
        updates: {t.db.profiles, t.db.reminders},
      );
      await waitUntil(
        () => gateway.scheduled.isEmpty,
        what: 'the purge cancel',
      );
      expect(await t.db.select(t.db.reminders).get(), isEmpty);
      expect(await t.db.remindersDao.allNotifications(), isEmpty);
    },
  );

  test('UT-REM-09 rescheduleAll skips an enabled reminder whose medicine or '
      'profile is in the bin', () async {
    final id = await meds.create(
      'p1',
      const MedicineInput(
        schedule: [ScheduleTimeInput(minute: 480, remind: true)],
      ),
    );
    await reminders.create(water('p2'));
    // The bin flag alone, without the repositories switching anything off.
    await t.db.customUpdate(
      'UPDATE medicines SET deleted_utc_ms = 5 WHERE id = ?',
      variables: [Variable<String>(id)],
      updates: {t.db.medicines},
    );
    await t.db.customUpdate(
      "UPDATE profiles SET deleted_utc_ms = 5 WHERE id = 'p2'",
      updates: {t.db.profiles},
    );
    await scheduler.rescheduleAll();
    expect(gateway.scheduled, isEmpty);
    expect(await t.db.remindersDao.allNotifications(), isEmpty);
  });

  test('UT-REM-09 after a wipe (a new, empty journal) every pending alarm of '
      'the old one is cancelled', () async {
    await reminders.create(water('p1'));
    expect(gateway.scheduled, isNotEmpty);
    await watching?.cancel();
    watching = null;
    // wipeAll starts again with a new empty database; the unlock then plans
    // again on it.
    final fresh = await TestDb.create(passphrase: otherPassphrase);
    addTearDown(fresh.dispose);
    await schedulerOn(fresh).rescheduleAll();
    expect(gateway.scheduled, isEmpty);
  });

  group('UT-REM-09 wipeAll (Q-81)', () {
    late Directory dir;
    late File dbFile;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('hj_wipe_notif_test');
      dbFile = File('${dir.path}/db/journal.db')
        ..createSync(recursive: true)
        ..writeAsStringSync('x');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    ProviderContainer wipeContainer(NotificationGateway gateway) {
      final container = ProviderContainer(
        overrides: [
          bootResultProvider.overrideWithValue(BootReady(_FakeDb())),
          masterKeyVaultProvider.overrideWithValue(_Vault()),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: MemoryStore(), clock: clock),
          ),
          tempFilesProvider.overrideWithValue(
            TempFiles(Directory('${dir.path}/tmp')),
          ),
          databaseFileProvider.overrideWithValue(() async => dbFile),
          databaseOpenerProvider.overrideWithValue(
            (file, key) async => _FakeDb(),
          ),
          smallPrefsProvider.overrideWithValue(FakePrefs()),
          secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          notificationGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('the wipe cancels every notification before the database file is '
        'deleted', () async {
      final wipe = _WipeGateway(dbFile);
      await wipeContainer(wipe).read(appLockProvider.notifier).wipeAll();
      expect(wipe.order, ['cancelAll:db-exists']);
      expect(dbFile.existsSync(), isFalse);
    });

    test('a cancelAll that throws does not stop the wipe', () async {
      final wipe = _WipeGateway(dbFile, fail: true);
      final container = wipeContainer(wipe);
      await container.read(appLockProvider.notifier).wipeAll();
      expect(wipe.order, ['cancelAll:db-exists']);
      expect(dbFile.existsSync(), isFalse);
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    });
  });
}
