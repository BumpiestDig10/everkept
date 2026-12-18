import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_payload.dart';
import '../../../core/notifications/notification_providers.dart'
    show notifEnabledKey, notifShowDetailsKey;
import '../../../core/notifications/notification_texts.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/zone_ref.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_planner.dart';
import 'reminder_plan_items.dart';

/// Whose deletion switches reminders off, see [ReminderScheduler.onOwnerDeleted].
enum ReminderOwner {
  /// A medicine moved to the bin.
  medicine,

  /// A profile moved to the bin.
  profile,
}

/// The settings key of "Precise reminders" (`05` §2.11): `1` asks for exact
/// alarms, used only while Android also allows them.
const String reminderPreciseKey = 'reminder_precise';

/// The settings key of the end of the scheduled water window (D-42).
const String waterWindowUntilKey = 'water_window_until_utc_ms';

/// Turns the reminders in the database into scheduled notifications
/// (`09_PHASES.md` P9-T3). [rescheduleAll] is idempotent: it plans everything
/// again, gives every notification its stored id, schedules it (the same id
/// replaces the old alarm, so nothing is doubled) and cancels what no longer
/// belongs.
class ReminderScheduler {
  /// Creates the scheduler on [_db].
  ReminderScheduler({
    required this._db,
    required this._gateway,
    required this._clock,
    required this._zone,
    required this._texts,
  });

  final AppDatabase _db;
  final NotificationGateway _gateway;
  final Clock _clock;
  final Future<ZoneRef> Function() _zone;
  final NotificationTexts _texts;

  Future<void>? _running;
  bool _again = false;

  /// Switches off the reminders of a medicine or a profile that goes to the
  /// bin (EC-MED-07, EC-NOT-06): `enabled` becomes 0, the rows stay, and a
  /// restore does not switch them on again. It runs inside the repository's
  /// `softDelete` transaction; the notifications are cancelled by the next
  /// [rescheduleAll], which [watchChanges] starts at once.
  static Future<void> onOwnerDeleted(
    AppDatabase db,
    ReminderOwner type,
    String id,
    int nowMs,
  ) => db.customUpdate(
    switch (type) {
      ReminderOwner.medicine =>
        // A schedule reminder of the medicine, and a list reminder whose
        // last medicine in the journal (not in the bin) this was (Q-86).
        'UPDATE reminders SET enabled = 0, updated_utc_ms = ? '
            'WHERE enabled = 1 AND (schedule_time_id IN '
            '(SELECT id FROM medicine_schedule_times WHERE medicine_id = ?) '
            'OR (id IN (SELECT reminder_id FROM reminder_medicines '
            'WHERE medicine_id = ?) AND NOT EXISTS (SELECT 1 FROM '
            'reminder_medicines rm JOIN medicines m ON m.id = rm.medicine_id '
            'WHERE rm.reminder_id = reminders.id AND rm.medicine_id != ? '
            'AND m.deleted_utc_ms IS NULL)))',
      ReminderOwner.profile =>
        'UPDATE reminders SET enabled = 0, updated_utc_ms = ? '
            'WHERE enabled = 1 AND profile_id = ?',
    },
    variables: [
      Variable<int>(nowMs),
      for (var i = 0; i < (type == ReminderOwner.medicine ? 3 : 1); i++)
        Variable<String>(id),
    ],
    updates: {db.reminders},
  );

  /// Plans again whenever something changes that decides which alarms should
  /// exist: a reminder, a medicine (moved to the bin, restored, its status),
  /// a schedule time or a profile. This is what cancels the alarms of a
  /// medicine that was deleted, of a schedule time removed by the cascade
  /// and of a purged profile at the moment it happens. Its SQL text is its
  /// own (C-19, C-20).
  Stream<void> watchChanges() => _db
      .customSelect(
        "SELECT 'r' AS k, id AS i, enabled AS v FROM reminders "
        "UNION ALL SELECT 'm', id, COALESCE(deleted_utc_ms, 0) || status "
        'FROM medicines '
        "UNION ALL SELECT 's', id, COALESCE(minute, -1) || COALESCE(bucket, '') "
        'FROM medicine_schedule_times '
        "UNION ALL SELECT 'p', id, COALESCE(deleted_utc_ms, 0) FROM profiles "
        "UNION ALL SELECT 'l', reminder_id || medicine_id, sort_order "
        'FROM reminder_medicines',
        readsFrom: {
          _db.reminders,
          _db.medicines,
          _db.medicineScheduleTimes,
          _db.profiles,
          _db.reminderMedicines,
        },
      )
      .watch()
      .map((_) {});

