import '../../l10n/app_localizations.dart';

/// Every text a notification can show, taken from the ARB file (no hard-coded
/// text, rule C-05). The notifications are posted while no screen exists
/// (a scheduled alarm, a restart), so the texts are read once at start.
final class NotificationTexts {
  /// Creates the texts.
  const NotificationTexts({
    required this.timersChannelName,
    required this.timersChannelDescription,
    required this.remindersChannelName,
    required this.remindersChannelDescription,
    required this.timerRunning,
    required this.stopAction,
    required this.reminderGeneric,
    required this.waterKeepGoing,
    required this.medicineTake,
    required this.waterReminder,
    required this.foodReminder,
    required this.sleepReminder,
    required this.exerciseReminder,
  });

  /// Reads the texts from the generated localizations.
  factory NotificationTexts.from(AppLocalizations texts) => NotificationTexts(
    timersChannelName: texts.notif_timersChannelName,
    timersChannelDescription: texts.notif_timersChannelDescription,
    remindersChannelName: texts.notif_remindersChannelName,
    remindersChannelDescription: texts.notif_remindersChannelDescription,
    timerRunning: texts.notif_timerRunning,
    stopAction: texts.notif_stopAction,
    reminderGeneric: texts.notif_reminderGeneric,
    waterKeepGoing: texts.notif_waterKeepGoing,
    medicineTake: texts.notif_medicineTake,
    waterReminder: texts.notif_waterReminder,
    foodReminder: texts.notif_foodReminder,
    sleepReminder: texts.notif_sleepReminder,
    exerciseReminder: texts.notif_exerciseReminder,
  );

  /// Name of the "Timers" channel in Android's notification settings.
  final String timersChannelName;

  /// What the "Timers" channel is for.
  final String timersChannelDescription;

  /// Name of the "Reminders" channel.
  final String remindersChannelName;

  /// What the "Reminders" channel is for.
  final String remindersChannelDescription;

  /// The generic title of a timer notification (PD-11).
  final String timerRunning;

  /// The label of the Stop button.
  final String stopAction;

  /// The generic title of a reminder notification (PD-11).
  final String reminderGeneric;

  /// The text of the last water reminder in the rolling window (D-42).
  final String waterKeepGoing;

  /// The detailed title of a medicine reminder, "Take NAME".
  final String Function(String medicine) medicineTake;

  /// The detailed title of a water reminder.
  final String waterReminder;

  /// The detailed title of a food reminder.
  final String foodReminder;

  /// The detailed title of the sleep reminder.
  final String sleepReminder;

  /// The detailed title of the exercise reminder.
  final String exerciseReminder;
}

/// A title with an optional second line.
typedef NotificationLines = ({String title, String? body});

/// Chooses between the generic text and the detailed text of a notification
/// (PD-11, UT-NOT-01). With "Show details in notifications" off (the default)
/// nothing but the generic text ever reaches the phone's notification
/// storage, which Android keeps unencrypted.
final class NotificationTextBuilder {
  /// Creates the builder. [showDetails] is the setting `notif_show_details`.
  const NotificationTextBuilder(this.texts, {required this.showDetails});

  /// The texts to choose from.
  final NotificationTexts texts;

  /// True when the user turned "Show details in notifications" on.
  final bool showDetails;

  /// The lines of a timer notification. [name] is what the timer is called
  /// ("Walk"), used only when details are on.
  NotificationLines timer({required String name}) => showDetails
      ? (title: name, body: texts.timerRunning)
      : (title: texts.timerRunning, body: null);

  /// The lines of a reminder notification. [title] and [body] are the
  /// detailed text, used only when details are on.
  NotificationLines reminder({required String title, String? body}) =>
      showDetails
      ? (title: title, body: body)
      : (title: texts.reminderGeneric, body: null);
}
