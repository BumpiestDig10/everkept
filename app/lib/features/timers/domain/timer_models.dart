import '../../../core/time/event_time.dart';
import '../../activities/domain/activity.dart';

/// The record types that can run as a timer (`02_FEATURES.md` §8, §9).
enum TimerRecordType {
  /// An activity ("Starting now").
  activity,

  /// A symptom ("Started now"; built in 5E, supported here already).
  symptom,
}

/// What a new timer is started with. The start is always "now" (D-18).
final class TimerInput {
  /// Creates the input; every field except [profileId] is optional.
  const TimerInput({
    required this.profileId,
    this.activityType,
    this.customName,
    this.description,
    this.bodyArea,
  });

  /// The profile the new record belongs to.
  final String profileId;

  /// An activity's type (activity timers only).
  final ActivityType? activityType;

  /// An "Other" activity's custom name (activity timers only).
  final String? customName;

  /// "What did you notice?" (symptom timers only).
  final String? description;

  /// "Where on the body" (symptom timers only).
  final String? bodyArea;
}

/// One running record as the banners see it.
final class RunningTimer {
  /// Creates a running timer.
  const RunningTimer({
    required this.recordType,
    required this.id,
    required this.profileId,
    required this.start,
    this.activityType,
    this.customName,
    this.description,
    this.bodyArea,
  });

  /// Which table the record is in.
  final TimerRecordType recordType;

  /// The record id.
  final String id;

  /// The profile the record belongs to.
  final String profileId;

  /// The "Starting now" start.
  final EventTime start;

  /// An activity's type.
  final ActivityType? activityType;

  /// An "Other" activity's custom name.
  final String? customName;

  /// A symptom's description.
  final String? description;

  /// A symptom's "Where on the body".
  final String? bodyArea;
}

/// What the user chose in the "Restart NAME?" dialog (Q-49); Cancel returns
/// `null` instead.
enum RestartChoice {
  /// The old start is dropped and the start becomes now; it keeps running.
  startOver,

  /// This timer is stopped and a new one of the same kind starts.
  stopAndStartNew,
}
