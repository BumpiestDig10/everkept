import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// A number pad: digits 1 to 9, backspace, 0 and OK. Every key is at least
/// 48 dp high. It only reports key presses; [PinEntry] keeps the digits.
class PinPad extends StatelessWidget {
  /// Creates the pad. [onSubmit] is `null` while OK must be disabled.
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
    this.enabled = true,
  });

  /// Called with `'0'`…`'9'`.
  final ValueChanged<String> onDigit;

  /// Called when backspace is pressed.
  final VoidCallback onBackspace;

  /// Called when OK is pressed; `null` disables OK.
  final VoidCallback? onSubmit;

  /// False disables every key (for example during a lockout wait).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget digit(String d) =>
        _Key(onPressed: enabled ? () => onDigit(d) : null, child: Text(d));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(children: [for (final d in row) digit(d)]),
        Row(
          children: [
            _Key(
              onPressed: enabled ? onBackspace : null,
              tooltip: texts.pin_backspaceTooltip,
              child: Icon(
                Icons.backspace_outlined,
                semanticLabel: texts.pin_backspaceTooltip,
              ),
            ),
            digit('0'),
            _Key(
              onPressed: enabled ? onSubmit : null,
              filled: true,
              child: Text(texts.pin_okButton),
            ),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.filled = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final button = filled
        ? FilledButton(onPressed: onPressed, child: child)
        : FilledButton.tonal(onPressed: onPressed, child: child);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox(
          height: 56,
          child: tooltip == null
              ? button
              : Tooltip(
                  message: tooltip,
                  // The icon carries the label for TalkBack (P10-T2).
                  excludeFromSemantics: true,
                  child: button,
                ),
        ),
      ),
    );
  }
}
