import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/notifications/notification_payload.dart';
import '../domain/reminder_models.dart';
import 'reminder_medicines.dart';

/// Where a tap on a notification goes (PD-26, `02_FEATURES.md` §15), or `null`
/// when what it was about no longer exists (EC-NOT-08):
///
/// - a running timer: the record's detail;
/// - a medicine reminder: "Log a dose" with its medicine (a list reminder:
///   one item per medicine still there) and the time now;
/// - a water reminder: the home screen;
/// - a meal reminder: a new food entry;
/// - a bedtime or exercise reminder: a new activity.
Future<String?> resolveNotificationRoute(
  AppDatabase db,
  NotificationPayload payload,
) async {
  switch (payload) {
    case TimerPayload(:final recordType, :final recordId):
      if (recordType == 'symptom') {
        final row = await db.symptomsDao.byId(recordId);
        if (row == null || row.deletedUtcMs != null) return null;
        return '/records/symptoms/$recordId';
      }
      final row = await db.activitiesDao.byId(recordId);
      if (row == null || row.deletedUtcMs != null) return null;
      return '/records/activities/$recordId';
    case ReminderPayload(:final reminderId):
      final reminder = await db.remindersDao.byId(reminderId);
      if (reminder == null || reminder.deletedUtcMs != null) return null;
      switch (ReminderType.fromKey(reminder.reminderType)) {
        case ReminderType.medicine:
          final timeId = reminder.scheduleTimeId;
          if (timeId == null) {
            // A list reminder: one item per medicine still there (Q-86).
            final ids = await activeMedicineIds(db, reminder.id);
            if (ids.isEmpty) return null;
            return '/records/doses/new?'
                '${[for (final id in ids) 'medicine=$id'].join('&')}&now=1';
          }
          final found = await db
              .customSelect(
                'SELECT m.id AS id FROM medicine_schedule_times st '
                'JOIN medicines m ON m.id = st.medicine_id '
                'WHERE st.id = ? AND m.deleted_utc_ms IS NULL',
                variables: [Variable<String>(timeId)],
                readsFrom: {db.medicineScheduleTimes, db.medicines},
              )
              .get();
          if (found.isEmpty) return null;
          return '/records/doses/new?medicine=${found.first.read<String>('id')}'
              '&now=1';
        case ReminderType.water:
        case null:
          return '/home';
        case ReminderType.food:
          return '/records/food/new';
        case ReminderType.sleep:
        case ReminderType.exercise:
          return '/records/activities/new';
      }
  }
}
