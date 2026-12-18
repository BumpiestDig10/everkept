import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/local_date.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/tz_service.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/data/activities_repository.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/activities/domain/activity_conflicts.dart';
import 'package:health_journal/features/activities/domain/activity_rules.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/doctor_visits/domain/visit_rules.dart';
import 'package:health_journal/features/food/data/food_repository.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/food/domain/food_rules.dart';
import 'package:health_journal/features/medicines/data/doses_repository.dart';
import 'package:health_journal/features/medicines/data/medicines_repository.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/dose_rules.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/domain/medicine_rules.dart';
import 'package:health_journal/features/onboarding/data/onboarding_repository.dart';
import 'package:health_journal/features/profiles/data/profiles_repository.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/symptoms/data/symptoms_repository.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/symptoms/domain/symptom_rules.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:health_journal/main.dart' as app;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'seed_benchmark.dart';

/// Dummy-data tool for the owner's manual tests (owner request 2026-11-28,
/// planner-written; the same need as P10-T3). Debug builds only, never in
/// `lib/`. FAKE DATA ONLY.
///
/// It ERASES all Everkept data on the phone, creates two profiles
/// ("Test Person" with the full set, "Test Relative" with a lighter one) and
/// writes SEED_DAYS days of records ending today through the app's own
/// repositories; every record is checked first by the same rules as the
/// forms. Then the normal app starts, with the lock off.
///
/// Run it from `app` (PowerShell), phone unlocked:
/// ```
/// flutter run -t integration_test/seed_dummy_data.dart -d <device-id> --dart-define=SEED_DAYS=60 --dart-define=SEED_RUN=$(Get-Date -Format yyyyMMddHHmmss)
/// ```
/// `SEED_RUN` must be new for each run: the tool writes it to a marker file
/// and seeds only when the marker differs, so opening this build again from
/// the launcher does not erase and seed again. Optional:
/// `--dart-define=SEED_RANDOM=<number>` for a different random pattern.
/// P10-T3: add `--profile` and `--dart-define=SEED_BENCHMARK=true` to also
/// time the 30-day timeline, PDF and backup after seeding (shown on the
/// tool's screen and printed as BENCHMARK), and to print FRAMES lines while
/// you scroll in the app.
/// Use `flutter run`, never `flutter test` (that uninstalls the app at the
/// end) and never `flutter install` (that uninstalls the old app first).
const int _days = int.fromEnvironment('SEED_DAYS', defaultValue: 60);
const String _run = String.fromEnvironment('SEED_RUN');
const int _randomSeed = int.fromEnvironment('SEED_RANDOM', defaultValue: 7);

/// `--dart-define=SEED_BENCHMARK=true` also times the 30-day timeline, PDF
/// and backup after seeding (P10-T3) and prints frame times while scrolling.
const bool _benchmark = bool.fromEnvironment('SEED_BENCHMARK');

final ValueNotifier<String> _status = ValueNotifier('Starting…');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _StatusApp());
  if (kReleaseMode) {
    _status.value = 'The seed tool runs in debug builds only.';
    return;
  }
  if (_run.isEmpty) {
    _status.value =
        'SEED_RUN is missing. Start the tool with the command in the header '
        'of integration_test/seed_dummy_data.dart. Nothing was changed.';
    return;
  }
  if (_days < 1 || _days > 400) {
    _status.value = 'SEED_DAYS must be 1 to 400. Nothing was changed.';
    return;
  }
  try {
    final marker = File(
      p.join((await getApplicationSupportDirectory()).path, 'dev_seed_run'),
    );
    if (marker.existsSync() && marker.readAsStringSync() == _run) {
      _status.value = 'Already seeded by this build. Starting the app…';
    } else {
      final summary = await _seed();
      marker.writeAsStringSync(_run);
      _status.value = '$summary\nStarting the app…';
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    if (_benchmark) startFrameReport();
    await app.main();
  } on Object catch (error, stack) {
    _status.value = 'Seeding failed:\n$error\n\n$stack';
  }
}

