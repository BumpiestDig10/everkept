import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/security_providers.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/doctor_visit.dart';

/// The shown name of a visit reason type (PD-05).
String visitReasonText(AppLocalizations texts, VisitReasonType type) =>
    switch (type) {
      VisitReasonType.generalCheckup => texts.visit_reasonGeneral,
      VisitReasonType.symptoms => texts.visit_reasonSymptoms,
      VisitReasonType.other => texts.visit_reasonOther,
    };

/// The main line of a visit in lists: hospital and doctor, else the reason
/// type, else "Doctor visit (not specified)" (D-40).
String visitTitle(AppLocalizations texts, DoctorVisitInput visit) {
  final place = [visit.hospitalName, visit.doctorName].whereType<String>();
  if (place.isNotEmpty) return place.join(' · ');
  final type = visit.reasonType;
  if (type != null) return visitReasonText(texts, type);
  return texts.visit_notSpecified;
}

/// Today's date (`YYYY-MM-DD`) in the display zone, for the "no future dates"
/// rule. The clock comes from [clockProvider] (C-06).
String todayDate(WidgetRef ref) {
  final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
  final zone = ref.read(displayZoneProvider).value;
  if (zone != null) return zone.localAt(nowMs).localDate;
  final utc = DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true);
  return LocalDate.fromUtc(utc);
}
