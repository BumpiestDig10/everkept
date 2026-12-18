import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../security/security_providers.dart';
import '../time/display_converter.dart';
import '../time/event_time.dart';
import '../time/local_date.dart';
import '../time/time_bucket.dart';
import '../time/time_format.dart';
import '../time/time_input_rules.dart';
import '../time/time_providers.dart';
import '../time/zone_ref.dart';
import 'arb_time_label_texts.dart';

enum _Mode { notSet, approx, bucket, dateOnly, now }

/// The input for one start or end time (F-08, `02_FEATURES.md` §3).
///
/// A mode selector (Not set, the default · Approximate time, any minute ·
/// Time of day · Date only · and Starting now where the caller allows it), the
/// date, the clock time or the bucket, and the zone hint. A time is edited in
/// the zone it was recorded in; if that is not the phone's zone, the hint
/// shows the converted time (PD-19). As an end field it gets the start in
/// [notBefore] and disables earlier values (PD-02).
class EventTimeField extends ConsumerWidget {
  /// Creates the field. The parent owns [value] and gets every change in
  /// [onChanged] (`null` means "Not set").
  const EventTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.allowStartingNow = false,
    this.allowFutureDates = false,
    this.notBefore,
  });

  /// The name of the field, for example "Start".
  final String label;

  /// The current time, or `null` for "Not set".
  final EventTime? value;

  /// Called with the new time.
  final ValueChanged<EventTime?> onChanged;

  /// True where "Starting now" is offered (start of activities and symptoms).
  final bool allowStartingNow;

  /// True for medicine course dates, which may be in the future.
  final bool allowFutureDates;

  /// The start time when this is an end field.
  final EventTime? notBefore;

  _Mode get _mode {
    final v = value;
    if (v == null) return _Mode.notSet;
    return switch (v.kind) {
      EventTimeKind.live => allowStartingNow ? _Mode.now : _Mode.approx,
      EventTimeKind.approx => _Mode.approx,
      EventTimeKind.bucket => _Mode.bucket,
      EventTimeKind.dateOnly => _Mode.dateOnly,
    };
  }

  static DateTime _date(String localDate) {
    final p = localDate.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  static String _dateString(DateTime d) =>
      LocalDate.format(d.year, d.month, d.day);

  /// The zone the time is edited in: the one it was recorded in.
  ZoneRef _editZone(ZoneRef display) {
    final v = value;
    if (v == null) return display;
    return ZoneRef.tryIana(v.tzId) ?? ZoneRef.utcFallback(v.utcOffsetMin);
  }

  int _nowMs(WidgetRef ref) =>
      ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;

  bool _validEnd(EventTime candidate) =>
      EventTime.isValidRange(notBefore, candidate);

  // The first date an end may have, in [zone].
  String? _firstDate(ZoneRef zone) {
    final start = notBefore;
    if (start == null) return null;
    if (start.sortUtcMs == null) return start.localDate;
    return zone.localAt(start.sortUtcMs!).localDate;
  }

  void _select(_Mode mode, WidgetRef ref, ZoneRef display) {
    final v = value;
    final zone = _editZone(display);
    if (mode == _Mode.notSet) return onChanged(null);
    if (mode == _Mode.now) {
      return onChanged(EventTime.liveAt(utcMs: _nowMs(ref), zone: display));
    }
    final now = zone.localAt(_nowMs(ref));
    final date = v?.localDate ?? now.localDate;
    final minute = v?.minute ?? v?.bucket?.startMinute ?? now.minute;
    onChanged(switch (mode) {
      _Mode.approx => EventTime.approx(
        localDate: date,
        minute: minute,
        zone: zone,
      ),
      _Mode.bucket => EventTime.bucket(
        localDate: date,
        bucket: TimeBucket.forMinute(minute),
        zone: zone,
      ),
      _ => EventTime.dateOnly(localDate: date, zone: zone),
    });
  }

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    ZoneRef display,
  ) async {
    final v = value!;
    final zone = _editZone(display);
    final today = zone.localAt(_nowMs(ref)).localDate;
    final last = allowFutureDates ? LocalDate.addDays(today, 3650) : today;
    final first = _firstDate(zone);
    var initial = v.localDate;
    if (LocalDate.compare(initial, last) > 0) initial = last;
    if (first != null && LocalDate.compare(initial, first) < 0) initial = first;
    if (first != null && LocalDate.compare(first, last) > 0) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date(initial),
      firstDate: DateTime(1900),
      lastDate: _date(last),
      selectableDayPredicate: first == null
          ? null
          : (day) => LocalDate.compare(_dateString(day), first) >= 0,
    );
    if (picked == null) return;
    final date = _dateString(picked);
    onChanged(switch (v.kind) {
      EventTimeKind.bucket => EventTime.bucket(
        localDate: date,
        bucket: v.bucket!,
        zone: zone,
      ),
      EventTimeKind.dateOnly => EventTime.dateOnly(localDate: date, zone: zone),
      _ => EventTime.approx(localDate: date, minute: v.minute!, zone: zone),
    });
  }

  /// Opens Material's time picker. The app's 12/24 h setting is passed in
  /// (D-21). For an end field, a time that is not after the start is refused:
  /// the picker opens again at once, at the start, with "The end must be
  /// after the start." and the old value stays until a valid time is chosen
  /// or the picker is cancelled (owner, Q-30).
  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    ZoneRef display,
    bool use24Hour,
  ) async {
    final v = value!;
    final zone = _editZone(display);
    final refusal = AppLocalizations.of(context).timeField_endNotAfter;
    final start = notBefore;
    final startMinute = start?.sortUtcMs == null
        ? 0
        : zone.localAt(start!.sortUtcMs!).minute;
    var initial = v.minute ?? 0;
    String? help;
    while (true) {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
        helpText: help,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(alwaysUse24HourFormat: use24Hour),
          child: child!,
        ),
      );
      if (picked == null) return;
      final candidate = EventTime.approx(
        localDate: v.localDate,
        minute: picked.hour * 60 + picked.minute,
        zone: zone,
      );
      if (_validEnd(candidate)) {
        onChanged(candidate);
        return;
      }
      if (!context.mounted) return;
      initial = startMinute;
      help = refusal;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final display = ref.watch(displayZoneProvider).value;
    if (display == null) return const SizedBox.shrink();
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    final format = TimeFormat(
      texts: ArbTimeLabelTexts(texts),
      use24Hour: use24Hour,
    );
    final v = value;
    final mode = _mode;
    final zone = _editZone(display);
    final theme = Theme.of(context);

    Widget modeChip(_Mode m, String text) => ChoiceChip(
      label: Text(text),
      selected: mode == m,
      onSelected: (_) => _select(m, ref, display),
    );

    String? error;
    if (v != null) {
      final today = zone.localAt(_nowMs(ref)).localDate;
      if (!TimeInputRules.isTimeAllowed(
        v,
        today,
        allowFuture: allowFutureDates,
      )) {
        error = texts.timeField_futureDate;
      } else if (!_validEnd(v)) {
        error = texts.timeField_endNotAfter;
      }
    }

    Widget dateRow() => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(texts.timeField_dateRow),
      subtitle: Text(DateFormat('d MMM yyyy').format(_date(v!.localDate))),
      trailing: const Icon(Icons.calendar_today_outlined),
      onTap: () => _pickDate(context, ref, display),
    );

    final rows = <Widget>[];
    switch (mode) {
      case _Mode.approx:
        rows.add(dateRow());
        rows.add(
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(texts.timeField_timeRow),
            subtitle: Text(
              '${format.clockText(v!.minute!)} '
              '${format.zoneLabel(zone, v.sortUtcMs!)}',
            ),
            trailing: const Icon(Icons.schedule),
            onTap: () => _pickTime(context, ref, display, use24Hour),
          ),
        );
      case _Mode.bucket:
        rows.add(dateRow());
        rows.add(
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in TimeBucket.values)
                ChoiceChip(
                  label: Text(_bucketChipText(texts, format, b)),
                  selected: v!.bucket == b,
                  onSelected:
                      _validEnd(
                        EventTime.bucket(
                          localDate: v.localDate,
                          bucket: b,
                          zone: zone,
                        ),
                      )
                      ? (_) => onChanged(
                          EventTime.bucket(
                            localDate: v.localDate,
                            bucket: b,
                            zone: zone,
                          ),
                        )
                      : null,
                ),
            ],
          ),
        );
      case _Mode.dateOnly:
        rows.add(dateRow());
      case _Mode.now:
        rows.add(
          Text(
            format.eventTime(v!, DisplayConverter(display)),
            style: theme.textTheme.bodyLarge,
          ),
        );
      case _Mode.notSet:
        break;
    }

    String? hint;
    if (v != null && _differsFromDisplay(v, display)) {
      hint = texts.timeField_zoneHint(
        format.zoneLabel(
          zone,
          v.sortUtcMs ?? LocalDate.utcMidnightMs(v.localDate),
        ),
        v.tzId,
        format.eventTime(v, DisplayConverter(display)),
      );
    }

    return Semantics(
      container: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              modeChip(_Mode.notSet, texts.timeField_modeNotSet),
              modeChip(_Mode.approx, texts.timeField_modeApprox),
              modeChip(_Mode.bucket, texts.timeField_modeBucket),
              modeChip(_Mode.dateOnly, texts.timeField_modeDateOnly),
              if (allowStartingNow)
                modeChip(_Mode.now, texts.timeField_modeNow),
            ],
          ),
          ...rows,
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(hint, style: theme.textTheme.bodySmall),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // True when the time was recorded in another zone than the phone is in now,
  // so that the display zone shows it differently.
  bool _differsFromDisplay(EventTime v, ZoneRef display) {
    if (v.kind == EventTimeKind.dateOnly) return false;
    if (v.tzId != display.id) return true;
    final at = v.sortUtcMs;
    return at != null && display.offsetMinutesAt(at) != v.utcOffsetMin;
  }

  String _bucketChipText(
    AppLocalizations texts,
    TimeFormat format,
    TimeBucket b,
  ) {
    final name = format.texts.bucketName(b);
    final capital = name.isEmpty
        ? name
        : '${name[0].toUpperCase()}${name.substring(1)}';
    return texts.timeField_bucketChip(
      capital,
      format.clockText(b.startMinute),
      format.clockText(b.endMinute),
    );
  }
}