/// The screen shown while seeding.
class _StatusApp extends StatelessWidget {
  const _StatusApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: ValueListenableBuilder<String>(
              valueListenable: _status,
              builder: (context, text, _) => Text(text),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<String> _seed() async {
  _status.value = 'Erasing the app data…';
  final texts = lookupAppLocalizations(const Locale('en'));
  final vault = MasterKeyVault(
    vault: PluginKeyValueStore.vault(),
    bio: PluginKeyValueStore.bio(
      promptTitle: texts.bio_promptTitle,
      promptCancel: texts.bio_promptCancel,
    ),
  );
  await vault.wipe();
  final file = await defaultDatabaseFile();
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final part = File('${file.path}$suffix');
    if (part.existsSync()) part.deleteSync();
  }
  final boot = await bootApp(
    vault: vault,
    temp: await TempFiles.create(),
    databaseFile: defaultDatabaseFile,
  );
  if (boot is! BootReady) throw StateError('The database did not open: $boot');
  final db = boot.database;
  try {
    final zone = (await TzService.create(clock: const SystemClock())).current;
    final now = const SystemClock().now();
    final summary = await seedRecords(
      db,
      zone,
      days: _days,
      random: Random(_randomSeed),
      now: now,
    );
    if (!_benchmark) return summary;
    _status.value = '$summary\nTiming the timeline, the PDF and the backup…';
    final timings = await runBenchmark(db, zone, now, await TempFiles.create());
    debugPrint('BENCHMARK\n$timings');
    return '$summary\n$timings';
  } finally {
    await db.close();
  }
}

/// Writes the two profiles, their records over [days] days ending on the
/// date of [now] in [zone], and marks onboarding done, into the empty [db].
/// Returns a summary. Public so a host test can check that every record
/// passes the rules.
Future<String> seedRecords(
  AppDatabase db,
  ZoneRef zone, {
  required int days,
  required Random random,
  required DateTime now,
}) => _Seeder(db, zone, random, days, now).run();

/// How much of a record is filled in.
enum _Fill { empty, minimal, partial, full }

class _Seeder {
  _Seeder(this.db, this.zone, this.random, this.days, DateTime now)
    : clock = FakeClock(now) {
    final attachments = DriftAttachmentsRepository(db, clock);
    profiles = DriftProfilesRepository(db, clock);
    visits = DriftDoctorVisitsRepository(db, clock, attachments);
    medicines = DriftMedicinesRepository(db, clock, attachments);
    doses = DriftDosesRepository(db, clock, attachments);
    food = DriftFoodRepository(db, clock, attachments);
    activities = DriftActivitiesRepository(db, clock, attachments);
    symptoms = DriftSymptomsRepository(db, clock, attachments);
    final now = zone.localAt(clock.now().toUtc().millisecondsSinceEpoch);
    today = now.localDate;
    nowMinute = now.minute;
  }

  final AppDatabase db;
  final ZoneRef zone;
  final Random random;
  final int days;
  final FakeClock clock;
  late final DriftProfilesRepository profiles;
  late final DriftDoctorVisitsRepository visits;
  late final DriftMedicinesRepository medicines;
  late final DriftDosesRepository doses;
  late final DriftFoodRepository food;
  late final DriftActivitiesRepository activities;
  late final DriftSymptomsRepository symptoms;
  late final String today;
  late final int nowMinute;

  final Map<String, int> counts = {};

  Future<String> run() async {
    final first = LocalDate.addDays(today, -(days - 1));
    _at(first, 0);
    final main = await _profile('Test Person', dob: '1980-04-12');
    final relative = await _profile('Test Relative');
    await DriftOnboardingRepository(db).markDone();

    await _fillProfile(main, first, density: 1.0);
    await _fillProfile(relative, first, density: 0.4);

    final lines = [
      'Done: $days days ($first to $today), zone ${zone.id}.',
      for (final entry in counts.entries) '${entry.key}: ${entry.value}',
    ];
    return lines.join('\n');
  }

  // ---------------------------------------------------------------- helpers

  bool chance(double p) => random.nextDouble() < p;

  T pick<T>(List<T> values) => values[random.nextInt(values.length)];

  int between(int low, int high) => low + random.nextInt(high - low + 1);

