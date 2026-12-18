import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/time_bucket.dart';
import '../domain/reminder_models.dart';
import 'reminder_medicines.dart';
import 'reminder_scheduler.dart';

/// Saves, switches and removes reminders (`09_PHASES.md` P9-T3, P9-T4). Every
/// change ends with [ReminderScheduler.rescheduleAll], so the phone's alarms
/// always follow the database.
class RemindersRepository {
  /// Creates the repository on [_db].
  RemindersRepository(this._db, this._clock, this._scheduler);

  final AppDatabase _db;
  final Clock _clock;
  final ReminderScheduler _scheduler;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// The reminders of [profileId] that are not in the bin, oldest first.
  Future<List<ReminderRow>> list(String profileId) =>
      _db.remindersDao.list(profileId);

  /// Watches the reminders of [profileId] (their switches change the list).
  Stream<List<ReminderRow>> watch(String profileId) => _db
      .customSelect(
        'SELECT r.id, r.enabled, r.updated_utc_ms, r.profile_id FROM '
        'reminders r WHERE r.profile_id = ? AND r.deleted_utc_ms IS NULL '
        'ORDER BY r.created_utc_ms, r.id',
        variables: [Variable<String>(profileId)],
        readsFrom: {
          _db.reminders,
          _db.profiles,
          _db.medicineScheduleTimes,
          _db.reminderMedicines,
          _db.medicines,
        },
      )
      .watch()
      .asyncMap((_) => list(profileId));

  /// The medicines of the list reminder [id], in order.
  Future<List<String>> medicineIdsOf(String id) => reminderMedicineIds(_db, id);

  /// The saved medicines of [profileId] a list reminder can be made for.
  Future<List<PickableMedicine>> pickableMedicinesOf(String profileId) =>
      pickableMedicines(_db, profileId);

  /// The reminder [id], or `null`.
  Future<ReminderRow?> byId(String id) => _db.remindersDao.byId(id);

  /// Watches the reminders of [profileId] as list items; a medicine reminder
  /// carries its medicine and time.
  Stream<List<ReminderListItem>> watchItems(String profileId) =>
      watch(profileId).asyncMap(_items);

  Future<List<ReminderListItem>> _items(List<ReminderRow> rows) async {
    final ids = [
      for (final row in rows)
        if (row.scheduleTimeId != null) row.scheduleTimeId!,
    ];
    final info = <String, ({String? name, int? minute})>{};
    if (ids.isNotEmpty) {
      final found = await _db
          .customSelect(
            'SELECT st.id AS st_id, st.minute AS minute, st.bucket AS bucket, '
            'm.name AS name '
            'FROM medicine_schedule_times st '
            'JOIN medicines m ON m.id = st.medicine_id '
            'WHERE st.id IN (${List.filled(ids.length, '?').join(',')})',
            variables: [for (final id in ids) Variable<String>(id)],
            readsFrom: {_db.medicineScheduleTimes, _db.medicines},
          )
          .get();
      for (final r in found) {
        info[r.read<String>('st_id')] = (
          name: r.read<String?>('name'),
          // A time of day shows its start (Q-83, D-17).
          minute:
              r.read<int?>('minute') ??
              TimeBucket.fromKey(r.read<String?>('bucket') ?? '')?.startMinute,
        );
      }
    }
    return [
      for (final row in rows)
        ReminderListItem(
          row,
          medicineName:
              row.scheduleTimeId == null &&
                  row.reminderType == ReminderType.medicine.key
              ? await _listNames(row.id)
              : info[row.scheduleTimeId]?.name,
          medicineMinute: info[row.scheduleTimeId]?.minute,
        ),
    ];
  }

  /// The medicines of a list reminder that are not in the bin, joined; stopped
  /// ones are kept in the title (the notification leaves them out, EC-NOT-13).
  Future<String?> _listNames(String reminderId) async {
    final rows = await _db
        .customSelect(
          'SELECT m.name AS name FROM reminder_medicines rm '
          'JOIN medicines m ON m.id = rm.medicine_id '
          'WHERE rm.reminder_id = ? AND m.deleted_utc_ms IS NULL '
          'ORDER BY rm.sort_order, rm.medicine_id',
          variables: [Variable<String>(reminderId)],
          readsFrom: {_db.reminderMedicines, _db.medicines},
        )
        .get();
    final names = [
      for (final r in rows)
        if ((r.read<String?>('name') ?? '').isNotEmpty) r.read<String>('name'),
    ];
    return names.isEmpty ? null : names.join(', ');
  }

