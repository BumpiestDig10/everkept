import 'dart:async';

import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/doctor_visits/domain/visit_medicine.dart';

/// An in-memory [DoctorVisitsRepository] for widget tests. The drift one is
/// tested against a real database (UT-REPO-01, UT-REPO-02).
class FakeDoctorVisitsRepository implements DoctorVisitsRepository {
  /// Creates the fake with [initial] visits and their [attachments] by id.
  FakeDoctorVisitsRepository({
    List<DoctorVisit> initial = const [],
    Map<String, List<RecordAttachment>> attachments = const {},
    this.medicines = const {},
  }) {
    _visits.addAll(initial);
    _attachments.addAll(attachments);
  }

  final List<DoctorVisit> _visits = [];
  final Map<String, List<RecordAttachment>> _attachments = {};
  final Set<String> _deleted = {};
  int _next = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  /// The medicines linked to a visit, by visit id.
  final Map<String, List<VisitMedicine>> medicines;

  /// When set, `create` and `update` throw it.
  Object? failWith;

  /// The `changes` of the last create or update.
  AttachmentChanges? lastChanges;

  /// The visits that are not in the bin, in the order they were saved.
  List<DoctorVisit> get visits => [
    for (final v in _visits)
      if (!_deleted.contains(v.id)) v,
  ];

  /// The ids of the visits in the bin.
  Set<String> get deleted => Set.unmodifiable(_deleted);

  @override
  Stream<List<DoctorVisit>> watchList(String profileId) async* {
    List<DoctorVisit> mine() => [
      for (final v in visits.reversed)
        if (v.profileId == profileId) v,
    ];
    yield mine();
    await for (final _ in _changes.stream) {
      yield mine();
    }
  }

  @override
  Stream<DoctorVisit?> watchById(String id) async* {
    yield await byId(id);
    await for (final _ in _changes.stream) {
      yield await byId(id);
    }
  }

  @override
  Future<DoctorVisit?> byId(String id) async {
    for (final v in _visits) {
      if (v.id == id) return v;
    }
    return null;
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) async* {
    yield _attachments[id] ?? const [];
    await for (final _ in _changes.stream) {
      yield _attachments[id] ?? const [];
    }
  }

  @override
  Future<String> create(
    String profileId,
    DoctorVisitInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final id = 'v${_next++}';
    lastChanges = changes;
    _visits.add(
      DoctorVisit(
        id: id,
        profileId: profileId,
        content: input,
        createdUtcMs: 1000 + _visits.length,
        updatedUtcMs: 1000 + _visits.length,
      ),
    );
    _attachments[id] = [
      for (final p in changes.added)
        RecordAttachment(
          id: p.id,
          label: p.label,
          fileName: p.fileName,
          mimeType: p.mimeType,
          sizeBytes: p.sizeBytes,
          dataMissing: false,
          thumbnailJpeg: p.thumbnailJpeg,
        ),
    ];
    _changes.add(null);
    return id;
  }

  @override
  Future<bool> update(
    String id,
    DoctorVisitInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final index = _visits.indexWhere((v) => v.id == id);
    if (index < 0) return false;
    lastChanges = changes;
    final old = _visits[index];
    _visits[index] = DoctorVisit(
      id: id,
      profileId: old.profileId,
      content: input,
      createdUtcMs: old.createdUtcMs,
      updatedUtcMs: old.updatedUtcMs + 1,
    );
    _changes.add(null);
    return true;
  }

  @override
  Future<List<VisitMedicine>> medicinesOfVisit(String id) async =>
      medicines[id] ?? const [];

  @override
  Future<void> softDelete(String id) async {
    _deleted.add(id);
    _changes.add(null);
  }

  @override
  Future<bool> restore(String id) async {
    final ok = _deleted.remove(id);
    _changes.add(null);
    return ok;
  }

  @override
  Future<List<DoctorVisit>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => visits;
}
