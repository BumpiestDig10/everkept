import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging/log.dart';
import '../../core/notifications/notification_permission.dart';
import '../../core/notifications/notification_providers.dart';
import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../../core/time/time_providers.dart';
import '../profiles/providers.dart';
import 'data/reminder_scheduler.dart';
import 'data/reminder_medicines.dart';
import 'data/reminders_repository.dart';
import 'domain/reminder_models.dart';

/// The reminder scheduler on the open database (P9-T3). It is dropped when
/// the journal locks and built again at the next unlock.
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  final scheduler = ReminderScheduler(
    db: ref.watch(databaseProvider),
    gateway: ref.watch(notificationGatewayProvider),
    clock: ref.read(clockProvider),
    zone: () => ref.read(displayZoneProvider.future),
    texts: ref.watch(notificationTextsProvider),
  );
  // A deleted medicine or profile, a removed schedule time: the alarms follow
  // at once (P9-T7, EC-MED-07, EC-NOT-06).
  final subscription = scheduler.watchChanges().listen(
    (_) => scheduler.rescheduleAll(),
    onError: (Object error) => Log.e('reminders', 'E-NOT-705', error),
  );
  ref.onDispose(subscription.cancel);
  return scheduler;
});

/// The reminders repository on the open database.
final remindersRepositoryProvider = Provider<RemindersRepository>(
  (ref) => RemindersRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(reminderSchedulerProvider),
  ),
);

/// The reminders of the active profile, for the Reminders list.
final remindersProvider = StreamProvider<List<ReminderListItem>>((ref) async* {
  final profileId = await ref.watch(activeProfileIdProvider.future);
  if (profileId == null) {
    yield const [];
    return;
  }
  yield* ref.watch(remindersRepositoryProvider).watchItems(profileId);
});

/// True when "Precise reminders" is on and Android still allows exact alarms
/// (EC-NOT-02: a revoked permission shows the switch off). Checked again each
/// time the Reminders list opens.
final preciseRemindersProvider = FutureProvider.autoDispose<bool>((ref) async {
  final on =
      await ref.watch(databaseProvider).settingsDao.get(reminderPreciseKey) ==
      '1';
  return on && await ref.read(notificationGatewayProvider).canScheduleExact();
});

/// True while Android blocks the app's notifications (Q-93, Q-94): the
/// Settings switch is then Off and greyed out, with the note.
final notificationsBlockedProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  if (await ref.watch(notificationsAllowedProvider.future)) return false;
  return notificationsBlocked(
    ref.read(notificationGatewayProvider),
    asked: () async =>
        await ref.read(databaseProvider).settingsDao.get(notifAskedKey) == '1',
  );
});

/// Whether Android lets the app show notifications right now.
final notificationsAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(notificationGatewayProvider).areNotificationsAllowed(),
);

/// Writes the master switch "Notifications" and plans again at once: off
/// cancels everything, on schedules the reminders that are on (owner Q-86).
final setNotificationsEnabledProvider = Provider<Future<void> Function(bool)>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  final scheduler = ref.watch(reminderSchedulerProvider);
  return (on) async {
    await db.settingsDao.set(notifEnabledKey, on ? '1' : '0');
    await scheduler.rescheduleAll();
  };
});

/// The saved medicines of the active profile for the medicine reminder form
/// (owner Q-86).
final pickableMedicinesProvider =
    FutureProvider.autoDispose<List<PickableMedicine>>((ref) async {
      final profileId = await ref.watch(activeProfileIdProvider.future);
      if (profileId == null) return const [];
      return ref
          .watch(remindersRepositoryProvider)
          .pickableMedicinesOf(profileId);
    });
