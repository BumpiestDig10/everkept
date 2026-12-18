import '../domain/backup_data.dart';
import '../domain/backup_tables.dart';
import '../domain/record_content.dart';
import '../domain/record_plan.dart';
import 'import_rows.dart';

/// Writes the planned records into the database (`05` §8.2).
final class RecordWriter {
  /// Creates the writer.
  RecordWriter({
    required this.rows,
    required this.backup,
    required this.ids,
    required this.withData,
    required this.newId,
  });

  /// The row writer.
  final ImportRows rows;

  /// The backup's rows.
  final RecordContent backup;

  /// The ids after the import.
  final IdMap ids;

  /// The attachments whose bytes are in the file.
  final Set<String> withData;

  /// Makes a new id.
  final String Function() newId;

  /// Where the file's bytes of each attachment go.
  final Map<String, String> fileTargets = {};

  /// Every attachment that gets bytes, so its thumbnail is made again.
  final Set<String> newData = {};

  /// The types in an order that has every link target before the link.
  static const List<BackupTable> _order = [
    BackupTable.doctorVisits,
    BackupTable.symptoms,
    BackupTable.medicines,
    BackupTable.medicineDoses,
    BackupTable.foodEntries,
    BackupTable.activities,
  ];

  /// Writes [writes]: the records, then their children and attachments, then
  /// the erasing of the records that were taken over.
  Future<void> write(List<RecordWrite> writes) async {
    for (final table in _order) {
      for (final write in writes.where((w) => w.table == table)) {
        await _record(write);
      }
    }
    for (final write in writes) {
      await _children(write);
      await _attachments(write);
    }
    for (final write in writes) {
      final erased = write.erasedId;
      if (erased != null) await _erase(write.table, erased, write.finalId);
    }
  }

  /// The value of an optional link: kept when that record is on the phone now
  /// (also in the bin, or just imported), else `null` (owner, Q-66).
  Future<String?> _link(BackupTable table, Object? backupId) async {
    if (backupId == null) return null;
    final id = ids.of(table, backupId as String);
    return await rows.exists(table, id) ? id : null;
  }

  Future<void> _record(RecordWrite write) async {
    final row = {
      ...write.row,
      'id': write.finalId,
      'profile_id': write.profileId,
    };
    if (write.table == BackupTable.medicines) {
      row['prescribed_visit_id'] = await _link(
        BackupTable.doctorVisits,
        row['prescribed_visit_id'],
      );
    }
    if (write.action == WriteAction.overwrite) {
      await rows.update(write.table, row);
    } else {
      await rows.insert(write.table, row);
    }
  }

  /// A child row's id: new for a copy, and when a row holds it already.
  Future<String> _childId(
    BackupTable table,
    String id, {
    required bool copy,
  }) async {
    final result = copy || await rows.exists(table, id) ? newId() : id;
    ids.set(table, id, result);
    return result;
  }

  Future<void> _children(RecordWrite write) async {
    final id = write.finalId;
    final children = backup.children(write.table, write.row['id']! as String);
    final overwrite = write.action == WriteAction.overwrite;
    Future<void> clear(String table, String column) async {
      if (!overwrite) return;
      await rows.run('DELETE FROM $table WHERE $column = ?', [id]);
    }

    switch (write.table) {
      case BackupTable.doctorVisits:
        await clear('doctor_visit_symptoms', 'visit_id');
        for (final link in children[BackupTable.doctorVisitSymptoms]!) {
          final symptom = await _link(BackupTable.symptoms, link['symptom_id']);
          if (symptom == null) continue;
          await rows.run(
            'INSERT OR IGNORE INTO doctor_visit_symptoms '
            '(visit_id, symptom_id) VALUES (?, ?)',
            [id, symptom],
          );
        }
      case BackupTable.medicines:
        await _scheduleTimes(
          write,
          children[BackupTable.medicineScheduleTimes]!,
        );
      case BackupTable.medicineDoses:
        await clear('medicine_dose_items', 'dose_id');
        for (final item in children[BackupTable.medicineDoseItems]!) {
          await rows.insert(BackupTable.medicineDoseItems, {
            ...item,
            'id': await _childId(
              BackupTable.medicineDoseItems,
              item['id']! as String,
              copy: write.copy,
            ),
            'dose_id': id,
            'medicine_id': await _link(
              BackupTable.medicines,
              item['medicine_id'],
            ),
          });
        }
        for (final replaced
            in children[BackupTable.medicineDoseItemReplaced]!) {
          await rows.insert(BackupTable.medicineDoseItemReplaced, {
            ...replaced,
            'id': await _childId(
              BackupTable.medicineDoseItemReplaced,
              replaced['id']! as String,
              copy: write.copy,
            ),
            'item_id': ids.of(
              BackupTable.medicineDoseItems,
              replaced['item_id']! as String,
            ),
            'medicine_id': await _link(
              BackupTable.medicines,
              replaced['medicine_id'],
            ),
          });
        }
      case BackupTable.symptoms:
        await clear('symptom_entries', 'symptom_id');
        await clear('symptom_sections', 'symptom_id');
        for (final section in children[BackupTable.symptomSections]!) {
          await rows.insert(BackupTable.symptomSections, {
            ...section,
            'id': await _childId(
              BackupTable.symptomSections,
              section['id']! as String,
              copy: write.copy,
            ),
            'symptom_id': id,
          });
        }
        for (final entry in children[BackupTable.symptomEntries]!) {
          final section = entry['section_id'] as String?;
          await rows.insert(BackupTable.symptomEntries, {
            ...entry,
            'id': await _childId(
              BackupTable.symptomEntries,
              entry['id']! as String,
              copy: write.copy,
            ),
            'symptom_id': id,
            'section_id': section == null
                ? null
                : ids.of(BackupTable.symptomSections, section),
          });
        }
      default:
    }
  }

