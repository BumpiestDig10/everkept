import 'package:material_ui/material_ui.dart';

import '../../../core/domain/record_rules.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../symptoms/domain/symptom_rules.dart';

/// The dialog after "▶ Symptom started now" (`02_FEATURES.md` §9, owner Q-52):
/// "Symptom started · ~6:02 AM IST" with the field "What did you notice?" and
/// [Skip] / [Save]. It returns the typed text, or `null` for [Skip], Back, a
/// tap outside or an empty field; the symptom is already saved and running, so
/// leaving it unnamed writes nothing. Text over 2000 characters is refused like
/// in the form and the dialog stays open.
Future<String?> askSymptomName(BuildContext context, {required String time}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _SymptomNameDialog(time: time),
  );
}

class _SymptomNameDialog extends StatefulWidget {
  const _SymptomNameDialog({required this.time});

  final String time;

  @override
  State<_SymptomNameDialog> createState() => _SymptomNameDialogState();
}

class _SymptomNameDialogState extends State<_SymptomNameDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _tooLong = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = RecordRules.cleanText(_controller.text);
    if (!RecordRules.fitsLength(text, SymptomRules.maxDescriptionLength)) {
      setState(() => _tooLong = true);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.symptomName_title(widget.time)),
      content: SingleChildScrollView(
        child: AppTextField(
          controller: _controller,
          labelText: texts.symptomForm_descriptionLabel,
          maxLines: 3,
          autofocus: true,
          errorText: _tooLong ? texts.recordError_tooLong : null,
          onChanged: (_) {
            if (_tooLong) setState(() => _tooLong = false);
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.symptomName_skip),
        ),
        FilledButton(onPressed: _save, child: Text(texts.symptomName_save)),
      ],
    );
  }
}
