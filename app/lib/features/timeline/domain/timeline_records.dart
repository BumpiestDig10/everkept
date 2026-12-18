import '../../activities/domain/activity.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../food/domain/food_entry.dart';
import '../../medicines/domain/dose.dart';
import '../../symptoms/domain/symptom.dart';

/// The records the timeline is built from: plain domain lists, as the record
/// repositories' `listInWindow` return them (`05_DATA_MODEL.md` §6a). The
/// repositories already leave out records in the bin and records of a
/// deleted profile; the builder only keeps the records of one profile and
/// places them exactly.
final class TimelineRecords {
  /// Creates the lists; every list may be left out.
  const TimelineRecords({
    this.visits = const [],
    this.doses = const [],
    this.food = const [],
    this.activities = const [],
    this.symptoms = const [],
  });

  /// Doctor visits.
  final List<DoctorVisit> visits;

  /// Medicine doses.
  final List<Dose> doses;

  /// Food and drink entries.
  final List<FoodEntry> food;

  /// Activities.
  final List<ActivityEntry> activities;

  /// Symptoms with their entries and sections.
  final List<SymptomRecord> symptoms;
}