  /// Schedule times that stay are updated, not replaced: deleting one would
  /// also delete its reminders.
  Future<void> _scheduleTimes(RecordWrite write, List<BackupRow> times) async {
    const table = BackupTable.medicineScheduleTimes;
    final own = write.action == WriteAction.overwrite
        ? (await rows.ids(
            'SELECT id FROM medicine_schedule_times WHERE medicine_id = ?',
            [write.finalId],
          )).toSet()
        : <String>{};
    final kept = {for (final time in times) time['id']! as String};
    for (final old in own.difference(kept)) {
      await rows.run('DELETE FROM medicine_schedule_times WHERE id = ?', [old]);
    }
    for (final time in times) {
      final id = time['id']! as String;
      if (own.contains(id)) {
        await rows.update(table, {...time, 'medicine_id': write.finalId});
      } else {
        await rows.insert(table, {
          ...time,
          'id': await _childId(table, id, copy: write.copy),
          'medicine_id': write.finalId,
        });
      }
    }
  }

  Future<void> _attachments(RecordWrite write) async {
    const table = BackupTable.attachments;
    final theirs = backup.attachments(write.table, write.row['id']! as String);
    final ownerType = BackupTable.attachmentOwners.entries
        .firstWhere((e) => e.value == write.table)
        .key;
    final own = write.action == WriteAction.overwrite
        ? (await rows.ids(
            'SELECT id FROM attachments WHERE owner_type = ? AND owner_id = ?',
            [ownerType, write.finalId],
          )).toSet()
        : <String>{};
    final kept = {for (final a in theirs) a['id']! as String};
    for (final old in own.difference(kept)) {
      await rows.run('DELETE FROM attachments WHERE id = ?', [old]);
    }
    for (final attachment in theirs) {
      final backupId = attachment['id']! as String;
      final inFile = withData.contains(backupId);
      final row = {
        ...attachment,
        'profile_id': write.profileId,
        'owner_id': write.finalId,
        'data_missing': 1,
      };
      if (own.contains(backupId)) {
        final phone = await rows.db.attachmentsDao.byId(backupId);
        if (!inFile) {
          // The phone keeps its data, described as it is (UT-BAK-12).
          row
            ..['data_missing'] = phone!.dataMissing ? 1 : 0
            ..['size_bytes'] = phone.sizeBytes
            ..['sha256_hex'] = phone.sha256Hex;
        }
        await rows.update(table, row);
        if (inFile) fileTargets[backupId] = backupId;
        continue;
      }
      final id = write.copy || await rows.exists(table, backupId)
          ? newId()
          : backupId;
      await rows.insert(table, {...row, 'id': id});
      if (inFile) {
        fileTargets[backupId] = id;
      } else {
        await _borrow(write, attachment, id);
      }
    }
  }

  /// Gives an attachment that came without data the bytes the phone already
  /// has: for a record that takes another's place, of an erased attachment
  /// with the same checksum; for any other new id, of the attachment with the
  /// same id and checksum (owner, Q-71). The empty mark never matches.
  Future<void> _borrow(
    RecordWrite write,
    BackupRow attachment,
    String id,
  ) async {
    final checksum = attachment['sha256_hex']! as String;
    if (checksum.isEmpty) return;
    final erased = write.erasedId;
    const withBytes =
        'SELECT a.id FROM attachments a '
        'JOIN attachment_data d ON d.attachment_id = a.id '
        'WHERE a.data_missing = 0 AND a.sha256_hex = ?';
    final found = erased != null
        ? await rows.ids('$withBytes AND a.owner_id = ?', [checksum, erased])
        : await rows.ids('$withBytes AND a.id = ?', [
            checksum,
            attachment['id']! as String,
          ]);
    if (found.isEmpty || found.first == id) return;
    await rows.run(
      'INSERT INTO attachment_data (attachment_id, bytes) '
      'SELECT ?, bytes FROM attachment_data WHERE attachment_id = ?',
      [id, found.first],
    );
    await rows.run(
      'UPDATE attachments SET data_missing = 0, size_bytes = '
      '(SELECT length(bytes) FROM attachment_data WHERE attachment_id = ?) '
      'WHERE id = ?',
      [id, id],
    );
    newData.add(id);
  }

  /// Points every link at the record [kept] and erases [erased] with its
  /// child rows and attachments. It does not go to the bin (owner, Q-71).
  Future<void> _erase(BackupTable table, String erased, String kept) async {
    final links = switch (table) {
      BackupTable.doctorVisits => const [('medicines', 'prescribed_visit_id')],
      BackupTable.symptoms => const [('doctor_visit_symptoms', 'symptom_id')],
      BackupTable.medicines => const [
        ('medicine_dose_items', 'medicine_id'),
        ('medicine_dose_item_replaced', 'medicine_id'),
      ],
      _ => const <(String, String)>[],
    };
    for (final (linkTable, column) in links) {
      // A visit may link both already; the old link then goes with [erased].
      await rows.run(
        'UPDATE OR IGNORE $linkTable SET $column = ? WHERE $column = ?',
        [kept, erased],
      );
    }
    final ownerType = BackupTable.attachmentOwners.entries
        .firstWhere((e) => e.value == table)
        .key;
    await rows.run(
      'DELETE FROM attachments WHERE owner_type = ? AND owner_id = ?',
      [ownerType, erased],
    );
    await rows.run('DELETE FROM ${table.sqlName} WHERE id = ?', [erased]);
  }
}
