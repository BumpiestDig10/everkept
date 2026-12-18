import 'package:material_ui/material_ui.dart';

import '../../../core/ui/pin_entry.dart';
import '../../../l10n/app_localizations.dart';

/// Asks for a new PIN twice. [onChosen] gets the PIN when both entries match;
/// a mismatch shows "PINs don't match" and starts again.
class NewPinForm extends StatefulWidget {
  /// Creates the form. [firstPrompt] is shown for the first entry.
  const NewPinForm({
    super.key,
    required this.firstPrompt,
    required this.onChosen,
  });

  /// The text above the first entry.
  final String firstPrompt;

  /// Called with the PIN once it was entered twice the same.
  final ValueChanged<String> onChosen;

  @override
  State<NewPinForm> createState() => _NewPinFormState();
}

class _NewPinFormState extends State<NewPinForm> {
  String? _first;
  bool _mismatch = false;

  void _submit(String pin) {
    final first = _first;
    if (first == null) {
      setState(() {
        _first = pin;
        _mismatch = false;
      });
    } else if (first == pin) {
      widget.onChosen(pin);
    } else {
      setState(() {
        _first = null;
        _mismatch = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_mismatch)
          Text(
            texts.lockSetup_mismatch,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        Text(
          _first == null ? widget.firstPrompt : texts.lockSetup_confirmPin,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        PinEntry(onSubmit: _submit),
      ],
    );
  }
}
