import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/timeline_category.dart';
import '../domain/timeline_length.dart';

/// The controls of the timeline: start date, length, category chips and, once
/// the export screen exists, the "Export PDF" button.
class TimelineControls extends StatelessWidget {
  /// Creates the controls.
  const TimelineControls({
    super.key,
    required this.startDate,
    required this.length,
    required this.categories,
    required this.zoneText,
    required this.onPickDate,
    required this.onLength,
    required this.onCategory,
    this.onExport,
  });

  /// The shown start date, `YYYY-MM-DD`.
  final String startDate;

  /// The chosen length.
  final TimelineLength length;

  /// The ticked categories.
  final Set<TimelineCategory> categories;

  /// "Times shown in IST".
  final String zoneText;

  /// The start-date button was pressed.
  final VoidCallback onPickDate;

  /// A length was chosen.
  final ValueChanged<TimelineLength> onLength;

  /// A category chip was toggled.
  final void Function(TimelineCategory category, bool selected) onCategory;

  /// "Export PDF"; `null` hides the button.
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String lengthText(TimelineLength l) => switch (l) {
      TimelineLength.day => t.timeline_length1,
      TimelineLength.week => t.timeline_length7,
      TimelineLength.month => t.timeline_length30,
    };
    String categoryText(TimelineCategory c) => switch (c) {
      TimelineCategory.doctorVisits => t.records_visits,
      TimelineCategory.medicines => t.records_medicines,
      TimelineCategory.food => t.records_food,
      TimelineCategory.activities => t.records_activities,
      TimelineCategory.symptoms => t.records_symptoms,
    };
    final date = DateFormat('d MMM y').format(DateTime.parse(startDate));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: onPickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text('${t.timeline_startDate}: $date'),
          ),
          const SizedBox(height: 8),
          SegmentedButton<TimelineLength>(
            showSelectedIcon: false,
            segments: [
              for (final l in TimelineLength.values)
                ButtonSegment(value: l, label: Text(lengthText(l))),
            ],
            selected: {length},
            onSelectionChanged: (s) => onLength(s.first),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in TimelineCategory.values)
                FilterChip(
                  label: Text(categoryText(c)),
                  selected: categories.contains(c),
                  onSelected: (on) => onCategory(c, on),
                ),
            ],
          ),
          if (onExport != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onExport,
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(t.more_export),
              ),
            ),
          const SizedBox(height: 8),
          Text(zoneText, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
