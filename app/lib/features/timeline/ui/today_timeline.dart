import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/security_providers.dart';
import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/timeline_category.dart';
import '../providers.dart';
import 'arb_timeline_texts.dart';
import 'timeline_day_view.dart';

/// Today's entries on the Today tab: the timeline of one day (today in the
/// display zone, every category), drawn like the Timeline tab (`02` §12).
/// The router hands it to the Today tab, because feature folders may not
/// import each other's `ui/`.
class TodayTimeline extends ConsumerWidget {
  /// Creates the widget.
  const TodayTimeline({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileId = ref.watch(activeProfileIdProvider).value;
    final zone = ref.watch(displayZoneProvider).value;
    if (profileId == null || zone == null) return const SizedBox.shrink();
    final nowMs = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final timeline = ref
        .watch(
          timelineProvider(
            TimelineParams(
              profileId: profileId,
              startDate: zone.localAt(nowMs).localDate,
              lengthDays: 1,
              categories: TimelineCategory.all,
              texts: ArbTimelineTexts(AppLocalizations.of(context)),
            ),
          ),
        )
        .value;
    if (timeline == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          AppLocalizations.of(context).today_entriesHeading,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        TimelineDayView(timeline.days.single, showHeading: false),
      ],
    );
  }
}
