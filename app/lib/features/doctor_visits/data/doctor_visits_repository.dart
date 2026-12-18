import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../attachments/data/attachments_repository.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../labels/domain/label.dart';
import '../domain/doctor_visit.dart';
import '../domain/visit_medicine.dart';

/// The `attachments.owner_type` of a doctor visit.
const String visitOwnerType = 'doctor_visit';

/// Reads and writes doctor visits (`02_FEATURES.md` §4). Inputs are checked
/// by `VisitRules` before they get here.
abstract interface class DoctorVisitsRepository {
  /// Watches the visits of [profileId] that are not in the bin, newest first.
  Stream<List<DoctorVisit>> watchList(String profileId);

  /// Watches the visit [id], also when it is in the bin; `null` when erased.
  Stream<DoctorVisit?> watchById(String id);

  /// The visit [id], or `null`.
  Future<DoctorVisit?> byId(String id);

  /// Watches the attachments of the visit [id], in order.
  Stream<List<RecordAttachment>> watchAttachments(String id);

  /// Saves a new visit of [profileId] with its linked symptoms, the new
  /// hospital and doctor labels and [changes].added, all in one transaction,
  /// and returns its id. A failure anywhere saves nothing.
  Future<String> create(
    String profileId,
    DoctorVisitInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Changes the visit [id] and applies [changes] to its attachments in one
  /// transaction. Returns false when the visit does not exist.
  Future<bool> update(
    String id,
    DoctorVisitInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// The medicines prescribed at the visit [id] that are not in the bin,
  /// oldest first. Empty until medicines exist (5B).
  Future<List<VisitMedicine>> medicinesOfVisit(String id);

  /// Moves the visit to the bin (its attachments go with it).
  Future<void> softDelete(String id);

  /// Takes the visit out of the bin. Returns false when it does not exist or
  /// its profile is in the bin (restore the profile first).
  Future<bool> restore(String id);

  /// The visits that may belong in a timeline window (`05` §6a), with their
  /// linked symptoms.
  Future<List<DoctorVisit>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  });
}

/// The drift implementation of [DoctorVisitsRepository].
class DriftDoctorVisitsRepository implements DoctorVisitsRepository {
  /// Creates the repository on [_db]. [_attachments] writes attachments
  /// inside this repository's transactions; [_clock] stamps the rows.
  DriftDoctorVisitsRepository(this._db, this._clock, this._attachments);

  final AppDatabase _db;
  final Clock _clock;
  final AttachmentsRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<DoctorVisit>> watchList(String profileId) =>
      _db.doctorVisitsDao.watchList(profileId).asyncMap(_withLinks);

  @override
  Stream<DoctorVisit?> watchById(String id) =>
      _db.doctorVisitsDao.watchById(id).asyncMap((row) async {
        if (row == null) return null;
        return _toVisit(row, await _db.doctorVisitsDao.linkedSymptomIds(id));
      });

  @override
  Future<DoctorVisit?> byId(String id) async {
    final row = await _db.doctorVisitsDao.byId(id);
    if (row == null) return null;
    return _toVisit(row, await _db.doctorVisitsDao.linkedSymptomIds(id));
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) =>
      _attachments.watchForOwner(visitOwnerType, id);

  @override
  Future<String> create(
    String profileId,
    DoctorVisitInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) {
    final id = const Uuid().v4();
    final now = _nowMs;
    return _db.transaction(() async {
      await _db.doctorVisitsDao.insertRow(
        _row(id, input, now, profileId: profileId, created: now),
      );
      await _saveChildren(profileId, id, input, changes);
      return id;
    });
  }

  @override
  Future<bool> update(
    String id,
    DoctorVisitInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) => _db.transaction(() async {
    final existing = await _db.doctorVisitsDao.byId(id);
    if (existing == null) return false;
    await _db.doctorVisitsDao.updateRow(id, _row(id, input, _nowMs));
    await _saveChildren(existing.profileId, id, input, changes);
    return true;
  });

  @override
  Future<List<VisitMedicine>> medicinesOfVisit(String id) async => [
    for (final row in await _db.doctorVisitsDao.medicinesOfVisit(id))
      VisitMedicine(id: row.id, name: row.name, strength: row.strength),
  ];

  @override
  Future<void> softDelete(String id) =>
      _db.doctorVisitsDao.softDelete(id, _nowMs);

