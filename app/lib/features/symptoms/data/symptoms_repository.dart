import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/record_rules.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../attachments/data/attachments_repository.dart';
import '../../attachments/domain/record_attachment.dart';
import '../../labels/domain/label.dart';
import '../domain/symptom.dart';
import '../domain/symptom_rules.dart';

/// The `attachments.owner_type` of a symptom.
const String symptomOwnerType = 'symptom';

const String _kindRemedy = 'remedy';
const String _kindRelief = 'relief';
const String _kindCustom = 'custom';

/// Reads and writes symptoms with their remedies, relief entries and custom
/// sections (`02_FEATURES.md` §9). Inputs are checked by `SymptomRules` before
/// they get here.
abstract interface class SymptomsRepository {
  /// Watches the symptoms of [profileId] that are not in the bin, newest
  /// first.
  Stream<List<SymptomRecord>> watchList(String profileId);

  /// Watches the symptom [id], also when it is in the bin; `null` when
  /// erased.
  Stream<SymptomRecord?> watchById(String id);

  /// The symptom [id], or `null`.
  Future<SymptomRecord?> byId(String id);

  /// Watches the attachments of the symptom [id], in order.
  Stream<List<RecordAttachment>> watchAttachments(String id);

  /// Saves a new symptom of [profileId] with its sections, entries, section
  /// labels and [changes].added in one transaction, and returns its id. A
  /// failure anywhere saves nothing.
  Future<String> create(
    String profileId,
    SymptomInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Changes the symptom [id], replaces its sections and entries and applies
  /// [changes] to its attachments in one transaction. Returns false when the
  /// symptom does not exist.
  Future<bool> update(
    String id,
    SymptomInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  });

  /// Sets only the description of the symptom [id] (the name dialog of
  /// "Symptom started now", owner Q-52), with the form's rules: spaces are
  /// trimmed, text of only spaces or `null` leaves it empty, and more than
  /// 2000 characters throws an [ArgumentError]. Nothing else is changed.
  /// Returns false when the symptom does not exist.
  Future<bool> setDescription(String id, String? description);

  /// Moves the symptom to the bin (its attachments go with it).
  Future<void> softDelete(String id);

  /// Takes the symptom out of the bin. Returns false when it does not exist
  /// or its profile is in the bin (restore the profile first).
  Future<bool> restore(String id);

  /// The symptoms that may belong in a timeline window (`05` §6a), each with
  /// its entries and sections.
  Future<List<SymptomRecord>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  });
}

/// The drift implementation of [SymptomsRepository].
class DriftSymptomsRepository implements SymptomsRepository {
  /// Creates the repository on [_db]. [_attachments] writes attachments
  /// inside this repository's transactions; [_clock] stamps the rows.
  DriftSymptomsRepository(this._db, this._clock, this._attachments);

  final AppDatabase _db;
  final Clock _clock;
  final AttachmentsRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<SymptomRecord>> watchList(String profileId) => _db.symptomsDao
      .watchList(profileId)
      .asyncMap((rows) => Future.wait(rows.map(_load)));

  @override
  Stream<SymptomRecord?> watchById(String id) =>
      _db.symptomsDao.watchById(id).asyncMap((row) async {
        return row == null ? null : _load(row);
      });

  @override
  Future<SymptomRecord?> byId(String id) async {
    final row = await _db.symptomsDao.byId(id);
    return row == null ? null : _load(row);
  }

  @override
  Stream<List<RecordAttachment>> watchAttachments(String id) =>
      _attachments.watchForOwner(symptomOwnerType, id);

  @override
  Future<String> create(
    String profileId,
    SymptomInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) {
    final id = const Uuid().v4();
    final now = _nowMs;
    return _db.transaction(() async {
      await _db.symptomsDao.insertRow(
        _row(id, input, now, profileId: profileId, created: now),
      );
      await _saveChildren(id, input, now);
      await _attachments.applyChanges(profileId, symptomOwnerType, id, changes);
      return id;
    });
  }

  @override
  Future<bool> update(
    String id,
    SymptomInput input, {
    AttachmentChanges changes = AttachmentChanges.none,
  }) => _db.transaction(() async {
    final existing = await _db.symptomsDao.byId(id);
    if (existing == null) return false;
    final now = _nowMs;
    await _db.symptomsDao.updateRow(id, _row(id, input, now));
    await _saveChildren(id, input, now);
    await _attachments.applyChanges(
      existing.profileId,
      symptomOwnerType,
      id,
      changes,
    );
    return true;
  });

  @override
  Future<bool> setDescription(String id, String? description) async {
    final text = RecordRules.cleanText(description);
    if (!RecordRules.fitsLength(text, SymptomRules.maxDescriptionLength)) {
      throw ArgumentError.value(description, 'description', 'too long');
    }
    return _db.symptomsDao.updateRow(
      id,
      SymptomsCompanion(description: Value(text), updatedUtcMs: Value(_nowMs)),
    );
  }

  @override
  Future<void> softDelete(String id) => _db.symptomsDao.softDelete(id, _nowMs);

