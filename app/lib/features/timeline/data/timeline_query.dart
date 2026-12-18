import 'dart:isolate';

import 'package:drift/drift.dart' show TableUpdateQuery;

import '../../../core/db/app_database.dart';
import '../../../core/time/zone_ref.dart';
import '../../activities/data/activities_repository.dart';
import '../../doctor_visits/data/doctor_visits_repository.dart';
import '../../food/data/food_repository.dart';
import '../../medicines/data/doses_repository.dart';
import '../../symptoms/data/symptoms_repository.dart';
import '../domain/timeline_builder.dart';
import '../domain/timeline_category.dart';
import '../domain/timeline_item.dart';
import '../domain/timeline_records.dart';
import '../domain/timeline_texts.dart';
import '../domain/timeline_window.dart';

/// Loads the records of one window through the repositories' `listInWindow`
/// (never whole tables, C-09) in one read transaction, and builds the
/// timeline from them.
class TimelineQuery {
  /// Creates the query on [_db] and the five record repositories.
  TimelineQuery(
    this._db, {
    required this.visits,
    required this.doses,
    required this.food,
    required this.activities,
    required this.symptoms,
  });

  /// Windows longer than this are built off the UI thread (C-10).
  static const int isolateFromDays = 8;

  final AppDatabase _db;

  /// The doctor visits.
  final DoctorVisitsRepository visits;

  /// The medicine doses.
  final DosesRepository doses;

  /// The food and drink entries.
  final FoodRepository food;

  /// The activities.
  final ActivitiesRepository activities;

  /// The symptoms.
  final SymptomsRepository symptoms;

  /// Counts up whenever a table the timeline reads changes, so a screen can
  /// build the timeline again (a plain drift table-update stream, C-19).
  Stream<int> changes() {
    var count = 0;
    return _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _db.doctorVisits,
            _db.doctorVisitSymptoms,
            _db.medicineDoses,
            _db.medicineDoseItems,
            _db.medicineDoseItemReplaced,
            _db.foodEntries,
            _db.activities,
            _db.symptoms,
            _db.symptomSections,
            _db.symptomEntries,
            _db.profiles,
          ]),
        )
        .map((_) => ++count);
  }

  /// The candidate records of the window for [profileId], read in one
  /// transaction so every list shows the same moment of the data. Only the
  /// ticked [categories] are read.
  Future<TimelineRecords> load({
    required String profileId,
    required String startDate,
    required int lengthDays,
    required Set<TimelineCategory> categories,
    required ZoneRef displayZone,
  }) {
    final w = timelineWindow(startDate, lengthDays, displayZone);
    return _db.transaction(() async {
      Future<List<T>> read<T>(
        TimelineCategory category,
        Future<List<T>> Function(
          String profileId, {
          required int fromUtcMs,
          required int toUtcMs,
          required String fromDate,
          required String toDate,
        })
        list,
      ) async => categories.contains(category)
          ? await list(
              profileId,
              fromUtcMs: w.fromUtcMs,
              toUtcMs: w.toUtcMs,
              fromDate: w.fromDate,
              toDate: w.toDate,
            )
          : const [];
      return TimelineRecords(
        visits: await read(TimelineCategory.doctorVisits, visits.listInWindow),
        doses: await read(TimelineCategory.medicines, doses.listInWindow),
        food: await read(TimelineCategory.food, food.listInWindow),
        activities: await read(
          TimelineCategory.activities,
          activities.listInWindow,
        ),
        symptoms: await read(TimelineCategory.symptoms, symptoms.listInWindow),
      );
    });
  }

  /// Loads the window and builds the timeline. A window of
  /// [isolateFromDays] days or more is built in a background isolate (C-10).
  Future<Timeline> run({
    required String profileId,
    required String startDate,
    required int lengthDays,
    required Set<TimelineCategory> categories,
    required ZoneRef displayZone,
    required TimelineTexts texts,
    bool use24Hour = false,
  }) async {
    final records = await load(
      profileId: profileId,
      startDate: startDate,
      lengthDays: lengthDays,
      categories: categories,
      displayZone: displayZone,
    );
    Timeline build() =>
        TimelineBuilder(texts: texts, use24Hour: use24Hour).build(
          records: records,
          profileId: profileId,
          startDate: startDate,
          lengthDays: lengthDays,
          categories: categories,
          displayZone: displayZone,
        );
    return lengthDays >= isolateFromDays ? Isolate.run(build) : build();
  }
}