  _Fill fill() {
    final r = random.nextDouble();
    if (r < 0.08) return _Fill.empty;
    if (r < 0.33) return _Fill.minimal;
    if (r < 0.68) return _Fill.partial;
    return _Fill.full;
  }

  /// The latest minute allowed on [date]: today stops at the current minute.
  int maxMinute(String date) => date == today ? nowMinute : 1439;

  /// Sets the clock that stamps "Recorded at" to [minute] on [date], never
  /// later than now.
  void _at(String date, int minute) {
    final m = min(minute.clamp(0, 1439), maxMinute(date));
    clock.set(
      DateTime.fromMillisecondsSinceEpoch(
        zone.resolveLocal(date, m).utcMs,
        isUtc: true,
      ),
    );
  }

  /// A start time near [minute] on [date] in one of the ways a user may
  /// enter it, or null (not set). [live] allows "Starting now" kinds.
  EventTime? time(String date, int minute, {bool live = false}) {
    final m = min(minute, maxMinute(date));
    final r = random.nextDouble();
    if (r < 0.18) return null;
    if (r < 0.28) return EventTime.dateOnly(localDate: date, zone: zone);
    if (r < 0.48) {
      return EventTime.bucket(
        localDate: date,
        bucket: TimeBucket.values.firstWhere(
          (b) => m >= b.startMinute && m <= b.endMinute,
        ),
        zone: zone,
      );
    }
    if (live && r > 0.93) {
      return EventTime.live(localDate: date, minute: m, zone: zone);
    }
    return EventTime.approx(localDate: date, minute: m, zone: zone);
  }

  /// An end for [start], [minutes] later (the next day when it passes
  /// midnight), of a matching kind; null when it would be in the future or
  /// sometimes on purpose.
  EventTime? endFor(EventTime? start, String date, int minute, int minutes) {
    if (chance(0.2)) return null;
    var endDate = date;
    var endMinute = minute + minutes;
    if (endMinute > 1439) {
      endDate = LocalDate.addDays(date, 1);
      endMinute -= 1440;
    }
    if (LocalDate.compare(endDate, today) > 0) return null;
    if (endDate == today && endMinute > nowMinute) return null;
    switch (start?.kind) {
      case EventTimeKind.dateOnly:
        return EventTime.dateOnly(localDate: endDate, zone: zone);
      case EventTimeKind.bucket:
        return EventTime.bucket(
          localDate: endDate,
          bucket: TimeBucket.values.firstWhere(
            (b) => endMinute >= b.startMinute && endMinute <= b.endMinute,
          ),
          zone: zone,
        );
      case EventTimeKind.live:
        return EventTime.live(
          localDate: endDate,
          minute: endMinute,
          zone: zone,
        );
      case EventTimeKind.approx || null:
        return EventTime.approx(
          localDate: endDate,
          minute: endMinute,
          zone: zone,
        );
    }
  }

  /// Sets the "Recorded at" stamp: a little after [start] when it has a
  /// clock or bucket time, otherwise any time of [date] up to [latest].
  void stamp(String date, EventTime? start, int latest) {
    final sort = start?.sortUtcMs;
    if (sort != null && start!.localDate == date) {
      final minute = zone.localAt(sort).minute;
      _at(date, minute + between(0, 90));
    } else {
      _at(date, between(0, min(latest, maxMinute(date))));
    }
  }

  void count(String what) => counts[what] = (counts[what] ?? 0) + 1;

  String? notes(_Fill f) {
    if (f == _Fill.empty || f == _Fill.minimal) return null;
    if (f == _Fill.partial && chance(0.5)) return null;
    if (chance(0.04)) return _longNote;
    return pick(_notes);
  }

  // ---------------------------------------------------------------- setup

  Future<String> _profile(String name, {String? dob}) async {
    final result = await profiles.create(
      ProfileInput(
        name: name,
        dateOfBirth: dob,
        doctorNotes: dob == null ? null : 'Fake profile for testing.',
      ),
    );
    final id = result.id;
    if (id == null) throw StateError('Profile $name was not saved');
    count('profiles');
    return id;
  }

