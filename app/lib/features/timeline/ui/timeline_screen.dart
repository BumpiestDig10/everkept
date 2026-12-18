import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/security_providers.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/timeline_category.dart';
import '../domain/timeline_length.dart';
import '../providers.dart';
import 'arb_timeline_texts.dart';
import 'timeline_controls.dart';
import 'timeline_day_view.dart';

/// Whether the "Export PDF" button shows: on since the export screen of
/// Phase 7 (`09_PHASES.md` P7).
const bool kExportEnabled = true;

/// The Timeline tab (F-19): running timers, the controls and the days of the
/// window in order, oldest first, in the phone's current zone (PD-19).
class TimelineScreen extends ConsumerStatefulWidget {
  /// Creates the screen. [runningTimers] are the timer banners; they live in
  /// `features/timers/`, which this feature may not import, so the router
  /// hands them in (like the Today tab).
  const TimelineScreen({super.key, this.runningTimers});

  /// The banners of the running timers (Q-49).
  final Widget? runningTimers;

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  TimelineLength _length = TimelineLength.day;
  Set<TimelineCategory> _categories = TimelineCategory.all;

  /// The start the user picked, or `null` for the latest allowed start.
  String? _picked;

  String _today() {
    final zone = ref.read(displayZoneProvider).value;
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    if (zone != null) return zone.localAt(nowMs).localDate;
    return LocalDate.fromUtc(
      DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true),
    );
  }

  String _start() {
    final picked = _picked;
    final today = _today();
    return picked == null
        ? latestAllowedStart(today, _length.days)
        : clampStart(picked, today, _length.days);
  }

  Future<void> _pickDate() async {
    final latest = DateTime.parse(latestAllowedStart(_today(), _length.days));
    final chosen = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_start()),
      firstDate: DateTime(2000),
      lastDate: latest,
    );
    if (chosen == null || !mounted) return;
    setState(
      () => _picked = LocalDate.format(chosen.year, chosen.month, chosen.day),
    );
  }

  void _setLength(TimelineLength length) => setState(() {
    _length = length;
    final picked = _picked;
    if (picked != null) _picked = clampStart(picked, _today(), length.days);
  });

  void _setCategory(TimelineCategory category, bool on) => setState(
    () => _categories = {
      ..._categories.where((c) => c != category),
      if (on) category,
    },
  );

  void _export(String start) {
    final uri = Uri(
      path: '/more/export',
      queryParameters: {
        'start': start,
        'length': '${_length.days}',
        'categories': _categories.map((c) => c.name).join(','),
      },
    );
    context.push(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final zone = ref.watch(displayZoneProvider).value;
    final nowMs = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final start = zone == null ? null : _start();
    final zoneText = zone == null
        ? ''
        : t.timeline_timesShownIn(
            TimeFormat(texts: ArbTimeLabelTexts(t)).zoneLabel(zone, nowMs),
          );
    final leading = <Widget>[
      ?widget.runningTimers,
      if (start != null)
        TimelineControls(
          startDate: start,
          length: _length,
          categories: _categories,
          zoneText: zoneText,
          onPickDate: _pickDate,
          onLength: _setLength,
          onCategory: _setCategory,
          onExport: kExportEnabled ? () => _export(start) : null,
        ),
    ];
    final params = profileId == null || start == null
        ? null
        : TimelineParams(
            profileId: profileId,
            startDate: start,
            lengthDays: _length.days,
            categories: _categories,
            texts: ArbTimelineTexts(t),
          );
    final async = params == null ? null : ref.watch(timelineProvider(params));
    final timeline = async?.value;
    final rows = <Widget Function()>[
      if (timeline != null)
        for (final day in timeline.days) ...[
          () => TimelineDayHeading(day.date),
          if (day.items.isEmpty)
            () => const TimelineNothingRecorded()
          else
            for (final item in day.items) () => TimelineLineTile(item),
        ],
    ];
    return ListView.builder(
      itemCount: leading.length + rows.length + 1,
      itemBuilder: (context, index) {
        if (index < leading.length) return leading[index];
        final row = index - leading.length;
        if (row < rows.length) return rows[row]();
        if (async == null) return const SizedBox(height: 16);
        if (async.isLoading && timeline == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (async.hasError && timeline == null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(t.timeline_loadFailed),
          );
        }
        return const SizedBox(height: 16);
      },
    );
  }
}
