import 'package:material_ui/material_ui.dart';

import '../../../core/ui/label_field.dart';
import '../../../core/ui/repeatable_entry_list.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/symptom.dart';
import '../domain/symptom_rules.dart';
import 'symptom_field_error.dart';

class _Draft {
  _Draft(this.key, this.name, this.entries);

  final int key;
  String name;
  List<RepeatableEntry> entries;
}

/// The custom sections of the symptom form: "+ Add a section" adds one (up to
/// five), each with a name (a `LabelField` of saved section names, PD-13) and
/// its own entry list; a section can be renamed or removed (`02_FEATURES.md`
/// §9, PD-09). It keeps its drafts itself and reports the whole list.
class SymptomSectionsEditor extends StatefulWidget {
  /// Creates the editor. [names] are the saved section names to suggest.
  const SymptomSectionsEditor({
    super.key,
    required this.initial,
    required this.names,
    required this.onChanged,
    this.errorText,
  });

  /// The sections to start with.
  final List<SymptomSectionInput> initial;

  /// The saved section names (labels of type symptom section).
  final List<String> names;

  /// Called with all sections after every change.
  final ValueChanged<List<SymptomSectionInput>> onChanged;

  /// An error shown under the editor.
  final String? errorText;

  @override
  State<SymptomSectionsEditor> createState() => _SymptomSectionsEditorState();
}

class _SymptomSectionsEditorState extends State<SymptomSectionsEditor> {
  final List<_Draft> _drafts = [];
  int _nextKey = 0;

  @override
  void initState() {
    super.initState();
    for (final s in widget.initial) {
      _drafts.add(
        _Draft(_nextKey++, s.name ?? '', [
          for (final e in s.entries)
            RepeatableEntry(text: e.text ?? '', time: e.time),
        ]),
      );
    }
  }

  void _report() => widget.onChanged([
    for (final d in _drafts)
      SymptomSectionInput(
        name: d.name,
        entries: [
          for (final e in d.entries)
            SymptomEntryInput(text: e.text, time: e.time),
        ],
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final draft in _drafts)
          Card(
            key: ValueKey(draft.key),
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LabelField(
                          labels: widget.names,
                          value: draft.name,
                          labelText: texts.symptomForm_sectionNameLabel,
                          maxLength: SymptomRules.maxSectionNameLength,
                          onChanged: (v) {
                            draft.name = v;
                            _report();
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: texts.symptomForm_removeSection,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          setState(() => _drafts.remove(draft));
                          _report();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RepeatableEntryList(
                    initial: draft.entries,
                    addTooltip: texts.entryList_add,
                    removeTooltip: texts.entryList_remove,
                    textLabel: texts.entryList_textLabel,
                    timeLabel: texts.entryList_timeLabel,
                    maxEntries: SymptomRules.maxEntriesPerList,
                    maxTextLength: SymptomRules.maxEntryTextLength,
                    onChanged: (rows) {
                      draft.entries = rows;
                      _report();
                    },
                  ),
                ],
              ),
            ),
          ),
        SymptomFieldError(widget.errorText),
        if (_drafts.length < SymptomRules.maxSections)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () {
                setState(() => _drafts.add(_Draft(_nextKey++, '', const [])));
                _report();
              },
              child: Text(texts.symptomForm_addSection),
            ),
          ),
      ],
    );
  }
}