  @override
  Future<bool> restore(String id) async {
    final row = await _db.doctorVisitsDao.byId(id);
    if (row == null) return false;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return false;
    await _db.doctorVisitsDao.restore(id, _nowMs);
    return true;
  }

  @override
  Future<List<DoctorVisit>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => _withLinks(
    await _db.doctorVisitsDao.listInWindow(
      profileId,
      fromUtcMs: fromUtcMs,
      toUtcMs: toUtcMs,
      fromDate: fromDate,
      toDate: toDate,
    ),
  );

  /// Links, labels and attachments of one save. Runs in the caller's
  /// transaction.
  Future<void> _saveChildren(
    String profileId,
    String id,
    DoctorVisitInput input,
    AttachmentChanges changes,
  ) async {
    await _db.doctorVisitsDao.setLinkedSymptoms(id, input.linkedSymptomIds);
    final hospital = input.hospitalName;
    if (hospital != null) await _ensureLabel(LabelType.hospital, hospital);
    final doctor = input.doctorName;
    if (doctor != null) await _ensureLabel(LabelType.doctor, doctor);
    await _attachments.applyChanges(profileId, visitOwnerType, id, changes);
  }

  Future<void> _ensureLabel(LabelType type, String value) async {
    if (value.runes.length > maxLabelLength) return;
    await _db.labelsDao.upsert(
      id: const Uuid().v4(),
      type: type.key,
      value: value,
      nowMs: _nowMs,
    );
  }

  Future<List<DoctorVisit>> _withLinks(List<DoctorVisitRow> rows) async => [
    for (final row in rows)
      _toVisit(row, await _db.doctorVisitsDao.linkedSymptomIds(row.id)),
  ];

  static DoctorVisitsCompanion _row(
    String id,
    DoctorVisitInput input,
    int now, {
    String? profileId,
    int? created,
  }) {
    final start = input.start;
    final end = input.end;
    final hospital = input.hospitalName;
    final doctor = input.doctorName;
    return DoctorVisitsCompanion(
      id: Value(id),
      profileId: profileId == null ? const Value.absent() : Value(profileId),
      createdUtcMs: created == null ? const Value.absent() : Value(created),
      updatedUtcMs: Value(now),
      reasonType: Value(input.reasonType?.key),
      reasonText: Value(input.reasonText),
      hospitalName: Value(hospital),
      hospitalNorm: Value(hospital == null ? null : normalize(hospital)),
      doctorName: Value(doctor),
      doctorNorm: Value(doctor == null ? null : normalize(doctor)),
      notes: Value(input.notes),
      startKind: Value(start?.kind.key),
      startLocalDate: Value(start?.localDate),
      startMinute: Value(start?.minute),
      startBucket: Value(start?.bucket?.key),
      startTzId: Value(start?.tzId),
      startUtcOffsetMin: Value(start?.utcOffsetMin),
      startSortUtcMs: Value(start?.sortUtcMs),
      endKind: Value(end?.kind.key),
      endLocalDate: Value(end?.localDate),
      endMinute: Value(end?.minute),
      endBucket: Value(end?.bucket?.key),
      endTzId: Value(end?.tzId),
      endUtcOffsetMin: Value(end?.utcOffsetMin),
      endSortUtcMs: Value(end?.sortUtcMs),
    );
  }

  static DoctorVisit _toVisit(DoctorVisitRow row, List<String> links) =>
      DoctorVisit(
        id: row.id,
        profileId: row.profileId,
        createdUtcMs: row.createdUtcMs,
        updatedUtcMs: row.updatedUtcMs,
        content: DoctorVisitInput(
          reasonType: VisitReasonType.fromKey(row.reasonType),
          reasonText: row.reasonText,
          hospitalName: row.hospitalName,
          doctorName: row.doctorName,
          notes: row.notes,
          linkedSymptomIds: links,
          start: EventTime.fromColumns(
            kind: row.startKind,
            localDate: row.startLocalDate,
            minute: row.startMinute,
            bucket: row.startBucket,
            tzId: row.startTzId,
            utcOffsetMin: row.startUtcOffsetMin,
            sortUtcMs: row.startSortUtcMs,
          ),
          end: EventTime.fromColumns(
            kind: row.endKind,
            localDate: row.endLocalDate,
            minute: row.endMinute,
            bucket: row.endBucket,
            tzId: row.endTzId,
            utcOffsetMin: row.endUtcOffsetMin,
            sortUtcMs: row.endSortUtcMs,
          ),
        ),
      );
}
