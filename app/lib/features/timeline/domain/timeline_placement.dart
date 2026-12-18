import '../../../core/time/display_converter.dart';
import '../../../core/time/event_time.dart';
import 'timeline_item.dart';

/// Where one record (or one moment of it) sits on the timeline, worked out
/// by the rules of `05_DATA_MODEL.md` §6 step 2 and D-41.
final class Placement {
  /// Creates a placement.
  const Placement({
    required this.kind,
    required this.date,
    this.at,
    this.until,
    this.endOnly = false,
    this.sortUtcMs,
  });

  /// Timed, date-only or untimed.
  final TimelinePlacement kind;

  /// The day the line belongs to, `YYYY-MM-DD`, in the display zone.
  final String date;

  /// The moment the line stands for, as stored; `null` when untimed.
  final EventTime? at;

  /// The end of a record whose start is [at], as stored, or `null`.
  final EventTime? until;

  /// True when the record has only an end time and sits at that end.
  final bool endOnly;

  /// The instant that orders timed lines; `null` otherwise.
  final int? sortUtcMs;
}

/// Places a record with an optional [start] and [end] (D-41):
/// - a start that is a clock time or a bucket: timed at the start;
/// - no start and an end that is a clock time or a bucket: timed at the end,
///   `endOnly`;
/// - otherwise, when a date-only time is set: the top block of that date (the
///   start's date if there is a start, else the end's), keeping a later end;
/// - no time at all: the top block of the day it was created.
///
/// A start that is only a date together with a clock or bucket end is not
/// described in `05` §6; it is placed on the start's date, like any date-only
/// start, and shows its end as "until …".
Placement placeRecord(
  EventTime? start,
  EventTime? end,
  int createdUtcMs,
  DisplayConverter converter,
) {
  if (start != null && start.sortUtcMs != null) {
    return _timed(start, converter, until: end);
  }
  if (start == null && end != null && end.sortUtcMs != null) {
    return _timed(end, converter, endOnly: true);
  }
  final dateOnly = start ?? end;
  if (dateOnly != null) {
    return Placement(
      kind: TimelinePlacement.dateOnly,
      date: dateOnly.localDate,
      at: dateOnly,
      until: start != null ? end : null,
    );
  }
  return Placement(
    kind: TimelinePlacement.untimed,
    date: converter.convertInstant(createdUtcMs).localDate,
  );
}

/// Places one moment, such as a symptom entry or a symptom's end: timed when
/// it is a clock time or a bucket, else in the top block of its date.
Placement placeMoment(EventTime time, DisplayConverter converter) {
  if (time.sortUtcMs != null) return _timed(time, converter);
  return Placement(
    kind: TimelinePlacement.dateOnly,
    date: time.localDate,
    at: time,
  );
}

Placement _timed(
  EventTime time,
  DisplayConverter converter, {
  EventTime? until,
  bool endOnly = false,
}) {
  final instant = time.sortUtcMs!;
  return Placement(
    kind: TimelinePlacement.timed,
    date: converter.convertInstant(instant).localDate,
    at: time,
    until: until,
    endOnly: endOnly,
    sortUtcMs: instant,
  );
}
