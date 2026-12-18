import 'dart:async';

import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/food/data/food_repository.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';

/// An in-memory [FoodRepository] for widget tests. The drift one is tested
/// against a real database (the food repository tests).
class FakeFoodRepository implements FoodRepository {
  /// Creates the fake with [initial] entries and their [attachments] by id.
  FakeFoodRepository({
    List<FoodEntry> initial = const [],
    Map<String, List<RecordAttachment>> attachments = const {},
  }) {
    _entries.addAll(initial);
    _attachments.addAll(attachments);
  }

  final List<FoodEntry> _entries = [];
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

  /// The entries that are not in the bin, in the order they were saved.
  List<FoodEntry> get entries => [
    for (final e in _entries)
      if (!_deleted.contains(e.id)) e,
  ];

  /// The ids of the entries in the bin.
  Set<String> get deleted => Set.unmodifiable(_deleted);

  @override
  Stream<List<FoodEntry>> watchList(String profileId) async* {
    List<FoodEntry> mine() => [
      for (final e in entries.reversed)
        if (e.profileId == profileId) e,
    ];
    yield mine();
    await for (final _ in _changes.stream) {
      yield mine();
    }
  }

  @override
  Stream<FoodEntry?> watchById(String id) async* {
    yield await byId(id);
    await for (final _ in _changes.stream) {
      yield await byId(id);
    }
  }

  @override
  Future<FoodEntry?> byId(String id) async {
    for (final e in _entries) {
      if (e.id == id) return e;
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
    FoodEntryInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final id = 'f${_next++}';
    lastChanges = changes;
    _entries.add(
      FoodEntry(
        id: id,
        profileId: profileId,
        content: input,
        createdUtcMs: 1000 + _entries.length,
        updatedUtcMs: 1000 + _entries.length,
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
    FoodEntryInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final index = _entries.indexWhere((e) => e.id == id);
    if (index < 0) return false;
    lastChanges = changes;
    final old = _entries[index];
    _entries[index] = FoodEntry(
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
  Future<List<FoodEntry>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => entries;
}
