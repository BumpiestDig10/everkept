import 'package:intl/intl.dart';

import 'display_converter.dart';
import 'event_time.dart';
import 'local_date.dart';
import 'time_bucket.dart';
import 'zone_ref.dart';

/// The words used in time labels. The app gives the real texts from the ARB
/// file (wired in Phase 3, `EventTimeLabel`); tests give plain English ones.
abstract interface class TimeLabelTexts {
  /// The name of [bucket], for example "morning".
  String bucketName(TimeBucket bucket);

  /// The text "sometime in the" followed by the bucket name.
  String sometimeIn(String bucketName);

  /// The text "sometime between" [from] "and" [to].
  String sometimeBetween(String from, String to);

  /// "time not known" (a date-only time, D-41).
  String get timeNotKnown;

  /// The text "Recorded at" followed by [time] (the creation time of a record
  /// without event times).
  String entered(String time);
}

/// Builds the time labels of `05_DATA_MODEL.md` §3.4.
///
/// Every event time carries "~" (PD-03). All times are shown in the display
/// zone of the [DisplayConverter] that is passed in.
class TimeFormat {
  /// Creates a formatter. [use24Hour] follows the Settings toggle (D-21).
  const TimeFormat({
    required this.texts,
    this.use24Hour = false,
    this.dateLocale,
  });

  /// The words of the labels.
  final TimeLabelTexts texts;

  /// True for `HH:mm`, false for `h:mm AM/PM`.
  final bool use24Hour;

  /// The locale of the short date added to a label, for example `16 Nov`.
  /// `null` uses intl's default locale.
  final String? dateLocale;

  /// The clock text of [minute] (0–1439): `8:10 AM` or `08:10`.
  String clockText(int minute) {
    final hour = minute ~/ 60;
    final mm = (minute % 60).toString().padLeft(2, '0');
    if (use24Hour) return '${hour.toString().padLeft(2, '0')}:$mm';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$hour12:$mm ${hour < 12 ? 'AM' : 'PM'}';
  }

  /// The zone text at the instant [utcMs]: `IST`, `EST`, or `UTC+05:45` when
  /// the zone has no letter abbreviation.
  String zoneLabel(ZoneRef zone, int utcMs) {
    final abbreviation = zone.abbreviationAt(utcMs);
    final offset = zone.offsetMinutesAt(utcMs);
    final noLetters =
        abbreviation.startsWith('+') || abbreviation.startsWith('-');
    if (noLetters || (zone.isFallback && offset != 0)) {
      final sign = offset < 0 ? '-' : '+';
      final abs = offset.abs();
      final hh = (abs ~/ 60).toString().padLeft(2, '0');
      final mm = (abs % 60).toString().padLeft(2, '0');
      return 'UTC$sign$hh:$mm';
    }
    return abbreviation;
  }

  /// The label of [time] in the display zone.
  ///
  /// When [contextDate] (`YYYY-MM-DD`, in the display zone) is given and a
  /// shown time falls on another date, its short date is appended, for
  /// example ` (16 Nov)`.
  String eventTime(
    EventTime time,
    DisplayConverter converter, {
    String? contextDate,
  }) {
    final zone = converter.zone;
    switch (converter.convert(time)) {
      case DisplayedMoment(:final moment):
        return '~${clockText(moment.minute)} ${zoneLabel(zone, moment.utcMs)}'
            '${_dateSuffix(moment.localDate, contextDate)}';
      case DisplayedBucket(:final bucket):
        return texts.sometimeIn(texts.bucketName(bucket));
      case DisplayedBucketRange(:final start, :final end):
        final from =
            '~${clockText(start.minute)}'
            '${_dateSuffix(start.localDate, contextDate)}';
        final to =
            '~${clockText(end.minute)} ${zoneLabel(zone, end.utcMs)}'
            '${_dateSuffix(end.localDate, contextDate)}';
        return texts.sometimeBetween(from, to);
      case DisplayedDateOnly():
        return texts.timeNotKnown;
    }
  }

  /// The label of the creation time of a record that has no event time:
  /// `Recorded at 3:42 PM IST` (no "~", it is not an event time).
  String entered(int createdUtcMs, DisplayConverter converter) {
    final moment = converter.convertInstant(createdUtcMs);
    return texts.entered(
      '${clockText(moment.minute)} '
      '${zoneLabel(converter.zone, moment.utcMs)}',
    );
  }

  String _dateSuffix(String date, String? contextDate) {
    if (contextDate == null || date == contextDate) return '';
    final parsed = DateTime.fromMillisecondsSinceEpoch(
      LocalDate.utcMidnightMs(date),
      isUtc: true,
    );
    final text = DateFormat(
      'd MMM',
      dateLocale,
    ).format(DateTime(parsed.year, parsed.month, parsed.day));
    return ' ($text)';
  }
}
