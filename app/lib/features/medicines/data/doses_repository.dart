import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../attachments/data/attachments_repository.dart';
import '../../attachments/domain/record_attachment.dart';
import '../domain/dose.dart';
import '../domain/medicine.dart';
import 'medicines_repository.dart';

/// The `attachments.owner_type` of a medicine dose.
const String doseOwnerType = 'medicine_dose';

/// The name stored for a medicine that has no name (`05_DATA_MODEL.md`
/// §2.5). An item with no medicine at all stores NULL instead (Q-44).
const String unnamedMedicineSnapshot = 'Unnamed medicine';

/// Reads and writes medicine doses (`02_FEATURES.md` §6). Inputs are checked
/// by `DoseRules` before they get here.
abstract interface class DosesRepository {
  /// Watches the doses of [profileId] that are not in the bin, newest first.
  Stream<List<Dose>> watchList(String profileId);

  /// Watches the dose [id], also when it is in the bin; `null` when erased.
  Stream<Dose?> watchById(String id);

  /// The dose [id], or `null`.
  Future<Dose?> byId(String id);

  /// Watches the attachments of the dose [id], in order.
  Stream<List<RecordAttachment>> watchAttachments(String id);

  /// Saves a new dose of [profileId] with its items, replaced medicines and
  /// [changes].added in one transaction and returns its id. Each item and
  /// replaced medicine stores the medicine's name and strength at save time.
  /// A failure anywhere (for example a medicine that does not exist) saves
  /// nothing.
  Future<String> create(
    String profileId,
    DoseInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Changes the dose [id], replaces its items and replaced medicines and
  /// applies [changes] in one transaction. Returns false when it does not
  /// exist.
  Future<bool> update(
    String id,
    DoseInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// The newest doses of the medicine [medicineId] that are not in the bin.
  Future<List<Dose>> dosesOfMedicine(String medicineId, {int limit = 20});

  /// Moves the dose to the bin (its attachments go with it).
  Future<void> softDelete(String id);

  /// Takes the dose out of the bin. Returns false when it does not exist or
  /// its profile is in the bin.
  Future<bool> restore(String id);

  /// The doses that may belong in a timeline window (`05` §6a), with their
  /// items and replaced medicines.
  Future<List<Dose>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  });
}

/// The drift implementation of [DosesRepository].
class DriftDosesRepository implements DosesRepository {
  /// Creates the repository on [_db]. [_attachments] writes attachments
  /// inside this repository's transactions; [_clock] stamps the rows.
  DriftDosesRepository(this._db, this._clock, this._attachments);

  final AppDatabase _db;
  final Clock _clock;
  final AttachmentsRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<Dose>> watchList(String profileId) =>
      _db.dosesDao.watchList(profileId).asyncMap(_withChildren);

  @override
  Stream<Dose?> watchById(String id) =>
      _db.dosesDao.watchById(id).asyncMap((row) async {
        if (row == null) return null;
        return _load(row);
      });

  @override
  Future<Dose?> byId(String id) async {
    final row = await _db.dosesDao.byId(id);
    return row == null ? null : _load(row);
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) =>
      _attachments.watchForOwner(doseOwnerType, id);

  @override
  Future<String> create(
    String profileId,
    DoseInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) {
    final id = const Uuid().v4();
    final now = _nowMs;
    return _db.transaction(() async {
      await _db.dosesDao.insertRow(
        _row(id, input, now, profileId: profileId, created: now),
      );
      await _saveChildren(profileId, id, input, changes);
      return id;
    });
  }

  @override
  Future<bool> update(
    String id,
    DoseInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) => _db.transaction(() async {
    final existing = await _db.dosesDao.byId(id);
    if (existing == null) return false;
    await _db.dosesDao.updateRow(id, _row(id, input, _nowMs));
    await _saveChildren(existing.profileId, id, input, changes);
    return true;
  });

  @override
  Future<List<Dose>> dosesOfMedicine(
    String medicineId, {
    int limit = 20,
  }) async => _withChildren(
    await _db.dosesDao.dosesOfMedicine(medicineId, limit: limit),
  );

  @override
  Future<void> softDelete(String id) => _db.dosesDao.softDelete(id, _nowMs);

  @override
  Future<bool> restore(String id) async {
    final row = await _db.dosesDao.byId(id);
    if (row == null) return false;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return false;
    await _db.dosesDao.restore(id, _nowMs);
    return true;
  }

  @override
  Future<List<Dose>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async => _withChildren(
    await _db.dosesDao.listInWindow(
      profileId,
      fromUtcMs: fromUtcMs,
      toUtcMs: toUtcMs,
      fromDate: fromDate,
      toDate: toDate,
    ),
  );

