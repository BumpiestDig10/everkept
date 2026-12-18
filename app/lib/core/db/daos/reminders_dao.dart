import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/reminder_tables.dart';
import 'dao_helpers.dart';

part 'reminders_dao.g.dart';

/// Queries for `reminders` and `reminder_notifications`: create, read, update
/// and delete only (`09_PHASES.md` P1-T5). The scheduling logic is Phase 9.
@DriftAccessor(tables: [Reminders, ReminderNotifications])
class RemindersDao extends DatabaseAccessor<AppDatabase>
    with _$RemindersDaoMixin {
  /// Creates the accessor.
  RemindersDao(super.attachedDatabase);

  /// Inserts a reminder.
  Future<void> insertRow(RemindersCompanion row) => into(reminders).insert(row);

  /// Writes the set fields of [row] to the reminder [id].
  Future<bool> updateRow(String id, RemindersCompanion row) async {
    final count = await (update(
      reminders,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The reminder [id].
  Future<ReminderRow?> byId(String id) =>
      (select(reminders)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The reminders of a profile that are not in the bin.
  Future<List<ReminderRow>> list(String profileId) =>
      (select(reminders)
            ..where(
              (t) =>
                  t.profileId.equals(profileId) &
                  visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdUtcMs)]))
          .get();

  /// Every reminder that is switched on and visible, for rescheduling.
  Future<List<ReminderRow>> listEnabled() =>
      (select(reminders)..where(
            (t) =>
                t.enabled.equals(true) &
                visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
          ))
          .get();

  /// Deletes a reminder for good (its notification rows cascade).
  Future<void> deleteById(String id) =>
      (delete(reminders)..where((t) => t.id.equals(id))).go();

  /// Records which OS notification id belongs to a reminder.
  Future<void> insertNotification(ReminderNotificationsCompanion row) =>
      into(reminderNotifications).insert(row);

  /// The notification rows of a reminder.
  Future<List<ReminderNotificationRow>> notificationsOf(String reminderId) =>
      (select(
        reminderNotifications,
      )..where((t) => t.reminderId.equals(reminderId))).get();

  /// Every notification row.
  Future<List<ReminderNotificationRow>> allNotifications() =>
      select(reminderNotifications).get();

  /// Deletes the notification rows of a reminder.
  Future<void> deleteNotificationsOf(String reminderId) => (delete(
    reminderNotifications,
  )..where((t) => t.reminderId.equals(reminderId))).go();

  /// The largest notification id in use, or 0.
  Future<int> maxNotificationId() async {
    final maxId = reminderNotifications.notificationId.max();
    final row = await (selectOnly(
      reminderNotifications,
    )..addColumns([maxId])).getSingle();
    return row.read(maxId) ?? 0;
  }
}