  /// Plans and schedules every enabled reminder now, or after the run that is
  /// under way (runs never overlap, a trigger during a run makes it go once
  /// more). Runs on: app start, unlock, a reminder change, a zone change seen
  /// at resume and the precise toggle.
  Future<void> rescheduleAll() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      try {
        await _once();
      } on Object catch (error) {
        Log.e('reminders', 'E-NOT-705', error);
      }
    } while (_again);
  }

  /// Writes the "Precise reminders" setting and plans again (UT-REM-05).
  Future<void> setPrecise(bool on) async {
    await _db.settingsDao.set(reminderPreciseKey, on ? '1' : '0');
    await rescheduleAll();
  }

  /// The plan of every enabled reminder plus [extra] (a reminder about to be
  /// saved), with [replaceId] left out: how many alarms it needs (UT-REM-13).
  Future<ReminderPlan> planWith({
    ReminderRow? extra,
    String? replaceId,
    List<String>? extraMedicineIds,
  }) async {
    final rows = [
      for (final row in await _db.remindersDao.listEnabled())
        if (row.id != replaceId) row,
      ?extra,
    ];
    return planReminders(
      items: await planItemsFor(
        _db,
        rows,
        overrideId: extra?.id,
        overrideMedicineIds: extraMedicineIds,
      ),
      nowUtcMs: _clock.now().toUtc().millisecondsSinceEpoch,
      zone: await _zone(),
    );
  }

  Future<void> _once() async {
    if (await _db.settingsDao.get(notifEnabledKey) == '0') {
      await _allOff();
      return;
    }
    final nowMs = _clock.now().toUtc().millisecondsSinceEpoch;
    final zone = await _zone();
    final rows = await _db.remindersDao.listEnabled();
    final plan = planReminders(
      items: await planItemsFor(_db, rows),
      nowUtcMs: nowMs,
      zone: zone,
    );
    final exact =
        await _db.settingsDao.get(reminderPreciseKey) == '1' &&
        await _gateway.canScheduleExact();
    final builder = NotificationTextBuilder(
      _texts,
      showDetails: await _db.settingsDao.get(notifShowDetailsKey) == '1',
    );

    final stored = await _db.remindersDao.allNotifications();
    final ids = <String, int>{
      for (final row in stored)
        _key(row.reminderId, row.fireMinute, row.weekday): row.notificationId,
    };
    var nextId = await _db.remindersDao.maxNotificationId() + 1;
    final wanted = <String>{};
    for (final alarm in plan.alarms) {
      final key = _key(alarm.item.row.id, alarm.fireMinute, alarm.weekday);
      wanted.add(key);
      var id = ids[key];
      if (id == null) {
        id = nextId++;
        // Ids of timer notifications carry bit 30 (`timerNotificationIdBit`);
        // sequential ids never get there.
        assert(id < 0x40000000, 'notification ids ran into the timer range');
        ids[key] = id;
        await _db.remindersDao.insertNotification(
          ReminderNotificationsCompanion.insert(
            notificationId: Value(id),
            reminderId: alarm.item.row.id,
            fireMinute: alarm.fireMinute,
            weekday: Value(alarm.weekday),
          ),
        );
      }
      final lines = _lines(builder, alarm);
      try {
        await _gateway.schedule(
          ScheduledNotification(
            id: id,
            title: lines.title,
            body: lines.body,
            payload: ReminderPayload(alarm.item.row.id).encode(),
            zoneId: zone.id,
            localDate: alarm.localDate,
            minute: alarm.fireMinute,
            repeat: alarm.repeat,
            exact: exact,
          ),
        );
      } on Object catch (error) {
        Log.e('reminders', 'E-NOT-705', error);
      }
    }

    // What no longer belongs: disabled or deleted reminders, slots out of the
    // window, a changed time.
    for (final row in stored) {
      if (wanted.contains(_key(row.reminderId, row.fireMinute, row.weekday))) {
        continue;
      }
      await _gateway.cancel(row.notificationId);
      await (_db.delete(
        _db.reminderNotifications,
      )..where((t) => t.notificationId.equals(row.notificationId))).go();
    }
    // A pending alarm that the table does not know: its reminder was removed
    // by the cascade of a deleted schedule time or profile (UT-REM-14).
    final known = {
      for (final row in await _db.remindersDao.allNotifications())
        row.notificationId,
    };
    for (final id in await _gateway.pendingIds()) {
      if (!known.contains(id)) await _gateway.cancel(id);
    }

    final hasWater = rows.any((r) => r.reminderType == ReminderType.water.key);
    if (hasWater) {
      await _db.settingsDao.set(
        waterWindowUntilKey,
        '${nowMs + plan.waterWindowHours * Duration.millisecondsPerHour}',
      );
    } else {
      await _db.settingsDao.remove(waterWindowUntilKey);
    }
  }

  /// "Notifications" is off in Settings (owner Q-86): nothing stays
  /// scheduled or shown, the ids table is emptied and the reminders' own
  /// `enabled` is not touched.
  Future<void> _allOff() async {
    try {
      await _gateway.cancelAll();
    } on Object catch (error) {
      Log.e('reminders', 'E-NOT-705', error);
    }
    await _db.delete(_db.reminderNotifications).go();
    await _db.settingsDao.remove(waterWindowUntilKey);
  }

  static String _key(String reminderId, int minute, int? weekday) =>
      '$reminderId|$minute|${weekday ?? -1}';

  NotificationLines _lines(
    NotificationTextBuilder builder,
    PlannedAlarm alarm,
  ) {
    if (alarm.lastOfWindow) {
      // The last water alarm says how to keep them going (D-42).
      return (title: _texts.waterKeepGoing, body: null);
    }
    final item = alarm.item;
    final label = item.row.label;
    final type = ReminderType.fromKey(item.row.reminderType);
    final name = item.medicine;
    final title = switch (type) {
      ReminderType.medicine =>
        name == null ? _texts.reminderGeneric : _texts.medicineTake(name),
      ReminderType.water => label ?? _texts.waterReminder,
      ReminderType.food => label ?? _texts.foodReminder,
      ReminderType.sleep => label ?? _texts.sleepReminder,
      ReminderType.exercise => label ?? _texts.exerciseReminder,
      null => _texts.reminderGeneric,
    };
    return builder.reminder(title: title, body: item.detail);
  }
}
