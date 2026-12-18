import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The only place in the app that builds a `TextField` (C-17, PD-16): the
/// keyboard's personalised learning and autocorrect are always off.
class AppTextField extends StatelessWidget {
  /// Creates a text field.
  ///
  /// [obscure] hides the text and turns suggestions off; [numeric] opens the
  /// number keyboard and accepts digits only.
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.errorText,
    this.obscure = false,
    this.numeric = false,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  /// Holds the text; optional.
  final TextEditingController? controller;

  /// The focus node; optional.
  final FocusNode? focusNode;

  /// The label above the text.
  final String? labelText;

  /// A hint shown while the field is empty.
  final String? hintText;

  /// An error shown under the field.
  final String? errorText;

  /// Hides the characters (passwords, PINs).
  final bool obscure;

  /// Number keyboard, digits only.
  final bool numeric;

  /// The longest text accepted, in characters.
  final int? maxLength;

  /// The number of lines; 1 for a single-line field.
  final int? maxLines;

  /// False greys the field out.
  final bool enabled;

  /// Focuses the field when the screen opens.
  final bool autofocus;

  /// What the keyboard's action key does.
  final TextInputAction? textInputAction;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called when the user presses the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: obscure,
      enableSuggestions: !obscure,
      autocorrect: false,
      enableIMEPersonalizedLearning: false,
      keyboardType: numeric ? TextInputType.number : null,
      inputFormatters: numeric
          ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
          : null,
      maxLength: maxLength,
      maxLines: obscure ? 1 : maxLines,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        errorText: errorText,
      ),
    );
  }
}