  /// Items, replaced medicines and attachments of one save. Runs in the
  /// caller's transaction.
  Future<void> _saveChildren(
    String profileId,
    String id,
    DoseInput input,
    AttachmentChanges changes,
  ) async {
    // Medicines made in this form are created first, in this transaction, for
    // the items that still use them (Q-43); the others are never created.
    final created = <String, String>{};
    for (final entry in input.newMedicines.entries) {
      if (input.items.any((item) => item.medicineId == entry.key)) {
        created[entry.key] = await DriftMedicinesRepository.insertWithin(
          _db,
          profileId,
          entry.value,
          _nowMs,
        );
      }
    }
    final items = <MedicineDoseItemsCompanion>[];
    final replaced = <MedicineDoseItemReplacedCompanion>[];
    for (var i = 0; i < input.items.length; i++) {
      final raw = input.items[i];
      final medicineId = created[raw.medicineId] ?? raw.medicineId;
      final itemId = const Uuid().v4();
      items.add(
        MedicineDoseItemsCompanion(
          id: Value(itemId),
          doseId: Value(id),
          medicineId: Value(medicineId),
          // NULL = no medicine picked (EC-MED-10); a medicine that was erased
          // keeps its saved name (EC-MED-02).
          medicineNameSnapshot: Value(
            medicineId == null ? raw.nameSnapshot : await _snapshot(medicineId),
          ),
          amount: Value(raw.amount),
          actualFoodRelation: Value(raw.actualFoodRelation?.key),
          isSubstitute: Value(raw.isSubstitute),
          sortOrder: Value(i),
        ),
      );
      if (!raw.isSubstitute) continue;
      var position = 0;
      for (final replacedId in raw.replacedMedicineIds) {
        replaced.add(
          MedicineDoseItemReplacedCompanion(
            id: Value(const Uuid().v4()),
            itemId: Value(itemId),
            medicineId: Value(replacedId),
            medicineNameSnapshot: Value(await _snapshot(replacedId)),
            sortOrder: Value(position++),
          ),
        );
      }
      for (final name in raw.erasedReplacedNames) {
        replaced.add(
          MedicineDoseItemReplacedCompanion(
            id: Value(const Uuid().v4()),
            itemId: Value(itemId),
            medicineId: const Value(null),
            medicineNameSnapshot: Value(name),
            sortOrder: Value(position++),
          ),
        );
      }
    }
    await _db.dosesDao.replaceChildren(id, items: items, replaced: replaced);
    await _attachments.applyChanges(profileId, doseOwnerType, id, changes);
  }

  /// "Name strength" of the medicine, or [unnamedMedicineSnapshot].
  Future<String> _snapshot(String? medicineId) async {
    if (medicineId == null) return unnamedMedicineSnapshot;
    final row = await _db.medicinesDao.byId(medicineId);
    final text = [
      row?.name,
      row?.strength,
    ].whereType<String>().join(' ').trim();
    return text.isEmpty ? unnamedMedicineSnapshot : text;
  }

  Future<List<Dose>> _withChildren(List<MedicineDoseRow> rows) async => [
    for (final row in rows) await _load(row),
  ];

  Future<Dose> _load(MedicineDoseRow row) async {
    final items = await _db.dosesDao.itemsOf(row.id);
    final replaced = await _db.dosesDao.replacedOfItems([
      for (final item in items) item.id,
    ]);
    List<MedicineDoseItemReplacedRow> of(String itemId) => [
      for (final r in replaced)
        if (r.itemId == itemId) r,
    ];
    return Dose(
      id: row.id,
      profileId: row.profileId,
      createdUtcMs: row.createdUtcMs,
      updatedUtcMs: row.updatedUtcMs,
      itemNames: [for (final item in items) item.medicineNameSnapshot],
      itemReplaced: [
        for (final item in items)
          [
            for (final r in of(item.id))
              DoseReplaced(
                medicineId: r.medicineId,
                name: r.medicineNameSnapshot,
              ),
          ],
      ],
      content: DoseInput(
        start: EventTime.fromColumns(
          kind: row.startKind,
          localDate: row.startLocalDate,
          minute: row.startMinute,
          bucket: row.startBucket,
          tzId: row.startTzId,
          utcOffsetMin: row.startUtcOffsetMin,
          sortUtcMs: row.startSortUtcMs,
        ),
        notes: row.notes,
        items: [
          for (final item in items)
            DoseItemInput(
              medicineId: item.medicineId,
              amount: item.amount,
              actualFoodRelation: FoodRelation.fromKey(item.actualFoodRelation),
              isSubstitute: item.isSubstitute,
              nameSnapshot: item.medicineNameSnapshot,
              replacedMedicineIds: [
                for (final r in of(item.id))
                  if (r.medicineId != null) r.medicineId!,
              ],
              erasedReplacedNames: [
                for (final r in of(item.id))
                  if (r.medicineId == null) r.medicineNameSnapshot,
              ],
            ),
        ],
      ),
    );
  }

  static MedicineDosesCompanion _row(
    String id,
    DoseInput input,
    int now, {
    String? profileId,
    int? created,
  }) {
    final start = input.start;
    return MedicineDosesCompanion(
      id: Value(id),
      profileId: profileId == null ? const Value.absent() : Value(profileId),
      createdUtcMs: created == null ? const Value.absent() : Value(created),
      updatedUtcMs: Value(now),
      isSubstitution: Value(input.isSubstitution),
      notes: Value(input.notes),
      startKind: Value(start?.kind.key),
      startLocalDate: Value(start?.localDate),
      startMinute: Value(start?.minute),
      startBucket: Value(start?.bucket?.key),
      startTzId: Value(start?.tzId),
      startUtcOffsetMin: Value(start?.utcOffsetMin),
      startSortUtcMs: Value(start?.sortUtcMs),
    );
  }
}
