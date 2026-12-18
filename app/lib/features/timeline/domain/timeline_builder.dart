import 'package:intl/intl.dart';

import '../../../core/time/display_converter.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/zone_ref.dart';
import 'timeline_category.dart';
import 'timeline_collector.dart';
import 'timeline_item.dart';
import 'timeline_records.dart';
import 'timeline_texts.dart';

/// Turns plain record lists into the timeline of one window
/// (`05_DATA_MODEL.md` §6, PD-04, PD-19, D-16, D-41). Pure Dart: no database,
/// no Flutter. Everything is shown in the display zone; the stored times are
/// never changed.
class TimelineBuilder {
  /// Creates a builder. [use24Hour] follows Settings (D-21); [dateLocale] is
  /// the locale of short dates such as `16 Nov` (`null` = intl's default).
  TimelineBuilder({
    required this.texts,
    bool use24Hour = false,
    this.dateLocale,
  }) : format = TimeFormat(
         texts: texts,
         use24Hour: use24Hour,
         dateLocale: dateLocale,
       );

  /// The words of the lines.
  final TimelineTexts texts;

  /// The locale of short dates.
  final String? dateLocale;

  /// The one formatter of every time shown on the timeline.
  final TimeFormat format;

  /// Builds the window of [lengthDays] days from [startDate] (`YYYY-MM-DD`,
  /// in [displayZone]) for [profileId], with only the [categories] ticked.
  /// Exactly [lengthDays] days come back, empty ones included.
  Timeline build({
    required TimelineRecords records,
    required String profileId,
    required String startDate,
    required int lengthDays,
    required Set<TimelineCategory> categories,
    required ZoneRef displayZone,
  }) {
    if (lengthDays < 1) {
      throw ArgumentError.value(lengthDays, 'lengthDays', 'must be at least 1');
    }
    final dates = [
      for (var i = 0; i < lengthDays; i++) LocalDate.addDays(startDate, i),
    ];
    final collector = TimelineCollector(
      this,
      DisplayConverter(displayZone),
      dates,
    );
    if (categories.contains(TimelineCategory.doctorVisits)) {
      records.visits
          .where((r) => r.profileId == profileId)
          .forEach(collector.visit);
    }
    if (categories.contains(TimelineCategory.medicines)) {
      records.doses
          .where((r) => r.profileId == profileId)
          .forEach(collector.dose);
    }
    if (categories.contains(TimelineCategory.food)) {
      records.food
          .where((r) => r.profileId == profileId)
          .forEach(collector.food);
    }
    if (categories.contains(TimelineCategory.activities)) {
      records.activities
          .where((r) => r.profileId == profileId)
          .forEach(collector.activity);
    }
    if (categories.contains(TimelineCategory.symptoms)) {
      records.symptoms
          .where((r) => r.profileId == profileId)
          .forEach(collector.symptom);
    }
    return Timeline(
      startDate: startDate,
      lengthDays: lengthDays,
      zoneId: displayZone.id,
      days: [
        for (final date in dates)
          TimelineDay(date: date, items: _order(collector.byDate[date])),
      ],
    );
  }

  /// A short date such as `16 Nov` (PD-23).
  String shortDate(String date) =>
      DateFormat('d MMM', dateLocale).format(DateTime.parse(date));

  /// The order inside a day (`05` §6 step 6): the top block (date-only and
  /// untimed lines by creation time), then the continued lines, then the
  /// timed lines by instant, type (PD-04) and creation time.
  static List<TimelineItem> _order(List<TimelineItem>? items) {
    if (items == null) return const [];
    final top = [
      for (final i in items)
        if (i.placement != TimelinePlacement.timed) i,
    ]..sort(_byCreation);
    final continued = [
      for (final i in items)
        if (i.placement == TimelinePlacement.timed && i.continued) i,
    ]..sort(_byInstant);
    final timed = [
      for (final i in items)
        if (i.placement == TimelinePlacement.timed && !i.continued) i,
    ]..sort(_byInstant);
    return [...top, ...continued, ...timed];
  }

  static int _byCreation(TimelineItem a, TimelineItem b) {
    final byCreated = a.createdUtcMs.compareTo(b.createdUtcMs);
    if (byCreated != 0) return byCreated;
    return _byRecord(a, b);
  }

  static int _byInstant(TimelineItem a, TimelineItem b) {
    final byInstant = (a.sortUtcMs ?? 0).compareTo(b.sortUtcMs ?? 0);
    if (byInstant != 0) return byInstant;
    final byType = a.typeOrder.compareTo(b.typeOrder);
    if (byType != 0) return byType;
    final byCreated = a.createdUtcMs.compareTo(b.createdUtcMs);
    if (byCreated != 0) return byCreated;
    return _byRecord(a, b);
  }

  static int _byRecord(TimelineItem a, TimelineItem b) {
    final byKind = a.recordType.index.compareTo(b.recordType.index);
    if (byKind != 0) return byKind;
    final byEntry = a.entryOrder.compareTo(b.entryOrder);
    if (byEntry != 0) return byEntry;
    return a.recordId.compareTo(b.recordId);
  }
}
