import 'dart:async';

import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/medicines/data/doses_repository.dart';
import 'package:health_journal/features/medicines/data/medicines_repository.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';

/// An in-memory [MedicinesRepository] for widget tests. The drift one is
/// tested against a real database (UT-REPO-03, UT-REPO-05).
class FakeMedicinesRepository implements MedicinesRepository {
  /// Creates the fake with [initial] medicines and their [attachments].
  FakeMedicinesRepository({
    List<Medicine> initial = const [],
    Map<String, List<RecordAttachment>> attachments = const {},
  }) {
    _medicines.addAll(initial);
    _attachments.addAll(attachments);
  }

  final List<Medicine> _medicines = [];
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

  /// The medicines that are not in the bin, in the order they were saved.
  List<Medicine> get medicines => [
    for (final m in _medicines)
      if (!_deleted.contains(m.id)) m,
  ];

  /// The ids of the medicines in the bin.
  Set<String> get deleted => Set.unmodifiable(_deleted);

  @override
  Stream<List<Medicine>> watchList(String profileId) async* {
    List<Medicine> mine() => [
      for (final m in medicines.reversed)
        if (m.profileId == profileId) m,
    ];
    yield mine();
    await for (final _ in _changes.stream) {
      yield mine();
    }
  }

  @override
  Stream<Medicine?> watchById(String id) async* {
    yield await byId(id);
    await for (final _ in _changes.stream) {
      yield await byId(id);
    }
  }

  @override
  Future<Medicine?> byId(String id) async {
    for (final m in _medicines) {
      if (m.id == id) return m;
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
    MedicineInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final id = 'm${_next++}';
    lastChanges = changes;
    _medicines.add(
      Medicine(
        id: id,
        profileId: profileId,
        content: input,
        createdUtcMs: 1000 + _medicines.length,
        updatedUtcMs: 1000 + _medicines.length,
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
    MedicineInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final index = _medicines.indexWhere((m) => m.id == id);
    if (index < 0) return false;
    lastChanges = changes;
    final old = _medicines[index];
    _medicines[index] = Medicine(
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
}

/// An in-memory [DosesRepository] for widget tests. The drift one is tested
/// against a real database (UT-REPO-04, UT-REPO-05).
class FakeDosesRepository implements DosesRepository {
  /// Creates the fake with [initial] doses. [medicineNames] maps a medicine id
  /// to the name saved with a new dose item.
  FakeDosesRepository({
    List<Dose> initial = const [],
    this.medicines,
    Map<String, String> medicineNames = const {},
    Map<String, List<RecordAttachment>> attachments = const {},
  }) {
    _doses.addAll(initial);
    _attachments.addAll(attachments);
    this.medicineNames.addAll(medicineNames);
  }

  /// Where a medicine made with "+ New medicine" is created when a dose is
  /// saved (Q-43); `null` drops them.
  final FakeMedicinesRepository? medicines;

  final List<Dose> _doses = [];
  final Map<String, List<RecordAttachment>> _attachments = {};
  final Set<String> _deleted = {};
  int _next = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  /// The names saved with new dose items, by medicine id.
  final Map<String, String> medicineNames = {};

  /// When set, `create` and `update` throw it.
  Object? failWith;

  /// The `changes` of the last create or update.
  AttachmentChanges? lastChanges;

  /// The doses that are not in the bin, in the order they were saved.
  List<Dose> get doses => [
    for (final d in _doses)
      if (!_deleted.contains(d.id)) d,
  ];

  /// The ids of the doses in the bin.
  Set<String> get deleted => Set.unmodifiable(_deleted);

  // Creates the new medicines the items still use and swaps in their ids.
  Future<DoseInput> _resolve(String profileId, DoseInput input) async {
    final ids = <String, String>{};
    for (final e in input.newMedicines.entries) {
      if (!input.items.any((i) => i.medicineId == e.key)) continue;
      final repo = medicines;
      if (repo == null) continue;
      final id = await repo.create(profileId, e.value);
      ids[e.key] = id;
      medicineNames[id] = [
        e.value.name,
        e.value.strength,
      ].whereType<String>().join(' ');
    }
    return DoseInput(
      start: input.start,
      notes: input.notes,
      items: [
        for (final i in input.items)
          DoseItemInput(
            medicineId: ids[i.medicineId] ?? i.medicineId,
            amount: i.amount,
            actualFoodRelation: i.actualFoodRelation,
            isSubstitute: i.isSubstitute,
            nameSnapshot: i.nameSnapshot,
            replacedMedicineIds: i.replacedMedicineIds,
            erasedReplacedNames: i.erasedReplacedNames,
          ),
      ],
    );
  }

  Dose _build(
    String id,
    String profileId,
    DoseInput input,
    int created,
    int updated,
  ) => Dose(
    id: id,
    profileId: profileId,
    content: input,
    createdUtcMs: created,
    updatedUtcMs: updated,
    itemNames: [
      for (final i in input.items)
        i.medicineId == null
            ? i.nameSnapshot
            : (medicineNames[i.medicineId] ?? 'Unnamed medicine'),
    ],
    itemReplaced: [
      for (final i in input.items)
        [
          for (final r in i.replacedMedicineIds)
            DoseReplaced(
              medicineId: r,
              name: medicineNames[r] ?? 'Unnamed medicine',
            ),
          for (final n in i.erasedReplacedNames) DoseReplaced(name: n),
        ],
    ],
  );

  @override
  Stream<List<Dose>> watchList(String profileId) async* {
    List<Dose> mine() => [
      for (final d in doses.reversed)
        if (d.profileId == profileId) d,
    ];
    yield mine();
    await for (final _ in _changes.stream) {
      yield mine();
    }
  }

  @override
  Stream<Dose?> watchById(String id) async* {
    yield await byId(id);
    await for (final _ in _changes.stream) {
      yield await byId(id);
    }
  }

  @override
  Future<Dose?> byId(String id) async {
    for (final d in _doses) {
      if (d.id == id) return d;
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
    DoseInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final id = 'd${_next++}';
    lastChanges = changes;
    final at = 1000 + _doses.length;
    _doses.add(_build(id, profileId, await _resolve(profileId, input), at, at));
    _changes.add(null);
    return id;
  }

  @override
  Future<bool> update(
    String id,
    DoseInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) async {
    final failure = failWith;
    if (failure != null) throw failure;
    final index = _doses.indexWhere((d) => d.id == id);
    if (index < 0) return false;
    lastChanges = changes;
    final old = _doses[index];
    _doses[index] = _build(
      id,
      old.profileId,
      await _resolve(old.profileId, input),
      old.createdUtcMs,
      old.updatedUtcMs + 1,
    );
    _changes.add(null);
    return true;
  }

  @override
  Future<List<Dose>> dosesOfMedicine(
    String medicineId, {
    int limit = 20,
  }) async => [
    for (final d in doses)
      if (d.content.items.any((i) => i.medicineId == medicineId)) d,
  ];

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
  Future<List<Dose>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => doses;
}
