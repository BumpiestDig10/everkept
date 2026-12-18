import 'package:drift/drift.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/db/norm.dart';

/// A fixed "now" for tests (UTC ms).
const int t0 = 1763190000000;

/// One day in ms.
const int day = Duration.millisecondsPerDay;

/// Adds a profile (optionally already in the bin).
Future<void> addProfile(
  AppDatabase db,
  String id, {
  String name = 'Test Person',
  int? deletedUtcMs,
}) => db.profilesDao.insertRow(
  ProfilesCompanion.insert(
    id: id,
    name: name,
    nameNorm: normalize(name),
    createdUtcMs: t0,
    updatedUtcMs: t0,
    deletedUtcMs: Value(deletedUtcMs),
  ),
);

/// Adds an attachment with data and thumbnail to an owner record.
Future<void> addAttachment(
  AppDatabase db,
  String id,
  String profileId,
  String ownerType,
  String ownerId,
) => db.attachmentsDao.insertWithData(
  AttachmentsCompanion.insert(
    id: id,
    profileId: profileId,
    ownerType: ownerType,
    ownerId: ownerId,
    fileName: 'photo.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: 3,
    sha256Hex: 'ab',
    createdUtcMs: t0,
  ),
  Uint8List.fromList([1, 2, 3]),
  thumbnailJpeg: Uint8List.fromList([9]),
);

/// A record type with the operations the generic tests need.
class RecordKind {
  /// Creates a record kind.
  const RecordKind({
    required this.ownerType,
    required this.add,
    required this.list,
    required this.watch,
    required this.softDelete,
    required this.hardDelete,
    required this.exists,
  });

  /// The attachment owner type.
  final String ownerType;

  /// Inserts a record.
  final Future<void> Function(AppDatabase db, String id, String profileId) add;

  /// The ids the list query returns.
  final Future<List<String>> Function(AppDatabase db, String profileId) list;

  /// The ids of the first watch event.
  final Future<List<String>> Function(AppDatabase db, String profileId) watch;

  /// Moves a record to the bin.
  final Future<void> Function(AppDatabase db, String id, int nowMs) softDelete;

  /// Erases a record.
  final Future<void> Function(AppDatabase db, String id) hardDelete;

  /// Whether the row exists (any state).
  final Future<bool> Function(AppDatabase db, String id) exists;
}

/// The six record types with a repository in Phase 5.
final List<RecordKind> recordKinds = [
  RecordKind(
    ownerType: 'doctor_visit',
    add: (db, id, p) => db.doctorVisitsDao.insertRow(
      DoctorVisitsCompanion.insert(
        id: id,
        profileId: p,
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    ),
    list: (db, p) async =>
        (await db.doctorVisitsDao.list(p)).map((r) => r.id).toList(),
    watch: (db, p) async =>
        (await db.doctorVisitsDao.watchList(p).first).map((r) => r.id).toList(),
    softDelete: (db, id, n) => db.doctorVisitsDao.softDelete(id, n),
    hardDelete: (db, id) => db.doctorVisitsDao.hardDelete(id),
    exists: (db, id) async => await db.doctorVisitsDao.byId(id) != null,
  ),
  RecordKind(
    ownerType: 'medicine',
    add: (db, id, p) => db.medicinesDao.insertRow(
      MedicinesCompanion.insert(
        id: id,
        profileId: p,
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    ),
    list: (db, p) async =>
        (await db.medicinesDao.list(p)).map((r) => r.id).toList(),
    watch: (db, p) async =>
        (await db.medicinesDao.watchList(p).first).map((r) => r.id).toList(),
    softDelete: (db, id, n) => db.medicinesDao.softDelete(id, n),
    hardDelete: (db, id) => db.medicinesDao.hardDelete(id),
    exists: (db, id) async => await db.medicinesDao.byId(id) != null,
  ),
  RecordKind(
    ownerType: 'medicine_dose',
    add: (db, id, p) => db.dosesDao.insertRow(
      MedicineDosesCompanion.insert(
        id: id,
        profileId: p,
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    ),
    list: (db, p) async =>
        (await db.dosesDao.list(p)).map((r) => r.id).toList(),
    watch: (db, p) async =>
        (await db.dosesDao.watchList(p).first).map((r) => r.id).toList(),
    softDelete: (db, id, n) => db.dosesDao.softDelete(id, n),
    hardDelete: (db, id) => db.dosesDao.hardDelete(id),
    exists: (db, id) async => await db.dosesDao.byId(id) != null,
  ),
  RecordKind(
    ownerType: 'food_entry',
    add: (db, id, p) => db.foodDao.insertRow(
      FoodEntriesCompanion.insert(
        id: id,
        profileId: p,
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    ),
    list: (db, p) async => (await db.foodDao.list(p)).map((r) => r.id).toList(),
    watch: (db, p) async =>
        (await db.foodDao.watchList(p).first).map((r) => r.id).toList(),
    softDelete: (db, id, n) => db.foodDao.softDelete(id, n),
    hardDelete: (db, id) => db.foodDao.hardDelete(id),
    exists: (db, id) async => await db.foodDao.byId(id) != null,
  ),
  RecordKind(
    ownerType: 'activity',
    add: (db, id, p) => db.activitiesDao.insertRow(
      ActivitiesCompanion.insert(
        id: id,
        profileId: p,
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    ),
    list: (db, p) async =>
        (await db.activitiesDao.list(p)).map((r) => r.id).toList(),
    watch: (db, p) async =>
        (await db.activitiesDao.watchList(p).first).map((r) => r.id).toList(),
    softDelete: (db, id, n) => db.activitiesDao.softDelete(id, n),
    hardDelete: (db, id) => db.activitiesDao.hardDelete(id),
    exists: (db, id) async => await db.activitiesDao.byId(id) != null,
  ),
  RecordKind(
    ownerType: 'symptom',
    add: (db, id, p) => db.symptomsDao.insertRow(
      SymptomsCompanion.insert(
        id: id,
        profileId: p,
        createdUtcMs: t0,
        updatedUtcMs: t0,
      ),
    ),
    list: (db, p) async =>
        (await db.symptomsDao.list(p)).map((r) => r.id).toList(),
    watch: (db, p) async =>
        (await db.symptomsDao.watchList(p).first).map((r) => r.id).toList(),
    softDelete: (db, id, n) => db.symptomsDao.softDelete(id, n),
    hardDelete: (db, id) => db.symptomsDao.hardDelete(id),
    exists: (db, id) async => await db.symptomsDao.byId(id) != null,
  ),
];
