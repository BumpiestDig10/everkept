import '../../../l10n/app_localizations.dart';
import '../domain/reminder_models.dart';

/// The message for a refused reminder (UT-REM-02, 13, 14).
String reminderRefusalText(AppLocalizations texts, ReminderRefused refused) =>
    switch (refused.problem) {
      ReminderProblem.medicineNeedsClockTime => texts.medicineForm_remindHint,
      ReminderProblem.noMedicine => texts.reminderForm_errorNoMedicine,
      ReminderProblem.minuteMissing => texts.reminderForm_errorTime,
      ReminderProblem.windowInvalid => texts.reminderForm_errorWindow,
      ReminderProblem.intervalOutOfRange => texts.reminderForm_errorInterval,
      ReminderProblem.noWeekdays => texts.reminderForm_errorDays,
      ReminderProblem.tooManyFood => texts.reminderForm_errorTooManyFood,
      ReminderProblem.tooManyAlarms => texts.reminderForm_errorTooMany(
        refused.count ?? 0,
      ),
    };
