import 'dart:async';

import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/symptoms/data/symptoms_repository.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';

/// An in-memory [SymptomsRepository] for widget tests. The drift one is tested
/// against a real database (the symptoms repository tests).
class FakeSymptomsRepository implements SymptomsRepository {
  /// Creates the fake with [initial] records and their [attachments] by id.
  FakeSymptomsRepository({
    List<SymptomRecord> initial = const [],
    Map<String, List<RecordAttachment>> attachments = const {},
  }) {
    _records.addAll(initial);
    _attachments.addAll(attachments);
  }

  final List<SymptomRecord> _records = [];
  final Map<String, List<RecordAttachment>> _attachments = {};
  final Set<String> _deleted = {};
  int _next = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  /// When set, `create` and `update` throw it.
  Object? failWith;

  /// The `changes` of the last create or update.
  AttachmentChanges? lastChanges;

  /// The symptoms that are not in the bin, in the order they were saved.
  List<SymptomRecord> get records => [
    for (final r in _records)
      if (!_deleted.contains(r.id)) r,
  ];

  /// The ids of the symptoms in the bin.
  Set<String> get deleted => Set.unmodifiable(_deleted);

  @override
  Stream<List<SymptomRecord>> watchList(String profileId) async* {
    List<SymptomRecord> mine() => [
      for (final r in records.reversed)
        if (r.profileId == profileId) r,
    ];
    yield mine();
    await for (final _ in _changes.stream) {
      yield mine();
    }
  }

  @override
  Stream<SymptomRecord?> watchById(String id) async* {
    yield await byId(id);
    await for (final _ in _changes.stream) {
      yield await byId(id);
    }
  }

  @override
  Future<SymptomRecord?> byId(String id) async {
    for (final r in _records) {
      if (r.id == id) return r;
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
    SymptomInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final id = 's${_next++}';
    lastChanges = changes;
    _records.add(
      SymptomRecord(
        id: id,
        profileId: profileId,
        content: input,
        createdUtcMs: 1000 + _records.length,
        updatedUtcMs: 1000 + _records.length,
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
    SymptomInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final index = _records.indexWhere((r) => r.id == id);
    if (index < 0) return false;
    lastChanges = changes;
    final old = _records[index];
    _records[index] = SymptomRecord(
      id: id,
      profileId: old.profileId,
      content: input,
      createdUtcMs: old.createdUtcMs,
      updatedUtcMs: old.updatedUtcMs + 1,
    );
    _changes.add(null);
    return true;
  }

  /// When set, `setDescription` throws it.
  Object? failSetDescription;

  @override
  Future<bool> setDescription(String id, String? description) async {
    final failure = failSetDescription;
    if (failure != null) throw failure;
    final index = _records.indexWhere((r) => r.id == id);
    if (index < 0) return false;
    final old = _records[index];
    final c = old.content;
    final text = description?.trim();
    _records[index] = SymptomRecord(
      id: id,
      profileId: old.profileId,
      content: SymptomInput(
        description: text == null || text.isEmpty ? null : text,
        bodyArea: c.bodyArea,
        severity: c.severity,
        notes: c.notes,
        start: c.start,
        end: c.end,
        isOngoing: c.isOngoing,
        remedies: c.remedies,
        relief: c.relief,
        sections: c.sections,
      ),
      createdUtcMs: old.createdUtcMs,
      updatedUtcMs: old.updatedUtcMs + 1,
    );
    _changes.add(null);
    return true;
  }

  /// Removes the symptom for good (as a purge does).
  void erase(String id) {
    _records.removeWhere((r) => r.id == id);
    _attachments.remove(id);
    _changes.add(null);
  }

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
  Future<List<SymptomRecord>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => records;
}
