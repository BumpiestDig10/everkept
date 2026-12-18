// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The app name, shown as the title of the app and on the placeholder home screen.
  ///
  /// In en, this message translates to:
  /// **'Everkept'**
  String get appTitle;

  /// Title of the fatal screen for error E-DB-101: the SQLite build has no encryption, so the app refuses to run.
  ///
  /// In en, this message translates to:
  /// **'Encryption is unavailable on this build'**
  String get boot_fatalCipherMissingTitle;

  /// Title of the system fingerprint prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock Everkept'**
  String get bio_promptTitle;

  /// Cancel button of the system fingerprint prompt.
  ///
  /// In en, this message translates to:
  /// **'Use PIN'**
  String get bio_promptCancel;

  /// Shown above the PIN pad while no digit has been typed.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pin_hint;

  /// The confirm key of the PIN pad.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get pin_okButton;

  /// Tooltip and screen-reader label of the backspace key of the PIN pad.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get pin_backspaceTooltip;

  /// Screen-reader text for the PIN dots; the PIN itself is never read out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No digits entered} =1{1 digit entered} other{{count} digits entered}}'**
  String pin_digitsEntered(int count);

  /// Button on the lock screen that opens the fingerprint prompt.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get lock_useFingerprint;

  /// Link on the lock screen to the forgot-PIN screen.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lock_forgotPinLink;

  /// Shown after a wrong PIN, with the number of wrong tries in a row.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Failed attempts: {count}'**
  String lock_wrongPin(int count);

  /// Shown while the wrong-PIN wait is running; time looks like 0:30.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {time}'**
  String lock_tooManyTries(String time);

  /// Shown when the fingerprint prompt cannot be used at the moment.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint not available right now'**
  String get lock_fingerprintUnavailable;

  /// Shown when the fingerprint key can no longer be used (06 section 2.4).
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock was turned off because your phone\'s fingerprints changed. Use your PIN.'**
  String get lock_fingerprintTurnedOff;

  /// Title of the screen for error E-KEY-201 (EC-KEY-01..03).
  ///
  /// In en, this message translates to:
  /// **'Your data can\'t be unlocked on this phone.'**
  String get keyUnreadable_title;

  /// Explains the E-KEY-201 screen.
  ///
  /// In en, this message translates to:
  /// **'The key that protects your data could not be read. This can happen after the phone\'s security was reset, or when app data was copied from another phone. The data cannot be opened. You can erase everything and start over.'**
  String get keyUnreadable_body;

  /// Title of the dialog offered after a PIN unlock when fingerprint unlock was turned off.
  ///
  /// In en, this message translates to:
  /// **'Turn fingerprint unlock on again?'**
  String get lockOffer_title;

  /// Body of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock was turned off because your phone\'s fingerprints changed. You can turn it on again now.'**
  String get lockOffer_body;

  /// Friendly text for an unexpected error; the error code is shown under it.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Your data was not changed.'**
  String get error_generic;

  /// Title of the PIN setup screen.
  ///
  /// In en, this message translates to:
  /// **'Set up app lock'**
  String get lockSetup_title;

  /// Prompt for the first PIN entry during setup.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN (4 to 8 digits)'**
  String get lockSetup_choosePin;

  /// Prompt for the second PIN entry.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get lockSetup_confirmPin;

  /// Shown when the two PIN entries differ.
  ///
  /// In en, this message translates to:
  /// **'PINs don\'t match'**
  String get lockSetup_mismatch;

  /// Question that offers fingerprint unlock after the PIN is chosen.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint to unlock as well?'**
  String get lockSetup_offerFingerprint;

  /// Button that turns fingerprint unlock on.
  ///
  /// In en, this message translates to:
  /// **'Turn on fingerprint'**
  String get lockSetup_turnOnFingerprint;

  /// Button that skips the fingerprint offer.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get lockSetup_notNow;

  /// Shown when the lock was set up.
  ///
  /// In en, this message translates to:
  /// **'App lock is on.'**
  String get lockSetup_done;

  /// Shown when the lock is on but the fingerprint step was cancelled or failed.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock wasn\'t turned on. You can turn it on in Settings.'**
  String get lockSetup_fingerprintNotOn;

  /// Shown when the phone's Keystore refuses the fingerprint key (D-43).
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock isn\'t available on this phone. Use your PIN.'**
  String get lockSetup_fingerprintUnsupported;

  /// Closes a finished lock flow.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get lockSetup_doneButton;

  /// Title of the change-PIN screen.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get lockChange_title;

  /// Shown on top of the PIN pad when the current PIN is needed.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get lockChange_enterCurrent;

  /// Prompt for the new PIN.
  ///
  /// In en, this message translates to:
  /// **'Enter your new PIN (4 to 8 digits)'**
  String get lockChange_newPin;

  /// Shown after the PIN was changed.
  ///
  /// In en, this message translates to:
  /// **'Your PIN was changed.'**
  String get lockChange_done;

  /// Title of the screen that asks for the PIN or fingerprint before a lock setting changes.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get lockFresh_title;

  /// Explains why the PIN is asked again.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN or use your fingerprint to continue.'**
  String get lockFresh_explanation;

  /// E-KEY-202: the vault could not be written; the old state is kept.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the lock settings. Nothing was changed. Please try again.'**
  String get error_lockSettingsNotSaved;

  /// Button that repeats a failed step.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get common_tryAgain;

  /// Title of the Settings screen and tooltip of the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// Heading of the app lock section in Settings.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settings_appLockSection;

  /// Switch that turns the PIN lock on or off.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settings_appLockSwitch;

  /// Explains the app lock switch.
  ///
  /// In en, this message translates to:
  /// **'Ask for a PIN when the app opens'**
  String get settings_appLockSubtitle;

  /// Settings row that opens the change-PIN screen.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get settings_changePin;

  /// Switch that turns fingerprint unlock on or off.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get settings_fingerprintSwitch;

  /// Heading of the screen security section in Settings.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get settings_screenSection;

  /// Switch for the screenshot and screen recording block (D-12).
  ///
  /// In en, this message translates to:
  /// **'Block screenshots'**
  String get settings_blockScreenshots;

  /// Explains the block screenshots switch.
  ///
  /// In en, this message translates to:
  /// **'Blocks screenshots and screen recording, and hides the app in the recent apps list.'**
  String get settings_blockScreenshotsHint;

  /// Heading of the data section in Settings.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settings_dataSection;

  /// Settings row that opens the erase-all-data screen.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get settings_eraseAll;

  /// Tooltip of the button that locks the app at once; only shown when the app lock is on.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get home_lockNowTooltip;

  /// Title of the erase-all-data screen.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get wipe_title;

  /// Warning on the erase-all-data screen (F-28, D-09).
  ///
  /// In en, this message translates to:
  /// **'This erases every profile, record and attachment on this phone, together with your lock settings. It cannot be undone. If you have a backup file, you can restore it afterwards.'**
  String get wipe_explanation;

  /// Label of the text field that must contain the word ERASE.
  ///
  /// In en, this message translates to:
  /// **'Type ERASE to confirm'**
  String get wipe_confirmLabel;

  /// Shown when a step of the erase failed (for example a lost Keystore key, EC-KEY-01); offers the Android clear-data fallback (Q-24).
  ///
  /// In en, this message translates to:
  /// **'Erasing couldn\'t finish. Clear all app data removes everything this app stores on this phone and closes the app. Open the app again afterwards. Backup files you saved elsewhere are not affected.'**
  String get wipe_fallbackText;

  /// Button of the erase fallback that asks Android to clear all data of this app.
  ///
  /// In en, this message translates to:
  /// **'Clear all app data'**
  String get wipe_clearAllButton;

  /// Last resort when even the Android clear-data call did not work.
  ///
  /// In en, this message translates to:
  /// **'Open Android Settings → Apps → Everkept → Storage and choose Clear storage (or Clear data).'**
  String get wipe_lastResort;

  /// Destructive button that erases all data.
  ///
  /// In en, this message translates to:
  /// **'Erase everything'**
  String get wipe_eraseButton;

  /// Full-screen text while all data is being erased.
  ///
  /// In en, this message translates to:
  /// **'Erasing your data…'**
  String get wipe_erasing;

  /// Title of the forgot-PIN screen.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lockForgot_title;

  /// Explains the options on the forgot-PIN screen (D-09).
  ///
  /// In en, this message translates to:
  /// **'You can set a new PIN with your fingerprint. If that is not possible, the only way back in is to erase all data and start over. Erased data cannot be recovered.'**
  String get lockForgot_explanation;

  /// Button on the forgot-PIN screen; only shown when fingerprint unlock is on.
  ///
  /// In en, this message translates to:
  /// **'Reset PIN with fingerprint'**
  String get lockForgot_resetWithFingerprint;

  /// Button on the forgot-PIN screen that leads to the erase flow.
  ///
  /// In en, this message translates to:
  /// **'Erase all data and start over'**
  String get lockForgot_eraseButton;

  /// Default text of the delete confirmation dialog (D-28).
  ///
  /// In en, this message translates to:
  /// **'Move to Recently deleted? You can restore it for 7 days.'**
  String get confirmDelete_message;

  /// Cancel button of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get confirmDelete_cancel;

  /// Confirm button of the delete confirmation dialog; shown in the error colour.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get confirmDelete_delete;

  /// Title of the dialog shown when a form with unsaved changes is left.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get unsaved_title;

  /// Button that leaves the form and drops the changes.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get unsaved_discard;

  /// Button that stays in the form.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get unsaved_keepEditing;

  /// Title of the profiles list screen.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profiles_title;

  /// Button on the profiles list that opens the new-profile form.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get profiles_addButton;

  /// Marks the active profile in the profiles list.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get profiles_activeLabel;

  /// Shown on the profiles list when there is no profile.
  ///
  /// In en, this message translates to:
  /// **'No profiles yet.'**
  String get profiles_empty;

  /// Shown on the edit screen when the profile was removed.
  ///
  /// In en, this message translates to:
  /// **'This profile no longer exists.'**
  String get profiles_notFound;

  /// Text of the profile switcher chip when there is no active profile.
  ///
  /// In en, this message translates to:
  /// **'No profile'**
  String get profiles_noneChip;

  /// Tooltip and screen-reader label of the profile switcher chip.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get profiles_switchTooltip;

  /// Entry at the end of the profile switcher sheet that opens the profiles list.
  ///
  /// In en, this message translates to:
  /// **'Manage profiles'**
  String get profiles_manage;

  /// App bar title of the form that creates a profile.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get profileForm_createTitle;

  /// App bar title of the form that edits a profile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileForm_editTitle;

  /// Label of the profile name field, the only required field in the app.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileForm_nameLabel;

  /// Error when the profile name is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get profileForm_nameRequired;

  /// Error when the profile name is longer than 40 characters.
  ///
  /// In en, this message translates to:
  /// **'The name can have at most 40 characters.'**
  String get profileForm_nameTooLong;

  /// Error when the profile name has digits, punctuation, symbols, emoji or two spaces in a row.
  ///
  /// In en, this message translates to:
  /// **'Use letters only, with one space between words.'**
  String get profileForm_nameInvalid;

  /// Error when another profile already uses the name.
  ///
  /// In en, this message translates to:
  /// **'A profile with this name already exists.'**
  String get profileForm_nameTaken;

  /// Label of the date of birth row.
  ///
  /// In en, this message translates to:
  /// **'Date of birth (optional)'**
  String get profileForm_dobLabel;

  /// Tooltip and screen-reader label of the button that clears the date of birth.
  ///
  /// In en, this message translates to:
  /// **'Clear date of birth'**
  String get profileForm_dobClearTooltip;

  /// Label of the notes field of the profile form.
  ///
  /// In en, this message translates to:
  /// **'Notes for doctor (optional)'**
  String get profileForm_notesLabel;

  /// Hint inside the notes field of the profile form.
  ///
  /// In en, this message translates to:
  /// **'For example allergies'**
  String get profileForm_notesHint;

  /// Save button of the profile form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileForm_save;

  /// Button on the edit screen that moves the profile to the bin.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get profileForm_deleteButton;

  /// Title of the first-launch disclaimer screen.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Everkept'**
  String get onboarding_disclaimerTitle;

  /// The disclaimer of PD-27, shown at first launch and again in Settings → About.
  ///
  /// In en, this message translates to:
  /// **'Everkept is a personal diary. It does not give medical advice. Everything you enter stays on this phone.'**
  String get onboarding_disclaimerText;

  /// The only button of the disclaimer screen; it accepts the disclaimer.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get onboarding_disclaimerButton;

  /// App bar title of the first-profile screen.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get onboarding_profileTitle;

  /// Text above the first-profile form.
  ///
  /// In en, this message translates to:
  /// **'Who is this journal for? You can add more profiles later.'**
  String get onboarding_profileIntro;

  /// Text above the profile form when no profile is left (Q-29).
  ///
  /// In en, this message translates to:
  /// **'Create a profile to continue.'**
  String get onboarding_createProfileText;

  /// Button that saves the first profile.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboarding_profileContinue;

  /// Title of the lock offer at the end of onboarding.
  ///
  /// In en, this message translates to:
  /// **'Protect your journal'**
  String get onboarding_lockTitle;

  /// Explains the optional app lock on the lock offer screen.
  ///
  /// In en, this message translates to:
  /// **'You can lock Everkept with a PIN, and with your fingerprint if your phone supports it. The lock is optional, and you can turn it on or off later in Settings.'**
  String get onboarding_lockExplanation;

  /// Button on the lock offer that opens the PIN setup.
  ///
  /// In en, this message translates to:
  /// **'Set up PIN'**
  String get onboarding_lockSetUp;

  /// Button on the lock offer that finishes onboarding without a lock.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboarding_lockSkip;

  /// Label of the Today tab.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get nav_today;

  /// Label of the Records tab.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get nav_records;

  /// Label of the Timeline tab.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get nav_timeline;

  /// Label of the More tab.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get nav_more;

  /// Shown on screens that a later version builds.
  ///
  /// In en, this message translates to:
  /// **'This part is coming soon.'**
  String get comingSoon_text;

  /// Heading above the quick-add buttons on the Today tab.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get today_quickAddHeading;

  /// Quick-add button: doctor visit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get today_visit;

  /// Quick-add button: medicine dose.
  ///
  /// In en, this message translates to:
  /// **'Medicine dose'**
  String get today_dose;

  /// Quick-add button: food and drink.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get today_food;

  /// Quick-add button: water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get today_water;

  /// Snackbar after the + Water quick action.
  ///
  /// In en, this message translates to:
  /// **'Water logged'**
  String get today_waterLogged;

  /// Snackbar action that opens the logged water entry for editing.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get today_waterEdit;

  /// Quick-add button: activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get today_activity;

  /// Quick-add button: symptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get today_symptom;

  /// Quick-add button that starts an activity timer.
  ///
  /// In en, this message translates to:
  /// **'Start activity now'**
  String get today_startActivity;

  /// Title of the sheet that asks which activity to start now.
  ///
  /// In en, this message translates to:
  /// **'Start which activity?'**
  String get today_startActivityTitle;

  /// Quick-add button that records a symptom starting now.
  ///
  /// In en, this message translates to:
  /// **'Symptom started now'**
  String get today_startSymptom;

  /// Records tile.
  ///
  /// In en, this message translates to:
  /// **'Doctor visits'**
  String get records_visits;

  /// Records tile.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get records_medicines;

  /// Records tile.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get records_food;

  /// Records tile.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get records_activities;

  /// Records tile.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get records_symptoms;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get more_export;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get more_backup;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get more_reminders;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get more_profiles;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get more_bin;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get more_settings;

  /// More tab entry.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get more_about;

  /// Name of the 00:00-03:59 time-of-day bucket, used inside sentences.
  ///
  /// In en, this message translates to:
  /// **'late night'**
  String get time_bucketLateNight;

  /// Name of the 04:00-07:59 bucket.
  ///
  /// In en, this message translates to:
  /// **'early morning'**
  String get time_bucketEarlyMorning;

  /// Name of the 08:00-11:59 bucket.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get time_bucketMorning;

  /// Name of the 12:00-15:59 bucket.
  ///
  /// In en, this message translates to:
  /// **'afternoon'**
  String get time_bucketAfternoon;

  /// Name of the 16:00-19:59 bucket.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get time_bucketEvening;

  /// Name of the 20:00-23:59 bucket.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get time_bucketNight;

  /// Label of a date-only time (D-41).
  ///
  /// In en, this message translates to:
  /// **'time not known'**
  String get time_notKnown;

  /// Time field mode: no time.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get timeField_modeNotSet;

  /// Time field mode: a clock time to any minute.
  ///
  /// In en, this message translates to:
  /// **'Approximate time'**
  String get timeField_modeApprox;

  /// Time field mode: only a time-of-day bucket.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get timeField_modeBucket;

  /// Time field mode: only a date.
  ///
  /// In en, this message translates to:
  /// **'Date only'**
  String get timeField_modeDateOnly;

  /// Time field mode: the current time (only where allowed).
  ///
  /// In en, this message translates to:
  /// **'Starting now'**
  String get timeField_modeNow;

  /// Label of the date row of a time field.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get timeField_dateRow;

  /// Label of the clock time row of a time field.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeField_timeRow;

  /// Error when an event date is after today.
  ///
  /// In en, this message translates to:
  /// **'Date can\'t be in the future.'**
  String get timeField_futureDate;

  /// Error when the end time is not after the start time.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get timeField_endNotAfter;

  /// A bucket-only time, e.g. "sometime in the morning".
  ///
  /// In en, this message translates to:
  /// **'sometime in the {bucket}'**
  String time_sometimeIn(String bucket);

  /// A bucket converted to another zone, e.g. "sometime between ~9:30 PM and ~1:29 AM EST".
  ///
  /// In en, this message translates to:
  /// **'sometime between {from} and {to}'**
  String time_sometimeBetween(String from, String to);

  /// The creation time of a record that has no event time, e.g. "Recorded at 3:42 PM IST" (owner, Q-53).
  ///
  /// In en, this message translates to:
  /// **'Recorded at {time}'**
  String time_entered(String time);

  /// Chip of a time-of-day bucket with its range, e.g. "Morning (8:00 AM–11:59 AM)".
  ///
  /// In en, this message translates to:
  /// **'{name} ({from}–{to})'**
  String timeField_bucketChip(String name, String from, String to);

  /// Hint under a time recorded in another zone than the phone is in now.
  ///
  /// In en, this message translates to:
  /// **'Recorded in {zone} ({id}). Shown here as {time}.'**
  String timeField_zoneHint(String zone, String id, String time);

  /// Heading of the time settings section.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settings_timeSection;

  /// Label of the 12/24 hour setting (D-21).
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get settings_timeFormat;

  /// Segment: 12-hour clock, e.g. 8:10 AM.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get settings_timeFormat12;

  /// Segment: 24-hour clock, e.g. 08:10.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get settings_timeFormat24;

  /// Title of the Recently deleted screen.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get bin_title;

  /// App bar button that erases everything in the bin.
  ///
  /// In en, this message translates to:
  /// **'Empty bin'**
  String get bin_emptyButton;

  /// Shown when the bin is empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here. Deleted items stay here for 7 days.'**
  String get bin_empty;

  /// Button that takes an item out of the bin.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get bin_restore;

  /// Button that erases one item for good.
  ///
  /// In en, this message translates to:
  /// **'Erase now'**
  String get bin_eraseNow;

  /// Shown instead of Restore for a record whose profile is also in the bin.
  ///
  /// In en, this message translates to:
  /// **'Restore the profile first.'**
  String get bin_restoreProfileFirst;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get bin_typeProfile;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Doctor visit'**
  String get bin_typeDoctorVisit;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get bin_typeMedicine;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Medicine dose'**
  String get bin_typeMedicineDose;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get bin_typeFoodEntry;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get bin_typeActivity;

  /// Type of a bin item.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get bin_typeSymptom;

  /// Question before one bin item is erased.
  ///
  /// In en, this message translates to:
  /// **'Erase this for good? It cannot be restored.'**
  String get bin_eraseConfirm;

  /// Confirm button of the erase question.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get bin_eraseConfirmButton;

  /// Question before the whole bin is emptied.
  ///
  /// In en, this message translates to:
  /// **'Erase everything in Recently deleted for good? This cannot be undone.'**
  String get bin_emptyConfirm;

  /// Shown after an item was taken out of the bin.
  ///
  /// In en, this message translates to:
  /// **'Restored.'**
  String get bin_restored;

  /// Shown when an item was erased meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer in the bin.'**
  String get bin_gone;

  /// Title of the dialog that asks for a new profile name on restore.
  ///
  /// In en, this message translates to:
  /// **'Name already in use'**
  String get bin_nameClashTitle;

  /// Label of the new-name field.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get bin_newNameLabel;

  /// Confirm button of the new-name dialog.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get bin_newNameConfirm;

  /// Button on the create-profile screen that opens the bin (Q-29).
  ///
  /// In en, this message translates to:
  /// **'Restore a deleted profile'**
  String get onboarding_restoreProfile;

  /// When an item was moved to the bin.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String bin_deletedOn(String date);

  /// Text of a bin item that has no content to show.
  ///
  /// In en, this message translates to:
  /// **'{type} (not specified)'**
  String bin_notSpecified(String type);

  /// Text of the new-name dialog.
  ///
  /// In en, this message translates to:
  /// **'Another profile already uses the name \"{name}\". Enter a new name to restore this profile.'**
  String bin_nameClashText(String name);

  /// How long an item stays in the bin.
  ///
  /// In en, this message translates to:
  /// **'Erased in {days, plural, =0{less than a day} =1{1 day} other{{days} days}}'**
  String bin_erasedIn(int days);

  /// Title of the About screen.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about_title;

  /// Shown under the app name on the About screen.
  ///
  /// In en, this message translates to:
  /// **'Personal Log'**
  String get about_tagline;

  /// Shown when Flutter does not provide the app version.
  ///
  /// In en, this message translates to:
  /// **'Version unknown'**
  String get about_versionUnknown;

  /// Heading above the disclaimer on the About screen.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get about_disclaimerHeading;

  /// Heading above the list of limitations (06_SECURITY.md section 12).
  ///
  /// In en, this message translates to:
  /// **'Privacy & limitations'**
  String get about_privacyHeading;

  /// Limitation: fingerprint enrolment (06_SECURITY.md section 12).
  ///
  /// In en, this message translates to:
  /// **'Anyone who knows your phone\'s own screen PIN and can add a fingerprint could possibly open the app with it if key invalidation does not work on that phone.'**
  String get about_limitFingerprint;

  /// Limitation: lock off.
  ///
  /// In en, this message translates to:
  /// **'With the app lock off, anyone holding the unlocked phone can open the app.'**
  String get about_limitLockOff;

  /// Limitation: exports (also EC-EXP-06).
  ///
  /// In en, this message translates to:
  /// **'Exported PDFs and shared files are outside the app\'s protection. An app that receives a shared file may keep a copy.'**
  String get about_limitExports;

  /// Limitation: notification text.
  ///
  /// In en, this message translates to:
  /// **'If \"Show details in notifications\" is on, Android stores the notification text without encryption.'**
  String get about_limitNotifications;

  /// Limitation: accessibility services.
  ///
  /// In en, this message translates to:
  /// **'Screen readers and accessibility services can read the screen even when screenshots are blocked.'**
  String get about_limitAccessibility;

  /// Limitation: system camera copies (EC-ATT-08).
  ///
  /// In en, this message translates to:
  /// **'Some camera apps keep their own copy of the photos you take.'**
  String get about_limitCamera;

  /// Limitation: bin purge uses the device clock (EC-BIN-03).
  ///
  /// In en, this message translates to:
  /// **'Items in Recently deleted are erased after 7 days by the phone\'s clock. If the phone\'s date is set forward, they are erased early.'**
  String get about_limitBinClock;

  /// Limitation: uninstall (EC-DEV-05).
  ///
  /// In en, this message translates to:
  /// **'If you uninstall the app, Android deletes all its data. Make a backup file first if you want to keep it.'**
  String get about_limitUninstall;

  /// Button that opens the list of open-source licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get about_licences;

  /// The app version and build number, e.g. "Version 1.0.0 (build 1)".
  ///
  /// In en, this message translates to:
  /// **'Version {name} (build {number})'**
  String about_version(String name, String number);

  /// Title of the Manage labels screen and of its Settings entry.
  ///
  /// In en, this message translates to:
  /// **'Manage labels'**
  String get labels_title;

  /// Note at the top of Manage labels and in the rename dialog (PD-13).
  ///
  /// In en, this message translates to:
  /// **'Changing a label does not change records you already saved.'**
  String get labels_note;

  /// Tab of the Manage labels screen.
  ///
  /// In en, this message translates to:
  /// **'Hospitals'**
  String get labels_tabHospitals;

  /// Tab of the Manage labels screen.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get labels_tabDoctors;

  /// Tab of the Manage labels screen.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get labels_tabMedicines;

  /// Tab of the Manage labels screen.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get labels_tabActivities;

  /// Tab of the Manage labels screen.
  ///
  /// In en, this message translates to:
  /// **'Symptom sections'**
  String get labels_tabSections;

  /// Shown on a Manage labels tab without labels.
  ///
  /// In en, this message translates to:
  /// **'No saved labels yet. They are added when you save a record.'**
  String get labels_empty;

  /// Tooltip of the rename button of a label.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get labels_rename;

  /// Tooltip of the delete button of a label.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get labels_delete;

  /// Title of the rename dialog.
  ///
  /// In en, this message translates to:
  /// **'Rename label'**
  String get labels_renameTitle;

  /// Label of the text field in the rename dialog.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get labels_renameField;

  /// Error when the new name is already used by another label of the same kind.
  ///
  /// In en, this message translates to:
  /// **'A label with this name already exists.'**
  String get labels_exists;

  /// Error when the new label name is empty or too long.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1 to 120 characters.'**
  String get labels_invalid;

  /// Question before a label is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this label? Records you already saved are not changed.'**
  String get labels_deleteConfirm;

  /// Heading of the Settings section with the profile, label and bin entries.
  ///
  /// In en, this message translates to:
  /// **'Your journal'**
  String get settings_journalSection;

  /// Entry in the label drop-down that adds the typed text as a new label.
  ///
  /// In en, this message translates to:
  /// **'+ Add \'{value}\''**
  String labelField_add(String value);

  /// Banner on Today after the phone time zone changed, e.g. Times are now shown in EST (America/New_York).
  ///
  /// In en, this message translates to:
  /// **'Times are now shown in {zone}'**
  String home_zoneBanner(String zone);

  /// Button that dismisses the time zone banner.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get home_zoneBannerOk;

  /// Title of the document scan review screen.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get scan_title;

  /// Shown on the scan review screen before the first photo is taken.
  ///
  /// In en, this message translates to:
  /// **'No pages yet. Take the first page of your document.'**
  String get scan_empty;

  /// Button that opens the camera for another page.
  ///
  /// In en, this message translates to:
  /// **'Add page'**
  String get scan_addPage;

  /// Button that turns the scanned pages into one PDF attachment.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get scan_save;

  /// Title of one page in the scan review list.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String scan_page(int number);

  /// Tooltip of the rotate button of a scanned page.
  ///
  /// In en, this message translates to:
  /// **'Turn page {number} clockwise'**
  String scan_rotate(int number);

  /// Tooltip of the remove button of a scanned page.
  ///
  /// In en, this message translates to:
  /// **'Remove page {number}'**
  String scan_delete(int number);

  /// Tooltip of the drag handle of a scanned page.
  ///
  /// In en, this message translates to:
  /// **'Drag to move page {number}'**
  String scan_move(int number);

  /// Shown when a scan has the most pages allowed.
  ///
  /// In en, this message translates to:
  /// **'You can scan up to {count} pages.'**
  String scan_maxPages(int count);

  /// E-ATT-401: the file is over the size limit (PD-10).
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 50 MB.'**
  String get attachError_tooLarge;

  /// EC-ATT-06: the image can't be processed on this phone.
  ///
  /// In en, this message translates to:
  /// **'This image is too large to process.'**
  String get attachError_imageTooLarge;

  /// E-ATT-402: not a JPEG, PNG, WebP or PDF (PD-10, EC-ATT-04).
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported. Please use JPEG or PNG images, or a PDF.'**
  String get attachError_unsupported;

  /// E-ATT-403: the file could not be read (EC-ATT-02).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the file.'**
  String get attachError_readFailed;

  /// EC-ATT-01: the camera could not be opened.
  ///
  /// In en, this message translates to:
  /// **'No camera app available. You can still choose a photo or a file.'**
  String get attachError_noCamera;

  /// Title of the attachments strip on a record form.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachStrip_title;

  /// Button that opens the menu of attachment sources.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get attachStrip_add;

  /// Add menu: open the camera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get attachStrip_takePhoto;

  /// Add menu: open the photo picker.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get attachStrip_chooseImage;

  /// Add menu: open the file picker.
  ///
  /// In en, this message translates to:
  /// **'Choose PDF'**
  String get attachStrip_choosePdf;

  /// Add menu: take several photos and save them as one PDF.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get attachStrip_scanDocument;

  /// Add menu on medicine forms: photograph a medicine strip (D-22).
  ///
  /// In en, this message translates to:
  /// **'Scan medicine'**
  String get attachStrip_scanMedicine;

  /// Screen-reader label of an attachment thumbnail.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String attachStrip_open(String name);

  /// Tooltip of the remove button of an attachment thumbnail.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String attachStrip_remove(String name);

  /// Shown instead of a page or image that can't be displayed, for example a password-protected PDF. The file is kept (02 §10).
  ///
  /// In en, this message translates to:
  /// **'Preview not available'**
  String get viewer_unavailable;

  /// Shown in the attachment viewer instead of a page of a password-protected PDF (02 §10, Q-63). A damaged PDF keeps viewer_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This PDF is password-protected.'**
  String get viewer_protectedPdf;

  /// Button under viewer_protectedPdf: hands the PDF to the phone's own PDF viewer, which asks for the password (Q-63).
  ///
  /// In en, this message translates to:
  /// **'Open in another app'**
  String get viewer_openInOtherApp;

  /// Shown when [Open in another app] finds no app that opens PDFs (Q-63).
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open PDFs.'**
  String get viewer_noPdfApp;

  /// Shown when the file data is missing, for example after a backup without attachments was restored.
  ///
  /// In en, this message translates to:
  /// **'Attachment not available'**
  String get viewer_notAvailable;

  /// Tooltip of the rename button in the attachment viewer.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get viewer_rename;

  /// Tooltip of the delete button in the attachment viewer.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get viewer_delete;

  /// Question of the delete dialog of the attachment viewer (02 §10).
  ///
  /// In en, this message translates to:
  /// **'Delete this attachment for good? It is not moved to Recently deleted.'**
  String get viewer_deleteMessage;

  /// The destructive button of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get viewer_deleteConfirm;

  /// Title of the rename dialog.
  ///
  /// In en, this message translates to:
  /// **'Rename attachment'**
  String get viewer_renameTitle;

  /// Label of the file name field in the rename dialog.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get viewer_renameField;

  /// Confirms the new file name.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get viewer_renameSave;

  /// Closes the rename dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get viewer_renameCancel;

  /// Screen-reader label of one page of a PDF in the viewer.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {total}'**
  String viewer_pageOf(int number, int total);

  /// Screen-reader label and tooltip of the label button of an attachment; it opens the label menu.
  ///
  /// In en, this message translates to:
  /// **'Label: {label}'**
  String attachStrip_label(String label);

  /// Shown when a record has the most attachments allowed (EC-ATT-09).
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {count} files to one record.'**
  String attachStrip_limit(int count);

  /// Label of the hospital field in the doctor visit form (a label drop-down, PD-13).
  ///
  /// In en, this message translates to:
  /// **'Hospital or clinic'**
  String get visitForm_hospitalLabel;

  /// Label of the doctor field in the doctor visit form (a label drop-down, PD-13).
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get visitForm_doctorLabel;

  /// Hint on the empty visit list.
  ///
  /// In en, this message translates to:
  /// **'No doctor visits yet.'**
  String get visits_empty;

  /// Primary button on the empty visit list.
  ///
  /// In en, this message translates to:
  /// **'Add a doctor visit'**
  String get visits_add;

  /// Tooltip of the + button on the visit list.
  ///
  /// In en, this message translates to:
  /// **'Add doctor visit'**
  String get visits_addTooltip;

  /// Title of a visit with nothing filled in (D-40).
  ///
  /// In en, this message translates to:
  /// **'Doctor visit (not specified)'**
  String get visit_notSpecified;

  /// Visit reason type (PD-05).
  ///
  /// In en, this message translates to:
  /// **'General check-up'**
  String get visit_reasonGeneral;

  /// Visit reason type (PD-05).
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get visit_reasonSymptoms;

  /// Visit reason type (PD-05).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get visit_reasonOther;

  /// App bar title of the new visit form.
  ///
  /// In en, this message translates to:
  /// **'New doctor visit'**
  String get visitForm_titleNew;

  /// App bar title of the edit visit form.
  ///
  /// In en, this message translates to:
  /// **'Edit doctor visit'**
  String get visitForm_titleEdit;

  /// Save button of the visit form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get visitForm_save;

  /// Heading of the reason type choice.
  ///
  /// In en, this message translates to:
  /// **'Reason for the visit'**
  String get visitForm_reasonTypeLabel;

  /// Label of the reason description field.
  ///
  /// In en, this message translates to:
  /// **'What prompted the visit'**
  String get visitForm_reasonTextLabel;

  /// Hint of the reason description field.
  ///
  /// In en, this message translates to:
  /// **'What prompted the visit, in your own words'**
  String get visitForm_reasonTextHint;

  /// Label of the visit start time field.
  ///
  /// In en, this message translates to:
  /// **'Visit start'**
  String get visitForm_startLabel;

  /// Label of the visit end time field.
  ///
  /// In en, this message translates to:
  /// **'Visit end'**
  String get visitForm_endLabel;

  /// Label of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get visitForm_notesLabel;

  /// App bar title of the visit detail screen.
  ///
  /// In en, this message translates to:
  /// **'Doctor visit'**
  String get visitDetail_title;

  /// Edit button on the visit detail screen.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get visitDetail_edit;

  /// Delete button on the visit detail screen.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get visitDetail_delete;

  /// Shown when a visit cannot be found.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get visitDetail_missing;

  /// Snackbar after deleting a visit.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently deleted.'**
  String get visitDetail_deleted;

  /// Heading of the medicines linked to the visit.
  ///
  /// In en, this message translates to:
  /// **'Medicines prescribed'**
  String get visitDetail_medicines;

  /// Shown when no medicine was prescribed at the visit.
  ///
  /// In en, this message translates to:
  /// **'No medicines linked to this visit.'**
  String get visitDetail_noMedicines;

  /// Name of a linked medicine without a name.
  ///
  /// In en, this message translates to:
  /// **'Unnamed medicine'**
  String get visitDetail_unnamedMedicine;

  /// Heading of the visit's attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get visitDetail_attachments;

  /// Error under a text field that is over its limit.
  ///
  /// In en, this message translates to:
  /// **'This text is too long.'**
  String get recordError_tooLong;

  /// Error when a record has more than 20 attachments.
  ///
  /// In en, this message translates to:
  /// **'Too many attachments.'**
  String get recordError_tooMany;

  /// Error for a value that is not allowed.
  ///
  /// In en, this message translates to:
  /// **'This value isn\'t valid.'**
  String get recordError_invalid;

  /// Attachment label.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get attachLabel_report;

  /// Attachment label.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get attachLabel_prescription;

  /// Attachment label.
  ///
  /// In en, this message translates to:
  /// **'Medicine strip'**
  String get attachLabel_medicineStrip;

  /// Attachment label.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get attachLabel_photo;

  /// Attachment label.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get attachLabel_other;

  /// Tab of the medicine list: the courses.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicines_tabMedicines;

  /// Tab of the medicine list: the dose log.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get medicines_tabDoses;

  /// Tooltip of the + button on the Medicines tab.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get medicines_addTooltip;

  /// Hint of an empty medicine list.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet.'**
  String get medicines_empty;

  /// Button of an empty medicine list.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get medicines_add;

  /// Title of a medicine without a name (D-40).
  ///
  /// In en, this message translates to:
  /// **'Unnamed medicine'**
  String get medicine_unnamed;

  /// Medicine status.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get medicine_statusActive;

  /// Medicine status.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get medicine_statusStopped;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get medicine_formTablet;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get medicine_formCapsule;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Syrup'**
  String get medicine_formSyrup;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get medicine_formInjection;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Drops'**
  String get medicine_formDrops;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Inhaler'**
  String get medicine_formInhaler;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Cream/Ointment'**
  String get medicine_formCreamOintment;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Powder'**
  String get medicine_formPowder;

  /// Medicine form (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get medicine_formOther;

  /// Food relation (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Before food'**
  String get medicine_foodBefore;

  /// Food relation (PD-06).
  ///
  /// In en, this message translates to:
  /// **'After food'**
  String get medicine_foodAfter;

  /// Food relation (PD-06).
  ///
  /// In en, this message translates to:
  /// **'Empty stomach'**
  String get medicine_foodEmptyStomach;

  /// Food relation (PD-06).
  ///
  /// In en, this message translates to:
  /// **'No instruction'**
  String get medicine_foodNoInstruction;

  /// Title of the new-medicine form.
  ///
  /// In en, this message translates to:
  /// **'New medicine'**
  String get medicineForm_titleNew;

  /// Title of the edit-medicine form.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine'**
  String get medicineForm_titleEdit;

  /// Save button of the medicine form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get medicineForm_save;

  /// Label of the medicine name field.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medicineForm_nameLabel;

  /// Hint of the medicine name field.
  ///
  /// In en, this message translates to:
  /// **'As written on the strip'**
  String get medicineForm_nameHint;

  /// Label of the strength field, e.g. 650 mg.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get medicineForm_strengthLabel;

  /// Label of the medicine form chips.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get medicineForm_formLabel;

  /// Label of the amount per dose field, e.g. 1 tablet.
  ///
  /// In en, this message translates to:
  /// **'Amount per dose'**
  String get medicineForm_doseAmountLabel;

  /// Label of the prescribed choice.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by a doctor?'**
  String get medicineForm_prescribedLabel;

  /// Choice chip.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get medicineForm_yes;

  /// Choice chip.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get medicineForm_no;

  /// Label of the doctor visit picker.
  ///
  /// In en, this message translates to:
  /// **'Prescribed at visit'**
  String get medicineForm_visitLabel;

  /// Entry of the visit picker for no visit.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get medicineForm_visitNone;

  /// Label of the course start date.
  ///
  /// In en, this message translates to:
  /// **'Course start date'**
  String get medicineForm_courseStartLabel;

  /// Label of the course end date.
  ///
  /// In en, this message translates to:
  /// **'Course end date'**
  String get medicineForm_courseEndLabel;

  /// Shown for a course date that is not set.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get medicineForm_dateNotSet;

  /// Tooltip of the button that clears a course date.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get medicineForm_clearDate;

  /// Label of the status chips.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get medicineForm_statusLabel;

  /// Heading of the schedule editor.
  ///
  /// In en, this message translates to:
  /// **'Daily dose times'**
  String get medicineForm_scheduleHeading;

  /// Hint under the schedule heading.
  ///
  /// In en, this message translates to:
  /// **'When the doctor asked you to take it'**
  String get medicineForm_scheduleHint;

  /// Button that adds a schedule time.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get medicineForm_scheduleAdd;

  /// Tooltip of the button that removes a schedule time.
  ///
  /// In en, this message translates to:
  /// **'Remove this time'**
  String get medicineForm_scheduleRemove;

  /// Schedule time mode: a time of the clock.
  ///
  /// In en, this message translates to:
  /// **'Clock time'**
  String get medicineForm_scheduleModeClock;

  /// Label of the clock time of a schedule row.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get medicineForm_scheduleClockRow;

  /// Label of the food relation of a schedule row.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get medicineForm_scheduleFood;

  /// Label of the amount override of a schedule row.
  ///
  /// In en, this message translates to:
  /// **'Amount (optional)'**
  String get medicineForm_scheduleAmount;

  /// Label of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get medicineForm_notesLabel;

  /// Error when the schedule has more than 8 times.
  ///
  /// In en, this message translates to:
  /// **'Too many dose times. At most 8.'**
  String get medicineError_scheduleTooMany;

  /// Error when the course end is before its start.
  ///
  /// In en, this message translates to:
  /// **'The end date can\'t be before the start date.'**
  String get medicineError_courseEnd;

  /// Title of the medicine detail screen.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicineDetail_title;

  /// Edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get medicineDetail_edit;

  /// Delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get medicineDetail_delete;

  /// Shown for a medicine that was erased.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get medicineDetail_missing;

  /// Snackbar after a medicine was deleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently deleted.'**
  String get medicineDetail_deleted;

  /// Heading of the medicine's attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get medicineDetail_attachments;

  /// Heading of the schedule on the detail screen.
  ///
  /// In en, this message translates to:
  /// **'Daily dose times'**
  String get medicineDetail_schedule;

  /// Heading of the doses of this medicine.
  ///
  /// In en, this message translates to:
  /// **'Recent doses'**
  String get medicineDetail_recentDoses;

  /// Shown when the medicine has no doses.
  ///
  /// In en, this message translates to:
  /// **'No doses logged yet.'**
  String get medicineDetail_noDoses;

  /// Label of the visit a medicine was prescribed at.
  ///
  /// In en, this message translates to:
  /// **'Prescribed at'**
  String get medicineDetail_prescribedAt;

  /// Label of the course dates.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get medicineDetail_period;

  /// Button in the Medicines prescribed section of the visit form: saves the visit, then opens the medicine form linked to it (Q-44).
  ///
  /// In en, this message translates to:
  /// **'Save and add medicine'**
  String get visitForm_saveAndAddMedicine;

  /// Button on the visit detail that opens the medicine form with the visit linked (PD-29).
  ///
  /// In en, this message translates to:
  /// **'+ Add medicine from this visit'**
  String get visitDetail_addMedicine;

  /// Shown for a link to a doctor visit that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'A visit in Recently deleted'**
  String get link_visitInBin;

  /// Shown on the detail screen of a visit that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'This record is in Recently deleted.'**
  String get visitDetail_inBin;

  /// Title of a dose with nothing filled in (D-40).
  ///
  /// In en, this message translates to:
  /// **'Took medicine (not specified)'**
  String get dose_notSpecified;

  /// A dose item with no medicine picked (EC-MED-10, Q-44); never shown as deleted.
  ///
  /// In en, this message translates to:
  /// **'Medicine not specified'**
  String get dose_medicineNotSpecified;

  /// Hint of an empty dose list.
  ///
  /// In en, this message translates to:
  /// **'No doses logged yet.'**
  String get doses_empty;

  /// Button of an empty dose list.
  ///
  /// In en, this message translates to:
  /// **'Log a dose'**
  String get doses_add;

  /// Tooltip of the + button on the Doses tab.
  ///
  /// In en, this message translates to:
  /// **'Log a dose'**
  String get doses_addTooltip;

  /// Title of the new-dose form.
  ///
  /// In en, this message translates to:
  /// **'New medicine dose'**
  String get doseForm_titleNew;

  /// Title of the edit-dose form.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine dose'**
  String get doseForm_titleEdit;

  /// Save button of the dose form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get doseForm_save;

  /// Label of the dose time.
  ///
  /// In en, this message translates to:
  /// **'Time taken'**
  String get doseForm_timeLabel;

  /// Heading of the list of medicines in a dose.
  ///
  /// In en, this message translates to:
  /// **'Medicines taken'**
  String get doseForm_itemsHeading;

  /// Label of the medicine picker of a dose item.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get doseForm_itemMedicine;

  /// Entry of the medicine picker for no medicine.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get doseForm_itemNone;

  /// Label of the amount of a dose item.
  ///
  /// In en, this message translates to:
  /// **'Amount taken'**
  String get doseForm_itemAmount;

  /// Label of the actual food relation of a dose item.
  ///
  /// In en, this message translates to:
  /// **'How it was taken'**
  String get doseForm_itemFood;

  /// Checkbox: this item was taken instead of a prescribed medicine.
  ///
  /// In en, this message translates to:
  /// **'This is a substitute'**
  String get doseForm_itemSubstitute;

  /// Tooltip of the button that removes a dose item.
  ///
  /// In en, this message translates to:
  /// **'Remove this medicine'**
  String get doseForm_itemRemove;

  /// Button that adds a dose item.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get doseForm_addItem;

  /// Button that opens the quick form for a new medicine.
  ///
  /// In en, this message translates to:
  /// **'New medicine'**
  String get doseForm_newMedicine;

  /// Title of the quick form for a new medicine.
  ///
  /// In en, this message translates to:
  /// **'New medicine'**
  String get doseForm_newMedicineTitle;

  /// Button that saves the quick medicine form.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get doseForm_newMedicineAdd;

  /// Button that closes the quick medicine form.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get doseForm_newMedicineCancel;

  /// Heading of the "Instead of" medicines of a substitute item (Q-44).
  ///
  /// In en, this message translates to:
  /// **'Instead of'**
  String get doseForm_replacedHeading;

  /// Label of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get doseForm_notesLabel;

  /// Error when a medicine is both a substitute and replaced (EC-MED-04).
  ///
  /// In en, this message translates to:
  /// **'A medicine can\'t replace itself.'**
  String get doseError_selfReplace;

  /// Error when a dose has more than 10 items.
  ///
  /// In en, this message translates to:
  /// **'Too many medicines. At most 10.'**
  String get doseError_tooManyItems;

  /// Error when a dose replaces more than 10 medicines.
  ///
  /// In en, this message translates to:
  /// **'Too many replaced medicines. At most 10.'**
  String get doseError_tooManyReplaced;

  /// Error when a dose item's amount is over its limit.
  ///
  /// In en, this message translates to:
  /// **'An amount is too long.'**
  String get doseError_amountTooLong;

  /// Title of the dose detail screen.
  ///
  /// In en, this message translates to:
  /// **'Medicine dose'**
  String get doseDetail_title;

  /// Edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get doseDetail_edit;

  /// Delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get doseDetail_delete;

  /// Shown for a dose that was erased.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get doseDetail_missing;

  /// Snackbar after a dose was deleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently deleted.'**
  String get doseDetail_deleted;

  /// Shown on the detail screen of a dose that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'This record is in Recently deleted.'**
  String get doseDetail_inBin;

  /// Heading of the dose's attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get doseDetail_attachments;

  /// Heading of the medicines of a dose.
  ///
  /// In en, this message translates to:
  /// **'Medicines taken'**
  String get doseDetail_items;

  /// Mark after a dose item that was taken as a substitute.
  ///
  /// In en, this message translates to:
  /// **'substitute'**
  String get dose_substituteMark;

  /// Shown for a link to a medicine that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'A medicine in Recently deleted'**
  String get link_medicineInBin;

  /// Button on the medicine detail that opens a new dose with this medicine and the current time.
  ///
  /// In en, this message translates to:
  /// **'Log a dose now'**
  String get medicineDetail_logDose;

  /// A doctor's food instruction with a clock time, e.g. "after food (~8:00 AM)".
  ///
  /// In en, this message translates to:
  /// **'{relation} (~{time})'**
  String dose_instruction(String relation, String time);

  /// A doctor's food instruction with a time of day, e.g. "before food (night)".
  ///
  /// In en, this message translates to:
  /// **'{relation} ({bucket})'**
  String dose_instructionBucket(String relation, String bucket);

  /// Non-blocking warning under a dose item (PD-28).
  ///
  /// In en, this message translates to:
  /// **'⚠ {name}: doctor\'s instruction: {instructions}'**
  String dose_warning(String name, String instructions);

  /// Part of a dose line that lists the replaced medicines (D-23).
  ///
  /// In en, this message translates to:
  /// **'instead of: {names}'**
  String dose_insteadOf(String names);

  /// Name of a medicine that was erased since the dose was saved (EC-MED-02).
  ///
  /// In en, this message translates to:
  /// **'{name} (deleted)'**
  String dose_deletedName(String name);

  /// Shown on the detail screen of a medicine that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'This record is in Recently deleted.'**
  String get medicineDetail_inBin;

  /// Name of a medicine that is in Recently deleted, on a dose (EC-MED-03).
  ///
  /// In en, this message translates to:
  /// **'{name} (in Recently deleted)'**
  String dose_inBinName(String name);

  /// Food category (PD-07).
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get food_categoryMeal;

  /// Food category (PD-07).
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get food_categorySnack;

  /// Food category (PD-07).
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get food_categoryDrink;

  /// Food category (PD-07).
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get food_categoryWater;

  /// Title of a food or drink entry with nothing filled in (D-40).
  ///
  /// In en, this message translates to:
  /// **'Food/drink (not specified)'**
  String get food_notSpecified;

  /// Hint on the empty food list.
  ///
  /// In en, this message translates to:
  /// **'No food or drink logged yet.'**
  String get food_empty;

  /// Primary button on the empty food list.
  ///
  /// In en, this message translates to:
  /// **'Add food or drink'**
  String get food_add;

  /// Tooltip of the + button on the food list.
  ///
  /// In en, this message translates to:
  /// **'Add food or drink'**
  String get food_addTooltip;

  /// App bar title of the new food form.
  ///
  /// In en, this message translates to:
  /// **'New food or drink'**
  String get foodForm_titleNew;

  /// App bar title of the edit food form.
  ///
  /// In en, this message translates to:
  /// **'Edit food or drink'**
  String get foodForm_titleEdit;

  /// Save button of the food form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get foodForm_save;

  /// Heading of the food category choice.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get foodForm_categoryLabel;

  /// Label of the field for what was eaten or drunk.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get foodForm_descriptionLabel;

  /// Hint of the food description field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 rotis, dal'**
  String get foodForm_descriptionHint;

  /// Label of the quantity field.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get foodForm_quantityLabel;

  /// Hint of the quantity field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1 bowl, 250 ml'**
  String get foodForm_quantityHint;

  /// Label of the food time field (the start).
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get foodForm_startLabel;

  /// Label of the food end time field.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get foodForm_endLabel;

  /// Label of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get foodForm_notesLabel;

  /// App bar title of the food detail screen.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get foodDetail_title;

  /// Edit button on the food detail screen.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get foodDetail_edit;

  /// Delete button on the food detail screen.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get foodDetail_delete;

  /// Shown when a food entry cannot be found.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get foodDetail_missing;

  /// Snackbar after deleting a food entry.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently deleted.'**
  String get foodDetail_deleted;

  /// Heading of the food entry's attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get foodDetail_attachments;

  /// Shown on the detail screen of a food entry that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'This record is in Recently deleted.'**
  String get foodDetail_inBin;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get activity_typeWakeUp;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get activity_typeSleep;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get activity_typeWalk;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get activity_typeRun;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get activity_typeExercise;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get activity_typeYoga;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Sitting'**
  String get activity_typeSitting;

  /// Activity type (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get activity_typeBathroom;

  /// Activity type with a custom name (PD-08).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get activity_typeOther;

  /// Title of an activity with nothing filled in (D-40).
  ///
  /// In en, this message translates to:
  /// **'Activity (not specified)'**
  String get activity_notSpecified;

  /// Title of an Other activity without a custom name.
  ///
  /// In en, this message translates to:
  /// **'Other activity'**
  String get activity_otherNoName;

  /// Status of an activity whose timer is running.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get activity_ongoing;

  /// Hint on the empty activity list.
  ///
  /// In en, this message translates to:
  /// **'No activities logged yet.'**
  String get activities_empty;

  /// Primary button on the empty activity list.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get activities_add;

  /// Tooltip of the + button on the activity list.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get activities_addTooltip;

  /// App bar title of the new activity form.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get activityForm_titleNew;

  /// App bar title of the edit activity form.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get activityForm_titleEdit;

  /// Save button of the activity form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get activityForm_save;

  /// Heading of the activity type choice.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityForm_typeLabel;

  /// Label of the custom name field of an Other activity.
  ///
  /// In en, this message translates to:
  /// **'Name of the activity'**
  String get activityForm_customNameLabel;

  /// Label of the activity start time field.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get activityForm_startLabel;

  /// Label of the activity end time field.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get activityForm_endLabel;

  /// Label of the notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get activityForm_notesLabel;

  /// App bar title of the activity detail screen.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityDetail_title;

  /// Edit button on the activity detail screen.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get activityDetail_edit;

  /// Delete button on the activity detail screen.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get activityDetail_delete;

  /// Shown when an activity cannot be found.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get activityDetail_missing;

  /// Snackbar after deleting an activity.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently deleted.'**
  String get activityDetail_deleted;

  /// Heading of the activity status on the detail screen.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get activityDetail_status;

  /// Heading of the activity's attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get activityDetail_attachments;

  /// Shown on the detail screen of an activity that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'This record is in Recently deleted.'**
  String get activityDetail_inBin;

  /// Name of a running symptom timer without a description.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get timer_symptom;

  /// Running timer banner, e.g. Run · started ~6:02 AM IST · 0:34.
  ///
  /// In en, this message translates to:
  /// **'{title} · started {start} · {elapsed}'**
  String timer_bannerLine(String title, String start, String elapsed);

  /// Stop button of the running timer banner.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get timer_stop;

  /// Stop button of a timer that has run for more than 6 hours (PD-18).
  ///
  /// In en, this message translates to:
  /// **'Stop now'**
  String get timer_stopNow;

  /// Shown on a timer that has run for more than 6 hours (PD-18).
  ///
  /// In en, this message translates to:
  /// **'Still going?'**
  String get timer_stillGoing;

  /// Button that asks for an approximate end time of a long-running timer.
  ///
  /// In en, this message translates to:
  /// **'Set end time…'**
  String get timer_setEnd;

  /// Title of the set-end-time dialog.
  ///
  /// In en, this message translates to:
  /// **'Set end time'**
  String get timer_setEndTitle;

  /// Save button of the set-end-time dialog.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get timer_setEndSave;

  /// Cancel button of the set-end-time dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get timer_cancel;

  /// Label of the end time field in the set-end-time dialog.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get timer_endLabel;

  /// Title of the dialog shown when Starting now is chosen on a saved activity (Q-47).
  ///
  /// In en, this message translates to:
  /// **'Start a timer now?'**
  String get activityTimer_startTitle;

  /// Says what Save replaces (Q-47).
  ///
  /// In en, this message translates to:
  /// **'This replaces the saved start {start} and end {end} when you save.'**
  String activityTimer_replaceBoth(String start, String end);

  /// Says what Save replaces (Q-47).
  ///
  /// In en, this message translates to:
  /// **'This replaces the saved start {start} when you save.'**
  String activityTimer_replaceStart(String start);

  /// Says what Save replaces (Q-47).
  ///
  /// In en, this message translates to:
  /// **'This replaces the saved end {end} when you save.'**
  String activityTimer_replaceEnd(String end);

  /// Confirm button of the Start a timer now dialog.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get activityTimer_startButton;

  /// Cancel button of the Starting now dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get activityTimer_cancel;

  /// Stops this activity and starts a new one on Save.
  ///
  /// In en, this message translates to:
  /// **'Stop it and start new'**
  String get activityTimer_stopAndStartNew;

  /// Sets the start to now; the activity keeps running.
  ///
  /// In en, this message translates to:
  /// **'Start over from now'**
  String get activityTimer_startOver;

  /// Stop button of a running timer, e.g. Stop Run.
  ///
  /// In en, this message translates to:
  /// **'Stop {name}'**
  String timer_stopNamed(String name);

  /// Restart button of a running timer, e.g. Restart Run.
  ///
  /// In en, this message translates to:
  /// **'Restart {name}'**
  String timer_restartNamed(String name);

  /// Title of the Restart dialog.
  ///
  /// In en, this message translates to:
  /// **'Restart {name}?'**
  String timer_restartTitle(String name);

  /// Home pop-up after a timer was started (Q-49).
  ///
  /// In en, this message translates to:
  /// **'Timer started: {title} · {time}'**
  String timer_popupStarted(String title, String time);

  /// Home pop-up after a timer was stopped (Q-49).
  ///
  /// In en, this message translates to:
  /// **'Timer stopped: {title} · {start} – {end}'**
  String timer_popupStopped(String title, String start, String end);

  /// Home pop-up after a timer was restarted (Q-49).
  ///
  /// In en, this message translates to:
  /// **'Timer restarted: {title} · {time}'**
  String timer_popupRestarted(String title, String time);

  /// OK button of the home pop-ups.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get timer_ok;

  /// Shown when a second timer of the same activity kind is started (Q-49).
  ///
  /// In en, this message translates to:
  /// **'A {name} timer is already running.'**
  String activity_alreadyRunning(String name);

  /// Shown when an activity would duplicate another one exactly (Q-49).
  ///
  /// In en, this message translates to:
  /// **'A {name} with the same start and end is already saved.'**
  String activity_duplicate(String name);

  /// Opens the activity that is already running.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get activity_openIt;

  /// Main line of a symptom with no description (D-40).
  ///
  /// In en, this message translates to:
  /// **'Symptom (not described)'**
  String get symptom_notSpecified;

  /// Status of a symptom whose timer is running.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get symptom_ongoing;

  /// Status of a symptom that went away, e.g. Gone ~4:30 PM IST.
  ///
  /// In en, this message translates to:
  /// **'Gone {time}'**
  String symptom_gone(String time);

  /// Status of a symptom with no end time.
  ///
  /// In en, this message translates to:
  /// **'No end time'**
  String get symptom_noEnd;

  /// Hint of the empty symptom list.
  ///
  /// In en, this message translates to:
  /// **'No symptoms logged yet.'**
  String get symptoms_empty;

  /// Primary button of the empty symptom list.
  ///
  /// In en, this message translates to:
  /// **'Add symptom'**
  String get symptoms_add;

  /// Tooltip of the add button of the symptom list.
  ///
  /// In en, this message translates to:
  /// **'Add symptom'**
  String get symptoms_addTooltip;

  /// Title of the new symptom form.
  ///
  /// In en, this message translates to:
  /// **'New symptom'**
  String get symptomForm_titleNew;

  /// Title of the edit symptom form.
  ///
  /// In en, this message translates to:
  /// **'Edit symptom'**
  String get symptomForm_titleEdit;

  /// Save button of the symptom form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get symptomForm_save;

  /// Label of the symptom description field.
  ///
  /// In en, this message translates to:
  /// **'What did you notice?'**
  String get symptomForm_descriptionLabel;

  /// Label of the body area field.
  ///
  /// In en, this message translates to:
  /// **'Where on the body'**
  String get symptomForm_bodyAreaLabel;

  /// Label of the severity field.
  ///
  /// In en, this message translates to:
  /// **'Severity (1–10)'**
  String get symptomForm_severityLabel;

  /// Severity choice for no severity.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get symptomForm_severityNotSet;

  /// Label of the symptom start time.
  ///
  /// In en, this message translates to:
  /// **'Noticed at'**
  String get symptomForm_startLabel;

  /// Label of the symptom end time.
  ///
  /// In en, this message translates to:
  /// **'Went away at'**
  String get symptomForm_endLabel;

  /// Hint under the end time.
  ///
  /// In en, this message translates to:
  /// **'Around what time did you notice it was gone? Blank means still there or unknown.'**
  String get symptomForm_endHint;

  /// Label of the symptom notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get symptomForm_notesLabel;

  /// Heading of the remedies list.
  ///
  /// In en, this message translates to:
  /// **'Remedies taken'**
  String get symptomForm_remediesHeading;

  /// Hint under the remedies heading.
  ///
  /// In en, this message translates to:
  /// **'Did you do anything to feel better?'**
  String get symptomForm_remediesHint;

  /// Heading of the relief list.
  ///
  /// In en, this message translates to:
  /// **'Relief noticed'**
  String get symptomForm_reliefHeading;

  /// Hint under the relief heading.
  ///
  /// In en, this message translates to:
  /// **'Did you feel any relief?'**
  String get symptomForm_reliefHint;

  /// Button that adds a custom section.
  ///
  /// In en, this message translates to:
  /// **'+ Add a section'**
  String get symptomForm_addSection;

  /// Label of a custom section name.
  ///
  /// In en, this message translates to:
  /// **'Section name'**
  String get symptomForm_sectionNameLabel;

  /// Tooltip of the remove-section button.
  ///
  /// In en, this message translates to:
  /// **'Remove this section'**
  String get symptomForm_removeSection;

  /// Tooltip of the + button of an entry list.
  ///
  /// In en, this message translates to:
  /// **'Add an entry'**
  String get entryList_add;

  /// Tooltip of the remove icon of an entry row.
  ///
  /// In en, this message translates to:
  /// **'Remove this entry'**
  String get entryList_remove;

  /// Label of the text of an entry row.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get entryList_textLabel;

  /// Label of the time of an entry row.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get entryList_timeLabel;

  /// Title of the symptom detail screen.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get symptomDetail_title;

  /// Edit button of the symptom detail screen.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get symptomDetail_edit;

  /// Delete button of the symptom detail screen.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get symptomDetail_delete;

  /// Shown when a symptom cannot be found.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get symptomDetail_missing;

  /// Snackbar after deleting a symptom.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently deleted.'**
  String get symptomDetail_deleted;

  /// Heading of the symptom status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get symptomDetail_status;

  /// Heading of the symptom's attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get symptomDetail_attachments;

  /// Shown on the detail of a symptom in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'This record is in Recently deleted.'**
  String get symptomDetail_inBin;

  /// Stop button of a running symptom (Q-51).
  ///
  /// In en, this message translates to:
  /// **'It went away now'**
  String get timer_wentAway;

  /// Home pop-up after a symptom timer was stopped (Q-51).
  ///
  /// In en, this message translates to:
  /// **'Went away: {title} · {start} – {end}'**
  String timer_popupWentAway(String title, String start, String end);

  /// Home pop-up after a symptom timer was restarted (Q-51).
  ///
  /// In en, this message translates to:
  /// **'Symptom restarted: {title} · {time}'**
  String timer_popupSymptomRestarted(String title, String time);

  /// Heading of the symptom picker of the visit form (PD-29).
  ///
  /// In en, this message translates to:
  /// **'Linked symptoms'**
  String get visitForm_linkedSymptomsHeading;

  /// Shown in the visit form when the profile has no symptom records.
  ///
  /// In en, this message translates to:
  /// **'No symptoms to link yet.'**
  String get visitForm_noSymptoms;

  /// Heading of the linked symptoms on the visit detail screen.
  ///
  /// In en, this message translates to:
  /// **'Linked symptoms'**
  String get visitDetail_linkedSymptoms;

  /// Shown for a link to a symptom that is in Recently deleted (Q-42).
  ///
  /// In en, this message translates to:
  /// **'A symptom in Recently deleted'**
  String get link_symptomInBin;

  /// Title of the name dialog after Symptom started now (Q-52).
  ///
  /// In en, this message translates to:
  /// **'Symptom started · {time}'**
  String symptomName_title(String time);

  /// Button that leaves the symptom unnamed.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get symptomName_skip;

  /// Button that saves the typed name.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get symptomName_save;

  /// Header of the timeline: the zone its times are shown in (PD-19).
  ///
  /// In en, this message translates to:
  /// **'Times shown in {zone}'**
  String timeline_timesShownIn(String zone);

  /// Label of the start-date button on the timeline.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get timeline_startDate;

  /// Length choice of the timeline (D-24).
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get timeline_length1;

  /// Length choice of the timeline (D-24).
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get timeline_length7;

  /// Length choice of the timeline (D-24).
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get timeline_length30;

  /// Shown under a day of the timeline that has no entries.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded'**
  String get timeline_nothingRecorded;

  /// Shown when loading the timeline fails.
  ///
  /// In en, this message translates to:
  /// **'The timeline could not be loaded.'**
  String get timeline_loadFailed;

  /// Type label of a doctor visit on a timeline line.
  ///
  /// In en, this message translates to:
  /// **'Doctor visit'**
  String get timeline_visitLabel;

  /// Type label of a medicine dose on a timeline line.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get timeline_medicinesLabel;

  /// Type label of a food or drink entry on a timeline line.
  ///
  /// In en, this message translates to:
  /// **'Food/drink'**
  String get timeline_foodLabel;

  /// Type label of an activity on a timeline line.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get timeline_activityLabel;

  /// Type label of a symptom on a timeline line.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get timeline_symptomLabel;

  /// Type label of a remedy entry of a symptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom remedy'**
  String get timeline_remedyLabel;

  /// Type label of a relief entry of a symptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom relief'**
  String get timeline_reliefLabel;

  /// In front of a record that began on an earlier day.
  ///
  /// In en, this message translates to:
  /// **'(continued)'**
  String get timeline_continued;

  /// A timer that is still running.
  ///
  /// In en, this message translates to:
  /// **'ongoing'**
  String get timeline_ongoing;

  /// After a record that has only an end time.
  ///
  /// In en, this message translates to:
  /// **'(start not recorded)'**
  String get timeline_startNotRecorded;

  /// End of a record that finishes the same day.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String timeline_until(String time);

  /// End of a record that finishes the next day.
  ///
  /// In en, this message translates to:
  /// **'→ next day {time}'**
  String timeline_untilNextDay(String time);

  /// End of a record that finishes two or more days later; the time carries its date.
  ///
  /// In en, this message translates to:
  /// **'→ {time}'**
  String timeline_untilLater(String time);

  /// A substitute dose item with no Instead of medicine.
  ///
  /// In en, this message translates to:
  /// **'substitute'**
  String get timeline_doseSubstitute;

  /// The name of a symptom the user did not describe, in a sentence.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get timeline_symptomPlainName;

  /// The end line of a symptom.
  ///
  /// In en, this message translates to:
  /// **'{name} went away'**
  String timeline_symptomWentAway(String name);

  /// Which symptom a remedy, relief or section entry belongs to.
  ///
  /// In en, this message translates to:
  /// **'(for: {name})'**
  String timeline_symptomFor(String name);

  /// Severity of a symptom on its timeline line.
  ///
  /// In en, this message translates to:
  /// **'severity {severity}'**
  String timeline_symptomSeverity(int severity);

  /// Name of a custom symptom section left unnamed.
  ///
  /// In en, this message translates to:
  /// **'Untitled section'**
  String get timeline_untitledSection;

  /// A timed symptom entry that has only a time.
  ///
  /// In en, this message translates to:
  /// **'(no description)'**
  String get timeline_entryNoText;

  /// Heading of untimed remedy entries inside a symptom line.
  ///
  /// In en, this message translates to:
  /// **'Remedies'**
  String get timeline_remediesHeading;

  /// Heading of untimed relief entries inside a symptom line.
  ///
  /// In en, this message translates to:
  /// **'Relief'**
  String get timeline_reliefHeading;

  /// Heading above today's entries on the Today tab (F-19).
  ///
  /// In en, this message translates to:
  /// **'Today\'s entries'**
  String get today_entriesHeading;

  /// Checkbox: put the day-by-day timeline into the PDF (Q-55).
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get export_timeline;

  /// Checkbox on the export screen (D-26, PD-20).
  ///
  /// In en, this message translates to:
  /// **'Include attachments'**
  String get export_includeAttachments;

  /// Shown while no category is ticked (Q-55).
  ///
  /// In en, this message translates to:
  /// **'Choose at least one thing to export.'**
  String get export_chooseSomething;

  /// Button that makes the PDF.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get export_create;

  /// Progress stage 1 (Q-61).
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get export_stagePlanning;

  /// Progress stage 2, only with attachments (Q-61).
  ///
  /// In en, this message translates to:
  /// **'Preparing attachments'**
  String get export_stageAttachments;

  /// Progress stage 3 (Q-61).
  ///
  /// In en, this message translates to:
  /// **'Preparing text images'**
  String get export_stageTextImages;

  /// Progress stage 4 (Q-61).
  ///
  /// In en, this message translates to:
  /// **'Building PDF'**
  String get export_stageBuilding;

  /// Warning above 100 MB of attachments (Q-57).
  ///
  /// In en, this message translates to:
  /// **'This PDF may be about {size} MB, which can be too large for some phones.'**
  String export_large(int size);

  /// Button of the large-export dialog.
  ///
  /// In en, this message translates to:
  /// **'Create anyway'**
  String get export_createAnyway;

  /// Warning above 100 attached PDF pages (Q-64).
  ///
  /// In en, this message translates to:
  /// **'The attached PDFs have more than 100 pages, too many to include. Create the PDF without attachments?'**
  String get export_tooManyPages;

  /// Button of the page-limit dialog.
  ///
  /// In en, this message translates to:
  /// **'Create without attachments'**
  String get export_createWithoutAttachments;

  /// Dialog after the PDF was saved.
  ///
  /// In en, this message translates to:
  /// **'PDF saved.'**
  String get export_saved;

  /// Closes the saved dialog.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get export_ok;

  /// Cancel button of the export dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get export_cancel;

  /// Warning before every Save and Share (Q-61).
  ///
  /// In en, this message translates to:
  /// **'This PDF is NOT encrypted. Anyone with the file can read it.'**
  String get export_notEncrypted;

  /// Button of the not-encrypted warning.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get export_continue;

  /// Opens the system save dialog.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get export_save;

  /// Opens the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get export_share;

  /// Saving failed (Q-61, EC-EXP-05).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file.'**
  String get export_saveFailed;

  /// Sharing failed (Q-61).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the file.'**
  String get export_shareFailed;

  /// Screen-reader label of the preview.
  ///
  /// In en, this message translates to:
  /// **'Page 1 of the PDF'**
  String get export_pagePreview;

  /// E-PDF-501.
  ///
  /// In en, this message translates to:
  /// **'Too many attachments to include. Try without attachments or a shorter period.'**
  String get export_errorMemory;

  /// E-PDF-502.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF. Please keep the app open while it is being created.'**
  String get export_errorTextImages;

  /// E-PDF-503.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF. Please try again.'**
  String get export_errorUnsafeText;

  /// E-PDF-504.
  ///
  /// In en, this message translates to:
  /// **'Out of space. Clear some storage and retry.'**
  String get export_errorStorage;

  /// E-PDF-505.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF. A file may be damaged. Please try again a couple of times.'**
  String get export_errorOther;

  /// PDF timeline: end of a record that finishes the next day (Q-58).
  ///
  /// In en, this message translates to:
  /// **'until next day {time}'**
  String pdf_untilNextDay(String time);

  /// PDF timeline: end of a record that finishes two or more days later (Q-58).
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String pdf_untilLater(String time);

  /// Title of the PDF report.
  ///
  /// In en, this message translates to:
  /// **'Everkept'**
  String get pdf_title;

  /// PDF header.
  ///
  /// In en, this message translates to:
  /// **'Profile: {name}'**
  String pdf_profile(String name);

  /// PDF header.
  ///
  /// In en, this message translates to:
  /// **'Date of birth: {date}'**
  String pdf_dateOfBirth(String date);

  /// PDF header.
  ///
  /// In en, this message translates to:
  /// **'Notes for doctor: {notes}'**
  String pdf_doctorNotes(String notes);

  /// PDF header, several days.
  ///
  /// In en, this message translates to:
  /// **'Period: {from} – {to}'**
  String pdf_period(String from, String to);

  /// PDF header, one day.
  ///
  /// In en, this message translates to:
  /// **'Period: {date}'**
  String pdf_periodOneDay(String date);

  /// PDF header.
  ///
  /// In en, this message translates to:
  /// **'Included: {names}'**
  String pdf_categories(String names);

  /// PDF header.
  ///
  /// In en, this message translates to:
  /// **'Generated: {dateTime}'**
  String pdf_generated(String dateTime);

  /// PDF header (PD-19).
  ///
  /// In en, this message translates to:
  /// **'Times shown in {abbreviation} ({zone})'**
  String pdf_timesShownIn(String abbreviation, String zone);

  /// PDF header (02_FEATURES.md section 13).
  ///
  /// In en, this message translates to:
  /// **'All information was entered by the patient. Times are the patient\'s estimates. This is not a medical document.'**
  String get pdf_disclaimer;

  /// Footer of every PDF page.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages} · Generated by Everkept'**
  String pdf_footer(String page, String pages);

  /// PDF section (Q-55).
  ///
  /// In en, this message translates to:
  /// **'Medicine doses'**
  String get pdf_sectionMedicineDoses;

  /// PDF appendix heading.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get pdf_sectionAttachments;

  /// A field line of the PDF.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String pdf_field(String label, String value);

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get pdf_fieldReason;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Hospital / clinic'**
  String get pdf_fieldHospital;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get pdf_fieldDoctor;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Visit time'**
  String get pdf_fieldVisitTime;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Linked symptoms'**
  String get pdf_fieldLinkedSymptoms;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Medicines prescribed'**
  String get pdf_fieldMedicinesPrescribed;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get pdf_fieldNotes;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get pdf_fieldForm;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Amount per dose'**
  String get pdf_fieldAmountPerDose;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by a doctor'**
  String get pdf_fieldPrescribed;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Prescribed at visit'**
  String get pdf_fieldPrescribedAtVisit;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get pdf_fieldCourse;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get pdf_fieldStatus;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get pdf_fieldSchedule;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Where on the body'**
  String get pdf_fieldBodyArea;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get pdf_fieldSeverity;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Noticed at'**
  String get pdf_fieldNoticed;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Went away at'**
  String get pdf_fieldWentAway;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Remedies taken'**
  String get pdf_fieldRemedies;

  /// PDF field.
  ///
  /// In en, this message translates to:
  /// **'Relief noticed'**
  String get pdf_fieldRelief;

  /// A course's dates.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String pdf_dateRange(String from, String to);

  /// A course with a start date only.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String pdf_dateFrom(String date);

  /// A start and an end time.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String pdf_timeRange(String from, String to);

  /// Record type in a medicine course's caption (Q-55).
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get pdf_medicineRecord;

  /// Caption of an attachment in the appendix.
  ///
  /// In en, this message translates to:
  /// **'{fileName} · {label} · {record} · {date}'**
  String pdf_caption(String fileName, String label, String record, String date);

  /// Caption on a page of an attached PDF (Q-57).
  ///
  /// In en, this message translates to:
  /// **'{caption} · Page {page} of {pages}'**
  String pdf_captionPage(String caption, int page, int pages);

  /// A password-protected PDF attachment.
  ///
  /// In en, this message translates to:
  /// **'Password-protected PDF, not included. View it in the Everkept app.'**
  String get pdf_attachmentProtected;

  /// A missing or damaged attachment (Q-57).
  ///
  /// In en, this message translates to:
  /// **'Attachment could not be included (file can\'t be read)'**
  String get pdf_attachmentUnreadable;

  /// Settings row that opens the backup screen.
  ///
  /// In en, this message translates to:
  /// **'Back up to file'**
  String get settings_backup;

  /// Title of the backup screen.
  ///
  /// In en, this message translates to:
  /// **'Back up to file'**
  String get backup_title;

  /// Profiles in the backup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 profile} other{{count} profiles}}'**
  String backup_profileCount(int count);

  /// Records in the backup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String backup_recordCount(int count);

  /// Attachments in the backup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attachment} other{{count} attachments}}'**
  String backup_attachmentCount(int count);

  /// Estimated backup size.
  ///
  /// In en, this message translates to:
  /// **'Size without attachments: about {size}'**
  String backup_sizeWithout(String size);

  /// Estimated backup size.
  ///
  /// In en, this message translates to:
  /// **'Size with attachments: about {size}'**
  String backup_sizeWith(String size);

  /// A size in kilobytes.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String backup_sizeKb(int value);

  /// A size in megabytes.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String backup_sizeMb(String value);

  /// Checkbox on the backup screen.
  ///
  /// In en, this message translates to:
  /// **'Include attachments'**
  String get backup_includeAttachments;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backup_password;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get backup_passwordConfirm;

  /// Password error.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get backup_passwordTooShort;

  /// Password error.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get backup_passwordMismatch;

  /// Warning under the password.
  ///
  /// In en, this message translates to:
  /// **'If you forget this password the backup cannot be opened. We cannot recover it.'**
  String get backup_forgetWarning;

  /// Note on the backup screen.
  ///
  /// In en, this message translates to:
  /// **'If you uninstall the app, your data is erased unless you have a backup.'**
  String get backup_uninstallNote;

  /// Note on the backup screen.
  ///
  /// In en, this message translates to:
  /// **'Use a strong password. Anyone with the file can try to guess it.'**
  String get backup_strongPasswordNote;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backup_create;

  /// Progress text.
  ///
  /// In en, this message translates to:
  /// **'Creating the backup'**
  String get backup_creating;

  /// Shown with Save and Share.
  ///
  /// In en, this message translates to:
  /// **'Your backup is ready. You can save it or share it once.'**
  String get backup_ready;

  /// Dialog after saving.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backup_saved;

  /// Dialog button.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get backup_ok;

  /// E-BAK-604.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space. Nothing was changed.'**
  String get backup_noSpace;

  /// Restore: restore.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get settings_restore;

  /// Restore: restore.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup file'**
  String get keyUnreadable_restore;

  /// Restore: title.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get restore_title;

  /// Restore: pickText.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file. Nothing changes until you confirm.'**
  String get restore_pickText;

  /// Restore: pickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get restore_pickFile;

  /// Restore: pickAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get restore_pickAnother;

  /// Restore: continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get restore_continue;

  /// Restore: working.
  ///
  /// In en, this message translates to:
  /// **'Please keep the app open'**
  String get restore_working;

  /// Restore: damaged.
  ///
  /// In en, this message translates to:
  /// **'Wrong password or damaged file'**
  String get restore_damaged;

  /// Restore: newerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Please update the app first.'**
  String get restore_newerVersion;

  /// Restore: incomplete.
  ///
  /// In en, this message translates to:
  /// **'The backup file is incomplete'**
  String get restore_incomplete;

  /// Restore: madeOn.
  ///
  /// In en, this message translates to:
  /// **'Backup made on {date}'**
  String restore_madeOn(String date);

  /// Restore: visitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 doctor visit} other{{count} doctor visits}}'**
  String restore_visitCount(int count);

  /// Restore: medicineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 medicine} other{{count} medicines}}'**
  String restore_medicineCount(int count);

  /// Restore: doseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 medicine dose} other{{count} medicine doses}}'**
  String restore_doseCount(int count);

  /// Restore: foodCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 food or drink entry} other{{count} food and drink entries}}'**
  String restore_foodCount(int count);

  /// Restore: activityCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String restore_activityCount(int count);

  /// Restore: symptomCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 symptom} other{{count} symptoms}}'**
  String restore_symptomCount(int count);

  /// Restore: withAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments are included'**
  String get restore_withAttachments;

  /// Restore: withoutAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments are not included'**
  String get restore_withoutAttachments;

  /// Restore: merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get restore_merge;

  /// Restore: replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get restore_replace;

  /// Restore: cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get restore_cancel;

  /// Restore: replaceWarning.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone will be replaced by the backup.'**
  String get restore_replaceWarning;

  /// Restore: typeReplace.
  ///
  /// In en, this message translates to:
  /// **'Type REPLACE to confirm'**
  String get restore_typeReplace;

  /// Restore: replaceEverything.
  ///
  /// In en, this message translates to:
  /// **'Replace everything'**
  String get restore_replaceEverything;

  /// Restore: noDuplicates.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found. {count, plural, =1{1 item} other{{count} items}} will be added.'**
  String restore_noDuplicates(int count);

  /// Restore: noDuplicatesWithAttachments.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found. {count, plural, =1{1 item} other{{count} items}} will be added, and {attachments, plural, =1{1 attachment} other{{attachments} attachments}}.'**
  String restore_noDuplicatesWithAttachments(int count, int attachments);

  /// Restore: duplicatesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 possible duplicate} other{{count} possible duplicates}} found.'**
  String restore_duplicatesFound(int count);

  /// Restore: keepAll.
  ///
  /// In en, this message translates to:
  /// **'Keep all (both copies)'**
  String get restore_keepAll;

  /// Restore: reviewOneByOne.
  ///
  /// In en, this message translates to:
  /// **'Review one by one'**
  String get restore_reviewOneByOne;

  /// Restore: review.
  ///
  /// In en, this message translates to:
  /// **'Review duplicates'**
  String get restore_review;

  /// Restore: compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get restore_compare;

  /// Restore: selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get restore_selectAll;

  /// Restore: select.
  ///
  /// In en, this message translates to:
  /// **'Select duplicate {number}'**
  String restore_select(int number);

  /// Restore: usePhone.
  ///
  /// In en, this message translates to:
  /// **'Use phone version'**
  String get restore_usePhone;

  /// Restore: useBackup.
  ///
  /// In en, this message translates to:
  /// **'Use backup version'**
  String get restore_useBackup;

  /// Restore: keepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get restore_keepBoth;

  /// Restore: keepVersion.
  ///
  /// In en, this message translates to:
  /// **'Keep this version'**
  String get restore_keepVersion;

  /// Restore: notDecided.
  ///
  /// In en, this message translates to:
  /// **'Not decided'**
  String get restore_notDecided;

  /// Restore: answerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone version'**
  String get restore_answerPhone;

  /// Restore: answerBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup version'**
  String get restore_answerBackup;

  /// Restore: onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get restore_onThisPhone;

  /// Restore: fromBackup.
  ///
  /// In en, this message translates to:
  /// **'From backup file'**
  String get restore_fromBackup;

  /// Restore: differs.
  ///
  /// In en, this message translates to:
  /// **'{label} (different)'**
  String restore_differs(String label);

  /// Restore: result.
  ///
  /// In en, this message translates to:
  /// **'Added {added} · Replaced {replaced} · Skipped {skipped}'**
  String restore_result(int added, int replaced, int skipped);

  /// Restore: resultAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments added: {count}'**
  String restore_resultAttachments(int count);

  /// Restore: done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get restore_done;

  /// Restore: profileDiffers.
  ///
  /// In en, this message translates to:
  /// **'This profile has different details in the backup.'**
  String get restore_profileDiffers;

  /// Restore: samePersonQuestion.
  ///
  /// In en, this message translates to:
  /// **'A profile with the same name and date of birth is on this phone.'**
  String get restore_samePersonQuestion;

  /// Restore: samePerson.
  ///
  /// In en, this message translates to:
  /// **'Same person (merge into existing)'**
  String get restore_samePerson;

  /// Restore: differentPerson.
  ///
  /// In en, this message translates to:
  /// **'Different person (add as new profile)'**
  String get restore_differentPerson;

  /// Restore: profileInBin.
  ///
  /// In en, this message translates to:
  /// **'The profile {name} from the backup is in Recently deleted on this phone.'**
  String restore_profileInBin(String name);

  /// Restore: cancelRestoreFirst.
  ///
  /// In en, this message translates to:
  /// **'Cancel and restore it first'**
  String get restore_cancelRestoreFirst;

  /// Restore: addAsNew.
  ///
  /// In en, this message translates to:
  /// **'Add as new profile'**
  String get restore_addAsNew;

  /// Restore: nameUsed.
  ///
  /// In en, this message translates to:
  /// **'The name {name} is already used. Enter another name.'**
  String restore_nameUsed(String name);

  /// Restore: sameName.
  ///
  /// In en, this message translates to:
  /// **'Both profiles have the same name. Choose which one to rename.'**
  String get restore_sameName;

  /// Restore: renameBackup.
  ///
  /// In en, this message translates to:
  /// **'Rename the profile from the backup'**
  String get restore_renameBackup;

  /// Restore: renamePhone.
  ///
  /// In en, this message translates to:
  /// **'Rename the profile on this phone'**
  String get restore_renamePhone;

  /// Restore: newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get restore_newName;

  /// Restore: useName.
  ///
  /// In en, this message translates to:
  /// **'Use this name'**
  String get restore_useName;

  /// Restore: enterNewName.
  ///
  /// In en, this message translates to:
  /// **'Enter a new name'**
  String get restore_enterNewName;

  /// Restore: nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 40 letters, with single spaces between words.'**
  String get restore_nameInvalid;

  /// Restore: nameTaken.
  ///
  /// In en, this message translates to:
  /// **'This name is already used.'**
  String get restore_nameTaken;

  /// Restore: notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get restore_notSet;

  /// Restore: linkedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'A record that is not shown here'**
  String get restore_linkedElsewhere;

  /// Restore: profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get restore_profileName;

  /// Restore: profileBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get restore_profileBirthDate;

  /// Restore: profileNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for doctor'**
  String get restore_profileNotes;

  /// Restore: fieldStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get restore_fieldStart;

  /// Restore: fieldEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get restore_fieldEnd;

  /// Restore: fieldRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get restore_fieldRecorded;

  /// Restore: fieldMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get restore_fieldMedicine;

  /// Restore: fieldWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get restore_fieldWhat;

  /// Restore: fieldActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get restore_fieldActivity;

  /// Restore: fieldCustomName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get restore_fieldCustomName;

  /// Restore: fieldBodyArea.
  ///
  /// In en, this message translates to:
  /// **'Where on the body'**
  String get restore_fieldBodyArea;

  /// Restore: fieldSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get restore_fieldSeverity;

  /// Restore: fieldRemedy.
  ///
  /// In en, this message translates to:
  /// **'Remedy'**
  String get restore_fieldRemedy;

  /// Restore: fieldRelief.
  ///
  /// In en, this message translates to:
  /// **'Relief'**
  String get restore_fieldRelief;

  /// Restore: fieldSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get restore_fieldSection;

  /// Restore: fieldAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get restore_fieldAttachment;

  /// Restore: typeVisit.
  ///
  /// In en, this message translates to:
  /// **'Doctor visit'**
  String get restore_typeVisit;

  /// Restore: typeMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get restore_typeMedicine;

  /// Restore: typeDose.
  ///
  /// In en, this message translates to:
  /// **'Medicine dose'**
  String get restore_typeDose;

  /// Restore: typeFood.
  ///
  /// In en, this message translates to:
  /// **'Food or drink'**
  String get restore_typeFood;

  /// Restore: typeActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get restore_typeActivity;

  /// Restore: typeSymptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get restore_typeSymptom;

  /// Name of the Timers notification channel in Android's notification settings.
  ///
  /// In en, this message translates to:
  /// **'Timers'**
  String get notif_timersChannelName;

  /// What the Timers notification channel is for.
  ///
  /// In en, this message translates to:
  /// **'Shows a running timer, with a Stop button.'**
  String get notif_timersChannelDescription;

  /// Name of the Reminders notification channel in Android's notification settings.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notif_remindersChannelName;

  /// What the Reminders notification channel is for.
  ///
  /// In en, this message translates to:
  /// **'Medicine, water, food, sleep and exercise reminders.'**
  String get notif_remindersChannelDescription;

  /// Generic title of the ongoing notification of a running timer (PD-11).
  ///
  /// In en, this message translates to:
  /// **'Timer running'**
  String get notif_timerRunning;

  /// Label of the Stop button on the notification of a running timer.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get notif_stopAction;

  /// Generic title of a reminder notification (PD-11).
  ///
  /// In en, this message translates to:
  /// **'Everkept reminder'**
  String get notif_reminderGeneric;

  /// Text of the last water reminder of the rolling 36-hour window (D-42).
  ///
  /// In en, this message translates to:
  /// **'Open Everkept to keep water reminders going'**
  String get notif_waterKeepGoing;

  /// Title of the explanation shown before Android asks for the notification permission.
  ///
  /// In en, this message translates to:
  /// **'Show running timers in the notification shade?'**
  String get notif_permTitle;

  /// Explanation shown before Android asks for the notification permission; also says where to change it later.
  ///
  /// In en, this message translates to:
  /// **'Everkept can show a notification while a timer runs, with a Stop button. Without it the timers still work. You can change this later in Android Settings, under Apps, Everkept, Notifications.'**
  String get notif_permBody;

  /// Button that goes on to Android's notification permission dialog.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get notif_permAllow;

  /// Shown when the user refused notifications for a running timer.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so the timer shows only in the app. Turn them on in Android Settings, under Apps, Everkept, Notifications, then in this app\'s Settings.'**
  String get notif_permTimerDenied;

  /// Button that closes the notification permission explanation without asking Android.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notif_permNotNow;

  /// Heading of the notification settings in Settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settings_notifSection;

  /// Master switch in Settings: all reminders and timer notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settings_notifMasterSwitch;

  /// Hint under the Notifications master switch.
  ///
  /// In en, this message translates to:
  /// **'Off: no reminder or timer notification at all. Your reminders keep their own on/off.'**
  String get settings_notifMasterHint;

  /// Banner of the Reminders list while the Settings master switch is off.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in Settings'**
  String get reminders_masterOff;

  /// Note in Settings while Android blocks the app's notifications.
  ///
  /// In en, this message translates to:
  /// **'Android is blocking notifications for Everkept.'**
  String get settings_notifBlockedNote;

  /// Button that opens Android's notification page for the app.
  ///
  /// In en, this message translates to:
  /// **'Open Android settings'**
  String get settings_notifBlockedButton;

  /// Switch in Settings: notifications show timer names and reminder texts.
  ///
  /// In en, this message translates to:
  /// **'Show details in notifications'**
  String get settings_notifDetailsSwitch;

  /// Hint under the Show details switch.
  ///
  /// In en, this message translates to:
  /// **'Off: notifications only say that a timer or reminder is on.'**
  String get settings_notifDetailsHint;

  /// Title of the warning shown when the Show details switch is turned on.
  ///
  /// In en, this message translates to:
  /// **'Show details in notifications?'**
  String get settings_notifDetailsWarnTitle;

  /// Warning shown when the Show details switch is turned on.
  ///
  /// In en, this message translates to:
  /// **'Notifications will then show the names of your timers and the text of your reminders, for example medicine names. Anyone who sees your notification shade can read them.'**
  String get settings_notifDetailsWarnBody;

  /// Button that confirms turning on details in notifications.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get settings_notifDetailsWarnConfirm;

  /// Button that keeps notification details off.
  ///
  /// In en, this message translates to:
  /// **'Keep them hidden'**
  String get settings_notifDetailsWarnCancel;

  /// Detailed title of a medicine reminder (only with Show details on).
  ///
  /// In en, this message translates to:
  /// **'Take {medicine}'**
  String notif_medicineTake(String medicine);

  /// Detailed title of a water reminder (only with Show details on).
  ///
  /// In en, this message translates to:
  /// **'Time to drink water'**
  String get notif_waterReminder;

  /// Detailed title of a food reminder (only with Show details on).
  ///
  /// In en, this message translates to:
  /// **'Time to eat'**
  String get notif_foodReminder;

  /// Detailed title of the sleep reminder (only with Show details on).
  ///
  /// In en, this message translates to:
  /// **'Time to get ready for bed'**
  String get notif_sleepReminder;

  /// Detailed title of the exercise reminder (only with Show details on).
  ///
  /// In en, this message translates to:
  /// **'Time to exercise'**
  String get notif_exerciseReminder;

  /// Switch on a schedule row of the medicine form: remind at that time every day.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get medicineForm_remindMe;

  /// Hint under the disabled Remind me switch of a row with no time.
  ///
  /// In en, this message translates to:
  /// **'Pick a time or a time of day to get a reminder'**
  String get medicineForm_remindHint;

  /// Title of the explanation shown before Android asks for the notification permission for a reminder.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders?'**
  String get notif_permReminderTitle;

  /// Explanation shown before Android asks for the notification permission for a reminder.
  ///
  /// In en, this message translates to:
  /// **'Everkept needs to show notifications to remind you. If you do not allow it, the reminder is saved switched off. You can change this later in Android Settings, under Apps, Everkept, Notifications.'**
  String get notif_permReminderBody;

  /// Message when a reminder was saved without the notification permission.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so the reminder was saved switched off. Turn them on in Android Settings, under Apps, Everkept, Notifications, then in this app\'s Settings.'**
  String get reminders_savedOff;

  /// Empty Reminders list.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet. Tap + to add one.'**
  String get reminders_empty;

  /// Tooltip of the + button of the Reminders list.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get reminders_add;

  /// Banner of the Reminders list when the notification permission is missing.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Everkept. Turn them on in Android Settings, under Apps, Everkept, Notifications, then in this app\'s Settings, to get reminders.'**
  String get reminders_notificationsOff;

  /// Name of the medicine reminder type.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get reminders_typeMedicine;

  /// Name of the water reminder type.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get reminders_typeWater;

  /// Name of the food reminder type.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get reminders_typeFood;

  /// Name of the sleep reminder type.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get reminders_typeSleep;

  /// Name of the exercise reminder type.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get reminders_typeExercise;

  /// Hint on a medicine reminder in the Reminders list.
  ///
  /// In en, this message translates to:
  /// **'Change it in the medicine\'s schedule.'**
  String get reminders_medicineHint;

  /// Weekday summary when every day is on.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get reminders_everyDay;

  /// Short name of weekday 1 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get reminders_day0;

  /// Short name of weekday 2 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get reminders_day1;

  /// Short name of weekday 3 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get reminders_day2;

  /// Short name of weekday 4 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get reminders_day3;

  /// Short name of weekday 5 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get reminders_day4;

  /// Short name of weekday 6 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get reminders_day5;

  /// Short name of weekday 7 (Monday is 1).
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get reminders_day6;

  /// Summary of a water reminder.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min, {from} to {to}'**
  String reminders_waterSummary(int minutes, String from, String to);

  /// Switch in the Reminders list: exact alarm times.
  ///
  /// In en, this message translates to:
  /// **'Precise reminders'**
  String get reminders_preciseTitle;

  /// Hint under the Precise reminders switch.
  ///
  /// In en, this message translates to:
  /// **'Reminders arrive at the exact minute. This needs Android\'s Alarms and reminders permission.'**
  String get reminders_preciseHint;

  /// Title of the explanation before Android's Alarms and reminders screen.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms?'**
  String get reminders_preciseExplainTitle;

  /// Explanation before Android's Alarms and reminders screen.
  ///
  /// In en, this message translates to:
  /// **'To be on time to the minute, Android needs you to allow Alarms and reminders for Everkept on the next screen. Without it, reminders can be a few minutes late.'**
  String get reminders_preciseExplainBody;

  /// Message when the exact alarm permission was not given.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are not allowed, so reminders stay approximate.'**
  String get reminders_preciseDenied;

  /// Title of the new reminder form.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get reminderForm_newTitle;

  /// Title of the edit reminder form.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get reminderForm_editTitle;

  /// Label field of the reminder form.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get reminderForm_label;

  /// Time row of the reminder form.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderForm_time;

  /// Water window start row.
  ///
  /// In en, this message translates to:
  /// **'First reminder'**
  String get reminderForm_windowStart;

  /// Water window end row.
  ///
  /// In en, this message translates to:
  /// **'Last reminder'**
  String get reminderForm_windowEnd;

  /// Water interval field.
  ///
  /// In en, this message translates to:
  /// **'Every (minutes, 15 to 120)'**
  String get reminderForm_interval;

  /// Weekdays heading of the reminder form.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get reminderForm_days;

  /// Switch of the reminder form.
  ///
  /// In en, this message translates to:
  /// **'Switched on'**
  String get reminderForm_enabled;

  /// Save button of the reminder form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get reminderForm_save;

  /// Save button of the reminder form while it saves (disabled).
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get reminderForm_saving;

  /// Heading of the medicine checkboxes in the medicine reminder form.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get reminderForm_medicines;

  /// Mark on a stopped medicine in the medicine reminder form.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get reminderForm_medicineStopped;

  /// Shown in the medicine reminder form when the profile has no saved medicine.
  ///
  /// In en, this message translates to:
  /// **'No saved medicines yet. Add one in Medicines first.'**
  String get reminderForm_noMedicines;

  /// Message when a medicine reminder is saved with no medicine ticked.
  ///
  /// In en, this message translates to:
  /// **'Tick at least one medicine.'**
  String get reminderForm_errorNoMedicine;

  /// Overlay text while a reminder is being deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get reminderForm_deleting;

  /// Delete button of the reminder form.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get reminderForm_delete;

  /// Title of the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this reminder?'**
  String get reminderForm_deleteTitle;

  /// Confirm button of the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get reminderForm_deleteConfirm;

  /// Cancel button of the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reminderForm_cancel;

  /// Error of the water interval.
  ///
  /// In en, this message translates to:
  /// **'Choose 15 to 120 minutes.'**
  String get reminderForm_errorInterval;

  /// Error of the water window.
  ///
  /// In en, this message translates to:
  /// **'The last reminder must be after the first one.'**
  String get reminderForm_errorWindow;

  /// Error when no weekday is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get reminderForm_errorDays;

  /// Error when a seventh meal reminder is saved.
  ///
  /// In en, this message translates to:
  /// **'You can have up to 6 meal reminders.'**
  String get reminderForm_errorTooManyFood;

  /// Error when the alarm budget is used up.
  ///
  /// In en, this message translates to:
  /// **'This would need {count} alarms, and Android allows fewer. Use a longer interval or fewer reminders.'**
  String reminderForm_errorTooMany(int count);

  /// Error when a fixed-time reminder has no time.
  ///
  /// In en, this message translates to:
  /// **'Choose a time.'**
  String get reminderForm_errorTime;

  /// Message on the home screen after a tap on a notification whose record or reminder is gone.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get notif_itemMissing;

  /// Help card at the end of the Reminders list about battery optimisation (EC-NOT-03).
  ///
  /// In en, this message translates to:
  /// **'If reminders arrive late or not at all, allow Everkept to run in the background: Settings → Apps → Everkept → Battery → Unrestricted (the names differ by phone brand).'**
  String get reminders_batteryHelp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
