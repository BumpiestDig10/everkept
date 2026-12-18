import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activities/providers.dart';
import '../doctor_visits/providers.dart';
import '../food/providers.dart';
import '../medicines/providers.dart';
import '../profiles/providers.dart';
import '../symptoms/providers.dart';

/// How many records of each type the active profile has.
final class RecordCounts {
  /// Creates the counts.
  const RecordCounts({
    this.visits = 0,
    this.medicines = 0,
    this.food = 0,
    this.activities = 0,
    this.symptoms = 0,
  });

  /// Doctor visits.
  final int visits;

  /// Medicine courses.
  final int medicines;

  /// Food and drink entries.
  final int food;

  /// Activities.
  final int activities;

  /// Symptoms.
  final int symptoms;
}

/// The counts shown on the Records tiles: the records of the active profile
/// that are not in Recently deleted, one count per record type.
final recordCountsProvider = Provider<RecordCounts>((ref) {
  final profileId = ref.watch(activeProfileIdProvider).value;
  final visits = profileId == null
      ? null
      : ref.watch(visitListProvider(profileId)).value;
  final medicines = profileId == null
      ? null
      : ref.watch(medicineListProvider(profileId)).value;
  final food = profileId == null
      ? null
      : ref.watch(foodListProvider(profileId)).value;
  final activities = profileId == null
      ? null
      : ref.watch(activityListProvider(profileId)).value;
  final symptoms = profileId == null
      ? null
      : ref.watch(symptomListProvider(profileId)).value;
  return RecordCounts(
    visits: visits?.length ?? 0,
    medicines: medicines?.length ?? 0,
    food: food?.length ?? 0,
    activities: activities?.length ?? 0,
    symptoms: symptoms?.length ?? 0,
  );
});
