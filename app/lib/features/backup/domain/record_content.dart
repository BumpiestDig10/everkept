import 'backup_data.dart';
import 'backup_tables.dart';

/// The records of one [BackupData] with their child rows and attachments,
/// ready to be compared.
final class RecordContent {
  /// Indexes [data].
  RecordContent(this.data);

  /// The rows.
  final BackupData data;

  late final _links = _by(BackupTable.doctorVisitSymptoms, 'visit_id');
  late final _times = _by(BackupTable.medicineScheduleTimes, 'medicine_id');
  late final _items = _by(BackupTable.medicineDoseItems, 'dose_id');
  late final _replaced = _by(BackupTable.medicineDoseItemReplaced, 'item_id');
  late final _sections = _by(BackupTable.symptomSections, 'symptom_id');
  late final _entries = _by(BackupTable.symptomEntries, 'symptom_id');
  late final _attachments = _by(BackupTable.attachments, 'owner_id');

  Map<String, List<BackupRow>> _by(BackupTable table, String column) {
    final out = <String, List<BackupRow>>{};
    for (final row in data.rows(table)) {
      out.putIfAbsent(row[column]! as String, () => []).add(row);
    }
    return out;
  }

  /// The items of the dose [doseId].
  List<BackupRow> doseItems(String doseId) => _items[doseId] ?? const [];

  /// The attachments of the record [id] of [table].
  List<BackupRow> attachments(BackupTable table, String id) => [
    for (final row in _attachments[id] ?? const <BackupRow>[])
      if (BackupTable.attachmentOwners[row['owner_type']] == table) row,
  ];

  /// The child rows of the record [id] of [table], by their table.
  Map<BackupTable, List<BackupRow>> children(BackupTable table, String id) {
    List<BackupRow> of(Map<String, List<BackupRow>> index) =>
        index[id] ?? const [];
    return {
      ...switch (table) {
        BackupTable.doctorVisits => {
          BackupTable.doctorVisitSymptoms: of(_links),
        },
        BackupTable.medicines => {
          BackupTable.medicineScheduleTimes: of(_times),
        },
        BackupTable.medicineDoses => {
          BackupTable.medicineDoseItems: of(_items),
          BackupTable.medicineDoseItemReplaced: [
            for (final item in of(_items)) ...?_replaced[item['id']! as String],
          ],
        },
        BackupTable.symptoms => {
          BackupTable.symptomSections: of(_sections),
          BackupTable.symptomEntries: of(_entries),
        },
        _ => <BackupTable, List<BackupRow>>{},
      },
      BackupTable.attachments: attachments(table, id),
    };
  }
}

/// Whether the record [mine] of [phone] and the record [theirs] of [backup]
/// are identical (§8.2 step 2): every column and child row. Left out are
/// `updated_utc_ms`, the profile (already matched), and, for an attachment,
/// `data_missing` and a checksum that carries the export's empty mark (owner,
/// Q-66).
bool identicalRecords(
  BackupTable table, {
  required RecordContent phone,
  required BackupRow mine,
  required RecordContent backup,
  required BackupRow theirs,
}) {
  if (!_sameRow(table, mine, theirs)) return false;
  final id = theirs['id']! as String;
  final myChildren = phone.children(table, mine['id']! as String);
  final theirChildren = backup.children(table, id);
  for (final MapEntry(key: child, value: rows) in theirChildren.entries) {
    final own = myChildren[child]!;
    if (own.length != rows.length) return false;
    final a = _sorted(child, own);
    final b = _sorted(child, rows);
    for (var i = 0; i < a.length; i++) {
      if (!_sameRow(child, a[i], b[i])) return false;
    }
  }
  return true;
}

String _key(BackupTable table, BackupRow row) =>
    [for (final column in table.key) row[column]].join('|');

List<BackupRow> _sorted(BackupTable table, List<BackupRow> rows) =>
    [...rows]..sort((a, b) => _key(table, a).compareTo(_key(table, b)));

bool _sameRow(BackupTable table, BackupRow a, BackupRow b) {
  for (final column in table.columns.keys) {
    if (column == 'updated_utc_ms' || column == 'profile_id') continue;
    if (table == BackupTable.attachments) {
      if (column == 'data_missing') continue;
      if (column == 'sha256_hex' && (a[column] == '' || b[column] == '')) {
        continue;
      }
    }
    if (a[column] != b[column]) return false;
  }
  return true;
}
