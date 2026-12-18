import 'dart:async';

import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/data/timer_service.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/domain/timer_rules.dart';

import 'package:health_journal/features/symptoms/domain/symptom.dart';

import 'fake_activities_repository.dart';
import 'fake_symptoms_repository.dart';

/// An in-memory [TimerService] for widget tests. Activity timers live in the
/// given [FakeActivitiesRepository]; the real service is tested against a
/// real database (the timer service tests).
class FakeTimerService implements TimerService {
  /// Creates the fake over [activities], with times from [clock] in [zone].
  FakeTimerService(this.activities, this.clock, this.zone, {this.symptoms});

  /// Where the symptoms are kept; symptom timers need it.
  final FakeSymptomsRepository? symptoms;

  /// Where the activities are kept.
  final FakeActivitiesRepository activities;

  /// The source of "now".
  final Clock clock;

  /// The zone new times are recorded in.
  final ZoneRef zone;

  /// The ids passed to [stop], with the end given (if any).
  final List<({String id, EventTime? end})> stops = [];

  /// The inputs of every started timer.
  final List<TimerInput> starts = [];

  /// When set, [stopAndStartNew] throws it after saving the stopped record.
  Object? failStart;

  int get _nowMs => clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Future<String> start(TimerRecordType type, TimerInput input) async {
    starts.add(input);
    if (type == TimerRecordType.symptom) {
      return symptoms!.create(
        input.profileId,
        SymptomInput(
          description: input.description,
          bodyArea: input.bodyArea,
          start: EventTime.liveAt(utcMs: _nowMs, zone: zone),
          isOngoing: true,
        ),
      );
    }
    return activities.create(
      input.profileId,
      ActivityInput(
        type: input.activityType,
        customName: input.customName,
        start: EventTime.liveAt(utcMs: _nowMs, zone: zone),
        isOngoing: true,
      ),
    );
  }

  @override
  Future<EventTime?> stop(
    TimerRecordType type,
    String id, {
    EventTime? end,
    ({int utcMs, ZoneRef zone})? at,
  }) async {
    stops.add((id: id, end: end));
    if (type == TimerRecordType.symptom) {
      final record = await symptoms!.byId(id);
      if (record == null || !record.content.isOngoing) return null;
      final c = record.content;
      final stopTime =
          end ??
          TimerRules.liveEnd(
            start: c.start,
            nowMs: at?.utcMs ?? _nowMs,
            zone: at?.zone ?? zone,
          );
      await symptoms!.update(
        id,
        SymptomInput(
          description: c.description,
          bodyArea: c.bodyArea,
          severity: c.severity,
          notes: c.notes,
          start: c.start,
          end: stopTime,
        ),
      );
      return stopTime;
    }
    final entry = await activities.byId(id);
    if (entry == null || !entry.content.isOngoing) return null;
    final c = entry.content;
    final stopTime =
        end ??
        TimerRules.liveEnd(
          start: c.start,
          nowMs: at?.utcMs ?? _nowMs,
          zone: at?.zone ?? zone,
        );
    await activities.update(
      id,
      ActivityInput(
        type: c.type,
        customName: c.customName,
        notes: c.notes,
        start: c.start,
        end: stopTime,
      ),
    );
    return stopTime;
  }

  /// The ids passed to [restart].
  final List<String> restarts = [];

  @override
  Future<EventTime?> restart(TimerRecordType type, String id) async {
    restarts.add(id);
    if (type == TimerRecordType.symptom) {
      final record = await symptoms!.byId(id);
      if (record == null || !record.content.isOngoing) return null;
      final c = record.content;
      final start = EventTime.liveAt(utcMs: _nowMs, zone: zone);
      await symptoms!.update(
        id,
        SymptomInput(
          description: c.description,
          bodyArea: c.bodyArea,
          notes: c.notes,
          start: start,
          isOngoing: true,
        ),
      );
      return start;
    }
    final entry = await activities.byId(id);
    if (entry == null || !entry.content.isOngoing) return null;
    final c = entry.content;
    final start = EventTime.liveAt(utcMs: _nowMs, zone: zone);
    await activities.update(
      id,
      ActivityInput(
        type: c.type,
        customName: c.customName,
        notes: c.notes,
        start: start,
        isOngoing: true,
      ),
    );
    return start;
  }

  @override
  Future<String> stopAndStartNew(
    TimerRecordType type,
    TimerInput next, {
    required String stoppedId,
    required Future<void> Function() saveStopped,
  }) async {
    final s = type == TimerRecordType.symptom
        ? (await symptoms!.byId(stoppedId))?.content.start
        : (await activities.byId(stoppedId))?.content.start;
    if (s != null && TimerRules.isUnderOneMinute(s, _nowMs)) {
      if (type == TimerRecordType.symptom) {
        symptoms!.erase(stoppedId);
      } else {
        activities.erase(stoppedId);
      }
    } else {
      await saveStopped();
    }
    final failure = failStart;
    if (failure != null) throw failure;
    return start(type, next);
  }

  @override
  Stream<List<RunningTimer>> watchRunning(String profileId) =>
      const Stream.empty();
}
