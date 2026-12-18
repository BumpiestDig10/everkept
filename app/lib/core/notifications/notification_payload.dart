/// The id of the Stop button of a timer notification.
const String stopActionId = 'stop';

/// What a notification hands back when it is tapped or one of its buttons is
/// pressed. It holds random ids only, never health content, because the OS
/// keeps the payload of a scheduled notification unencrypted (`06` §6).
sealed class NotificationPayload {
  const NotificationPayload();

  /// The text form that goes into the notification.
  String encode();

  /// Reads a payload; `null` for anything that is not one of ours.
  static NotificationPayload? parse(String? text) {
    if (text == null) return null;
    final parts = text.split(':');
    if (parts.length == 3 && parts[0] == 'timer') {
      final type = parts[1];
      if ((type == 'activity' || type == 'symptom') && parts[2].isNotEmpty) {
        return TimerPayload(recordType: type, recordId: parts[2]);
      }
    }
    if (parts.length == 2 && parts[0] == 'reminder' && parts[1].isNotEmpty) {
      return ReminderPayload(parts[1]);
    }
    return null;
  }
}

/// The payload of a running timer's notification.
final class TimerPayload extends NotificationPayload {
  /// Creates the payload. [recordType] is `activity` or `symptom`.
  const TimerPayload({required this.recordType, required this.recordId});

  /// `activity` or `symptom`.
  final String recordType;

  /// The id of the running record.
  final String recordId;

  @override
  String encode() => 'timer:$recordType:$recordId';
}

/// The payload of a reminder notification.
final class ReminderPayload extends NotificationPayload {
  /// Creates the payload for the reminder [reminderId].
  const ReminderPayload(this.reminderId);

  /// The id of the reminder that fired.
  final String reminderId;

  @override
  String encode() => 'reminder:$reminderId';
}
