import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/timeline_item.dart';
import 'timeline_navigation.dart';

/// The heading of one day, for example `Sun, 15 Nov 2026`.
class TimelineDayHeading extends StatelessWidget {
  /// Creates the heading for [date] (`YYYY-MM-DD`).
  const TimelineDayHeading(this.date, {super.key});

  /// The date, `YYYY-MM-DD`.
  final String date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(
        DateFormat('EEE, d MMM y').format(DateTime.parse(date)),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
  );
}

/// One line of the timeline; a tap opens the record it belongs to.
class TimelineLineTile extends StatelessWidget {
  /// Creates the tile for [item].
  const TimelineLineTile(this.item, {super.key});

  /// The line.
  final TimelineItem item;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(item.line),
    onTap: () => context.push(timelineRecordRoute(item)),
  );
}

/// "Nothing recorded" under a day without entries.
class TimelineNothingRecorded extends StatelessWidget {
  /// Creates the text.
  const TimelineNothingRecorded({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Text(AppLocalizations.of(context).timeline_nothingRecorded),
  );
}

/// One day's heading and its lines, or "Nothing recorded". Used on the
/// Today tab and, as rows of one lazy list, on the Timeline tab.
class TimelineDayView extends StatelessWidget {
  /// Creates the view of [day]. [showHeading] is false on the Today tab,
  /// which has its own heading.
  const TimelineDayView(this.day, {super.key, this.showHeading = true});

  /// The day to show.
  final TimelineDay day;

  /// Whether the date heading is shown.
  final bool showHeading;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (showHeading) TimelineDayHeading(day.date),
      if (day.items.isEmpty)
        const TimelineNothingRecorded()
      else
        for (final item in day.items) TimelineLineTile(item),
    ],
  );
}