  Future<void> _fillProfile(
    String profileId,
    String first, {
    required double density,
  }) async {
    _status.value = 'Writing medicines…';
    final firstVisit = await _visit(profileId, first, forceFull: true);
    final meds = await _medicines(profileId, first, firstVisit);
    var date = first;
    var day = 0;
    while (LocalDate.compare(date, today) <= 0) {
      _status.value = 'Writing day ${day + 1} of $days ($date)…';
      final symptomIds = <String>[];
      if (chance(0.85 * density)) {
        symptomIds.add(await _symptom(profileId, date));
        if (chance(0.25)) symptomIds.add(await _symptom(profileId, date));
      }
      if (day > 0 && chance(0.8 * density)) {
        await _visit(profileId, date, symptomIds: symptomIds);
      }
      for (final meal in _meals) {
        if (chance(meal.chance * (density < 1 ? 0.5 : 1))) {
          await _food(profileId, date, meal);
        }
      }
      await _activities(profileId, date, density);
      await _doses(profileId, date, day, meds, density);
      date = LocalDate.addDays(date, 1);
      day++;
    }
  }

  // ---------------------------------------------------------------- records

  Future<String> _visit(
    String profileId,
    String date, {
    List<String> symptomIds = const [],
    bool forceFull = false,
  }) async {
    final f = forceFull ? _Fill.full : fill();
    final minute = between(540, 1140);
    final DoctorVisitInput input;
    if (f == _Fill.empty) {
      input = const DoctorVisitInput();
    } else {
      final start = forceFull
          ? EventTime.approx(
              localDate: date,
              minute: min(minute, maxMinute(date)),
              zone: zone,
            )
          : time(date, minute);
      final reason = symptomIds.isNotEmpty && chance(0.7)
          ? VisitReasonType.symptoms
          : pick(VisitReasonType.values);
      input = DoctorVisitInput(
        reasonType: reason,
        reasonText: f == _Fill.minimal ? null : pick(_visitReasons),
        hospitalName: f == _Fill.minimal && chance(0.5)
            ? null
            : pick(_hospitals),
        doctorName: f == _Fill.full || chance(0.4) ? pick(_doctors) : null,
        start: start,
        end: f == _Fill.full
            ? endFor(start, date, minute, between(20, 90))
            : null,
        notes: notes(f),
        linkedSymptomIds: f == _Fill.minimal ? const [] : symptomIds,
      );
    }
    final check = VisitRules.check(input, today: today);
    final value = _valid(check.value, check.issues, 'visit');
    stamp(date, value.start, 1260);
    count('doctor visits');
    return visits.create(profileId, value);
  }

  Future<List<String>> _medicines(
    String profileId,
    String first,
    String visitId,
  ) async {
    final stopDate = LocalDate.addDays(first, (days ~/ 2).clamp(0, 400));
    final inputs = [
      MedicineInput(
        name: 'Paracetamol',
        strength: '650 mg',
        form: MedicineForm.tablet,
        doseAmount: '1 tablet',
        isPrescribed: true,
        prescribedVisitId: visitId,
        courseStartDate: first,
        schedule: const [
          ScheduleTimeInput(minute: 510, foodRelation: FoodRelation.afterFood),
          ScheduleTimeInput(
            bucket: TimeBucket.night,
            foodRelation: FoodRelation.afterFood,
            amountOverride: 'half tablet',
          ),
        ],
        notes: 'Only when the fever is above 100 F.',
      ),
      MedicineInput(
        name: 'Pantoprazole',
        strength: '40 mg',
        form: MedicineForm.tablet,
        doseAmount: '1 tablet',
        isPrescribed: true,
        prescribedVisitId: visitId,
        courseStartDate: first,
        schedule: const [
          ScheduleTimeInput(
            minute: 420,
            foodRelation: FoodRelation.emptyStomach,
          ),
        ],
      ),
      const MedicineInput(
        name: 'Vitamin D3',
        strength: '60000 IU',
        form: MedicineForm.capsule,
        doseAmount: '1 capsule',
        isPrescribed: false,
        notes: 'Once a week, on Sunday.',
      ),
      MedicineInput(
        name: 'Cough syrup',
        form: MedicineForm.syrup,
        doseAmount: '10 ml',
        courseStartDate: first,
        courseEndDate: stopDate,
        status: MedicineStatus.stopped,
        schedule: const [
          ScheduleTimeInput(bucket: TimeBucket.morning),
          ScheduleTimeInput(bucket: TimeBucket.night),
        ],
      ),
      const MedicineInput(name: 'अश्वगंधा', form: MedicineForm.capsule),
      const MedicineInput(),
    ];
    final ids = <String>[];
    for (final input in inputs) {
      final check = MedicineRules.check(input);
      final value = _valid(check.value, check.issues, 'medicine');
      _at(first, between(600, 700));
      count('medicines');
      ids.add(await medicines.create(profileId, value));
    }
    return ids;
  }

