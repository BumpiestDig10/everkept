import 'activity.dart';

/// Thrown when an activity of the same kind is already running: one running
/// timer per kind, where the kind is the type and, for "Other", the custom
/// name (`02_FEATURES.md` §8, owner Q-49). Nothing is saved.
final class ActivityAlreadyRunning implements Exception {
  /// Creates the error for the running activity [runningId] of [type] (and
  /// [customName] for "Other").
  const ActivityAlreadyRunning(this.runningId, this.type, this.customName);

  /// The id of the activity that is already running.
  final String runningId;

  /// Its type.
  final ActivityType? type;

  /// Its custom name, for "Other".
  final String? customName;

  /// The activity as an input, for its shown name.
  ActivityInput get content =>
      ActivityInput(type: type, customName: customName);
}

/// Thrown when another saved activity of the profile has the same kind, start
/// and end (`02_FEATURES.md` §8, owner Q-49). Nothing is saved.
final class DuplicateActivity implements Exception {
  /// Creates the error for the kind [type] (and [customName] for "Other").
  const DuplicateActivity(this.type, this.customName);

  /// The kind's type.
  final ActivityType? type;

  /// The kind's custom name, for "Other".
  final String? customName;

  /// The activity as an input, for its shown name.
  ActivityInput get content =>
      ActivityInput(type: type, customName: customName);
}
