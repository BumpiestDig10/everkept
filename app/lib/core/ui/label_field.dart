import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../db/norm.dart';
import 'app_text_field.dart';

class _Option {
  const _Option(this.text, {required this.isNew});

  final String text;
  final bool isNew;
}

/// A text field for a label (PD-13, F-29): a drop-down of the saved labels
/// that match what is typed, plus free typing. A typed value that is not in
/// the list is offered as "+ Add '…'". The form keeps the text; the caller
/// saves a new value as a label through the labels repository in the record's
/// transaction, so the list only grows when the record is saved.
class LabelField extends StatefulWidget {
  /// Creates the field. [labels] are the saved labels of this kind and
  /// [value] is the current text; [onChanged] gets every change.
  const LabelField({
    super.key,
    required this.labels,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.maxLength = 120,
  });

  /// The saved labels to suggest.
  final List<String> labels;

  /// The current text.
  final String value;

  /// Called with the text whenever it changes or a suggestion is chosen.
  final ValueChanged<String> onChanged;

  /// The label above the field.
  final String? labelText;

  /// The longest text, in characters.
  final int maxLength;

  @override
  State<LabelField> createState() => _LabelFieldState();
}

class _LabelFieldState extends State<LabelField> {
  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(LabelField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The form changed the text from outside (for example a reset).
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Iterable<_Option> _options(TextEditingValue typed) {
    final text = typed.text.trim();
    final query = normalize(text);
    final matches = [
      for (final label in widget.labels)
        if (query.isEmpty || normalize(label).contains(query))
          _Option(label, isNew: false),
    ];
    final exists = widget.labels.any((l) => normalize(l) == query);
    if (text.isNotEmpty && !exists) matches.add(_Option(text, isNew: true));
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<_Option>(
        textEditingController: _controller,
        focusNode: _focus,
        optionsBuilder: _options,
        displayStringForOption: (option) => option.text,
        onSelected: (option) => widget.onChanged(option.text),
        fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
            AppTextField(
              controller: controller,
              focusNode: focusNode,
              labelText: widget.labelText,
              maxLength: widget.maxLength,
              onChanged: widget.onChanged,
              onSubmitted: (_) => onSubmitted(),
            ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            elevation: 4,
            child: SizedBox(
              width: constraints.maxWidth,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final option in options)
                      ListTile(
                        title: Text(
                          option.isNew
                              ? texts.labelField_add(option.text)
                              : option.text,
                        ),
                        onTap: () => onSelected(option),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
