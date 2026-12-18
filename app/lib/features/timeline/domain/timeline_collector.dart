import '../../../core/time/display_converter.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../activities/domain/activity.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../food/domain/food_entry.dart';
import '../../medicines/domain/dose.dart';
import '../../symptoms/domain/symptom.dart';
import 'timeline_item.dart';
import 'timeline_placement.dart';
import 'timeline_summaries.dart';
import 'timeline_texts.dart';

import 'timeline_builder.dart';

/// Collects the lines of one build, by day. Lines outside the window are
/// dropped. Used only by [TimelineBuilder], which was split from it (P10-T1c).
class TimelineCollector {
  TimelineCollector(this._builder, this._converter, this._dates)
    : _inWindow = _dates.toSet();

  final TimelineBuilder _builder;
  final DisplayConverter _converter;
  final List<String> _dates;
  final Set<String> _inWindow;

  /// The lines by date.
  final Map<String, List<TimelineItem>> byDate = {};

  TimelineTexts get _texts => _builder.texts;
  TimeFormat get _format => _builder.format;

  void visit(DoctorVisit visit) {
    final c = visit.content;
    _ranged(
      type: TimelineRecordType.doctorVisit,
      id: visit.id,
      created: visit.createdUtcMs,
      start: c.start,
      end: c.end,
      words: visitText(_texts, c),
    );
  }

  void dose(Dose dose) {
    _ranged(
      type: TimelineRecordType.medicineDose,
      id: dose.id,
      created: dose.createdUtcMs,
      start: dose.content.start,
      end: null,
      words: doseText(_texts, dose),
    );
  }

  void food(FoodEntry entry) {
    final c = entry.content;
    _ranged(
      type: TimelineRecordType.food,
      id: entry.id,
      created: entry.createdUtcMs,
      start: c.start,
      end: c.end,
      words: foodText(_texts, c),
    );
  }

  void activity(ActivityEntry entry) {
    final c = entry.content;
    _ranged(
      type: TimelineRecordType.activity,
      id: entry.id,
      created: entry.createdUtcMs,
      start: c.start,
      end: c.end,
      ongoing: c.isOngoing,
      words: activityText(_texts, c),
    );
  }

  /// A symptom: its own line, a "went away" line when it has a start and an
  /// end, and one line for every entry that has a clock time or a bucket.
  void symptom(SymptomRecord record) {
    final c = record.content;
    final name = symptomName(_texts, c);
    final endOnly = c.start == null && c.end != null;
    _ranged(
      type: TimelineRecordType.symptom,
      id: record.id,
      created: record.createdUtcMs,
      start: c.start,
      end: c.end,
      ongoing: c.isOngoing,
      words: endOnly
          ? RecordText(name: name, full: _texts.symptomWentAway(name))
          : symptomText(_texts, c),
      showUntil: false,
    );
    final end = c.end;
    if (c.start != null && end != null) {
      _moment(
        type: TimelineRecordType.symptomEnd,
        id: record.id,
        created: record.createdUtcMs,
        time: end,
        text: _texts.symptomWentAway(name),
      );
    }
    _entries(
      record,
      TimelineRecordType.symptomRemedy,
      _texts.remedyLabel,
      c.remedies,
    );
    _entries(
      record,
      TimelineRecordType.symptomRelief,
      _texts.reliefLabel,
      c.relief,
    );
    for (final section in c.sections) {
      _entries(
        record,
        TimelineRecordType.symptomCustom,
        section.name?.trim().isNotEmpty ?? false
            ? section.name!.trim()
            : _texts.untitledSection,
        section.entries,
      );
    }
  }