  /// Saves a new reminder and returns its id. Throws [ReminderRefused] when a
  /// rule or the alarm budget says no (UT-REM-02, 13, 14).
  Future<String> create(ReminderInput input) async {
    final id = const Uuid().v4();
    await _write(id, input, existing: null);
    return id;
  }

  /// Replaces what the reminder [id] is set to.
  Future<void> update(String id, ReminderInput input) async {
    final existing = await _db.remindersDao.byId(id);
    if (existing == null) return;
    await _write(id, input, existing: existing);
  }

  /// Switches the reminder [id] on or off. Off keeps the row and cancels its
  /// notifications (UT-REM-07). Switching on checks the budget again.
  Future<void> setEnabled(String id, bool enabled) async {
    final row = await _db.remindersDao.byId(id);
    if (row == null || row.enabled == enabled) return;
    if (enabled) {
      await _refuseOverBudget(row.copyWith(enabled: true), replaceId: id);
    }
    await _db.remindersDao.updateRow(
      id,
      RemindersCompanion(enabled: Value(enabled), updatedUtcMs: Value(_nowMs)),
    );
    await _scheduler.rescheduleAll();
  }

  /// Deletes the reminder [id] for good; its notifications are cancelled.
  Future<void> delete(String id) async {
    await _db.remindersDao.deleteById(id);
    await _scheduler.rescheduleAll();
  }

  Future<void> _write(
    String id,
    ReminderInput input, {
    required ReminderRow? existing,
  }) async {
    final problem = ReminderRules.check(
      input,
      scheduleHasClockTime: await _hasClockTime(input.scheduleTimeId),
    );
    if (problem != null) throw ReminderRefused(problem);
    if (input.type == ReminderType.food) {
      final others = [
        for (final row in await _db.remindersDao.list(input.profileId))
          if (row.reminderType == ReminderType.food.key && row.id != id) row,
      ];
      if (others.length >= ReminderRules.maxFoodReminders) {
        throw const ReminderRefused(ReminderProblem.tooManyFood);
      }
    }
    final now = _nowMs;
    final row = ReminderRow(
      id: id,
      profileId: input.profileId,
      reminderType: input.type.key,
      scheduleTimeId: input.scheduleTimeId,
      label: input.label,
      minute: input.minute,
      bucket: input.bucket?.key,
      windowStartMinute: input.windowStartMinute,
      windowEndMinute: input.windowEndMinute,
      intervalMinutes: input.intervalMinutes,
      weekdaysMask: input.weekdaysMask,
      enabled: input.enabled,
      createdUtcMs: existing?.createdUtcMs ?? now,
      updatedUtcMs: now,
      deletedUtcMs: null,
    );
    if (input.enabled) {
      await _refuseOverBudget(row, replaceId: id, medicines: input.medicineIds);
    }
    await _db.transaction(() async {
      if (existing == null) {
        await _db.remindersDao.insertRow(row.toCompanion(false));
      } else {
        await _db.remindersDao.updateRow(id, row.toCompanion(false));
      }
      // The medicines of a list reminder (owner Q-86); every other reminder
      // has none.
      await writeReminderMedicines(_db, id, input.medicineIds);
    });
    await _scheduler.rescheduleAll();
  }

  Future<void> _refuseOverBudget(
    ReminderRow row, {
    required String replaceId,
    List<String>? medicines,
  }) async {
    final plan = await _scheduler.planWith(
      extra: row,
      replaceId: replaceId,
      extraMedicineIds: medicines,
    );
    if (plan.overBudget) {
      throw ReminderRefused(ReminderProblem.tooManyAlarms, count: plan.count);
    }
  }

  Future<bool> _hasClockTime(String? scheduleTimeId) async {
    if (scheduleTimeId == null) return false;
    final found = await _db
        .customSelect(
          "SELECT 1 FROM medicine_schedule_times WHERE id = ? "
          "AND time_kind IN ('approx', 'bucket')",
          variables: [Variable<String>(scheduleTimeId)],
          readsFrom: {_db.medicineScheduleTimes},
        )
        .get();
    return found.isNotEmpty;
  }
}
