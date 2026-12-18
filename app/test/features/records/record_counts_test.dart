import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/providers.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/doctor_visits/providers.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/providers.dart';
import 'package:health_journal/features/medicines/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/records/providers.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/symptoms/providers.dart';

import '../../helpers/fake_activities_repository.dart';
import '../../helpers/fake_doctor_visits_repository.dart';
import '../../helpers/fake_food_repository.dart';
import '../../helpers/fake_medicines_repository.dart';
import '../../helpers/fake_profiles_repository.dart';
import '../../helpers/fake_symptoms_repository.dart';
import '../../helpers/wait_until.dart';

void main() {
  test('REG-5E-COUNTS the Records counts follow every record type, symptoms '
      'included, and ignore records in Recently deleted', () async {
    final visits = FakeDoctorVisitsRepository();
    final food = FakeFoodRepository();
    final activities = FakeActivitiesRepository();
    final symptoms = FakeSymptomsRepository();
    final container = ProviderContainer(
      overrides: [
        profilesRepositoryProvider.overrideWithValue(
          FakeProfilesRepository(const [
            Profile(id: 'p1', name: 'Test Person'),
          ]),
        ),
        doctorVisitsRepositoryProvider.overrideWithValue(visits),
        medicinesRepositoryProvider.overrideWithValue(
          FakeMedicinesRepository(),
        ),
        foodRepositoryProvider.overrideWithValue(food),
        activitiesRepositoryProvider.overrideWithValue(activities),
        symptomsRepositoryProvider.overrideWithValue(symptoms),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(recordCountsProvider, (_, _) {});
    addTearDown(sub.close);
    // Every list is listening before the first record is created: the fakes
    // report a change only to listeners that already exist.
    await waitUntil(
      () =>
          container.read(visitListProvider('p1')).hasValue &&
          container.read(medicineListProvider('p1')).hasValue &&
          container.read(foodListProvider('p1')).hasValue &&
          container.read(activityListProvider('p1')).hasValue &&
          container.read(symptomListProvider('p1')).hasValue,
      what: 'the five record lists to load',
    );
    expect(sub.read().symptoms, 0);

    await visits.create('p1', const DoctorVisitInput());
    await food.create('p1', const FoodEntryInput());
    await activities.create('p1', const ActivityInput());
    final first = await symptoms.create('p1', const SymptomInput());
    await waitUntil(
      () =>
          sub.read().visits == 1 &&
          sub.read().food == 1 &&
          sub.read().activities == 1 &&
          sub.read().symptoms == 1,
      what: 'one record of each type to be counted',
    );
    expect(sub.read().visits, 1);
    expect(sub.read().food, 1);
    expect(sub.read().activities, 1);
    expect(sub.read().symptoms, 1);

    await symptoms.create('p1', const SymptomInput(description: 'Cough'));
    await waitUntil(
      () => sub.read().symptoms == 2,
      what: 'two symptoms to be counted',
    );
    expect(sub.read().symptoms, 2);

    await symptoms.softDelete(first);
    await waitUntil(
      () => sub.read().symptoms == 1,
      what: 'the deleted symptom to leave the count',
    );
    expect(sub.read().symptoms, 1);
  });
}
