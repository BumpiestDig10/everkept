import '../../../core/time/time_format.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../domain/medicine.dart';

/// The shown name of a medicine form (PD-06).
String medicineFormText(AppLocalizations texts, MedicineForm form) =>
    switch (form) {
      MedicineForm.tablet => texts.medicine_formTablet,
      MedicineForm.capsule => texts.medicine_formCapsule,
      MedicineForm.syrup => texts.medicine_formSyrup,
      MedicineForm.injection => texts.medicine_formInjection,
      MedicineForm.drops => texts.medicine_formDrops,
      MedicineForm.inhaler => texts.medicine_formInhaler,
      MedicineForm.creamOintment => texts.medicine_formCreamOintment,
      MedicineForm.powder => texts.medicine_formPowder,
      MedicineForm.other => texts.medicine_formOther,
    };

/// The shown name of a food relation (PD-06).
String foodRelationText(AppLocalizations texts, FoodRelation relation) =>
    switch (relation) {
      FoodRelation.beforeFood => texts.medicine_foodBefore,
      FoodRelation.afterFood => texts.medicine_foodAfter,
      FoodRelation.emptyStomach => texts.medicine_foodEmptyStomach,
      FoodRelation.noInstruction => texts.medicine_foodNoInstruction,
    };

/// The shown name of a medicine status.
String medicineStatusText(AppLocalizations texts, MedicineStatus status) =>
    switch (status) {
      MedicineStatus.active => texts.medicine_statusActive,
      MedicineStatus.stopped => texts.medicine_statusStopped,
    };

/// The main line of a medicine in lists: name and strength, else "Unnamed
/// medicine" (D-40).
String medicineTitle(AppLocalizations texts, MedicineInput medicine) {
  final parts = [medicine.name, medicine.strength].whereType<String>();
  return parts.isEmpty ? texts.medicine_unnamed : parts.join(' ');
}

/// One schedule row as text, for example `8:00 AM · After food · 2 tablets`.
/// A schedule time has no zone (`05` §2.4).
String scheduleRowText(
  AppLocalizations texts,
  ScheduleTimeInput row, {
  required bool use24Hour,
}) {
  final labels = ArbTimeLabelTexts(texts);
  final format = TimeFormat(texts: labels, use24Hour: use24Hour);
  final minute = row.minute;
  final bucket = row.bucket;
  final relation = row.foodRelation;
  return [
    if (minute != null) format.clockText(minute),
    if (bucket != null) texts.time_sometimeIn(labels.bucketName(bucket)),
    if (relation != null) foodRelationText(texts, relation),
    if (row.amountOverride != null) row.amountOverride!,
  ].join(' · ');
}

/// A doctor visit as the medicine form and detail name it: `date · hospital ·
/// doctor`, or "Doctor visit (not specified)" when nothing is known
/// (`02_FEATURES.md` §5).
String visitChoiceText(AppLocalizations texts, DoctorVisitInput visit) {
  final place = [
    visit.hospitalName,
    visit.doctorName,
  ].whereType<String>().join(' · ');
  final date = visit.start?.localDate ?? visit.end?.localDate;
  final text = place.isEmpty ? texts.visit_notSpecified : place;
  return date == null ? text : '$date · $text';
}
