import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/symptom.dart';
import 'symptom_texts.dart';

/// The status chip of a symptom: "Ongoing", "Gone ~4:30 PM IST" or "No end
/// time" (`02_FEATURES.md` §9).
class SymptomStatusChip extends ConsumerWidget {
  /// Creates the chip for [symptom].
  const SymptomStatusChip({super.key, required this.symptom});

  /// The symptom's fields.
  final SymptomInput symptom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    // Watched, so the chip is drawn again once the zone and the 12/24 h
    // setting are known.
    ref.watch(displayZoneProvider);
    ref.watch(use24HourProvider);
    final end = symptom.end;
    final gone = end == null ? null : symptomTimeText(ref, texts, end);
    return Chip(label: Text(symptomStatus(texts, symptom, goneTime: gone)));
  }
}
