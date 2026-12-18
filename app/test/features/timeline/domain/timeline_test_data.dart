import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/domain/timeline_builder.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_item.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import 'english_timeline_texts.dart';

/// The zones the timeline tests use.
final ZoneRef ist = ZoneRef.iana('Asia/Kolkata');

/// New York (EST in November).
final ZoneRef newYork = ZoneRef.iana('America/New_York');

/// London (GMT in November).
final ZoneRef london = ZoneRef.iana('Europe/London');

/// A creation time, in UTC ms (15 Nov 2026, 06:00 UTC). Later [n] means
/// created later.
int created(int n) =>
    DateTime.utc(2026, 11, 15, 6).millisecondsSinceEpoch + n * 1000;

/// An approximate clock time on [date] at [hour]:[minute] in [zone].
EventTime at(
  String date,
  int hour,
  int minute, {
  ZoneRef? zone,
  bool live = false,
}) => live
    ? EventTime.live(
        localDate: date,
        minute: hour * 60 + minute,
        zone: zone ?? ist,
      )
    : EventTime.approx(
        localDate: date,
        minute: hour * 60 + minute,
        zone: zone ?? ist,
      );

/// A bucket time.
EventTime inBucket(String date, TimeBucket bucket, {ZoneRef? zone}) =>
    EventTime.bucket(localDate: date, bucket: bucket, zone: zone ?? ist);

/// A date-only time.
EventTime onDate(String date, {ZoneRef? zone}) =>
    EventTime.dateOnly(localDate: date, zone: zone ?? ist);

/// A visit.
DoctorVisit visitRecord(
  String id,
  DoctorVisitInput content, {
  String profile = 'p1',
  int? createdMs,
}) => DoctorVisit(
  id: id,
  profileId: profile,
  content: content,
  createdUtcMs: createdMs ?? created(1),
  updatedUtcMs: createdMs ?? created(1),
);

/// A food entry.
FoodEntry foodRecord(
  String id,
  FoodEntryInput content, {
  String profile = 'p1',
  int? createdMs,
}) => FoodEntry(
  id: id,
  profileId: profile,
  content: content,
  createdUtcMs: createdMs ?? created(1),
  updatedUtcMs: createdMs ?? created(1),
);

/// An activity.
ActivityEntry activityRecord(
  String id,
  ActivityInput content, {
  String profile = 'p1',
  int? createdMs,
}) => ActivityEntry(
  id: id,
  profileId: profile,
  content: content,
  createdUtcMs: createdMs ?? created(1),
  updatedUtcMs: createdMs ?? created(1),
);

/// A symptom.
SymptomRecord symptomRecord(
  String id,
  SymptomInput content, {
  String profile = 'p1',
  int? createdMs,
}) => SymptomRecord(
  id: id,
  profileId: profile,
  content: content,
  createdUtcMs: createdMs ?? created(1),
  updatedUtcMs: createdMs ?? created(1),
);

/// A dose. [names] and [replaced] are the saved names of each item.
Dose doseRecord(
  String id,
  DoseInput content, {
  List<String?> names = const [],
  List<List<DoseReplaced>> replaced = const [],
  String profile = 'p1',
  int? createdMs,
}) => Dose(
  id: id,
  profileId: profile,
  content: content,
  createdUtcMs: createdMs ?? created(1),
  updatedUtcMs: createdMs ?? created(1),
  itemNames: names,
  itemReplaced: replaced,
);

/// Builds a timeline with the English texts, in [zone] (default IST).
Timeline buildTimeline(
  TimelineRecords records, {
  String start = '2026-11-15',
  int length = 1,
  Set<TimelineCategory>? categories,
  ZoneRef? zone,
  String profile = 'p1',
  bool use24Hour = false,
}) => TimelineBuilder(texts: const EnglishTimelineTexts(), use24Hour: use24Hour)
    .build(
      records: records,
      profileId: profile,
      startDate: start,
      lengthDays: length,
      categories: categories ?? TimelineCategory.all,
      displayZone: zone ?? ist,
    );

/// The lines of one day of [timeline], as `line` texts.
List<String> linesOf(Timeline timeline, String date) => [
  for (final item in timeline.days.firstWhere((d) => d.date == date).items)
    item.line,
];