  Future<void> _doses(
    String profileId,
    String date,
    int day,
    List<String> meds,
    double density,
  ) async {
    final paracetamol = meds[0];
    final pantoprazole = meds[1];
    final vitaminD = meds[2];
    final syrup = meds[3];
    final ashwagandha = meds[4];
    final unnamed = meds[5];
    final syrupActive = day <= days ~/ 2;
    final plans = <(int, List<String>)>[
      (420, [pantoprazole]),
      (510, [paracetamol, if (syrupActive) syrup]),
      (1290, [paracetamol, if (chance(0.3)) ashwagandha]),
      if (DateTime.parse(date).weekday == DateTime.sunday) (600, [vitaminD]),
    ];
    for (final (minute, medIds) in plans) {
      if (!chance(0.85 * density) || minute > maxMinute(date)) continue;
      final f = fill();
      final DoseInput input;
      if (f == _Fill.empty) {
        input = const DoseInput();
      } else {
        final items = <DoseItemInput>[
          for (final id in medIds)
            if (f != _Fill.minimal || id == medIds.first)
              DoseItemInput(
                medicineId: id,
                amount: f == _Fill.minimal ? null : pick(_amounts),
                actualFoodRelation: f == _Fill.full
                    ? pick(FoodRelation.values)
                    : null,
              ),
          if (f == _Fill.full && chance(0.12))
            DoseItemInput(
              medicineId: ashwagandha,
              amount: '1 capsule',
              isSubstitute: true,
              replacedMedicineIds: [paracetamol],
            ),
          if (chance(0.03)) DoseItemInput(medicineId: unnamed),
        ];
        input = DoseInput(
          start: time(date, minute + between(-20, 40)),
          items: items,
          notes: notes(f),
        );
      }
      final check = DoseRules.check(input, today: today);
      final value = _valid(check.value, check.issues, 'dose');
      stamp(date, value.start, minute + 120);
      count('doses');
      await doses.create(profileId, value);
    }
  }

  Future<void> _food(String profileId, String date, _Meal meal) async {
    final minute = between(meal.from, meal.to);
    if (minute > maxMinute(date)) return;
    final f = fill();
    final FoodEntryInput input;
    if (f == _Fill.empty) {
      input = const FoodEntryInput();
    } else {
      final start = time(date, minute);
      input = FoodEntryInput(
        category: f == _Fill.minimal && chance(0.5) ? null : meal.category,
        description: f == _Fill.minimal && chance(0.4)
            ? null
            : pick(meal.items),
        quantity: f == _Fill.full || chance(0.3) ? pick(meal.quantities) : null,
        start: start,
        end: f == _Fill.full && chance(0.5)
            ? endFor(start, date, minute, between(10, 40))
            : null,
        notes: notes(f),
      );
    }
    final check = FoodRules.check(input, today: today);
    final value = _valid(check.value, check.issues, 'food');
    stamp(date, value.start, meal.to + 60);
    count('food and drink');
    await food.create(profileId, value);
  }

  Future<void> _activities(
    String profileId,
    String date,
    double density,
  ) async {
    final wake = between(330, 480);
    if (chance(0.9 * density)) {
      await _activity(profileId, date, ActivityType.wakeUp, wake, null);
    }
    final extra = density < 1 ? between(0, 1) : between(1, 3);
    for (var i = 0; i < extra; i++) {
      final type = pick(_dayActivities);
      await _activity(
        profileId,
        date,
        type,
        between(wake + 30, 1260),
        between(10, 75),
      );
    }
    if (chance(0.85 * density)) {
      await _activity(
        profileId,
        date,
        ActivityType.sleep,
        between(1290, 1410),
        between(390, 510),
      );
    }
  }

