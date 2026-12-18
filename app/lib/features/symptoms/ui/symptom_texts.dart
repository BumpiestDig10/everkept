import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/display_converter.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../labels/domain/label.dart';
import '../../labels/providers.dart';
import '../domain/symptom.dart';

/// The main line of a symptom in lists: what the user noticed, or "Symptom
/// (not described)" when nothing was written (`02_FEATURES.md` §9, D-40).
String symptomTitle(AppLocalizations texts, SymptomInput symptom) =>
    symptom.description ?? texts.symptom_notSpecified;

/// Today's date (`YYYY-MM-DD`) in the display zone, for the "no future dates"
/// rule. The clock comes from [clockProvider] (C-06).
String symptomTodayDate(WidgetRef ref) {
  final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
  final zone = ref.read(displayZoneProvider).value;
  if (zone != null) return zone.localAt(nowMs).localDate;
  return LocalDate.fromUtc(
    DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true),
  );
}

/// [time] as text in the display zone and the 12/24-hour style of Settings
/// (PD-03), for sentences; `null` before the display zone is known.
String? symptomTimeText(WidgetRef ref, AppLocalizations texts, EventTime time) {
  final zone = ref.read(displayZoneProvider).value;
  if (zone == null) return null;
  final format = TimeFormat(
    texts: ArbTimeLabelTexts(texts),
    use24Hour: ref.read(use24HourProvider).value ?? false,
  );
  return format.eventTime(time, DisplayConverter(zone));
}

/// The status shown in lists: "Ongoing", "Gone ~4:30 PM IST" or "No end
/// time" (`02` §9). [goneTime] is the end already formatted, or `null`.
String symptomStatus(
  AppLocalizations texts,
  SymptomInput symptom, {
  required String? goneTime,
}) {
  if (symptom.isOngoing) return texts.symptom_ongoing;
  if (symptom.end != null && goneTime != null) {
    return texts.symptom_gone(goneTime);
  }
  return texts.symptom_noEnd;
}

/// The message for the first of [issues] on [field], or `null`.
String? symptomIssueText(
  AppLocalizations texts,
  List<RecordIssue<SymptomField>> issues,
  SymptomField field,
) {
  for (final issue in issues) {
    if (issue.field != field) continue;
    return switch (issue.kind) {
      RecordIssueKind.tooLong => texts.recordError_tooLong,
      RecordIssueKind.tooMany => texts.recordError_tooMany,
      RecordIssueKind.futureDate => texts.timeField_futureDate,
      RecordIssueKind.endNotAfterStart => texts.timeField_endNotAfter,
      RecordIssueKind.liveNotAllowed ||
      RecordIssueKind.invalid => texts.recordError_invalid,
    };
  }
  return null;
}

/// The saved custom section names to suggest (PD-13), or none while they load.
List<String> symptomSectionNames(WidgetRef ref) => [
  for (final label
      in ref.watch(labelsProvider(LabelType.symptomSection)).asData?.value ??
          const <Label>[])
    label.value,
];
