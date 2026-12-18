import '../../../core/time/event_time.dart';

/// What a timeline line stands for (`05_DATA_MODEL.md` §6). The order of the
/// values is the last tie-break between lines of one symptom: the symptom
/// itself, its entries, then its end.
enum TimelineRecordType {
  /// An activity.
  activity,

  /// A food or drink entry.
  food,

  /// A medicine dose.
  medicineDose,

  /// A symptom (its start, or its only end time).
  symptom,

  /// A timed remedy entry of a symptom.
  symptomRemedy,

  /// A timed relief entry of a symptom.
  symptomRelief,

  /// A timed entry of a custom section of a symptom.
  symptomCustom,

  /// The end of a symptom that also has a start ("went away").
  symptomEnd,

  /// A doctor visit.
  doctorVisit;

  /// The order of lines with the same instant (PD-04): activity, food,
  /// medicine dose, symptom and its entries and end, doctor visit.
  int get typeOrder => switch (this) {
    activity => 0,
    food => 1,
    medicineDose => 2,
    symptom ||
    symptomRemedy ||
    symptomRelief ||
    symptomCustom ||
    symptomEnd => 3,
    doctorVisit => 4,
  };
}

/// Where a line sits in its day (D-41).
enum TimelinePlacement {
  /// At a clock time or a bucket start.
  timed,

  /// The record has only a date: the top block, "time not known".
  dateOnly,

  /// The record has no time at all: the top block of the day it was created,
  /// "Recorded at …".
  untimed,
}

/// One line of the timeline. Built by `TimelineBuilder`; the screens only
/// show it. [text] and [timeLabel] are already worded and formatted in the
/// display zone, so a zone or 12/24-hour change means building the timeline
/// again.
final class TimelineItem {
  /// Creates a line.
  const TimelineItem({
    required this.recordType,
    required this.recordId,
    required this.placement,
    required this.timeLabel,
    required this.text,
    required this.createdUtcMs,
    this.at,
    this.until,
    this.endOnly = false,
    this.continued = false,
    this.isOngoing = false,
    this.sortUtcMs,
    this.entryOrder = 0,
  });

  /// What the line stands for.
  final TimelineRecordType recordType;

  /// The id of the parent record; for the lines of a symptom, the symptom's
  /// id. A tap opens this record.
  final String recordId;

  /// Timed, date-only or untimed.
  final TimelinePlacement placement;

  /// The moment the line stands for, as stored; `null` for an untimed
  /// record.
  final EventTime? at;

  /// The end of a ranged record, as stored, or `null`.
  final EventTime? until;

  /// True when the record has only an end time and sits at that end.
  final bool endOnly;

  /// True on a later day of a record that began on an earlier day.
  final bool continued;

  /// True for a timer that is still running.
  final bool isOngoing;

  /// The text in front of the " · ": `~8:45 AM IST`, `time not known`,
  /// `Recorded at 3:42 PM IST` or `(continued)`.
  final String timeLabel;

  /// The rest of the line: `Medicines: Pan-D 40 mg (1 tablet, before food)`.
  final String text;

  /// When the record was created (UTC ms); the order inside the top block
  /// and the tie-break of equal times (D-41).
  final int createdUtcMs;

  /// The instant used to order timed lines; `null` in the top block.
  final int? sortUtcMs;

  /// The position of a symptom entry in its list; keeps the order of entries
  /// with the same time.
  final int entryOrder;

  /// PD-04 order of lines with the same instant.
  int get typeOrder => recordType.typeOrder;

  /// The whole line: `~8:45 AM IST · Medicines: Pan-D 40 mg`, or
  /// `(continued) Sleep · until ~7:00 AM IST`.
  String get line => continued ? '$timeLabel $text' : '$timeLabel · $text';
}

/// One day of the timeline: its date in the display zone and its lines.
final class TimelineDay {
  /// Creates a day.
  const TimelineDay({required this.date, required this.items});

  /// The date, `YYYY-MM-DD`, in the display zone.
  final String date;

  /// The lines in order: the top block first, then continued lines, then the
  /// timed lines (`05_DATA_MODEL.md` §6 step 6). Empty for "Nothing
  /// recorded".
  final List<TimelineItem> items;
}

/// The result of `TimelineBuilder.build`: exactly `lengthDays` days, empty
/// ones included.
final class Timeline {
  /// Creates a timeline.
  const Timeline({
    required this.startDate,
    required this.lengthDays,
    required this.zoneId,
    required this.days,
  });

  /// The first date, `YYYY-MM-DD`, in the display zone.
  final String startDate;

  /// The number of days (1, 7 or 30).
  final int lengthDays;

  /// The IANA id of the display zone the lines were built in.
  final String zoneId;

  /// The days, oldest first.
  final List<TimelineDay> days;

  /// Every line of every day.
  Iterable<TimelineItem> get items => days.expand((day) => day.items);
}