  Future<void> _activity(
    String profileId,
    String date,
    ActivityType type,
    int minute,
    int? minutes,
  ) async {
    if (minute > maxMinute(date)) return;
    final f = fill();
    final ActivityInput input;
    if (f == _Fill.empty) {
      input = const ActivityInput();
    } else {
      final start = time(date, minute, live: true);
      input = ActivityInput(
        type: f == _Fill.minimal && chance(0.3) ? null : type,
        customName: type == ActivityType.other ? pick(_otherActivities) : null,
        start: start,
        end: minutes == null || (f == _Fill.minimal && chance(0.5))
            ? null
            : endFor(start, date, minute, minutes),
        notes: notes(f),
      );
    }
    final check = ActivityRules.check(input, today: today);
    final value = _valid(check.value, check.issues, 'activity');
    stamp(date, value.start, minute + 60);
    try {
      await activities.create(profileId, value);
      count('activities');
    } on DuplicateActivity {
      // The app refuses an exact duplicate (same kind, start and end, Q-49),
      // as it would for the user: this one is left out.
      count('activities left out as exact duplicates');
    }
  }

  Future<String> _symptom(String profileId, String date) async {
    final minute = between(360, min(1320, maxMinute(date)).clamp(360, 1439));
    final f = fill();
    final SymptomInput input;
    if (f == _Fill.empty) {
      input = const SymptomInput();
    } else {
      final kind = pick(_symptomKinds);
      final start = time(date, minute, live: true);
      final full = f == _Fill.full;
      input = SymptomInput(
        description: f == _Fill.minimal && chance(0.3) ? null : kind.$1,
        bodyArea: f == _Fill.minimal ? null : kind.$2,
        severity: f == _Fill.minimal && chance(0.5) ? null : between(1, 10),
        start: start,
        end: f == _Fill.minimal
            ? null
            : endFor(start, date, minute, between(30, 300)),
        notes: notes(f),
        remedies: [
          if (f != _Fill.minimal)
            SymptomEntryInput(
              text: pick(_remedies),
              time: chance(0.6) ? time(date, minute + 15) : null,
            ),
          if (full && chance(0.5)) SymptomEntryInput(text: pick(_remedies)),
        ],
        relief: [
          if (full)
            SymptomEntryInput(
              text: pick(_reliefs),
              time: chance(0.5) ? time(date, minute + 90) : null,
            ),
        ],
        sections: [
          if (full && chance(0.35))
            SymptomSectionInput(
              name: chance(0.8) ? pick(_sectionNames) : null,
              entries: [
                SymptomEntryInput(
                  text: pick(_sectionEntries),
                  time: time(date, minute + 30),
                ),
                if (chance(0.5)) SymptomEntryInput(text: pick(_sectionEntries)),
              ],
            ),
        ],
      );
    }
    final check = SymptomRules.check(input, today: today);
    final value = _valid(check.value, check.issues, 'symptom');
    stamp(date, value.start, minute + 60);
    count('symptoms');
    return symptoms.create(profileId, value);
  }

  T _valid<T>(T? value, List<Object> issues, String what) {
    if (value == null) {
      throw StateError('The seed tool made an invalid $what: $issues');
    }
    return value;
  }
}

// ------------------------------------------------------------------ texts

class _Meal {
  const _Meal(
    this.category,
    this.from,
    this.to,
    this.chance,
    this.items,
    this.quantities,
  );