  @override
  Future<bool> restore(String id) async {
    final row = await _db.symptomsDao.byId(id);
    if (row == null) return false;
    final profile = await _db.profilesDao.byId(row.profileId);
    if (profile == null || profile.deletedUtcMs != null) return false;
    await _db.symptomsDao.restore(id, _nowMs);
    return true;
  }

  @override
  Future<List<SymptomRecord>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) async {
    final rows = await _db.symptomsDao.listInWindow(
      profileId,
      fromUtcMs: fromUtcMs,
      toUtcMs: toUtcMs,
      fromDate: fromDate,
      toDate: toDate,
    );
    return [for (final row in rows) await _load(row)];
  }

  /// Writes the sections and entries and remembers the section names as
  /// shared labels (PD-13). Runs in the caller's transaction.
  Future<void> _saveChildren(String id, SymptomInput input, int now) async {
    final sections = <SymptomSectionsCompanion>[];
    final entries = <SymptomEntriesCompanion>[];
    void addEntries(
      List<SymptomEntryInput> list,
      String kind, {
      String? sectionId,
    }) {
      for (var i = 0; i < list.length; i++) {
        entries.add(_entryRow(id, kind, sectionId, list[i], i));
      }
    }

    addEntries(input.remedies, _kindRemedy);
    addEntries(input.relief, _kindRelief);
    for (var i = 0; i < input.sections.length; i++) {
      final section = input.sections[i];
      final sectionId = const Uuid().v4();
      sections.add(
        SymptomSectionsCompanion(
          id: Value(sectionId),
          symptomId: Value(id),
          name: Value(section.name ?? SymptomRules.untitledSectionName),
          sortOrder: Value(i),
        ),
      );
      addEntries(section.entries, _kindCustom, sectionId: sectionId);
      await _ensureSectionLabel(section.name, now);
    }
    await _db.symptomsDao.replaceChildren(
      id,
      sections: sections,
      entries: entries,
    );
  }

  // The "Untitled section" default is not something the user typed, so it is
  // not remembered as a label.
  Future<void> _ensureSectionLabel(String? name, int now) async {
    if (name == null || name == SymptomRules.untitledSectionName) return;
    if (name.runes.length > maxLabelLength) return;
    await _db.labelsDao.upsert(
      id: const Uuid().v4(),
      type: LabelType.symptomSection.key,
      value: name,
      nowMs: now,
    );
  }

  Future<SymptomRecord> _load(SymptomRow row) async {
    final entryRows = await _db.symptomsDao.entriesOf(row.id);
    final sectionRows = await _db.symptomsDao.sectionsOf(row.id);
    List<SymptomEntryInput> of(String kind, [String? sectionId]) => [
      for (final e in entryRows)
        if (e.entryKind == kind && e.sectionId == sectionId) _toEntry(e),
    ];
    return SymptomRecord(
      id: row.id,
      profileId: row.profileId,
      createdUtcMs: row.createdUtcMs,
      updatedUtcMs: row.updatedUtcMs,
      content: SymptomInput(
        description: row.description,
        bodyArea: row.bodyArea,
        severity: row.severity,
        notes: row.notes,
        isOngoing: row.isOngoing,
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
        remedies: of(_kindRemedy),
        relief: of(_kindRelief),
        sections: [
          for (final s in sectionRows)
            SymptomSectionInput(name: s.name, entries: of(_kindCustom, s.id)),
        ],
      ),
    );
  }

  static SymptomEntryInput _toEntry(SymptomEntryRow e) => SymptomEntryInput(
    text: e.description,
    time: EventTime.fromColumns(
      kind: e.startKind,
      localDate: e.startLocalDate,
      minute: e.startMinute,
      bucket: e.startBucket,
      tzId: e.startTzId,
      utcOffsetMin: e.startUtcOffsetMin,
      sortUtcMs: e.startSortUtcMs,
    ),
  );

  static SymptomEntriesCompanion _entryRow(
    String symptomId,
    String kind,
    String? sectionId,
    SymptomEntryInput entry,
    int order,
  ) {
    final time = entry.time;
    return SymptomEntriesCompanion(
      id: Value(const Uuid().v4()),
      symptomId: Value(symptomId),
      entryKind: Value(kind),
      sectionId: Value(sectionId),
      description: Value(entry.text),
      sortOrder: Value(order),
      startKind: Value(time?.kind.key),
      startLocalDate: Value(time?.localDate),
      startMinute: Value(time?.minute),
      startBucket: Value(time?.bucket?.key),
      startTzId: Value(time?.tzId),
      startUtcOffsetMin: Value(time?.utcOffsetMin),
      startSortUtcMs: Value(time?.sortUtcMs),
    );
  }

  static SymptomsCompanion _row(
    String id,
    SymptomInput input,
    int now, {
    String? profileId,
    int? created,
  }) {
    final start = input.start;
    final end = input.end;
    return SymptomsCompanion(
      id: Value(id),
      profileId: profileId == null ? const Value.absent() : Value(profileId),
      createdUtcMs: created == null ? const Value.absent() : Value(created),
      updatedUtcMs: Value(now),
      description: Value(input.description),
      bodyArea: Value(input.bodyArea),
      severity: Value(input.severity),
      isOngoing: Value(input.isOngoing),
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
}
