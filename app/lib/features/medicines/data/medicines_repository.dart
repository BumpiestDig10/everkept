import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/time_bucket.dart';
import '../../attachments/data/attachments_repository.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../labels/domain/label.dart';
import '../../reminders/data/reminder_scheduler.dart';
import '../domain/medicine.dart';

/// The `attachments.owner_type` of a medicine course.
const String medicineOwnerType = 'medicine';

/// Reads and writes medicine courses (`02_FEATURES.md` §5). Inputs are checked
/// by `MedicineRules` before they get here.
abstract interface class MedicinesRepository {
  /// Watches the medicines of [profileId] that are not in the bin, newest
  /// first, each with its schedule.
  Stream<List<Medicine>> watchList(String profileId);

  /// Watches the medicine [id], also when it is in the bin; `null` when
  /// erased.
  Stream<Medicine?> watchById(String id);

  /// The medicine [id], or `null`.
  Future<Medicine?> byId(String id);

  /// Watches the attachments of the medicine [id], in order.
  Stream<List<RecordAttachment>> watchAttachments(String id);

  /// Saves a new medicine of [profileId] with its schedule, its new name
  /// label and [changes].added, all in one transaction, and returns its id.
  /// A failure anywhere saves nothing.
  Future<String> create(
    String profileId,
    MedicineInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Changes the medicine [id], replaces its schedule and applies [changes]
  /// to its attachments in one transaction. Returns false when it does not
  /// exist.
  Future<bool> update(
    String id,
    MedicineInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Moves the medicine to the bin (its attachments go with it). Doses keep
  /// showing its name (EC-MED-03).
  Future<void> softDelete(String id);

  /// Takes the medicine out of the bin. Returns false when it does not exist
  /// or its profile is in the bin (restore the profile first).
  Future<bool> restore(String id);
}

/// The drift implementation of [MedicinesRepository].
class DriftMedicinesRepository implements MedicinesRepository {
  /// Creates the repository on [_db]. [_attachments] writes attachments
  /// inside this repository's transactions; [_clock] stamps the rows.
  DriftMedicinesRepository(this._db, this._clock, this._attachments);

  final AppDatabase _db;
  final Clock _clock;
  final AttachmentsRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<Medicine>> watchList(String profileId) =>
      _db.medicinesDao.watchList(profileId).asyncMap(_withSchedules);

  @override
  Stream<Medicine?> watchById(String id) =>
      _db.medicinesDao.watchById(id).asyncMap((row) async {
        if (row == null) return null;
        return _load(row);
      });

  @override
  Future<Medicine?> byId(String id) async {
    final row = await _db.medicinesDao.byId(id);
    if (row == null) return null;
    return _load(row);
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) =>
      _attachments.watchForOwner(medicineOwnerType, id);

  @override
  Future<String> create(
    String profileId,
    MedicineInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) {
    final id = const Uuid().v4();
    final now = _nowMs;
    return _db.transaction(() async {
      await _db.medicinesDao.insertRow(
        _row(id, input, now, profileId: profileId, created: now),
      );
      await _saveChildren(profileId, id, input, changes);
      return id;
    });
  }

  @override
  Future<bool> update(
    String id,
    MedicineInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) => _db.transaction(() async {
    final existing = await _db.medicinesDao.byId(id);
    if (existing == null) return false;
    await _db.medicinesDao.updateRow(id, _row(id, input, _nowMs));
    await _saveChildren(existing.profileId, id, input, changes);
    return true;
  });

  @override
  Future<void> softDelete(String id) => _db.transaction(() async {
    final now = _nowMs;
    await _db.medicinesDao.softDelete(id, now);
    // Its reminders are switched off with it; restoring does not switch them
    // on again (EC-MED-07, P9-T7).
    await ReminderScheduler.onOwnerDeleted(
      _db,
      ReminderOwner.medicine,
      id,
      now,
    );
  });

  @override
  Future<bool> restore(String id) async {
    final row = await _db.medicinesDao.byId(id);
    if (row == null) return false;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return false;
    await _db.medicinesDao.restore(id, _nowMs);
    return true;
  }

  /// Inserts a new medicine of [profileId] with its schedule and name label
  /// and returns its id. It must run inside the caller's transaction: the
  /// dose repository uses it to save a medicine made with "+ New medicine"
  /// together with the dose (Q-43).
  static Future<String> insertWithin(
    AppDatabase db,
    String profileId,
    MedicineInput input,
    int nowMs,
  ) async {
    final id = const Uuid().v4();
    await db.medicinesDao.insertRow(
      _row(id, input, nowMs, profileId: profileId, created: nowMs),
    );
    await _syncSchedule(db, profileId, id, input.schedule, nowMs);
    final name = input.name;
    if (name != null && name.runes.length <= maxLabelLength) {
      await db.labelsDao.upsert(
        id: const Uuid().v4(),
        type: LabelType.medicineName.key,
        value: name,
        nowMs: nowMs,
      );
    }
    return id;
  }

  /// Schedule, label and attachments of one save. Runs in the caller's
  /// transaction.
  Future<void> _saveChildren(
    String profileId,
    String id,
    MedicineInput input,
    AttachmentChanges changes,
  ) async {
    await _syncSchedule(_db, profileId, id, input.schedule, _nowMs);
    final name = input.name;
    if (name != null && name.runes.length <= maxLabelLength) {
      await _db.labelsDao.upsert(
        id: const Uuid().v4(),
        type: LabelType.medicineName.key,
        value: name,
        nowMs: _nowMs,
      );
    }
    await _attachments.applyChanges(profileId, medicineOwnerType, id, changes);
  }

  Future<List<Medicine>> _withSchedules(List<MedicineRow> rows) async => [
    for (final row in rows) await _load(row),
  ];

  Future<Medicine> _load(MedicineRow row) async {
    final schedule = await _db.medicinesDao.scheduleOf(row.id);
    return _toMedicine(row, schedule, await _reminding(schedule));
  }

  /// The schedule rows whose reminder is switched on (Remind me).
  Future<Set<String>> _reminding(List<MedicineScheduleTimeRow> schedule) async {
    if (schedule.isEmpty) return const {};
    final ids = {for (final row in schedule) row.id};
    final found = await (_db.select(
      _db.reminders,
    )..where((t) => t.scheduleTimeId.isIn(ids) & t.enabled.equals(true))).get();
    return {for (final row in found) ?row.scheduleTimeId};
  }

  /// Saves the schedule of [medicineId] (Q-79): a row that keeps its [id] is
  /// updated, so it keeps its reminder, even when its time changes; a row
  /// without a known id is inserted with a new id; a row that is gone is
  /// deleted, and its reminder with it (foreign key cascade). Then the
  /// reminders follow "Remind me": on creates the reminder if it is missing
  /// (weekdays 127) or switches it on, off switches it off (the row stays, so
  /// the Reminders list still shows it); a row without a clock time has none.
  /// Runs in the caller's transaction, so a failure changes nothing.
  static Future<void> _syncSchedule(
    AppDatabase db,
    String profileId,
    String medicineId,
    List<ScheduleTimeInput> schedule,
    int nowMs,
  ) async {
    final existing = {
      for (final row in await db.medicinesDao.scheduleOf(medicineId))
        row.id: row,
    };
    final kept = <String>{};
    for (var i = 0; i < schedule.length; i++) {
      final time = schedule[i];
      final known =
          time.id != null &&
          existing.containsKey(time.id) &&
          !kept.contains(time.id);
      final id = known ? time.id! : const Uuid().v4();
      kept.add(id);
      final row = _scheduleRow(id, medicineId, time, i);
      if (known) {
        await db.medicinesDao.updateScheduleRow(id, row);
      } else {
        await db.medicinesDao.insertScheduleRow(row);
      }
      await _syncReminder(db, profileId, id, time, nowMs);
    }
    for (final id in existing.keys) {
      if (!kept.contains(id)) await db.medicinesDao.deleteScheduleRow(id);
    }
  }

  static Future<void> _syncReminder(
    AppDatabase db,
    String profileId,
    String scheduleTimeId,
    ScheduleTimeInput time,
    int nowMs,
  ) async {
    final reminders = await (db.select(
      db.reminders,
    )..where((t) => t.scheduleTimeId.equals(scheduleTimeId))).get();
    final current = reminders.isEmpty ? null : reminders.first;
    if (!time.canRemind) {
      if (current != null) await db.remindersDao.deleteById(current.id);
      return;
    }
    if (current == null) {
      if (!time.remind) return;
      await db.remindersDao.insertRow(
        RemindersCompanion.insert(
          id: const Uuid().v4(),
          profileId: profileId,
          reminderType: 'medicine',
          scheduleTimeId: Value(scheduleTimeId),
          createdUtcMs: nowMs,
          updatedUtcMs: nowMs,
        ),
      );
    } else if (current.enabled != time.remind) {
      await db.remindersDao.updateRow(
        current.id,
        RemindersCompanion(
          enabled: Value(time.remind),
          updatedUtcMs: Value(nowMs),
        ),
      );
    }
  }

  static MedicineScheduleTimesCompanion _scheduleRow(
    String id,
    String medicineId,
    ScheduleTimeInput time,
    int order,
  ) {
    final kind = time.minute != null
        ? 'approx'
        : (time.bucket != null ? 'bucket' : null);
    return MedicineScheduleTimesCompanion(
      id: Value(id),
      medicineId: Value(medicineId),
      timeKind: Value(kind),
      minute: Value(time.minute),
      bucket: Value(time.bucket?.key),
      foodRelation: Value(time.foodRelation?.key),
      amountOverride: Value(time.amountOverride),
      sortOrder: Value(order),
    );
  }

  static MedicinesCompanion _row(
    String id,
    MedicineInput input,
    int now, {
    String? profileId,
    int? created,
  }) {
    final name = input.name;
    return MedicinesCompanion(
      id: Value(id),
      profileId: profileId == null ? const Value.absent() : Value(profileId),
      createdUtcMs: created == null ? const Value.absent() : Value(created),
      updatedUtcMs: Value(now),
      name: Value(name),
      nameNorm: Value(name == null ? null : normalize(name)),
      strength: Value(input.strength),
      form: Value(input.form?.key),
      doseAmount: Value(input.doseAmount),
      isPrescribed: Value(input.isPrescribed),
      prescribedVisitId: Value(input.prescribedVisitId),
      courseStartDate: Value(input.courseStartDate),
      courseEndDate: Value(input.courseEndDate),
      status: Value(input.status.key),
      notes: Value(input.notes),
    );
  }

  static Medicine _toMedicine(
    MedicineRow row,
    List<MedicineScheduleTimeRow> schedule,
    Set<String> reminding,
  ) => Medicine(
    id: row.id,
    profileId: row.profileId,
    createdUtcMs: row.createdUtcMs,
    updatedUtcMs: row.updatedUtcMs,
    content: MedicineInput(
      name: row.name,
      strength: row.strength,
      form: MedicineForm.fromKey(row.form),
      doseAmount: row.doseAmount,
      isPrescribed: row.isPrescribed,
      prescribedVisitId: row.prescribedVisitId,
      courseStartDate: row.courseStartDate,
      courseEndDate: row.courseEndDate,
      status: MedicineStatus.fromKey(row.status),
      notes: row.notes,
      schedule: [
        for (final time in schedule)
          ScheduleTimeInput(
            id: time.id,
            remind: reminding.contains(time.id),
            minute: time.timeKind == 'approx' ? time.minute : null,
            bucket: time.timeKind == 'bucket' && time.bucket != null
                ? TimeBucket.fromKey(time.bucket!)
                : null,
            foodRelation: FoodRelation.fromKey(time.foodRelation),
            amountOverride: time.amountOverride,
          ),
      ],
    ),
  );
}
