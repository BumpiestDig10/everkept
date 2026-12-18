import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/label_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../labels/domain/label.dart';
import '../../labels/providers.dart';
import '../domain/visit_rules.dart';

/// The hospital and doctor fields of the visit form (`02_FEATURES.md` §4).
/// Both are [LabelField]s over the labels shared by all profiles (PD-13); a
/// new typed value is added to the list when the visit is saved, in the
/// repository's transaction.
class VisitPlaceFields extends ConsumerWidget {
  /// Creates the two fields with their current texts.
  const VisitPlaceFields({
    super.key,
    required this.hospital,
    required this.doctor,
    required this.onHospitalChanged,
    required this.onDoctorChanged,
  });

  /// The current hospital text.
  final String hospital;

  /// The current doctor text.
  final String doctor;

  /// Called with the hospital text whenever it changes.
  final ValueChanged<String> onHospitalChanged;

  /// Called with the doctor text whenever it changes.
  final ValueChanged<String> onDoctorChanged;

  List<String> _values(WidgetRef ref, LabelType type) => [
    for (final label
        in ref.watch(labelsProvider(type)).asData?.value ?? const <Label>[])
      label.value,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelField(
          labels: _values(ref, LabelType.hospital),
          value: hospital,
          labelText: texts.visitForm_hospitalLabel,
          maxLength: VisitRules.maxHospitalLength,
          onChanged: onHospitalChanged,
        ),
        const SizedBox(height: 16),
        LabelField(
          labels: _values(ref, LabelType.doctor),
          value: doctor,
          labelText: texts.visitForm_doctorLabel,
          maxLength: VisitRules.maxDoctorLength,
          onChanged: onDoctorChanged,
        ),
      ],
    );
  }
}
