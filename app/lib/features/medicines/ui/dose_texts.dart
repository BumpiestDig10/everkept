import '../../../core/time/time_format.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/dose.dart';
import '../domain/food_relation_warning.dart';
import 'medicine_texts.dart';

/// The main line of a dose in lists: the medicines taken with their amounts
/// and, after each substitute item, its "instead of: …"; "Took medicine (not
/// specified)" when there are none (D-23, D-40, owner Q-44). An item with no
/// medicine picked reads "Medicine not specified" (EC-MED-10).
String doseTitle(AppLocalizations texts, Dose dose) {
  final c = dose.content;
  final parts = <String>[
    for (var i = 0; i < c.items.length; i++)
      [
        i < dose.itemNames.length && dose.itemNames[i] != null
            ? dose.itemNames[i]!
            : texts.dose_medicineNotSpecified,
        if (c.items[i].amount != null) '(${c.items[i].amount})',
        ?_insteadPart(texts, dose, i),
      ].join(' '),
  ];
  return parts.isEmpty ? texts.dose_notSpecified : parts.join(', ');
}

String? _insteadPart(AppLocalizations texts, Dose dose, int index) {
  final text = doseItemInsteadText(texts, dose, index);
  return text == null ? null : '($text)';
}

/// "instead of: A, B" for the medicines item [index] of [dose] was taken
/// instead of, or `null` when it has none.
String? doseItemInsteadText(AppLocalizations texts, Dose dose, int index) {
  if (index >= dose.itemReplaced.length || dose.itemReplaced[index].isEmpty) {
    return null;
  }
  return texts.dose_insteadOf(
    [
      for (final r in dose.itemReplaced[index])
        r.medicineId == null ? texts.dose_deletedName(r.name) : r.name,
    ].join(', '),
  );
}

/// The warning text of PD-28 under a dose item, for example
/// `⚠ Medicine A: doctor's instruction: after food (~8:00 AM), before food
/// (night)`. The instructions are only what the user entered.
String foodWarningText(
  AppLocalizations texts,
  FoodRelationWarning warning, {
  required String medicineName,
  required bool use24Hour,
}) {
  final labels = ArbTimeLabelTexts(texts);
  final format = TimeFormat(texts: labels, use24Hour: use24Hour);
  final parts = [
    for (final i in warning.instructions)
      () {
        final relation = foodRelationText(texts, i.relation).toLowerCase();
        if (i.minute != null) {
          return texts.dose_instruction(relation, format.clockText(i.minute!));
        }
        if (i.bucket != null) {
          return texts.dose_instructionBucket(
            relation,
            labels.bucketName(i.bucket!),
          );
        }
        return relation;
      }(),
  ];
  return texts.dose_warning(medicineName, parts.join(', '));
}
