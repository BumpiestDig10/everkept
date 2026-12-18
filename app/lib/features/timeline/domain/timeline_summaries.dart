import '../../activities/domain/activity.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../food/domain/food_entry.dart';
import '../../medicines/domain/dose.dart';
import '../../symptoms/domain/symptom.dart';
import 'timeline_texts.dart';

/// The words of one record in the timeline: [full] is the line text after the
/// time label (`Activity: Run`), [name] is its short form for a "(continued)"
/// line (`Run`).
final class RecordText {
  /// Creates the two forms of a record's text.
  const RecordText({required this.name, required this.full});

  /// The short name, for example `Run` or `Headache`.
  final String name;

  /// The text after the time label, for example `Activity: Run`.
  final String full;
}

String? _clean(String? text) {
  final trimmed = text?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

RecordText _labelled(String label, String? detail, String notSpecified) =>
    detail == null
    ? RecordText(name: notSpecified, full: notSpecified)
    : RecordText(name: detail, full: '$label: $detail');

/// A doctor visit: hospital and doctor, with the reason type in brackets;
/// the reason type alone; or "Doctor visit (not specified)" (D-40).
RecordText visitText(TimelineTexts t, DoctorVisitInput visit) {
  final place = [
    _clean(visit.hospitalName),
    _clean(visit.doctorName),
  ].whereType<String>().join(' · ');
  final type = visit.reasonType;
  final reason = type == null ? null : t.visitReasonName(type);
  final detail = place.isNotEmpty
      ? (reason == null ? place : '$place ($reason)')
      : reason;
  return _labelled(t.visitLabel, detail, t.visitNotSpecified);
}

/// A food or drink entry: what it was, with category and quantity in
/// brackets; "Food/drink (not specified)" when nothing is set (D-40).
RecordText foodText(TimelineTexts t, FoodEntryInput food) {
  final description = _clean(food.description);
  final category = food.category;
  final extras = [
    if (category != null) t.foodCategoryName(category),
    ?_clean(food.quantity),
  ];
  final detail = description == null
      ? (extras.isEmpty ? null : extras.join(', '))
      : (extras.isEmpty ? description : '$description (${extras.join(', ')})');
  return _labelled(t.foodLabel, detail, t.foodNotSpecified);
}

/// An activity: its type, the custom name of an Other one, "Other activity"
/// for Other without a name, "Activity (not specified)" when no type is set.
RecordText activityText(TimelineTexts t, ActivityInput activity) {
  final type = activity.type;
  final String? detail;
  if (type == null) {
    detail = null;
  } else if (type == ActivityType.other) {
    detail = _clean(activity.customName) ?? t.activityOtherNoName;
  } else {
    detail = t.activityTypeName(type);
  }
  return _labelled(t.activityLabel, detail, t.activityNotSpecified);
}

/// A medicine dose: `Pan-D 40 mg (1 tablet, before food); Calpol 650
/// (instead of: Dolo 650)`. A substitute item without an "Instead of" list
/// says "substitute"; an item without a medicine reads "Medicine not
/// specified"; a dose without items reads "Took medicine (not specified)".
RecordText doseText(TimelineTexts t, Dose dose) {
  final items = dose.content.items;
  if (items.isEmpty) {
    return RecordText(name: t.doseNotSpecified, full: t.doseNotSpecified);
  }
  final parts = <String>[
    for (var i = 0; i < items.length; i++) _doseItemText(t, dose, i),
  ];
  final detail = parts.join('; ');
  return RecordText(name: detail, full: '${t.medicinesLabel}: $detail');
}

String _doseItemText(TimelineTexts t, Dose dose, int index) {
  final item = dose.content.items[index];
  final name = index < dose.itemNames.length && dose.itemNames[index] != null
      ? dose.itemNames[index]!
      : t.doseMedicineNotSpecified;
  final relation = item.actualFoodRelation;
  final replaced = index < dose.itemReplaced.length
      ? dose.itemReplaced[index]
      : const <DoseReplaced>[];
  final details = [
    ?_clean(item.amount),
    if (relation != null) t.foodRelationName(relation),
    if (replaced.isNotEmpty)
      t.doseInsteadOf(
        [
          for (final r in replaced)
            r.medicineId == null ? t.doseDeletedName(r.name) : r.name,
        ].join(', '),
      )
    else if (item.isSubstitute)
      t.doseSubstitute,
  ];
  return details.isEmpty ? name : '$name (${details.join(', ')})';
}

/// The name of a symptom in a sentence: what the user noticed, or "Symptom".
String symptomName(TimelineTexts t, SymptomInput symptom) =>
    _clean(symptom.description) ?? t.symptomPlainName;

/// A symptom: what the user noticed, with body area and severity in
/// brackets, then its entries that have no clock time or bucket (they are
/// listed here instead of on their own line, PD-09). Without a description
/// the line starts with "Symptom (not described)" and has no label.
RecordText symptomText(TimelineTexts t, SymptomInput symptom) {
  final description = _clean(symptom.description);
  final severity = symptom.severity;
  final brackets = [
    ?_clean(symptom.bodyArea),
    if (severity != null) t.symptomSeverity(severity),
  ];
  final untimed = [
    ..._untimedGroup(t.remediesHeading, symptom.remedies),
    ..._untimedGroup(t.reliefHeading, symptom.relief),
    for (final section in symptom.sections)
      ..._untimedGroup(
        _clean(section.name) ?? t.untitledSection,
        section.entries,
      ),
  ];
  final extras = [
    if (brackets.isNotEmpty) ' (${brackets.join(', ')})',
    if (untimed.isNotEmpty) ' · ${untimed.join('; ')}',
  ].join();
  if (description != null) {
    return RecordText(
      name: description,
      full: '${t.symptomLabel}: $description$extras',
    );
  }
  final plain = t.symptomNotDescribed;
  return RecordText(name: plain, full: '$plain$extras');
}

/// The `heading: a, b` text of the entries of one list that are shown
/// inside the symptom line (no time, or a date only), or nothing.
List<String> _untimedGroup(String heading, List<SymptomEntryInput> entries) {
  final texts = [
    for (final entry in entries)
      if (!hasOwnLine(entry)) ?_clean(entry.text),
  ];
  return texts.isEmpty ? const [] : ['$heading: ${texts.join(', ')}'];
}

/// True when a symptom entry has its own timeline line: it has a clock time
/// or a bucket. An entry with a date only, or with no time, is listed inside
/// the symptom's line instead.
bool hasOwnLine(SymptomEntryInput entry) {
  final time = entry.time;
  return time != null && time.sortUtcMs != null;
}

/// The line text of a timed entry: `Symptom remedy: breathing exercise (for:
/// headache)`. [label] is the type label or the section name.
String symptomEntryText(
  TimelineTexts t,
  SymptomInput symptom,
  String label,
  SymptomEntryInput entry,
) {
  final description = _clean(symptom.description);
  final body = _clean(entry.text) ?? t.entryNoText;
  final forPart = description == null ? '' : ' ${t.symptomFor(description)}';
  return '$label: $body$forPart';
}
