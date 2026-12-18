import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../time/display_converter.dart';
import '../time/event_time.dart';
import '../time/time_format.dart';
import '../time/time_providers.dart';
import 'arb_time_label_texts.dart';

/// Shows a stored time as text (PD-03, D-20, D-21, PD-19): always with "~",
/// in the 12- or 24-hour style of Settings, converted to the phone's current
/// zone, "time not known" for a date-only time. Times are never formatted
/// anywhere else (`03_UI_SCREENS.md` §4).
class EventTimeLabel extends ConsumerWidget {
  /// Shows [time]. [contextDate] (`YYYY-MM-DD` in the display zone) adds a
  /// short date such as ` (16 Nov)` when the shown time falls on another day.
  const EventTimeLabel(this.time, {super.key, this.contextDate, this.style})
    : createdUtcMs = null;

  /// Shows "Recorded at 3:42 PM IST" for a record that has no event time, from its
  /// creation instant [createdUtcMs] (D-41).
  const EventTimeLabel.entered(this.createdUtcMs, {super.key, this.style})
    : time = null,
      contextDate = null;

  /// The stored time.
  final EventTime? time;

  /// The creation instant of an untimed record.
  final int? createdUtcMs;

  /// The date the label is shown under, for the short-date suffix.
  final String? contextDate;

  /// The text style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zone = ref.watch(displayZoneProvider).value;
    if (zone == null) return const SizedBox.shrink();
    final format = TimeFormat(
      texts: ArbTimeLabelTexts(AppLocalizations.of(context)),
      use24Hour: ref.watch(use24HourProvider).value ?? false,
    );
    final converter = DisplayConverter(zone);
    final shown = time;
    final text = shown != null
        ? format.eventTime(shown, converter, contextDate: contextDate)
        : format.entered(createdUtcMs ?? 0, converter);
    return Text(text, style: style);
  }
}
