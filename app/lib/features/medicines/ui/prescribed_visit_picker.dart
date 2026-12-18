import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import 'medicine_texts.dart';

/// The "Prescribed at visit" picker of the medicine form (PD-29). Split from
/// the form in P10-T1c, behaviour unchanged.
class PrescribedVisitPicker extends StatelessWidget {
  /// Creates the picker of [visits] with [visitId] chosen.
  const PrescribedVisitPicker({
    super.key,
    required this.visitId,
    required this.visits,
    required this.onChanged,
  });

  /// The linked visit id, or null.
  final String? visitId;

  /// The visits of the profile, by id.
  final List<({String id, DoctorVisitInput content})> visits;

  /// Called with the chosen visit id, or null for none.
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final visitIds = {for (final v in visits) v.id};
    return DropdownButtonFormField<String?>(
      // A linked visit that is not in the list is in Recently deleted: it
      // stays linked and selected (Q-42).
      initialValue: visitId,
      isExpanded: true,
      decoration: InputDecoration(labelText: texts.medicineForm_visitLabel),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(texts.medicineForm_visitNone),
        ),
        if (visitId != null && !visitIds.contains(visitId))
          DropdownMenuItem<String?>(
            value: visitId,
            child: Text(texts.link_visitInBin, overflow: TextOverflow.ellipsis),
          ),
        for (final v in visits)
          DropdownMenuItem<String?>(
            value: v.id,
            child: Text(
              visitChoiceText(texts, v.content),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
