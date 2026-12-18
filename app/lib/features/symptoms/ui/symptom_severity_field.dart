import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/symptom_rules.dart';

/// The severity choice of the symptom form: "Not set" or 1 to 10
/// (`02_FEATURES.md` §9, PD-09).
class SymptomSeverityField extends StatelessWidget {
  /// Creates the field.
  const SymptomSeverityField({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  /// The chosen severity, or `null` for "Not set".
  final int? value;

  /// Called with the new severity.
  final ValueChanged<int?> onChanged;

  /// An error shown under the field.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return DropdownButtonFormField<int?>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: texts.symptomForm_severityLabel,
        errorText: errorText,
      ),
      items: [
        DropdownMenuItem<int?>(
          value: null,
          child: Text(texts.symptomForm_severityNotSet),
        ),
        for (
          var i = SymptomRules.minSeverity;
          i <= SymptomRules.maxSeverity;
          i++
        )
          DropdownMenuItem<int?>(value: i, child: Text('$i')),
      ],
      onChanged: onChanged,
    );
  }
}
