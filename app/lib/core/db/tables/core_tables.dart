import 'package:drift/drift.dart';

import 'time_columns.dart';

/// `profiles` (`05` §2.1).
@DataClassName('ProfileRow')
class Profiles extends Table with LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// Display name, 1–40 code points (validated in `domain/`).
  TextColumn get name => text()();

  /// Normalised name; unique among rows that are not deleted (repository).
  TextColumn get nameNorm => text()();

  /// Date of birth `YYYY-MM-DD`.
  TextColumn get dateOfBirth => text().nullable()();

  /// "Notes for doctor", up to 2000 characters.
  TextColumn get doctorNotes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// `labels`: shared suggestion list (`05` §2.8a, PD-13).
@DataClassName('LabelRow')
class Labels extends Table {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// `hospital` | `doctor` | `medicine_name` | `activity` | `symptom_section`.
  TextColumn get labelType => text()();

  /// The label text, up to 120 characters.
  TextColumn get value => text()();

  /// Normalised value.
  TextColumn get valueNorm => text()();

  /// When the label was added (UTC ms).
  IntColumn get createdUtcMs => integer()();

  /// When the label was last changed (UTC ms).
  IntColumn get updatedUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {labelType, valueNorm},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK (label_type IN ('hospital', 'doctor', 'medicine_name', 'activity', 'symptom_section'))",
  ];
}

/// `settings`: key-value pairs (`05` §2.11).
@DataClassName('SettingRow')
class Settings extends Table {
  /// The setting key.
  TextColumn get key => text()();

  /// The setting value.
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
