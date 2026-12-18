import 'package:material_ui/material_ui.dart';

import '../time/event_time.dart';
import 'app_text_field.dart';
import 'event_time_field.dart';

/// One row of a [RepeatableEntryList]: optional free text and an optional
/// time (`03_UI_SCREENS.md` §3).
final class RepeatableEntry {
  /// Creates a row; both parts may be empty.
  const RepeatableEntry({this.text = '', this.time});

  /// The typed text.
  final String text;

  /// The chosen time, or `null` for "Not set".
  final EventTime? time;
}

/// A list of entries (free text and an optional [EventTimeField]) with a "+"
/// button that adds a row and a remove icon on every row. Used for remedies,
/// relief and custom sections (PD-09). The widget keeps its rows itself, starts
/// from [initial] and reports the whole list through [onChanged].
class RepeatableEntryList extends StatefulWidget {
  /// Creates the list. The texts come from the caller (from ARB).
  const RepeatableEntryList({
    super.key,
    required this.initial,
    required this.onChanged,
    required this.addTooltip,
    required this.removeTooltip,
    required this.textLabel,
    required this.timeLabel,
    this.maxEntries = 20,
    this.maxTextLength = 500,
    this.enabled = true,
    this.errorText,
  });

  /// The rows to start with.
  final List<RepeatableEntry> initial;

  /// Called with all rows after every change.
  final ValueChanged<List<RepeatableEntry>> onChanged;

  /// Tooltip of the "+" button.
  final String addTooltip;

  /// Tooltip of the remove icon of a row.
  final String removeTooltip;

  /// Label of the text field of a row.
  final String textLabel;

  /// Label of the time field of a row.
  final String timeLabel;

  /// The most rows; "+" is hidden when it is reached.
  final int maxEntries;

  /// The longest text of a row, in characters.
  final int maxTextLength;

  /// False greys the buttons out.
  final bool enabled;

  /// An error shown under the list.
  final String? errorText;

  @override
  State<RepeatableEntryList> createState() => _RepeatableEntryListState();
}

class _Row {
  _Row(this.key, RepeatableEntry entry)
    : controller = TextEditingController(text: entry.text),
      time = entry.time;

  final int key;
  final TextEditingController controller;
  EventTime? time;
}

class _RepeatableEntryListState extends State<RepeatableEntryList> {
  final List<_Row> _rows = [];
  int _nextKey = 0;

  @override
  void initState() {
    super.initState();
    for (final entry in widget.initial) {
      _rows.add(_Row(_nextKey++, entry));
    }
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.controller.dispose();
    }
    super.dispose();
  }

  void _report() => widget.onChanged([
    for (final row in _rows)
      RepeatableEntry(text: row.controller.text, time: row.time),
  ]);

  void _add() {
    setState(() => _rows.add(_Row(_nextKey++, const RepeatableEntry())));
    _report();
  }

  void _remove(_Row row) {
    setState(() => _rows.remove(row));
    row.controller.dispose();
    _report();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in _rows)
          Card(
            key: ValueKey(row.key),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: row.controller,
                          labelText: widget.textLabel,
                          maxLines: 2,
                          maxLength: widget.maxTextLength,
                          enabled: widget.enabled,
                          onChanged: (_) => _report(),
                        ),
                        EventTimeField(
                          label: widget.timeLabel,
                          value: row.time,
                          onChanged: (value) {
                            setState(() => row.time = value);
                            _report();
                          },
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: widget.removeTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: widget.enabled ? () => _remove(row) : null,
                  ),
                ],
              ),
            ),
          ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.errorText!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (_rows.length < widget.maxEntries)
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton.filledTonal(
              tooltip: widget.addTooltip,
              icon: const Icon(Icons.add),
              onPressed: widget.enabled ? _add : null,
            ),
          ),
      ],
    );
  }
}
