import 'dart:async';

import 'package:flutter_test/flutter_test.dart' show Fake;
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/features/reminders/data/reminder_medicines.dart';
import 'package:health_journal/features/reminders/data/reminders_repository.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';

/// An in-memory [RemindersRepository] for widget tests: it applies the real
/// [ReminderRules] and records what was saved.
class FakeRemindersRepository extends Fake implements RemindersRepository {
  /// The inputs of every [create].
  final List<ReminderInput> created = [];

  /// The `(id, input)` of every [update].
  final List<(String, ReminderInput)> updated = [];

  /// The `(id, enabled)` of every [setEnabled].
  final List<(String, bool)> switched = [];

  /// The ids passed to [delete].
  final List<String> deleted = [];

  /// The row [byId] returns.
  ReminderRow? row;

  /// When set, [setEnabled] to on throws it.
  ReminderRefused? refuseOn;

  @override
  Future<ReminderRow?> byId(String id) async => row;

  /// What [medicineIdsOf] returns.
  List<String> linked = [];

  /// What [pickableMedicinesOf] returns.
  List<PickableMedicine> pickable = [];

  @override
  Future<List<String>> medicineIdsOf(String id) async => linked;

  @override
  Future<List<PickableMedicine>> pickableMedicinesOf(String profileId) async =>
      pickable;

  /// When set, [create] waits for it (a save that takes time).
  Completer<void>? holdCreate;

  @override
  Future<String> create(ReminderInput input) async {
    await holdCreate?.future;
    final problem = ReminderRules.check(input);
    if (problem != null) throw ReminderRefused(problem);
    created.add(input);
    return 'new-id';
  }

  @override
  Future<void> update(String id, ReminderInput input) async {
    final problem = ReminderRules.check(input);
    if (problem != null) throw ReminderRefused(problem);
    updated.add((id, input));
  }

  @override
  Future<void> setEnabled(String id, bool enabled) async {
    if (enabled && refuseOn != null) throw refuseOn!;
    switched.add((id, enabled));
  }

  /// When set, [delete] waits for it (a delete that takes time).
  Completer<void>? holdDelete;

  @override
  Future<void> delete(String id) async {
    await holdDelete?.future;
    deleted.add(id);
  }
}

/// A reminder row for tests.
ReminderRow reminderRow({
  String id = 'r1',
  String type = 'water',
  String? label,
  int? minute,
  String? bucket,
  int? start = 480,
  int? end = 600,
  int? interval = 30,
  int mask = 127,
  bool enabled = true,
  String? scheduleTimeId,
}) => ReminderRow(
  id: id,
  profileId: 'p1',
  reminderType: type,
  scheduleTimeId: scheduleTimeId,
  label: label,
  minute: minute,
  bucket: bucket,
  windowStartMinute: type == 'water' ? start : null,
  windowEndMinute: type == 'water' ? end : null,
  intervalMinutes: type == 'water' ? interval : null,
  weekdaysMask: mask,
  enabled: enabled,
  createdUtcMs: 1,
  updatedUtcMs: 1,
);
