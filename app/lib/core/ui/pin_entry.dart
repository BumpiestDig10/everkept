import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'pin_pad.dart';

/// PIN entry: dots that show how many digits were typed, and a [PinPad].
///
/// OK is enabled from [minLength] digits and input stops at [maxLength]
/// (D-07: 4 to 8 digits). After OK the typed digits are cleared and
/// [onSubmit] gets the PIN. The PIN is never shown or logged.
class PinEntry extends StatefulWidget {
  /// Creates the entry. [enabled] false disables the pad.
  const PinEntry({
    super.key,
    required this.onSubmit,
    this.enabled = true,
    this.minLength = 4,
    this.maxLength = 8,
  });

  /// Called with the PIN when OK is pressed.
  final ValueChanged<String> onSubmit;

  /// False disables every key.
  final bool enabled;

  /// The fewest digits OK accepts.
  final int minLength;

  /// The most digits that can be typed.
  final int maxLength;

  @override
  State<PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends State<PinEntry> {
  String _digits = '';

  void _add(String digit) {
    if (_digits.length >= widget.maxLength) return;
    setState(() => _digits += digit);
  }

  void _back() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  void _submit() {
    final pin = _digits;
    setState(() => _digits = '');
    widget.onSubmit(pin);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: texts.pin_digitsEntered(_digits.length),
          excludeSemantics: true,
          child: SizedBox(
            height: 40,
            child: _digits.isEmpty
                ? Center(
                    child: Text(
                      texts.pin_hint,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _digits.length; i++)
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.circle,
                            size: 16,
                            color: scheme.primary,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        PinPad(
          enabled: widget.enabled,
          onDigit: _add,
          onBackspace: _back,
          onSubmit: _digits.length >= widget.minLength ? _submit : null,
        ),
      ],
    );
  }
}
