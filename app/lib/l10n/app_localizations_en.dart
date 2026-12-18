// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Everkept';

  @override
  String get boot_fatalCipherMissingTitle =>
      'Encryption is unavailable on this build';

  @override
  String get bio_promptTitle => 'Unlock Everkept';

  @override
  String get bio_promptCancel => 'Use PIN';

  @override
  String get pin_hint => 'Enter your PIN';

  @override
  String get pin_okButton => 'OK';

  @override
  String get pin_backspaceTooltip => 'Delete last digit';

  @override
  String pin_digitsEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count digits entered',
      one: '1 digit entered',
      zero: 'No digits entered',
    );
    return '$_temp0';
  }

  @override
  String get lock_useFingerprint => 'Use fingerprint';

  @override
  String get lock_forgotPinLink => 'Forgot PIN?';

  @override
  String lock_wrongPin(int count) {
    return 'Wrong PIN. Failed attempts: $count';
  }

  @override
  String lock_tooManyTries(String time) {
    return 'Too many tries. Try again in $time';
  }

  @override
  String get lock_fingerprintUnavailable =>
      'Fingerprint not available right now';

  @override
  String get lock_fingerprintTurnedOff =>
      'Fingerprint unlock was turned off because your phone\'s fingerprints changed. Use your PIN.';

  @override
  String get keyUnreadable_title =>
      'Your data can\'t be unlocked on this phone.';

  @override
  String get keyUnreadable_body =>
      'The key that protects your data could not be read. This can happen after the phone\'s security was reset, or when app data was copied from another phone. The data cannot be opened. You can erase everything and start over.';

  @override
  String get lockOffer_title => 'Turn fingerprint unlock on again?';

  @override
  String get lockOffer_body =>
      'Fingerprint unlock was turned off because your phone\'s fingerprints changed. You can turn it on again now.';

  @override
  String get error_generic =>
      'Something went wrong. Your data was not changed.';

  @override
  String get lockSetup_title => 'Set up app lock';

  @override
  String get lockSetup_choosePin => 'Choose a PIN (4 to 8 digits)';

  @override
  String get lockSetup_confirmPin => 'Enter the PIN again';

  @override
  String get lockSetup_mismatch => 'PINs don\'t match';

  @override
  String get lockSetup_offerFingerprint =>
      'Use your fingerprint to unlock as well?';

  @override
  String get lockSetup_turnOnFingerprint => 'Turn on fingerprint';

  @override
  String get lockSetup_notNow => 'Not now';

  @override
  String get lockSetup_done => 'App lock is on.';

  @override
  String get lockSetup_fingerprintNotOn =>
      'Fingerprint unlock wasn\'t turned on. You can turn it on in Settings.';

  @override
  String get lockSetup_fingerprintUnsupported =>
      'Fingerprint unlock isn\'t available on this phone. Use your PIN.';

  @override
  String get lockSetup_doneButton => 'Done';

  @override
  String get lockChange_title => 'Change PIN';

  @override
  String get lockChange_enterCurrent => 'Enter your current PIN';

  @override
  String get lockChange_newPin => 'Enter your new PIN (4 to 8 digits)';

  @override
  String get lockChange_done => 'Your PIN was changed.';

  @override
  String get lockFresh_title => 'Confirm it\'s you';

  @override
  String get lockFresh_explanation =>
      'Enter your PIN or use your fingerprint to continue.';

  @override
  String get error_lockSettingsNotSaved =>
      'Couldn\'t save the lock settings. Nothing was changed. Please try again.';

  @override
  String get common_tryAgain => 'Try again';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_appLockSection => 'App lock';

  @override
  String get settings_appLockSwitch => 'App lock';

  @override
  String get settings_appLockSubtitle => 'Ask for a PIN when the app opens';

  @override
  String get settings_changePin => 'Change PIN';

  @override
  String get settings_fingerprintSwitch => 'Use fingerprint';

  @override
  String get settings_screenSection => 'Screen';

  @override
  String get settings_blockScreenshots => 'Block screenshots';

  @override
  String get settings_blockScreenshotsHint =>
      'Blocks screenshots and screen recording, and hides the app in the recent apps list.';

  @override
  String get settings_dataSection => 'Your data';

  @override
  String get settings_eraseAll => 'Erase all data';

  @override
  String get home_lockNowTooltip => 'Lock now';

  @override
  String get wipe_title => 'Erase all data';

  @override
  String get wipe_explanation =>
      'This erases every profile, record and attachment on this phone, together with your lock settings. It cannot be undone. If you have a backup file, you can restore it afterwards.';

  @override
  String get wipe_confirmLabel => 'Type ERASE to confirm';

  @override
  String get wipe_fallbackText =>
      'Erasing couldn\'t finish. Clear all app data removes everything this app stores on this phone and closes the app. Open the app again afterwards. Backup files you saved elsewhere are not affected.';

  @override
  String get wipe_clearAllButton => 'Clear all app data';

  @override
  String get wipe_lastResort =>
      'Open Android Settings → Apps → Everkept → Storage and choose Clear storage (or Clear data).';

  @override
  String get wipe_eraseButton => 'Erase everything';

  @override
  String get wipe_erasing => 'Erasing your data…';

  @override
  String get lockForgot_title => 'Forgot PIN?';

  @override
  String get lockForgot_explanation =>
      'You can set a new PIN with your fingerprint. If that is not possible, the only way back in is to erase all data and start over. Erased data cannot be recovered.';

  @override
  String get lockForgot_resetWithFingerprint => 'Reset PIN with fingerprint';

  @override
  String get lockForgot_eraseButton => 'Erase all data and start over';

  @override
  String get confirmDelete_message =>
      'Move to Recently deleted? You can restore it for 7 days.';

  @override
  String get confirmDelete_cancel => 'Cancel';

  @override
  String get confirmDelete_delete => 'Delete';

  @override
  String get unsaved_title => 'Discard changes?';

  @override
  String get unsaved_discard => 'Discard';

  @override
  String get unsaved_keepEditing => 'Keep editing';

  @override
  String get profiles_title => 'Profiles';

  @override
  String get profiles_addButton => 'Add profile';

  @override
  String get profiles_activeLabel => 'Active';

  @override
  String get profiles_empty => 'No profiles yet.';

  @override
  String get profiles_notFound => 'This profile no longer exists.';

  @override
  String get profiles_noneChip => 'No profile';

  @override
  String get profiles_switchTooltip => 'Switch profile';

  @override
  String get profiles_manage => 'Manage profiles';

  @override
  String get profileForm_createTitle => 'New profile';

  @override
  String get profileForm_editTitle => 'Edit profile';

  @override
  String get profileForm_nameLabel => 'Name';

  @override
  String get profileForm_nameRequired => 'Enter a name.';

  @override
  String get profileForm_nameTooLong =>
      'The name can have at most 40 characters.';

  @override
  String get profileForm_nameInvalid =>
      'Use letters only, with one space between words.';

  @override
  String get profileForm_nameTaken =>
      'A profile with this name already exists.';

  @override
  String get profileForm_dobLabel => 'Date of birth (optional)';

  @override
  String get profileForm_dobClearTooltip => 'Clear date of birth';

  @override
  String get profileForm_notesLabel => 'Notes for doctor (optional)';

  @override
  String get profileForm_notesHint => 'For example allergies';

  @override
  String get profileForm_save => 'Save';

  @override
  String get profileForm_deleteButton => 'Delete profile';

  @override
  String get onboarding_disclaimerTitle => 'Welcome to Everkept';

  @override
  String get onboarding_disclaimerText =>
      'Everkept is a personal diary. It does not give medical advice. Everything you enter stays on this phone.';

  @override
  String get onboarding_disclaimerButton => 'I understand';

  @override
  String get onboarding_profileTitle => 'Your profile';

  @override
  String get onboarding_profileIntro =>
      'Who is this journal for? You can add more profiles later.';

  @override
  String get onboarding_createProfileText => 'Create a profile to continue.';

  @override
  String get onboarding_profileContinue => 'Continue';

  @override
  String get onboarding_lockTitle => 'Protect your journal';

  @override
  String get onboarding_lockExplanation =>
      'You can lock Everkept with a PIN, and with your fingerprint if your phone supports it. The lock is optional, and you can turn it on or off later in Settings.';

  @override
  String get onboarding_lockSetUp => 'Set up PIN';

  @override
  String get onboarding_lockSkip => 'Skip for now';

  @override
  String get nav_today => 'Today';

  @override
  String get nav_records => 'Records';

  @override
  String get nav_timeline => 'Timeline';

  @override
  String get nav_more => 'More';

  @override
  String get comingSoon_text => 'This part is coming soon.';

  @override
  String get today_quickAddHeading => 'Quick add';

  @override
  String get today_visit => 'Visit';

  @override
  String get today_dose => 'Medicine dose';

  @override
  String get today_food => 'Food';

  @override
  String get today_water => 'Water';

  @override
  String get today_waterLogged => 'Water logged';

  @override
  String get today_waterEdit => 'Edit';

  @override
  String get today_activity => 'Activity';

  @override
  String get today_symptom => 'Symptom';

  @override
  String get today_startActivity => 'Start activity now';

  @override
  String get today_startActivityTitle => 'Start which activity?';

  @override
  String get today_startSymptom => 'Symptom started now';

  @override
  String get records_visits => 'Doctor visits';

  @override
  String get records_medicines => 'Medicines';

  @override
  String get records_food => 'Food & drink';

  @override
  String get records_activities => 'Activities';

  @override
  String get records_symptoms => 'Symptoms';

  @override
  String get more_export => 'Export PDF';

  @override
  String get more_backup => 'Backup';

  @override
  String get more_reminders => 'Reminders';

  @override
  String get more_profiles => 'Profiles';

  @override
  String get more_bin => 'Recently deleted';

  @override
  String get more_settings => 'Settings';

  @override
  String get more_about => 'About';

  @override
  String get time_bucketLateNight => 'late night';

  @override
  String get time_bucketEarlyMorning => 'early morning';

  @override
  String get time_bucketMorning => 'morning';

  @override
  String get time_bucketAfternoon => 'afternoon';

  @override
  String get time_bucketEvening => 'evening';

  @override
  String get time_bucketNight => 'night';

  @override
  String get time_notKnown => 'time not known';

  @override
  String get timeField_modeNotSet => 'Not set';

  @override
  String get timeField_modeApprox => 'Approximate time';

  @override
  String get timeField_modeBucket => 'Time of day';

  @override
  String get timeField_modeDateOnly => 'Date only';

  @override
  String get timeField_modeNow => 'Starting now';

  @override
  String get timeField_dateRow => 'Date';

  @override
  String get timeField_timeRow => 'Time';

  @override
  String get timeField_futureDate => 'Date can\'t be in the future.';

  @override
  String get timeField_endNotAfter => 'The end must be after the start.';

  @override
  String time_sometimeIn(String bucket) {
    return 'sometime in the $bucket';
  }

  @override
  String time_sometimeBetween(String from, String to) {
    return 'sometime between $from and $to';
  }

  @override
  String time_entered(String time) {
    return 'Recorded at $time';
  }

  @override
  String timeField_bucketChip(String name, String from, String to) {
    return '$name ($from–$to)';
  }

  @override
  String timeField_zoneHint(String zone, String id, String time) {
    return 'Recorded in $zone ($id). Shown here as $time.';
  }

  @override
  String get settings_timeSection => 'Time';

  @override
  String get settings_timeFormat => 'Time format';

  @override
  String get settings_timeFormat12 => '12-hour';

  @override
  String get settings_timeFormat24 => '24-hour';

  @override
  String get bin_title => 'Recently deleted';

  @override
  String get bin_emptyButton => 'Empty bin';

  @override
  String get bin_empty => 'Nothing here. Deleted items stay here for 7 days.';

  @override
  String get bin_restore => 'Restore';

  @override
  String get bin_eraseNow => 'Erase now';

  @override
  String get bin_restoreProfileFirst => 'Restore the profile first.';

  @override
  String get bin_typeProfile => 'Profile';

  @override
  String get bin_typeDoctorVisit => 'Doctor visit';

  @override
  String get bin_typeMedicine => 'Medicine';

  @override
  String get bin_typeMedicineDose => 'Medicine dose';

  @override
  String get bin_typeFoodEntry => 'Food & drink';

  @override
  String get bin_typeActivity => 'Activity';

  @override
  String get bin_typeSymptom => 'Symptom';

  @override
  String get bin_eraseConfirm => 'Erase this for good? It cannot be restored.';

  @override
  String get bin_eraseConfirmButton => 'Erase';

  @override
  String get bin_emptyConfirm =>
      'Erase everything in Recently deleted for good? This cannot be undone.';

  @override
  String get bin_restored => 'Restored.';

  @override
  String get bin_gone => 'This item is no longer in the bin.';

  @override
  String get bin_nameClashTitle => 'Name already in use';

  @override
  String get bin_newNameLabel => 'New name';

  @override
  String get bin_newNameConfirm => 'Restore';

  @override
  String get onboarding_restoreProfile => 'Restore a deleted profile';

  @override
  String bin_deletedOn(String date) {
    return 'Deleted $date';
  }

  @override
  String bin_notSpecified(String type) {
    return '$type (not specified)';
  }

  @override
  String bin_nameClashText(String name) {
    return 'Another profile already uses the name \"$name\". Enter a new name to restore this profile.';
  }

  @override
  String bin_erasedIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'less than a day',
    );
    return 'Erased in $_temp0';
  }

  @override
  String get about_title => 'About';

  @override
  String get about_tagline => 'Personal Log';

  @override
  String get about_versionUnknown => 'Version unknown';

  @override
  String get about_disclaimerHeading => 'Disclaimer';

  @override
  String get about_privacyHeading => 'Privacy & limitations';

  @override
  String get about_limitFingerprint =>
      'Anyone who knows your phone\'s own screen PIN and can add a fingerprint could possibly open the app with it if key invalidation does not work on that phone.';

  @override
  String get about_limitLockOff =>
      'With the app lock off, anyone holding the unlocked phone can open the app.';

  @override
  String get about_limitExports =>
      'Exported PDFs and shared files are outside the app\'s protection. An app that receives a shared file may keep a copy.';

  @override
  String get about_limitNotifications =>
      'If \"Show details in notifications\" is on, Android stores the notification text without encryption.';

  @override
  String get about_limitAccessibility =>
      'Screen readers and accessibility services can read the screen even when screenshots are blocked.';

  @override
  String get about_limitCamera =>
      'Some camera apps keep their own copy of the photos you take.';

  @override
  String get about_limitBinClock =>
      'Items in Recently deleted are erased after 7 days by the phone\'s clock. If the phone\'s date is set forward, they are erased early.';

  @override
  String get about_limitUninstall =>
      'If you uninstall the app, Android deletes all its data. Make a backup file first if you want to keep it.';

  @override
  String get about_licences => 'Open-source licences';

  @override
  String about_version(String name, String number) {
    return 'Version $name (build $number)';
  }

  @override
  String get labels_title => 'Manage labels';

  @override
  String get labels_note =>
      'Changing a label does not change records you already saved.';

  @override
  String get labels_tabHospitals => 'Hospitals';

  @override
  String get labels_tabDoctors => 'Doctors';

  @override
  String get labels_tabMedicines => 'Medicines';

  @override
  String get labels_tabActivities => 'Activities';

  @override
  String get labels_tabSections => 'Symptom sections';

  @override
  String get labels_empty =>
      'No saved labels yet. They are added when you save a record.';

  @override
  String get labels_rename => 'Rename';

  @override
  String get labels_delete => 'Delete';

  @override
  String get labels_renameTitle => 'Rename label';

  @override
  String get labels_renameField => 'Label';

  @override
  String get labels_exists => 'A label with this name already exists.';

  @override
  String get labels_invalid => 'Enter a name of 1 to 120 characters.';

  @override
  String get labels_deleteConfirm =>
      'Delete this label? Records you already saved are not changed.';

  @override
  String get settings_journalSection => 'Your journal';

  @override
  String labelField_add(String value) {
    return '+ Add \'$value\'';
  }

  @override
  String home_zoneBanner(String zone) {
    return 'Times are now shown in $zone';
  }

  @override
  String get home_zoneBannerOk => 'OK';

  @override
  String get scan_title => 'Scan document';

  @override
  String get scan_empty =>
      'No pages yet. Take the first page of your document.';

  @override
  String get scan_addPage => 'Add page';

  @override
  String get scan_save => 'Save as PDF';

  @override
  String scan_page(int number) {
    return 'Page $number';
  }

  @override
  String scan_rotate(int number) {
    return 'Turn page $number clockwise';
  }

  @override
  String scan_delete(int number) {
    return 'Remove page $number';
  }

  @override
  String scan_move(int number) {
    return 'Drag to move page $number';
  }

  @override
  String scan_maxPages(int count) {
    return 'You can scan up to $count pages.';
  }

  @override
  String get attachError_tooLarge => 'This file is larger than 50 MB.';

  @override
  String get attachError_imageTooLarge => 'This image is too large to process.';

  @override
  String get attachError_unsupported =>
      'This file type isn\'t supported. Please use JPEG or PNG images, or a PDF.';

  @override
  String get attachError_readFailed => 'Couldn\'t read the file.';

  @override
  String get attachError_noCamera =>
      'No camera app available. You can still choose a photo or a file.';

  @override
  String get attachStrip_title => 'Attachments';

  @override
  String get attachStrip_add => 'Add';

  @override
  String get attachStrip_takePhoto => 'Take photo';

  @override
  String get attachStrip_chooseImage => 'Choose image';

  @override
  String get attachStrip_choosePdf => 'Choose PDF';

  @override
  String get attachStrip_scanDocument => 'Scan document';

  @override
  String get attachStrip_scanMedicine => 'Scan medicine';

  @override
  String attachStrip_open(String name) {
    return 'Open $name';
  }

  @override
  String attachStrip_remove(String name) {
    return 'Remove $name';
  }

  @override
  String get viewer_unavailable => 'Preview not available';

  @override
  String get viewer_protectedPdf => 'This PDF is password-protected.';

  @override
  String get viewer_openInOtherApp => 'Open in another app';

  @override
  String get viewer_noPdfApp => 'No app on this phone can open PDFs.';

  @override
  String get viewer_notAvailable => 'Attachment not available';

  @override
  String get viewer_rename => 'Rename';

  @override
  String get viewer_delete => 'Delete';

  @override
  String get viewer_deleteMessage =>
      'Delete this attachment for good? It is not moved to Recently deleted.';

  @override
  String get viewer_deleteConfirm => 'Delete';

  @override
  String get viewer_renameTitle => 'Rename attachment';

  @override
  String get viewer_renameField => 'File name';

  @override
  String get viewer_renameSave => 'Save';

  @override
  String get viewer_renameCancel => 'Cancel';

  @override
  String viewer_pageOf(int number, int total) {
    return 'Page $number of $total';
  }

  @override
  String attachStrip_label(String label) {
    return 'Label: $label';
  }

  @override
  String attachStrip_limit(int count) {
    return 'You can attach up to $count files to one record.';
  }

  @override
  String get visitForm_hospitalLabel => 'Hospital or clinic';

  @override
  String get visitForm_doctorLabel => 'Doctor';

  @override
  String get visits_empty => 'No doctor visits yet.';

  @override
  String get visits_add => 'Add a doctor visit';

  @override
  String get visits_addTooltip => 'Add doctor visit';

  @override
  String get visit_notSpecified => 'Doctor visit (not specified)';

  @override
  String get visit_reasonGeneral => 'General check-up';

  @override
  String get visit_reasonSymptoms => 'Symptoms';

  @override
  String get visit_reasonOther => 'Other';

  @override
  String get visitForm_titleNew => 'New doctor visit';

  @override
  String get visitForm_titleEdit => 'Edit doctor visit';

  @override
  String get visitForm_save => 'Save';

  @override
  String get visitForm_reasonTypeLabel => 'Reason for the visit';

  @override
  String get visitForm_reasonTextLabel => 'What prompted the visit';

  @override
  String get visitForm_reasonTextHint =>
      'What prompted the visit, in your own words';

  @override
  String get visitForm_startLabel => 'Visit start';

  @override
  String get visitForm_endLabel => 'Visit end';

  @override
  String get visitForm_notesLabel => 'Notes';

  @override
  String get visitDetail_title => 'Doctor visit';

  @override
  String get visitDetail_edit => 'Edit';

  @override
  String get visitDetail_delete => 'Delete';

  @override
  String get visitDetail_missing => 'This item no longer exists.';

  @override
  String get visitDetail_deleted => 'Moved to Recently deleted.';

  @override
  String get visitDetail_medicines => 'Medicines prescribed';

  @override
  String get visitDetail_noMedicines => 'No medicines linked to this visit.';

  @override
  String get visitDetail_unnamedMedicine => 'Unnamed medicine';

  @override
  String get visitDetail_attachments => 'Attachments';

  @override
  String get recordError_tooLong => 'This text is too long.';

  @override
  String get recordError_tooMany => 'Too many attachments.';

  @override
  String get recordError_invalid => 'This value isn\'t valid.';

  @override
  String get attachLabel_report => 'Report';

  @override
  String get attachLabel_prescription => 'Prescription';

  @override
  String get attachLabel_medicineStrip => 'Medicine strip';

  @override
  String get attachLabel_photo => 'Photo';

  @override
  String get attachLabel_other => 'Other';

  @override
  String get medicines_tabMedicines => 'Medicines';

  @override
  String get medicines_tabDoses => 'Doses';

  @override
  String get medicines_addTooltip => 'Add medicine';

  @override
  String get medicines_empty => 'No medicines yet.';

  @override
  String get medicines_add => 'Add a medicine';

  @override
  String get medicine_unnamed => 'Unnamed medicine';

  @override
  String get medicine_statusActive => 'Active';

  @override
  String get medicine_statusStopped => 'Stopped';

  @override
  String get medicine_formTablet => 'Tablet';

  @override
  String get medicine_formCapsule => 'Capsule';

  @override
  String get medicine_formSyrup => 'Syrup';

  @override
  String get medicine_formInjection => 'Injection';

  @override
  String get medicine_formDrops => 'Drops';

  @override
  String get medicine_formInhaler => 'Inhaler';

  @override
  String get medicine_formCreamOintment => 'Cream/Ointment';

  @override
  String get medicine_formPowder => 'Powder';

  @override
  String get medicine_formOther => 'Other';

  @override
  String get medicine_foodBefore => 'Before food';

  @override
  String get medicine_foodAfter => 'After food';

  @override
  String get medicine_foodEmptyStomach => 'Empty stomach';

  @override
  String get medicine_foodNoInstruction => 'No instruction';

  @override
  String get medicineForm_titleNew => 'New medicine';

  @override
  String get medicineForm_titleEdit => 'Edit medicine';

  @override
  String get medicineForm_save => 'Save';

  @override
  String get medicineForm_nameLabel => 'Medicine name';

  @override
  String get medicineForm_nameHint => 'As written on the strip';

  @override
  String get medicineForm_strengthLabel => 'Strength';

  @override
  String get medicineForm_formLabel => 'Form';

  @override
  String get medicineForm_doseAmountLabel => 'Amount per dose';

  @override
  String get medicineForm_prescribedLabel => 'Prescribed by a doctor?';

  @override
  String get medicineForm_yes => 'Yes';

  @override
  String get medicineForm_no => 'No';

  @override
  String get medicineForm_visitLabel => 'Prescribed at visit';

  @override
  String get medicineForm_visitNone => 'Not set';

  @override
  String get medicineForm_courseStartLabel => 'Course start date';

  @override
  String get medicineForm_courseEndLabel => 'Course end date';

  @override
  String get medicineForm_dateNotSet => 'Not set';

  @override
  String get medicineForm_clearDate => 'Clear date';

  @override
  String get medicineForm_statusLabel => 'Status';

  @override
  String get medicineForm_scheduleHeading => 'Daily dose times';

  @override
  String get medicineForm_scheduleHint =>
      'When the doctor asked you to take it';

  @override
  String get medicineForm_scheduleAdd => 'Add a time';

  @override
  String get medicineForm_scheduleRemove => 'Remove this time';

  @override
  String get medicineForm_scheduleModeClock => 'Clock time';

  @override
  String get medicineForm_scheduleClockRow => 'Time';

  @override
  String get medicineForm_scheduleFood => 'Food';

  @override
  String get medicineForm_scheduleAmount => 'Amount (optional)';

  @override
  String get medicineForm_notesLabel => 'Notes';

  @override
  String get medicineError_scheduleTooMany => 'Too many dose times. At most 8.';

  @override
  String get medicineError_courseEnd =>
      'The end date can\'t be before the start date.';

  @override
  String get medicineDetail_title => 'Medicine';

  @override
  String get medicineDetail_edit => 'Edit';

  @override
  String get medicineDetail_delete => 'Delete';

  @override
  String get medicineDetail_missing => 'This item no longer exists.';

  @override
  String get medicineDetail_deleted => 'Moved to Recently deleted.';

  @override
  String get medicineDetail_attachments => 'Attachments';

  @override
  String get medicineDetail_schedule => 'Daily dose times';

  @override
  String get medicineDetail_recentDoses => 'Recent doses';

  @override
  String get medicineDetail_noDoses => 'No doses logged yet.';

  @override
  String get medicineDetail_prescribedAt => 'Prescribed at';

  @override
  String get medicineDetail_period => 'Course';

  @override
  String get visitForm_saveAndAddMedicine => 'Save and add medicine';

  @override
  String get visitDetail_addMedicine => '+ Add medicine from this visit';

  @override
  String get link_visitInBin => 'A visit in Recently deleted';

  @override
  String get visitDetail_inBin => 'This record is in Recently deleted.';

  @override
  String get dose_notSpecified => 'Took medicine (not specified)';

  @override
  String get dose_medicineNotSpecified => 'Medicine not specified';

  @override
  String get doses_empty => 'No doses logged yet.';

  @override
  String get doses_add => 'Log a dose';

  @override
  String get doses_addTooltip => 'Log a dose';

  @override
  String get doseForm_titleNew => 'New medicine dose';

  @override
  String get doseForm_titleEdit => 'Edit medicine dose';

  @override
  String get doseForm_save => 'Save';

  @override
  String get doseForm_timeLabel => 'Time taken';

  @override
  String get doseForm_itemsHeading => 'Medicines taken';

  @override
  String get doseForm_itemMedicine => 'Medicine';

  @override
  String get doseForm_itemNone => 'Not set';

  @override
  String get doseForm_itemAmount => 'Amount taken';

  @override
  String get doseForm_itemFood => 'How it was taken';

  @override
  String get doseForm_itemSubstitute => 'This is a substitute';

  @override
  String get doseForm_itemRemove => 'Remove this medicine';

  @override
  String get doseForm_addItem => 'Add a medicine';

  @override
  String get doseForm_newMedicine => 'New medicine';

  @override
  String get doseForm_newMedicineTitle => 'New medicine';

  @override
  String get doseForm_newMedicineAdd => 'Add';

  @override
  String get doseForm_newMedicineCancel => 'Cancel';

  @override
  String get doseForm_replacedHeading => 'Instead of';

  @override
  String get doseForm_notesLabel => 'Notes';

  @override
  String get doseError_selfReplace => 'A medicine can\'t replace itself.';

  @override
  String get doseError_tooManyItems => 'Too many medicines. At most 10.';

  @override
  String get doseError_tooManyReplaced =>
      'Too many replaced medicines. At most 10.';

  @override
  String get doseError_amountTooLong => 'An amount is too long.';

  @override
  String get doseDetail_title => 'Medicine dose';

  @override
  String get doseDetail_edit => 'Edit';

  @override
  String get doseDetail_delete => 'Delete';

  @override
  String get doseDetail_missing => 'This item no longer exists.';

  @override
  String get doseDetail_deleted => 'Moved to Recently deleted.';

  @override
  String get doseDetail_inBin => 'This record is in Recently deleted.';

  @override
  String get doseDetail_attachments => 'Attachments';

  @override
  String get doseDetail_items => 'Medicines taken';

  @override
  String get dose_substituteMark => 'substitute';

  @override
  String get link_medicineInBin => 'A medicine in Recently deleted';

  @override
  String get medicineDetail_logDose => 'Log a dose now';

  @override
  String dose_instruction(String relation, String time) {
    return '$relation (~$time)';
  }

  @override
  String dose_instructionBucket(String relation, String bucket) {
    return '$relation ($bucket)';
  }

  @override
  String dose_warning(String name, String instructions) {
    return '⚠ $name: doctor\'s instruction: $instructions';
  }

  @override
  String dose_insteadOf(String names) {
    return 'instead of: $names';
  }

  @override
  String dose_deletedName(String name) {
    return '$name (deleted)';
  }

  @override
  String get medicineDetail_inBin => 'This record is in Recently deleted.';

  @override
  String dose_inBinName(String name) {
    return '$name (in Recently deleted)';
  }

  @override
  String get food_categoryMeal => 'Meal';

  @override
  String get food_categorySnack => 'Snack';

  @override
  String get food_categoryDrink => 'Drink';

  @override
  String get food_categoryWater => 'Water';

  @override
  String get food_notSpecified => 'Food/drink (not specified)';

  @override
  String get food_empty => 'No food or drink logged yet.';

  @override
  String get food_add => 'Add food or drink';

  @override
  String get food_addTooltip => 'Add food or drink';

  @override
  String get foodForm_titleNew => 'New food or drink';

  @override
  String get foodForm_titleEdit => 'Edit food or drink';

  @override
  String get foodForm_save => 'Save';

  @override
  String get foodForm_categoryLabel => 'Category';

  @override
  String get foodForm_descriptionLabel => 'What';

  @override
  String get foodForm_descriptionHint => 'e.g. 2 rotis, dal';

  @override
  String get foodForm_quantityLabel => 'Quantity';

  @override
  String get foodForm_quantityHint => 'e.g. 1 bowl, 250 ml';

  @override
  String get foodForm_startLabel => 'Time';

  @override
  String get foodForm_endLabel => 'End time';

  @override
  String get foodForm_notesLabel => 'Notes';

  @override
  String get foodDetail_title => 'Food & drink';

  @override
  String get foodDetail_edit => 'Edit';

  @override
  String get foodDetail_delete => 'Delete';

  @override
  String get foodDetail_missing => 'This item no longer exists.';

  @override
  String get foodDetail_deleted => 'Moved to Recently deleted.';

  @override
  String get foodDetail_attachments => 'Attachments';

  @override
  String get foodDetail_inBin => 'This record is in Recently deleted.';

  @override
  String get activity_typeWakeUp => 'Wake up';

  @override
  String get activity_typeSleep => 'Sleep';

  @override
  String get activity_typeWalk => 'Walk';

  @override
  String get activity_typeRun => 'Run';

  @override
  String get activity_typeExercise => 'Exercise';

  @override
  String get activity_typeYoga => 'Yoga';

  @override
  String get activity_typeSitting => 'Sitting';

  @override
  String get activity_typeBathroom => 'Bathroom';

  @override
  String get activity_typeOther => 'Other';

  @override
  String get activity_notSpecified => 'Activity (not specified)';

  @override
  String get activity_otherNoName => 'Other activity';

  @override
  String get activity_ongoing => 'Ongoing';

  @override
  String get activities_empty => 'No activities logged yet.';

  @override
  String get activities_add => 'Add activity';

  @override
  String get activities_addTooltip => 'Add activity';

  @override
  String get activityForm_titleNew => 'New activity';

  @override
  String get activityForm_titleEdit => 'Edit activity';

  @override
  String get activityForm_save => 'Save';

  @override
  String get activityForm_typeLabel => 'Activity';

  @override
  String get activityForm_customNameLabel => 'Name of the activity';

  @override
  String get activityForm_startLabel => 'Start';

  @override
  String get activityForm_endLabel => 'End';

  @override
  String get activityForm_notesLabel => 'Notes';

  @override
  String get activityDetail_title => 'Activity';

  @override
  String get activityDetail_edit => 'Edit';

  @override
  String get activityDetail_delete => 'Delete';

  @override
  String get activityDetail_missing => 'This item no longer exists.';

  @override
  String get activityDetail_deleted => 'Moved to Recently deleted.';

  @override
  String get activityDetail_status => 'Status';

  @override
  String get activityDetail_attachments => 'Attachments';

  @override
  String get activityDetail_inBin => 'This record is in Recently deleted.';

  @override
  String get timer_symptom => 'Symptom';

  @override
  String timer_bannerLine(String title, String start, String elapsed) {
    return '$title · started $start · $elapsed';
  }

  @override
  String get timer_stop => 'Stop';

  @override
  String get timer_stopNow => 'Stop now';

  @override
  String get timer_stillGoing => 'Still going?';

  @override
  String get timer_setEnd => 'Set end time…';

  @override
  String get timer_setEndTitle => 'Set end time';

  @override
  String get timer_setEndSave => 'Save';

  @override
  String get timer_cancel => 'Cancel';

  @override
  String get timer_endLabel => 'End';

  @override
  String get activityTimer_startTitle => 'Start a timer now?';

  @override
  String activityTimer_replaceBoth(String start, String end) {
    return 'This replaces the saved start $start and end $end when you save.';
  }

  @override
  String activityTimer_replaceStart(String start) {
    return 'This replaces the saved start $start when you save.';
  }

  @override
  String activityTimer_replaceEnd(String end) {
    return 'This replaces the saved end $end when you save.';
  }

  @override
  String get activityTimer_startButton => 'Start timer';

  @override
  String get activityTimer_cancel => 'Cancel';

  @override
  String get activityTimer_stopAndStartNew => 'Stop it and start new';

  @override
  String get activityTimer_startOver => 'Start over from now';

  @override
  String timer_stopNamed(String name) {
    return 'Stop $name';
  }

  @override
  String timer_restartNamed(String name) {
    return 'Restart $name';
  }

  @override
  String timer_restartTitle(String name) {
    return 'Restart $name?';
  }

  @override
  String timer_popupStarted(String title, String time) {
    return 'Timer started: $title · $time';
  }

  @override
  String timer_popupStopped(String title, String start, String end) {
    return 'Timer stopped: $title · $start – $end';
  }

  @override
  String timer_popupRestarted(String title, String time) {
    return 'Timer restarted: $title · $time';
  }

  @override
  String get timer_ok => 'OK';

  @override
  String activity_alreadyRunning(String name) {
    return 'A $name timer is already running.';
  }

  @override
  String activity_duplicate(String name) {
    return 'A $name with the same start and end is already saved.';
  }

  @override
  String get activity_openIt => 'Open it';

  @override
  String get symptom_notSpecified => 'Symptom (not described)';

  @override
  String get symptom_ongoing => 'Ongoing';

  @override
  String symptom_gone(String time) {
    return 'Gone $time';
  }

  @override
  String get symptom_noEnd => 'No end time';

  @override
  String get symptoms_empty => 'No symptoms logged yet.';

  @override
  String get symptoms_add => 'Add symptom';

  @override
  String get symptoms_addTooltip => 'Add symptom';

  @override
  String get symptomForm_titleNew => 'New symptom';

  @override
  String get symptomForm_titleEdit => 'Edit symptom';

  @override
  String get symptomForm_save => 'Save';

  @override
  String get symptomForm_descriptionLabel => 'What did you notice?';

  @override
  String get symptomForm_bodyAreaLabel => 'Where on the body';

  @override
  String get symptomForm_severityLabel => 'Severity (1–10)';

  @override
  String get symptomForm_severityNotSet => 'Not set';

  @override
  String get symptomForm_startLabel => 'Noticed at';

  @override
  String get symptomForm_endLabel => 'Went away at';

  @override
  String get symptomForm_endHint =>
      'Around what time did you notice it was gone? Blank means still there or unknown.';

  @override
  String get symptomForm_notesLabel => 'Notes';

  @override
  String get symptomForm_remediesHeading => 'Remedies taken';

  @override
  String get symptomForm_remediesHint => 'Did you do anything to feel better?';

  @override
  String get symptomForm_reliefHeading => 'Relief noticed';

  @override
  String get symptomForm_reliefHint => 'Did you feel any relief?';

  @override
  String get symptomForm_addSection => '+ Add a section';

  @override
  String get symptomForm_sectionNameLabel => 'Section name';

  @override
  String get symptomForm_removeSection => 'Remove this section';

  @override
  String get entryList_add => 'Add an entry';

  @override
  String get entryList_remove => 'Remove this entry';

  @override
  String get entryList_textLabel => 'What';

  @override
  String get entryList_timeLabel => 'Time';

  @override
  String get symptomDetail_title => 'Symptom';

  @override
  String get symptomDetail_edit => 'Edit';

  @override
  String get symptomDetail_delete => 'Delete';

  @override
  String get symptomDetail_missing => 'This item no longer exists.';

  @override
  String get symptomDetail_deleted => 'Moved to Recently deleted.';

  @override
  String get symptomDetail_status => 'Status';

  @override
  String get symptomDetail_attachments => 'Attachments';

  @override
  String get symptomDetail_inBin => 'This record is in Recently deleted.';

  @override
  String get timer_wentAway => 'It went away now';

  @override
  String timer_popupWentAway(String title, String start, String end) {
    return 'Went away: $title · $start – $end';
  }

  @override
  String timer_popupSymptomRestarted(String title, String time) {
    return 'Symptom restarted: $title · $time';
  }

  @override
  String get visitForm_linkedSymptomsHeading => 'Linked symptoms';

  @override
  String get visitForm_noSymptoms => 'No symptoms to link yet.';

  @override
  String get visitDetail_linkedSymptoms => 'Linked symptoms';

  @override
  String get link_symptomInBin => 'A symptom in Recently deleted';

  @override
  String symptomName_title(String time) {
    return 'Symptom started · $time';
  }

  @override
  String get symptomName_skip => 'Skip';

  @override
  String get symptomName_save => 'Save';

  @override
  String timeline_timesShownIn(String zone) {
    return 'Times shown in $zone';
  }

  @override
  String get timeline_startDate => 'Start date';

  @override
  String get timeline_length1 => '1 day';

  @override
  String get timeline_length7 => '1 week';

  @override
  String get timeline_length30 => '1 month';

  @override
  String get timeline_nothingRecorded => 'Nothing recorded';

  @override
  String get timeline_loadFailed => 'The timeline could not be loaded.';

  @override
  String get timeline_visitLabel => 'Doctor visit';

  @override
  String get timeline_medicinesLabel => 'Medicines';

  @override
  String get timeline_foodLabel => 'Food/drink';

  @override
  String get timeline_activityLabel => 'Activity';

  @override
  String get timeline_symptomLabel => 'Symptom';

  @override
  String get timeline_remedyLabel => 'Symptom remedy';

  @override
  String get timeline_reliefLabel => 'Symptom relief';

  @override
  String get timeline_continued => '(continued)';

  @override
  String get timeline_ongoing => 'ongoing';

  @override
  String get timeline_startNotRecorded => '(start not recorded)';

  @override
  String timeline_until(String time) {
    return 'until $time';
  }

  @override
  String timeline_untilNextDay(String time) {
    return '→ next day $time';
  }

  @override
  String timeline_untilLater(String time) {
    return '→ $time';
  }

  @override
  String get timeline_doseSubstitute => 'substitute';

  @override
  String get timeline_symptomPlainName => 'Symptom';

  @override
  String timeline_symptomWentAway(String name) {
    return '$name went away';
  }

  @override
  String timeline_symptomFor(String name) {
    return '(for: $name)';
  }

  @override
  String timeline_symptomSeverity(int severity) {
    return 'severity $severity';
  }

  @override
  String get timeline_untitledSection => 'Untitled section';

  @override
  String get timeline_entryNoText => '(no description)';

  @override
  String get timeline_remediesHeading => 'Remedies';

  @override
  String get timeline_reliefHeading => 'Relief';

  @override
  String get today_entriesHeading => 'Today\'s entries';

  @override
  String get export_timeline => 'Timeline';

  @override
  String get export_includeAttachments => 'Include attachments';

  @override
  String get export_chooseSomething => 'Choose at least one thing to export.';

  @override
  String get export_create => 'Create PDF';

  @override
  String get export_stagePlanning => 'Planning';

  @override
  String get export_stageAttachments => 'Preparing attachments';

  @override
  String get export_stageTextImages => 'Preparing text images';

  @override
  String get export_stageBuilding => 'Building PDF';

  @override
  String export_large(int size) {
    return 'This PDF may be about $size MB, which can be too large for some phones.';
  }

  @override
  String get export_createAnyway => 'Create anyway';

  @override
  String get export_tooManyPages =>
      'The attached PDFs have more than 100 pages, too many to include. Create the PDF without attachments?';

  @override
  String get export_createWithoutAttachments => 'Create without attachments';

  @override
  String get export_saved => 'PDF saved.';

  @override
  String get export_ok => 'OK';

  @override
  String get export_cancel => 'Cancel';

  @override
  String get export_notEncrypted =>
      'This PDF is NOT encrypted. Anyone with the file can read it.';

  @override
  String get export_continue => 'Continue';

  @override
  String get export_save => 'Save';

  @override
  String get export_share => 'Share';

  @override
  String get export_saveFailed => 'Couldn\'t save the file.';

  @override
  String get export_shareFailed => 'Couldn\'t share the file.';

  @override
  String get export_pagePreview => 'Page 1 of the PDF';

  @override
  String get export_errorMemory =>
      'Too many attachments to include. Try without attachments or a shorter period.';

  @override
  String get export_errorTextImages =>
      'Couldn\'t create the PDF. Please keep the app open while it is being created.';

  @override
  String get export_errorUnsafeText =>
      'Couldn\'t create the PDF. Please try again.';

  @override
  String get export_errorStorage =>
      'Out of space. Clear some storage and retry.';

  @override
  String get export_errorOther =>
      'Couldn\'t create the PDF. A file may be damaged. Please try again a couple of times.';

  @override
  String pdf_untilNextDay(String time) {
    return 'until next day $time';
  }

  @override
  String pdf_untilLater(String time) {
    return 'until $time';
  }

  @override
  String get pdf_title => 'Everkept';

  @override
  String pdf_profile(String name) {
    return 'Profile: $name';
  }

  @override
  String pdf_dateOfBirth(String date) {
    return 'Date of birth: $date';
  }

  @override
  String pdf_doctorNotes(String notes) {
    return 'Notes for doctor: $notes';
  }

  @override
  String pdf_period(String from, String to) {
    return 'Period: $from – $to';
  }

  @override
  String pdf_periodOneDay(String date) {
    return 'Period: $date';
  }

  @override
  String pdf_categories(String names) {
    return 'Included: $names';
  }

  @override
  String pdf_generated(String dateTime) {
    return 'Generated: $dateTime';
  }

  @override
  String pdf_timesShownIn(String abbreviation, String zone) {
    return 'Times shown in $abbreviation ($zone)';
  }

  @override
  String get pdf_disclaimer =>
      'All information was entered by the patient. Times are the patient\'s estimates. This is not a medical document.';

  @override
  String pdf_footer(String page, String pages) {
    return 'Page $page of $pages · Generated by Everkept';
  }

  @override
  String get pdf_sectionMedicineDoses => 'Medicine doses';

  @override
  String get pdf_sectionAttachments => 'Attachments';

  @override
  String pdf_field(String label, String value) {
    return '$label: $value';
  }

  @override
  String get pdf_fieldReason => 'Reason';

  @override
  String get pdf_fieldHospital => 'Hospital / clinic';

  @override
  String get pdf_fieldDoctor => 'Doctor';

  @override
  String get pdf_fieldVisitTime => 'Visit time';

  @override
  String get pdf_fieldLinkedSymptoms => 'Linked symptoms';

  @override
  String get pdf_fieldMedicinesPrescribed => 'Medicines prescribed';

  @override
  String get pdf_fieldNotes => 'Notes';

  @override
  String get pdf_fieldForm => 'Form';

  @override
  String get pdf_fieldAmountPerDose => 'Amount per dose';

  @override
  String get pdf_fieldPrescribed => 'Prescribed by a doctor';

  @override
  String get pdf_fieldPrescribedAtVisit => 'Prescribed at visit';

  @override
  String get pdf_fieldCourse => 'Course';

  @override
  String get pdf_fieldStatus => 'Status';

  @override
  String get pdf_fieldSchedule => 'Schedule';

  @override
  String get pdf_fieldBodyArea => 'Where on the body';

  @override
  String get pdf_fieldSeverity => 'Severity';

  @override
  String get pdf_fieldNoticed => 'Noticed at';

  @override
  String get pdf_fieldWentAway => 'Went away at';

  @override
  String get pdf_fieldRemedies => 'Remedies taken';

  @override
  String get pdf_fieldRelief => 'Relief noticed';

  @override
  String pdf_dateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pdf_dateFrom(String date) {
    return 'from $date';
  }

  @override
  String pdf_timeRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get pdf_medicineRecord => 'Medicine';

  @override
  String pdf_caption(
    String fileName,
    String label,
    String record,
    String date,
  ) {
    return '$fileName · $label · $record · $date';
  }

  @override
  String pdf_captionPage(String caption, int page, int pages) {
    return '$caption · Page $page of $pages';
  }

  @override
  String get pdf_attachmentProtected =>
      'Password-protected PDF, not included. View it in the Everkept app.';

  @override
  String get pdf_attachmentUnreadable =>
      'Attachment could not be included (file can\'t be read)';

  @override
  String get settings_backup => 'Back up to file';

  @override
  String get backup_title => 'Back up to file';

  @override
  String backup_profileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profiles',
      one: '1 profile',
    );
    return '$_temp0';
  }

  @override
  String backup_recordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String backup_attachmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '1 attachment',
    );
    return '$_temp0';
  }

  @override
  String backup_sizeWithout(String size) {
    return 'Size without attachments: about $size';
  }

  @override
  String backup_sizeWith(String size) {
    return 'Size with attachments: about $size';
  }

  @override
  String backup_sizeKb(int value) {
    return '$value KB';
  }

  @override
  String backup_sizeMb(String value) {
    return '$value MB';
  }

  @override
  String get backup_includeAttachments => 'Include attachments';

  @override
  String get backup_password => 'Backup password';

  @override
  String get backup_passwordConfirm => 'Confirm password';

  @override
  String get backup_passwordTooShort => 'Use at least 8 characters.';

  @override
  String get backup_passwordMismatch => 'The passwords don\'t match.';

  @override
  String get backup_forgetWarning =>
      'If you forget this password the backup cannot be opened. We cannot recover it.';

  @override
  String get backup_uninstallNote =>
      'If you uninstall the app, your data is erased unless you have a backup.';

  @override
  String get backup_strongPasswordNote =>
      'Use a strong password. Anyone with the file can try to guess it.';

  @override
  String get backup_create => 'Create backup';

  @override
  String get backup_creating => 'Creating the backup';

  @override
  String get backup_ready =>
      'Your backup is ready. You can save it or share it once.';

  @override
  String get backup_saved => 'Backup saved.';

  @override
  String get backup_ok => 'OK';

  @override
  String get backup_noSpace => 'Not enough storage space. Nothing was changed.';

  @override
  String get settings_restore => 'Restore from file';

  @override
  String get keyUnreadable_restore => 'Restore from a backup file';

  @override
  String get restore_title => 'Restore from file';

  @override
  String get restore_pickText =>
      'Choose a backup file. Nothing changes until you confirm.';

  @override
  String get restore_pickFile => 'Choose file';

  @override
  String get restore_pickAnother => 'Choose another file';

  @override
  String get restore_continue => 'Continue';

  @override
  String get restore_working => 'Please keep the app open';

  @override
  String get restore_damaged => 'Wrong password or damaged file';

  @override
  String get restore_newerVersion =>
      'This backup was made by a newer version of the app. Please update the app first.';

  @override
  String get restore_incomplete => 'The backup file is incomplete';

  @override
  String restore_madeOn(String date) {
    return 'Backup made on $date';
  }

  @override
  String restore_visitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doctor visits',
      one: '1 doctor visit',
    );
    return '$_temp0';
  }

  @override
  String restore_medicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicines',
      one: '1 medicine',
    );
    return '$_temp0';
  }

  @override
  String restore_doseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicine doses',
      one: '1 medicine dose',
    );
    return '$_temp0';
  }

  @override
  String restore_foodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count food and drink entries',
      one: '1 food or drink entry',
    );
    return '$_temp0';
  }

  @override
  String restore_activityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String restore_symptomCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count symptoms',
      one: '1 symptom',
    );
    return '$_temp0';
  }

  @override
  String get restore_withAttachments => 'Attachments are included';

  @override
  String get restore_withoutAttachments => 'Attachments are not included';

  @override
  String get restore_merge => 'Merge';

  @override
  String get restore_replace => 'Replace';

  @override
  String get restore_cancel => 'Cancel';

  @override
  String get restore_replaceWarning =>
      'Everything on this phone will be replaced by the backup.';

  @override
  String get restore_typeReplace => 'Type REPLACE to confirm';

  @override
  String get restore_replaceEverything => 'Replace everything';

  @override
  String restore_noDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'No duplicates found. $_temp0 will be added.';
  }

  @override
  String restore_noDuplicatesWithAttachments(int count, int attachments) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      attachments,
      locale: localeName,
      other: '$attachments attachments',
      one: '1 attachment',
    );
    return 'No duplicates found. $_temp0 will be added, and $_temp1.';
  }

  @override
  String restore_duplicatesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count possible duplicates',
      one: '1 possible duplicate',
    );
    return '$_temp0 found.';
  }

  @override
  String get restore_keepAll => 'Keep all (both copies)';

  @override
  String get restore_reviewOneByOne => 'Review one by one';

  @override
  String get restore_review => 'Review duplicates';

  @override
  String get restore_compare => 'Compare';

  @override
  String get restore_selectAll => 'Select all';

  @override
  String restore_select(int number) {
    return 'Select duplicate $number';
  }

  @override
  String get restore_usePhone => 'Use phone version';

  @override
  String get restore_useBackup => 'Use backup version';

  @override
  String get restore_keepBoth => 'Keep both';

  @override
  String get restore_keepVersion => 'Keep this version';

  @override
  String get restore_notDecided => 'Not decided';

  @override
  String get restore_answerPhone => 'Phone version';

  @override
  String get restore_answerBackup => 'Backup version';

  @override
  String get restore_onThisPhone => 'On this phone';

  @override
  String get restore_fromBackup => 'From backup file';

  @override
  String restore_differs(String label) {
    return '$label (different)';
  }

  @override
  String restore_result(int added, int replaced, int skipped) {
    return 'Added $added · Replaced $replaced · Skipped $skipped';
  }

  @override
  String restore_resultAttachments(int count) {
    return 'Attachments added: $count';
  }

  @override
  String get restore_done => 'Done';

  @override
  String get restore_profileDiffers =>
      'This profile has different details in the backup.';

  @override
  String get restore_samePersonQuestion =>
      'A profile with the same name and date of birth is on this phone.';

  @override
  String get restore_samePerson => 'Same person (merge into existing)';

  @override
  String get restore_differentPerson => 'Different person (add as new profile)';

  @override
  String restore_profileInBin(String name) {
    return 'The profile $name from the backup is in Recently deleted on this phone.';
  }

  @override
  String get restore_cancelRestoreFirst => 'Cancel and restore it first';

  @override
  String get restore_addAsNew => 'Add as new profile';

  @override
  String restore_nameUsed(String name) {
    return 'The name $name is already used. Enter another name.';
  }

  @override
  String get restore_sameName =>
      'Both profiles have the same name. Choose which one to rename.';

  @override
  String get restore_renameBackup => 'Rename the profile from the backup';

  @override
  String get restore_renamePhone => 'Rename the profile on this phone';

  @override
  String get restore_newName => 'New name';

  @override
  String get restore_useName => 'Use this name';

  @override
  String get restore_enterNewName => 'Enter a new name';

  @override
  String get restore_nameInvalid =>
      'Use 1 to 40 letters, with single spaces between words.';

  @override
  String get restore_nameTaken => 'This name is already used.';

  @override
  String get restore_notSet => 'Not set';

  @override
  String get restore_linkedElsewhere => 'A record that is not shown here';

  @override
  String get restore_profileName => 'Name';

  @override
  String get restore_profileBirthDate => 'Date of birth';

  @override
  String get restore_profileNotes => 'Notes for doctor';

  @override
  String get restore_fieldStart => 'Start';

  @override
  String get restore_fieldEnd => 'End';

  @override
  String get restore_fieldRecorded => 'Recorded';

  @override
  String get restore_fieldMedicine => 'Medicine';

  @override
  String get restore_fieldWhat => 'What';

  @override
  String get restore_fieldActivity => 'Activity';

  @override
  String get restore_fieldCustomName => 'Name';

  @override
  String get restore_fieldBodyArea => 'Where on the body';

  @override
  String get restore_fieldSeverity => 'Severity';

  @override
  String get restore_fieldRemedy => 'Remedy';

  @override
  String get restore_fieldRelief => 'Relief';

  @override
  String get restore_fieldSection => 'Section';

  @override
  String get restore_fieldAttachment => 'Attachment';

  @override
  String get restore_typeVisit => 'Doctor visit';

  @override
  String get restore_typeMedicine => 'Medicine';

  @override
  String get restore_typeDose => 'Medicine dose';

  @override
  String get restore_typeFood => 'Food or drink';

  @override
  String get restore_typeActivity => 'Activity';

  @override
  String get restore_typeSymptom => 'Symptom';

  @override
  String get notif_timersChannelName => 'Timers';

  @override
  String get notif_timersChannelDescription =>
      'Shows a running timer, with a Stop button.';

  @override
  String get notif_remindersChannelName => 'Reminders';

  @override
  String get notif_remindersChannelDescription =>
      'Medicine, water, food, sleep and exercise reminders.';

  @override
  String get notif_timerRunning => 'Timer running';

  @override
  String get notif_stopAction => 'Stop';

  @override
  String get notif_reminderGeneric => 'Everkept reminder';

  @override
  String get notif_waterKeepGoing =>
      'Open Everkept to keep water reminders going';

  @override
  String get notif_permTitle =>
      'Show running timers in the notification shade?';

  @override
  String get notif_permBody =>
      'Everkept can show a notification while a timer runs, with a Stop button. Without it the timers still work. You can change this later in Android Settings, under Apps, Everkept, Notifications.';

  @override
  String get notif_permAllow => 'Allow';

  @override
  String get notif_permTimerDenied =>
      'Notifications are off, so the timer shows only in the app. Turn them on in Android Settings, under Apps, Everkept, Notifications, then in this app\'s Settings.';

  @override
  String get notif_permNotNow => 'Not now';

  @override
  String get settings_notifSection => 'Notifications';

  @override
  String get settings_notifMasterSwitch => 'Notifications';

  @override
  String get settings_notifMasterHint =>
      'Off: no reminder or timer notification at all. Your reminders keep their own on/off.';

  @override
  String get reminders_masterOff => 'Notifications are off in Settings';

  @override
  String get settings_notifBlockedNote =>
      'Android is blocking notifications for Everkept.';

  @override
  String get settings_notifBlockedButton => 'Open Android settings';

  @override
  String get settings_notifDetailsSwitch => 'Show details in notifications';

  @override
  String get settings_notifDetailsHint =>
      'Off: notifications only say that a timer or reminder is on.';

  @override
  String get settings_notifDetailsWarnTitle => 'Show details in notifications?';

  @override
  String get settings_notifDetailsWarnBody =>
      'Notifications will then show the names of your timers and the text of your reminders, for example medicine names. Anyone who sees your notification shade can read them.';

  @override
  String get settings_notifDetailsWarnConfirm => 'Show details';

  @override
  String get settings_notifDetailsWarnCancel => 'Keep them hidden';

  @override
  String notif_medicineTake(String medicine) {
    return 'Take $medicine';
  }

  @override
  String get notif_waterReminder => 'Time to drink water';

  @override
  String get notif_foodReminder => 'Time to eat';

  @override
  String get notif_sleepReminder => 'Time to get ready for bed';

  @override
  String get notif_exerciseReminder => 'Time to exercise';

  @override
  String get medicineForm_remindMe => 'Remind me';

  @override
  String get medicineForm_remindHint =>
      'Pick a time or a time of day to get a reminder';

  @override
  String get notif_permReminderTitle => 'Allow reminders?';

  @override
  String get notif_permReminderBody =>
      'Everkept needs to show notifications to remind you. If you do not allow it, the reminder is saved switched off. You can change this later in Android Settings, under Apps, Everkept, Notifications.';

  @override
  String get reminders_savedOff =>
      'Notifications are off, so the reminder was saved switched off. Turn them on in Android Settings, under Apps, Everkept, Notifications, then in this app\'s Settings.';

  @override
  String get reminders_empty => 'No reminders yet. Tap + to add one.';

  @override
  String get reminders_add => 'Add a reminder';

  @override
  String get reminders_notificationsOff =>
      'Notifications are off for Everkept. Turn them on in Android Settings, under Apps, Everkept, Notifications, then in this app\'s Settings, to get reminders.';

  @override
  String get reminders_typeMedicine => 'Medicine';

  @override
  String get reminders_typeWater => 'Water';

  @override
  String get reminders_typeFood => 'Meal';

  @override
  String get reminders_typeSleep => 'Bedtime';

  @override
  String get reminders_typeExercise => 'Exercise';

  @override
  String get reminders_medicineHint => 'Change it in the medicine\'s schedule.';

  @override
  String get reminders_everyDay => 'Every day';

  @override
  String get reminders_day0 => 'Mon';

  @override
  String get reminders_day1 => 'Tue';

  @override
  String get reminders_day2 => 'Wed';

  @override
  String get reminders_day3 => 'Thu';

  @override
  String get reminders_day4 => 'Fri';

  @override
  String get reminders_day5 => 'Sat';

  @override
  String get reminders_day6 => 'Sun';

  @override
  String reminders_waterSummary(int minutes, String from, String to) {
    return 'Every $minutes min, $from to $to';
  }

  @override
  String get reminders_preciseTitle => 'Precise reminders';

  @override
  String get reminders_preciseHint =>
      'Reminders arrive at the exact minute. This needs Android\'s Alarms and reminders permission.';

  @override
  String get reminders_preciseExplainTitle => 'Allow exact alarms?';

  @override
  String get reminders_preciseExplainBody =>
      'To be on time to the minute, Android needs you to allow Alarms and reminders for Everkept on the next screen. Without it, reminders can be a few minutes late.';

  @override
  String get reminders_preciseDenied =>
      'Exact alarms are not allowed, so reminders stay approximate.';

  @override
  String get reminderForm_newTitle => 'New reminder';

  @override
  String get reminderForm_editTitle => 'Edit reminder';

  @override
  String get reminderForm_label => 'Name (optional)';

  @override
  String get reminderForm_time => 'Time';

  @override
  String get reminderForm_windowStart => 'First reminder';

  @override
  String get reminderForm_windowEnd => 'Last reminder';

  @override
  String get reminderForm_interval => 'Every (minutes, 15 to 120)';

  @override
  String get reminderForm_days => 'Days';

  @override
  String get reminderForm_enabled => 'Switched on';

  @override
  String get reminderForm_save => 'Save';

  @override
  String get reminderForm_saving => 'Saving…';

  @override
  String get reminderForm_medicines => 'Medicines';

  @override
  String get reminderForm_medicineStopped => 'Stopped';

  @override
  String get reminderForm_noMedicines =>
      'No saved medicines yet. Add one in Medicines first.';

  @override
  String get reminderForm_errorNoMedicine => 'Tick at least one medicine.';

  @override
  String get reminderForm_deleting => 'Deleting…';

  @override
  String get reminderForm_delete => 'Delete reminder';

  @override
  String get reminderForm_deleteTitle => 'Delete this reminder?';

  @override
  String get reminderForm_deleteConfirm => 'Delete';

  @override
  String get reminderForm_cancel => 'Cancel';

  @override
  String get reminderForm_errorInterval => 'Choose 15 to 120 minutes.';

  @override
  String get reminderForm_errorWindow =>
      'The last reminder must be after the first one.';

  @override
  String get reminderForm_errorDays => 'Choose at least one day.';

  @override
  String get reminderForm_errorTooManyFood =>
      'You can have up to 6 meal reminders.';

  @override
  String reminderForm_errorTooMany(int count) {
    return 'This would need $count alarms, and Android allows fewer. Use a longer interval or fewer reminders.';
  }

  @override
  String get reminderForm_errorTime => 'Choose a time.';

  @override
  String get notif_itemMissing => 'This item no longer exists.';

  @override
  String get reminders_batteryHelp =>
      'If reminders arrive late or not at all, allow Everkept to run in the background: Settings → Apps → Everkept → Battery → Unrestricted (the names differ by phone brand).';
}