  void _entries(
    SymptomRecord record,
    TimelineRecordType type,
    String label,
    List<SymptomEntryInput> entries,
  ) {
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (!hasOwnLine(entry)) continue;
      _moment(
        type: type,
        id: record.id,
        created: record.createdUtcMs,
        time: entry.time!,
        text: symptomEntryText(_texts, record.content, label, entry),
        entryOrder: i,
      );
    }
  }

  /// One record with an optional start and end: its line, and a "continued"
  /// line on every later day of the window it still runs into.
  void _ranged({
    required TimelineRecordType type,
    required String id,
    required int created,
    required EventTime? start,
    required EventTime? end,
    required RecordText words,
    bool ongoing = false,
    bool showUntil = true,
  }) {
    final p = placeRecord(start, end, created, _converter);
    final until = p.until;
    final parts = [
      words.full,
      if (ongoing)
        _texts.ongoing
      else if (showUntil && until != null)
        ?_untilText(until, p.date),
    ];
    final text = parts.join(' · ');
    _add(
      TimelineItem(
        recordType: type,
        recordId: id,
        placement: p.kind,
        at: p.at,
        until: until,
        endOnly: p.endOnly,
        isOngoing: ongoing,
        timeLabel: _timeLabel(p, created),
        text: start == null && end != null
            ? '$text ${_texts.startNotRecorded}'
            : text,
        createdUtcMs: created,
        sortUtcMs: p.sortUtcMs,
      ),
      p.date,
    );
    _continued(type, id, created, p, words.name);
  }

  /// A "(continued)" line on each day after the start day, up to and including
  /// the day the record ends. Only a clock time or bucket end counts, and only
  /// days inside the window are looked at (EC-TIME-05).
  void _continued(
    TimelineRecordType type,
    String id,
    int created,
    Placement p,
    String name,
  ) {
    final end = p.until;
    if (p.kind != TimelinePlacement.timed || end == null) return;
    final endInstant = end.sortUtcMs;
    if (endInstant == null) return;
    final endDate = _converter.convertInstant(endInstant).localDate;
    for (final day in _dates) {
      if (LocalDate.compare(day, p.date) <= 0) continue;
      if (LocalDate.compare(day, endDate) > 0) break;
      final label = _format.eventTime(end, _converter, contextDate: day);
      _add(
        TimelineItem(
          recordType: type,
          recordId: id,
          placement: TimelinePlacement.timed,
          at: p.at,
          until: end,
          continued: true,
          timeLabel: _texts.continued,
          text: [name, _texts.until(label)].join(' · '),
          createdUtcMs: created,
          sortUtcMs: p.sortUtcMs,
        ),
        day,
      );
    }
  }

  /// A line for one moment (a symptom entry or a symptom's end).
  void _moment({
    required TimelineRecordType type,
    required String id,
    required int created,
    required EventTime time,
    required String text,
    int entryOrder = 0,
  }) {
    final p = placeMoment(time, _converter);
    _add(
      TimelineItem(
        recordType: type,
        recordId: id,
        placement: p.kind,
        at: time,
        timeLabel: _timeLabel(p, created),
        text: text,
        createdUtcMs: created,
        sortUtcMs: p.sortUtcMs,
        entryOrder: entryOrder,
      ),
      p.date,
    );
  }

  String _timeLabel(Placement p, int created) {
    final at = p.at;
    if (at == null) return _format.entered(created, _converter);
    return _format.eventTime(at, _converter, contextDate: p.date);
  }

  /// "until ~10:00 AM IST", "→ next day ~7:00 AM IST" or "→ ~7:00 AM IST
  /// (18 Nov)", depending on the day the end falls on; `null` for a date-only
  /// end on the day itself.
  String? _untilText(EventTime end, String day) {
    final endInstant = end.sortUtcMs;
    if (endInstant == null) {
      return end.localDate == day
          ? null
          : _texts.untilLater(_builder.shortDate(end.localDate));
    }
    final endDate = _converter.convertInstant(endInstant).localDate;
    if (LocalDate.compare(endDate, day) <= 0) {
      return _texts.until(_format.eventTime(end, _converter));
    }
    if (endDate == LocalDate.addDays(day, 1)) {
      return _texts.untilNextDay(_format.eventTime(end, _converter));
    }
    return _texts.untilLater(
      _format.eventTime(end, _converter, contextDate: day),
    );
  }

  void _add(TimelineItem item, String date) {
    if (!_inWindow.contains(date)) return;
    (byDate[date] ??= []).add(item);
  }
}