  final FoodCategory category;
  final int from;
  final int to;
  final double chance;
  final List<String> items;
  final List<String> quantities;
}

const List<_Meal> _meals = [
  _Meal(
    FoodCategory.drink,
    360,
    450,
    0.8,
    ['Tea', 'Coffee', 'Green tea', 'Warm water with lemon'],
    ['1 cup', 'half cup'],
  ),
  _Meal(
    FoodCategory.meal,
    480,
    600,
    0.9,
    [
      'Poha',
      'Idli sambar',
      'Bread and omelette',
      'Upma',
      'Paratha with curd',
      'आलू पराठा',
    ],
    ['1 plate', '2 pieces', 'small bowl'],
  ),
  _Meal(
    FoodCategory.snack,
    660,
    720,
    0.4,
    ['Fruit', 'Biscuits', 'Roasted chana'],
    ['1 apple', 'a handful', '4 biscuits'],
  ),
  _Meal(
    FoodCategory.meal,
    750,
    870,
    0.9,
    [
      'Dal rice',
      'Roti sabzi',
      'Rajma chawal',
      'Curd rice',
      'दाल चावल',
      'Khichdi',
    ],
    ['1 plate', '2 roti', 'full plate'],
  ),
  _Meal(
    FoodCategory.water,
    600,
    1200,
    0.7,
    ['Water'],
    ['1 glass', '2 glasses', '1 litre'],
  ),
  _Meal(
    FoodCategory.snack,
    990,
    1080,
    0.5,
    ['Samosa', 'Tea and rusk', 'Sprouts'],
    ['1 piece', '1 cup', 'small bowl'],
  ),
  _Meal(
    FoodCategory.meal,
    1170,
    1290,
    0.9,
    [
      'Chapati and paneer',
      'Vegetable pulao',
      'Soup and toast',
      'rice → dal',
      'Fish curry rice',
    ],
    ['1 plate', '3 chapati', '1 bowl'],
  ),
];

const List<ActivityType> _dayActivities = [
  ActivityType.walk,
  ActivityType.walk,
  ActivityType.run,
  ActivityType.exercise,
  ActivityType.yoga,
  ActivityType.sitting,
  ActivityType.bathroom,
  ActivityType.other,
];

const List<String> _otherActivities = [
  'Gardening',
  'Swimming',
  'Cycling',
  'बागवानी',
];

const List<(String, String)> _symptomKinds = [
  ('Headache', 'Head'),
  ('Mild fever', 'Whole body'),
  ('Acidity after lunch', 'Stomach'),
  ('Knee pain while climbing stairs', 'Left knee'),
  ('Dry cough', 'Throat'),
  ('Tiredness', 'Whole body'),
  ('सिर दर्द और बुखार', 'सिर'),
  ('Back pain 🙂', 'Lower back'),
];

const List<String> _remedies = [
  'Rest',
  'Warm water',
  'Hot compress',
  'Steam inhalation',
  'हल्दी वाला दूध',
];

const List<String> _reliefs = [
  'Better after an hour',
  'Gone by evening',
  'Slightly better',
  'No change',
];

const List<String> _sectionNames = ['Morning', 'Evening', 'Readings'];

const List<String> _sectionEntries = [
  'Temperature 99.4 F',
  'BP 130/85',
  'Pain came back',
  'Sugar 110 fasting',
  'Felt dizzy for a few minutes',
];

const List<String> _visitReasons = [
  'Monthly check-up',
  'Fever for two days',
  'Follow-up on blood test results',
  'Knee pain',
  'Dolo 650 सुबह खाने के बाद',
];

const List<String> _hospitals = [
  'City Hospital',
  'Sunrise Clinic',
  'Apollo Health Centre',
  'श्री अस्पताल',
];

const List<String> _doctors = ['Dr. A Sharma', 'Dr. B Rao', 'Dr. C Iyer'];

const List<String> _amounts = [
  '1 tablet',
  'half tablet',
  '2 tablets',
  '10 ml',
  '1 capsule',
];

const List<String> _notes = [
  'Felt fine afterwards.',
  'Took it late today.',
  'Doctor said to continue for one more week.',
  'Line one of a note.\nLine two of the same note.',
  'सिर दर्द और बुखार, श्री अस्पताल',
  'Remember to ask about the blood test.',
];

final String _longNote = [
  for (var i = 1; i <= 35; i++)
    i.isEven
        ? 'Line $i: a long fake note to test page breaks in the PDF.'
        : 'पंक्ति $i: यह एक लंबा नकली नोट है।',
].join('\n');
