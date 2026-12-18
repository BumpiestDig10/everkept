import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../symptoms/domain/symptom.dart';
import '../../symptoms/providers.dart';

/// The "Linked symptoms" picker of the visit form (`02_FEATURES.md` §4,
/// PD-29): a checkbox per symptom of the profile, each shown by its date and
/// what was noticed. A linked symptom that is now in Recently deleted stays
/// selected as "A symptom in Recently deleted" until it is unticked (Q-42).
class VisitSymptomPicker extends ConsumerWidget {
  /// Creates the picker for the symptoms of [profileId]; [selected] are the
  /// linked symptom ids and [onChanged] gets the new list.
  const VisitSymptomPicker({
    super.key,
    required this.profileId,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  /// The profile whose symptoms are offered.
  final String? profileId;

  /// The ids of the linked symptoms.
  final List<String> selected;

  /// Called with the new list of linked ids.
  final ValueChanged<List<String>> onChanged;

  /// False greys the checkboxes out.
  final bool enabled;

  void _toggle(String id, bool on) => onChanged(
    on
        ? [...selected, id]
        : [
            for (final s in selected)
              if (s != id) s,
          ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final id = profileId;
    final list = id == null ? null : ref.watch(symptomListProvider(id));
    final visible = list?.value ?? const <SymptomRecord>[];
    final visibleIds = {for (final s in visible) s.id};
    // Linked ids that are not in the visible list are in the bin; wait for the
    // list before saying so.
    final binned = list != null && list.hasValue
        ? [
            for (final s in selected)
              if (!visibleIds.contains(s)) s,
          ]
        : const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.visitForm_linkedSymptomsHeading,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (visible.isEmpty && binned.isEmpty) Text(texts.visitForm_noSymptoms),
        for (final s in visible)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: selected.contains(s.id),
            onChanged: enabled ? (on) => _toggle(s.id, on ?? false) : null,
            title: Text(s.content.description ?? texts.symptom_notSpecified),
            subtitle: (s.content.start ?? s.content.end) != null
                ? EventTimeLabel(s.content.start ?? s.content.end)
                : EventTimeLabel.entered(s.createdUtcMs),
          ),
        for (final s in binned)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: true,
            onChanged: enabled ? (on) => _toggle(s, on ?? false) : null,
            title: Text(texts.link_symptomInBin),
          ),
      ],
    );
  }
}
