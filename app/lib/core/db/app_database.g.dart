// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameNormMeta = const VerificationMeta(
    'nameNorm',
  );
  @override
  late final GeneratedColumn<String> nameNorm = GeneratedColumn<String>(
    'name_norm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<String> dateOfBirth = GeneratedColumn<String>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doctorNotesMeta = const VerificationMeta(
    'doctorNotes',
  );
  @override
  late final GeneratedColumn<String> doctorNotes = GeneratedColumn<String>(
    'doctor_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    name,
    nameNorm,
    dateOfBirth,
    doctorNotes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_norm')) {
      context.handle(
        _nameNormMeta,
        nameNorm.isAcceptableOrUnknown(data['name_norm']!, _nameNormMeta),
      );
    } else if (isInserting) {
      context.missing(_nameNormMeta);
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('doctor_notes')) {
      context.handle(
        _doctorNotesMeta,
        doctorNotes.isAcceptableOrUnknown(
          data['doctor_notes']!,
          _doctorNotesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_norm'],
      )!,
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_of_birth'],
      ),
      doctorNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doctor_notes'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// Display name, 1–40 code points (validated in `domain/`).
  final String name;

  /// Normalised name; unique among rows that are not deleted (repository).
  final String nameNorm;

  /// Date of birth `YYYY-MM-DD`.
  final String? dateOfBirth;

  /// "Notes for doctor", up to 2000 characters.
  final String? doctorNotes;
  const ProfileRow({
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.name,
    required this.nameNorm,
    this.dateOfBirth,
    this.doctorNotes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['name_norm'] = Variable<String>(nameNorm);
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<String>(dateOfBirth);
    }
    if (!nullToAbsent || doctorNotes != null) {
      map['doctor_notes'] = Variable<String>(doctorNotes);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      name: Value(name),
      nameNorm: Value(nameNorm),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      doctorNotes: doctorNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(doctorNotes),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nameNorm: serializer.fromJson<String>(json['nameNorm']),
      dateOfBirth: serializer.fromJson<String?>(json['dateOfBirth']),
      doctorNotes: serializer.fromJson<String?>(json['doctorNotes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'nameNorm': serializer.toJson<String>(nameNorm),
      'dateOfBirth': serializer.toJson<String?>(dateOfBirth),
      'doctorNotes': serializer.toJson<String?>(doctorNotes),
    };
  }

  ProfileRow copyWith({
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? name,
    String? nameNorm,
    Value<String?> dateOfBirth = const Value.absent(),
    Value<String?> doctorNotes = const Value.absent(),
  }) => ProfileRow(
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    name: name ?? this.name,
    nameNorm: nameNorm ?? this.nameNorm,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    doctorNotes: doctorNotes.present ? doctorNotes.value : this.doctorNotes,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nameNorm: data.nameNorm.present ? data.nameNorm.value : this.nameNorm,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      doctorNotes: data.doctorNotes.present
          ? data.doctorNotes.value
          : this.doctorNotes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('doctorNotes: $doctorNotes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    name,
    nameNorm,
    dateOfBirth,
    doctorNotes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.name == this.name &&
          other.nameNorm == this.nameNorm &&
          other.dateOfBirth == this.dateOfBirth &&
          other.doctorNotes == this.doctorNotes);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> name;
  final Value<String> nameNorm;
  final Value<String?> dateOfBirth;
  final Value<String?> doctorNotes;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nameNorm = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.doctorNotes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String name,
    required String nameNorm,
    this.dateOfBirth = const Value.absent(),
    this.doctorNotes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       name = Value(name),
       nameNorm = Value(nameNorm);
  static Insertable<ProfileRow> custom({
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? nameNorm,
    Expression<String>? dateOfBirth,
    Expression<String>? doctorNotes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nameNorm != null) 'name_norm': nameNorm,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (doctorNotes != null) 'doctor_notes': doctorNotes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? name,
    Value<String>? nameNorm,
    Value<String?>? dateOfBirth,
    Value<String?>? doctorNotes,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      name: name ?? this.name,
      nameNorm: nameNorm ?? this.nameNorm,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameNorm.present) {
      map['name_norm'] = Variable<String>(nameNorm.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<String>(dateOfBirth.value);
    }
    if (doctorNotes.present) {
      map['doctor_notes'] = Variable<String>(doctorNotes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('doctorNotes: $doctorNotes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LabelsTable extends Labels with TableInfo<$LabelsTable, LabelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LabelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelTypeMeta = const VerificationMeta(
    'labelType',
  );
  @override
  late final GeneratedColumn<String> labelType = GeneratedColumn<String>(
    'label_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueNormMeta = const VerificationMeta(
    'valueNorm',
  );
  @override
  late final GeneratedColumn<String> valueNorm = GeneratedColumn<String>(
    'value_norm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    labelType,
    value,
    valueNorm,
    createdUtcMs,
    updatedUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'labels';
  @override
  VerificationContext validateIntegrity(
    Insertable<LabelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label_type')) {
      context.handle(
        _labelTypeMeta,
        labelType.isAcceptableOrUnknown(data['label_type']!, _labelTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_labelTypeMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('value_norm')) {
      context.handle(
        _valueNormMeta,
        valueNorm.isAcceptableOrUnknown(data['value_norm']!, _valueNormMeta),
      );
    } else if (isInserting) {
      context.missing(_valueNormMeta);
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {labelType, valueNorm},
  ];
  @override
  LabelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LabelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      labelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_type'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      valueNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_norm'],
      )!,
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
    );
  }

  @override
  $LabelsTable createAlias(String alias) {
    return $LabelsTable(attachedDatabase, alias);
  }
}

class LabelRow extends DataClass implements Insertable<LabelRow> {
  /// Random UUID v4.
  final String id;

  /// `hospital` | `doctor` | `medicine_name` | `activity` | `symptom_section`.
  final String labelType;

  /// The label text, up to 120 characters.
  final String value;

  /// Normalised value.
  final String valueNorm;

  /// When the label was added (UTC ms).
  final int createdUtcMs;

  /// When the label was last changed (UTC ms).
  final int updatedUtcMs;
  const LabelRow({
    required this.id,
    required this.labelType,
    required this.value,
    required this.valueNorm,
    required this.createdUtcMs,
    required this.updatedUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label_type'] = Variable<String>(labelType);
    map['value'] = Variable<String>(value);
    map['value_norm'] = Variable<String>(valueNorm);
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    return map;
  }

  LabelsCompanion toCompanion(bool nullToAbsent) {
    return LabelsCompanion(
      id: Value(id),
      labelType: Value(labelType),
      value: Value(value),
      valueNorm: Value(valueNorm),
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
    );
  }

  factory LabelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LabelRow(
      id: serializer.fromJson<String>(json['id']),
      labelType: serializer.fromJson<String>(json['labelType']),
      value: serializer.fromJson<String>(json['value']),
      valueNorm: serializer.fromJson<String>(json['valueNorm']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'labelType': serializer.toJson<String>(labelType),
      'value': serializer.toJson<String>(value),
      'valueNorm': serializer.toJson<String>(valueNorm),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
    };
  }

  LabelRow copyWith({
    String? id,
    String? labelType,
    String? value,
    String? valueNorm,
    int? createdUtcMs,
    int? updatedUtcMs,
  }) => LabelRow(
    id: id ?? this.id,
    labelType: labelType ?? this.labelType,
    value: value ?? this.value,
    valueNorm: valueNorm ?? this.valueNorm,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
  );
  LabelRow copyWithCompanion(LabelsCompanion data) {
    return LabelRow(
      id: data.id.present ? data.id.value : this.id,
      labelType: data.labelType.present ? data.labelType.value : this.labelType,
      value: data.value.present ? data.value.value : this.value,
      valueNorm: data.valueNorm.present ? data.valueNorm.value : this.valueNorm,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LabelRow(')
          ..write('id: $id, ')
          ..write('labelType: $labelType, ')
          ..write('value: $value, ')
          ..write('valueNorm: $valueNorm, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, labelType, value, valueNorm, createdUtcMs, updatedUtcMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LabelRow &&
          other.id == this.id &&
          other.labelType == this.labelType &&
          other.value == this.value &&
          other.valueNorm == this.valueNorm &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs);
}

class LabelsCompanion extends UpdateCompanion<LabelRow> {
  final Value<String> id;
  final Value<String> labelType;
  final Value<String> value;
  final Value<String> valueNorm;
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int> rowid;
  const LabelsCompanion({
    this.id = const Value.absent(),
    this.labelType = const Value.absent(),
    this.value = const Value.absent(),
    this.valueNorm = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LabelsCompanion.insert({
    required String id,
    required String labelType,
    required String value,
    required String valueNorm,
    required int createdUtcMs,
    required int updatedUtcMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       labelType = Value(labelType),
       value = Value(value),
       valueNorm = Value(valueNorm),
       createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs);
  static Insertable<LabelRow> custom({
    Expression<String>? id,
    Expression<String>? labelType,
    Expression<String>? value,
    Expression<String>? valueNorm,
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (labelType != null) 'label_type': labelType,
      if (value != null) 'value': value,
      if (valueNorm != null) 'value_norm': valueNorm,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LabelsCompanion copyWith({
    Value<String>? id,
    Value<String>? labelType,
    Value<String>? value,
    Value<String>? valueNorm,
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int>? rowid,
  }) {
    return LabelsCompanion(
      id: id ?? this.id,
      labelType: labelType ?? this.labelType,
      value: value ?? this.value,
      valueNorm: valueNorm ?? this.valueNorm,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (labelType.present) {
      map['label_type'] = Variable<String>(labelType.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (valueNorm.present) {
      map['value_norm'] = Variable<String>(valueNorm.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabelsCompanion(')
          ..write('id: $id, ')
          ..write('labelType: $labelType, ')
          ..write('value: $value, ')
          ..write('valueNorm: $valueNorm, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  /// The setting key.
  final String key;

  /// The setting value.
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DoctorVisitsTable extends DoctorVisits
    with TableInfo<$DoctorVisitsTable, DoctorVisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoctorVisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startKindMeta = const VerificationMeta(
    'startKind',
  );
  @override
  late final GeneratedColumn<String> startKind = GeneratedColumn<String>(
    'start_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLocalDateMeta = const VerificationMeta(
    'startLocalDate',
  );
  @override
  late final GeneratedColumn<String> startLocalDate = GeneratedColumn<String>(
    'start_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startBucketMeta = const VerificationMeta(
    'startBucket',
  );
  @override
  late final GeneratedColumn<String> startBucket = GeneratedColumn<String>(
    'start_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTzIdMeta = const VerificationMeta(
    'startTzId',
  );
  @override
  late final GeneratedColumn<String> startTzId = GeneratedColumn<String>(
    'start_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcOffsetMinMeta = const VerificationMeta(
    'startUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> startUtcOffsetMin = GeneratedColumn<int>(
    'start_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSortUtcMsMeta = const VerificationMeta(
    'startSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> startSortUtcMs = GeneratedColumn<int>(
    'start_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endKindMeta = const VerificationMeta(
    'endKind',
  );
  @override
  late final GeneratedColumn<String> endKind = GeneratedColumn<String>(
    'end_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endLocalDateMeta = const VerificationMeta(
    'endLocalDate',
  );
  @override
  late final GeneratedColumn<String> endLocalDate = GeneratedColumn<String>(
    'end_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endBucketMeta = const VerificationMeta(
    'endBucket',
  );
  @override
  late final GeneratedColumn<String> endBucket = GeneratedColumn<String>(
    'end_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTzIdMeta = const VerificationMeta(
    'endTzId',
  );
  @override
  late final GeneratedColumn<String> endTzId = GeneratedColumn<String>(
    'end_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcOffsetMinMeta = const VerificationMeta(
    'endUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> endUtcOffsetMin = GeneratedColumn<int>(
    'end_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endSortUtcMsMeta = const VerificationMeta(
    'endSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> endSortUtcMs = GeneratedColumn<int>(
    'end_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reasonTypeMeta = const VerificationMeta(
    'reasonType',
  );
  @override
  late final GeneratedColumn<String> reasonType = GeneratedColumn<String>(
    'reason_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonTextMeta = const VerificationMeta(
    'reasonText',
  );
  @override
  late final GeneratedColumn<String> reasonText = GeneratedColumn<String>(
    'reason_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hospitalNameMeta = const VerificationMeta(
    'hospitalName',
  );
  @override
  late final GeneratedColumn<String> hospitalName = GeneratedColumn<String>(
    'hospital_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hospitalNormMeta = const VerificationMeta(
    'hospitalNorm',
  );
  @override
  late final GeneratedColumn<String> hospitalNorm = GeneratedColumn<String>(
    'hospital_norm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doctorNameMeta = const VerificationMeta(
    'doctorName',
  );
  @override
  late final GeneratedColumn<String> doctorName = GeneratedColumn<String>(
    'doctor_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doctorNormMeta = const VerificationMeta(
    'doctorNorm',
  );
  @override
  late final GeneratedColumn<String> doctorNorm = GeneratedColumn<String>(
    'doctor_norm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    reasonType,
    reasonText,
    hospitalName,
    hospitalNorm,
    doctorName,
    doctorNorm,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doctor_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoctorVisitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_kind')) {
      context.handle(
        _startKindMeta,
        startKind.isAcceptableOrUnknown(data['start_kind']!, _startKindMeta),
      );
    }
    if (data.containsKey('start_local_date')) {
      context.handle(
        _startLocalDateMeta,
        startLocalDate.isAcceptableOrUnknown(
          data['start_local_date']!,
          _startLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('start_bucket')) {
      context.handle(
        _startBucketMeta,
        startBucket.isAcceptableOrUnknown(
          data['start_bucket']!,
          _startBucketMeta,
        ),
      );
    }
    if (data.containsKey('start_tz_id')) {
      context.handle(
        _startTzIdMeta,
        startTzId.isAcceptableOrUnknown(data['start_tz_id']!, _startTzIdMeta),
      );
    }
    if (data.containsKey('start_utc_offset_min')) {
      context.handle(
        _startUtcOffsetMinMeta,
        startUtcOffsetMin.isAcceptableOrUnknown(
          data['start_utc_offset_min']!,
          _startUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('start_sort_utc_ms')) {
      context.handle(
        _startSortUtcMsMeta,
        startSortUtcMs.isAcceptableOrUnknown(
          data['start_sort_utc_ms']!,
          _startSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('end_kind')) {
      context.handle(
        _endKindMeta,
        endKind.isAcceptableOrUnknown(data['end_kind']!, _endKindMeta),
      );
    }
    if (data.containsKey('end_local_date')) {
      context.handle(
        _endLocalDateMeta,
        endLocalDate.isAcceptableOrUnknown(
          data['end_local_date']!,
          _endLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    }
    if (data.containsKey('end_bucket')) {
      context.handle(
        _endBucketMeta,
        endBucket.isAcceptableOrUnknown(data['end_bucket']!, _endBucketMeta),
      );
    }
    if (data.containsKey('end_tz_id')) {
      context.handle(
        _endTzIdMeta,
        endTzId.isAcceptableOrUnknown(data['end_tz_id']!, _endTzIdMeta),
      );
    }
    if (data.containsKey('end_utc_offset_min')) {
      context.handle(
        _endUtcOffsetMinMeta,
        endUtcOffsetMin.isAcceptableOrUnknown(
          data['end_utc_offset_min']!,
          _endUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('end_sort_utc_ms')) {
      context.handle(
        _endSortUtcMsMeta,
        endSortUtcMs.isAcceptableOrUnknown(
          data['end_sort_utc_ms']!,
          _endSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('reason_type')) {
      context.handle(
        _reasonTypeMeta,
        reasonType.isAcceptableOrUnknown(data['reason_type']!, _reasonTypeMeta),
      );
    }
    if (data.containsKey('reason_text')) {
      context.handle(
        _reasonTextMeta,
        reasonText.isAcceptableOrUnknown(data['reason_text']!, _reasonTextMeta),
      );
    }
    if (data.containsKey('hospital_name')) {
      context.handle(
        _hospitalNameMeta,
        hospitalName.isAcceptableOrUnknown(
          data['hospital_name']!,
          _hospitalNameMeta,
        ),
      );
    }
    if (data.containsKey('hospital_norm')) {
      context.handle(
        _hospitalNormMeta,
        hospitalNorm.isAcceptableOrUnknown(
          data['hospital_norm']!,
          _hospitalNormMeta,
        ),
      );
    }
    if (data.containsKey('doctor_name')) {
      context.handle(
        _doctorNameMeta,
        doctorName.isAcceptableOrUnknown(data['doctor_name']!, _doctorNameMeta),
      );
    }
    if (data.containsKey('doctor_norm')) {
      context.handle(
        _doctorNormMeta,
        doctorNorm.isAcceptableOrUnknown(data['doctor_norm']!, _doctorNormMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoctorVisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoctorVisitRow(
      startKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_kind'],
      ),
      startLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_local_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      startBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_bucket'],
      ),
      startTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_tz_id'],
      ),
      startUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_min'],
      ),
      startSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sort_utc_ms'],
      ),
      endKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_kind'],
      ),
      endLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_local_date'],
      ),
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      ),
      endBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_bucket'],
      ),
      endTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_tz_id'],
      ),
      endUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_min'],
      ),
      endSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_sort_utc_ms'],
      ),
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      reasonType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_type'],
      ),
      reasonText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_text'],
      ),
      hospitalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hospital_name'],
      ),
      hospitalNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hospital_norm'],
      ),
      doctorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doctor_name'],
      ),
      doctorNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doctor_norm'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $DoctorVisitsTable createAlias(String alias) {
    return $DoctorVisitsTable(attachedDatabase, alias);
  }
}

class DoctorVisitRow extends DataClass implements Insertable<DoctorVisitRow> {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? startKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? startLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? startMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? startBucket;

  /// The IANA zone the time was recorded in.
  final String? startTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? startUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? startSortUtcMs;

  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? endKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? endLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? endMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? endBucket;

  /// The IANA zone the time was recorded in.
  final String? endTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? endUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? endSortUtcMs;

  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// `general_checkup` | `symptoms` | `other`.
  final String? reasonType;

  /// The reason in the user's words, up to 2000 characters.
  final String? reasonText;

  /// Hospital or clinic (a label copy).
  final String? hospitalName;

  /// Normalised hospital name.
  final String? hospitalNorm;

  /// Doctor (a label copy).
  final String? doctorName;

  /// Normalised doctor name.
  final String? doctorNorm;

  /// Free-text notes, up to 5000 characters.
  final String? notes;
  const DoctorVisitRow({
    this.startKind,
    this.startLocalDate,
    this.startMinute,
    this.startBucket,
    this.startTzId,
    this.startUtcOffsetMin,
    this.startSortUtcMs,
    this.endKind,
    this.endLocalDate,
    this.endMinute,
    this.endBucket,
    this.endTzId,
    this.endUtcOffsetMin,
    this.endSortUtcMs,
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    this.reasonType,
    this.reasonText,
    this.hospitalName,
    this.hospitalNorm,
    this.doctorName,
    this.doctorNorm,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(startKind);
    }
    if (!nullToAbsent || startLocalDate != null) {
      map['start_local_date'] = Variable<String>(startLocalDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || startBucket != null) {
      map['start_bucket'] = Variable<String>(startBucket);
    }
    if (!nullToAbsent || startTzId != null) {
      map['start_tz_id'] = Variable<String>(startTzId);
    }
    if (!nullToAbsent || startUtcOffsetMin != null) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin);
    }
    if (!nullToAbsent || startSortUtcMs != null) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs);
    }
    if (!nullToAbsent || endKind != null) {
      map['end_kind'] = Variable<String>(endKind);
    }
    if (!nullToAbsent || endLocalDate != null) {
      map['end_local_date'] = Variable<String>(endLocalDate);
    }
    if (!nullToAbsent || endMinute != null) {
      map['end_minute'] = Variable<int>(endMinute);
    }
    if (!nullToAbsent || endBucket != null) {
      map['end_bucket'] = Variable<String>(endBucket);
    }
    if (!nullToAbsent || endTzId != null) {
      map['end_tz_id'] = Variable<String>(endTzId);
    }
    if (!nullToAbsent || endUtcOffsetMin != null) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin);
    }
    if (!nullToAbsent || endSortUtcMs != null) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs);
    }
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || reasonType != null) {
      map['reason_type'] = Variable<String>(reasonType);
    }
    if (!nullToAbsent || reasonText != null) {
      map['reason_text'] = Variable<String>(reasonText);
    }
    if (!nullToAbsent || hospitalName != null) {
      map['hospital_name'] = Variable<String>(hospitalName);
    }
    if (!nullToAbsent || hospitalNorm != null) {
      map['hospital_norm'] = Variable<String>(hospitalNorm);
    }
    if (!nullToAbsent || doctorName != null) {
      map['doctor_name'] = Variable<String>(doctorName);
    }
    if (!nullToAbsent || doctorNorm != null) {
      map['doctor_norm'] = Variable<String>(doctorNorm);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  DoctorVisitsCompanion toCompanion(bool nullToAbsent) {
    return DoctorVisitsCompanion(
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startLocalDate: startLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startLocalDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      startBucket: startBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(startBucket),
      startTzId: startTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(startTzId),
      startUtcOffsetMin: startUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtcOffsetMin),
      startSortUtcMs: startSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startSortUtcMs),
      endKind: endKind == null && nullToAbsent
          ? const Value.absent()
          : Value(endKind),
      endLocalDate: endLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endLocalDate),
      endMinute: endMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(endMinute),
      endBucket: endBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(endBucket),
      endTzId: endTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(endTzId),
      endUtcOffsetMin: endUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtcOffsetMin),
      endSortUtcMs: endSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endSortUtcMs),
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      reasonType: reasonType == null && nullToAbsent
          ? const Value.absent()
          : Value(reasonType),
      reasonText: reasonText == null && nullToAbsent
          ? const Value.absent()
          : Value(reasonText),
      hospitalName: hospitalName == null && nullToAbsent
          ? const Value.absent()
          : Value(hospitalName),
      hospitalNorm: hospitalNorm == null && nullToAbsent
          ? const Value.absent()
          : Value(hospitalNorm),
      doctorName: doctorName == null && nullToAbsent
          ? const Value.absent()
          : Value(doctorName),
      doctorNorm: doctorNorm == null && nullToAbsent
          ? const Value.absent()
          : Value(doctorNorm),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory DoctorVisitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoctorVisitRow(
      startKind: serializer.fromJson<String?>(json['startKind']),
      startLocalDate: serializer.fromJson<String?>(json['startLocalDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      startBucket: serializer.fromJson<String?>(json['startBucket']),
      startTzId: serializer.fromJson<String?>(json['startTzId']),
      startUtcOffsetMin: serializer.fromJson<int?>(json['startUtcOffsetMin']),
      startSortUtcMs: serializer.fromJson<int?>(json['startSortUtcMs']),
      endKind: serializer.fromJson<String?>(json['endKind']),
      endLocalDate: serializer.fromJson<String?>(json['endLocalDate']),
      endMinute: serializer.fromJson<int?>(json['endMinute']),
      endBucket: serializer.fromJson<String?>(json['endBucket']),
      endTzId: serializer.fromJson<String?>(json['endTzId']),
      endUtcOffsetMin: serializer.fromJson<int?>(json['endUtcOffsetMin']),
      endSortUtcMs: serializer.fromJson<int?>(json['endSortUtcMs']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      reasonType: serializer.fromJson<String?>(json['reasonType']),
      reasonText: serializer.fromJson<String?>(json['reasonText']),
      hospitalName: serializer.fromJson<String?>(json['hospitalName']),
      hospitalNorm: serializer.fromJson<String?>(json['hospitalNorm']),
      doctorName: serializer.fromJson<String?>(json['doctorName']),
      doctorNorm: serializer.fromJson<String?>(json['doctorNorm']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startKind': serializer.toJson<String?>(startKind),
      'startLocalDate': serializer.toJson<String?>(startLocalDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'startBucket': serializer.toJson<String?>(startBucket),
      'startTzId': serializer.toJson<String?>(startTzId),
      'startUtcOffsetMin': serializer.toJson<int?>(startUtcOffsetMin),
      'startSortUtcMs': serializer.toJson<int?>(startSortUtcMs),
      'endKind': serializer.toJson<String?>(endKind),
      'endLocalDate': serializer.toJson<String?>(endLocalDate),
      'endMinute': serializer.toJson<int?>(endMinute),
      'endBucket': serializer.toJson<String?>(endBucket),
      'endTzId': serializer.toJson<String?>(endTzId),
      'endUtcOffsetMin': serializer.toJson<int?>(endUtcOffsetMin),
      'endSortUtcMs': serializer.toJson<int?>(endSortUtcMs),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'reasonType': serializer.toJson<String?>(reasonType),
      'reasonText': serializer.toJson<String?>(reasonText),
      'hospitalName': serializer.toJson<String?>(hospitalName),
      'hospitalNorm': serializer.toJson<String?>(hospitalNorm),
      'doctorName': serializer.toJson<String?>(doctorName),
      'doctorNorm': serializer.toJson<String?>(doctorNorm),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  DoctorVisitRow copyWith({
    Value<String?> startKind = const Value.absent(),
    Value<String?> startLocalDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<String?> startBucket = const Value.absent(),
    Value<String?> startTzId = const Value.absent(),
    Value<int?> startUtcOffsetMin = const Value.absent(),
    Value<int?> startSortUtcMs = const Value.absent(),
    Value<String?> endKind = const Value.absent(),
    Value<String?> endLocalDate = const Value.absent(),
    Value<int?> endMinute = const Value.absent(),
    Value<String?> endBucket = const Value.absent(),
    Value<String?> endTzId = const Value.absent(),
    Value<int?> endUtcOffsetMin = const Value.absent(),
    Value<int?> endSortUtcMs = const Value.absent(),
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    Value<String?> reasonType = const Value.absent(),
    Value<String?> reasonText = const Value.absent(),
    Value<String?> hospitalName = const Value.absent(),
    Value<String?> hospitalNorm = const Value.absent(),
    Value<String?> doctorName = const Value.absent(),
    Value<String?> doctorNorm = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => DoctorVisitRow(
    startKind: startKind.present ? startKind.value : this.startKind,
    startLocalDate: startLocalDate.present
        ? startLocalDate.value
        : this.startLocalDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    startBucket: startBucket.present ? startBucket.value : this.startBucket,
    startTzId: startTzId.present ? startTzId.value : this.startTzId,
    startUtcOffsetMin: startUtcOffsetMin.present
        ? startUtcOffsetMin.value
        : this.startUtcOffsetMin,
    startSortUtcMs: startSortUtcMs.present
        ? startSortUtcMs.value
        : this.startSortUtcMs,
    endKind: endKind.present ? endKind.value : this.endKind,
    endLocalDate: endLocalDate.present ? endLocalDate.value : this.endLocalDate,
    endMinute: endMinute.present ? endMinute.value : this.endMinute,
    endBucket: endBucket.present ? endBucket.value : this.endBucket,
    endTzId: endTzId.present ? endTzId.value : this.endTzId,
    endUtcOffsetMin: endUtcOffsetMin.present
        ? endUtcOffsetMin.value
        : this.endUtcOffsetMin,
    endSortUtcMs: endSortUtcMs.present ? endSortUtcMs.value : this.endSortUtcMs,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    reasonType: reasonType.present ? reasonType.value : this.reasonType,
    reasonText: reasonText.present ? reasonText.value : this.reasonText,
    hospitalName: hospitalName.present ? hospitalName.value : this.hospitalName,
    hospitalNorm: hospitalNorm.present ? hospitalNorm.value : this.hospitalNorm,
    doctorName: doctorName.present ? doctorName.value : this.doctorName,
    doctorNorm: doctorNorm.present ? doctorNorm.value : this.doctorNorm,
    notes: notes.present ? notes.value : this.notes,
  );
  DoctorVisitRow copyWithCompanion(DoctorVisitsCompanion data) {
    return DoctorVisitRow(
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startLocalDate: data.startLocalDate.present
          ? data.startLocalDate.value
          : this.startLocalDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      startBucket: data.startBucket.present
          ? data.startBucket.value
          : this.startBucket,
      startTzId: data.startTzId.present ? data.startTzId.value : this.startTzId,
      startUtcOffsetMin: data.startUtcOffsetMin.present
          ? data.startUtcOffsetMin.value
          : this.startUtcOffsetMin,
      startSortUtcMs: data.startSortUtcMs.present
          ? data.startSortUtcMs.value
          : this.startSortUtcMs,
      endKind: data.endKind.present ? data.endKind.value : this.endKind,
      endLocalDate: data.endLocalDate.present
          ? data.endLocalDate.value
          : this.endLocalDate,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      endBucket: data.endBucket.present ? data.endBucket.value : this.endBucket,
      endTzId: data.endTzId.present ? data.endTzId.value : this.endTzId,
      endUtcOffsetMin: data.endUtcOffsetMin.present
          ? data.endUtcOffsetMin.value
          : this.endUtcOffsetMin,
      endSortUtcMs: data.endSortUtcMs.present
          ? data.endSortUtcMs.value
          : this.endSortUtcMs,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      reasonType: data.reasonType.present
          ? data.reasonType.value
          : this.reasonType,
      reasonText: data.reasonText.present
          ? data.reasonText.value
          : this.reasonText,
      hospitalName: data.hospitalName.present
          ? data.hospitalName.value
          : this.hospitalName,
      hospitalNorm: data.hospitalNorm.present
          ? data.hospitalNorm.value
          : this.hospitalNorm,
      doctorName: data.doctorName.present
          ? data.doctorName.value
          : this.doctorName,
      doctorNorm: data.doctorNorm.present
          ? data.doctorNorm.value
          : this.doctorNorm,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoctorVisitRow(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('reasonType: $reasonType, ')
          ..write('reasonText: $reasonText, ')
          ..write('hospitalName: $hospitalName, ')
          ..write('hospitalNorm: $hospitalNorm, ')
          ..write('doctorName: $doctorName, ')
          ..write('doctorNorm: $doctorNorm, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    reasonType,
    reasonText,
    hospitalName,
    hospitalNorm,
    doctorName,
    doctorNorm,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoctorVisitRow &&
          other.startKind == this.startKind &&
          other.startLocalDate == this.startLocalDate &&
          other.startMinute == this.startMinute &&
          other.startBucket == this.startBucket &&
          other.startTzId == this.startTzId &&
          other.startUtcOffsetMin == this.startUtcOffsetMin &&
          other.startSortUtcMs == this.startSortUtcMs &&
          other.endKind == this.endKind &&
          other.endLocalDate == this.endLocalDate &&
          other.endMinute == this.endMinute &&
          other.endBucket == this.endBucket &&
          other.endTzId == this.endTzId &&
          other.endUtcOffsetMin == this.endUtcOffsetMin &&
          other.endSortUtcMs == this.endSortUtcMs &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.reasonType == this.reasonType &&
          other.reasonText == this.reasonText &&
          other.hospitalName == this.hospitalName &&
          other.hospitalNorm == this.hospitalNorm &&
          other.doctorName == this.doctorName &&
          other.doctorNorm == this.doctorNorm &&
          other.notes == this.notes);
}

class DoctorVisitsCompanion extends UpdateCompanion<DoctorVisitRow> {
  final Value<String?> startKind;
  final Value<String?> startLocalDate;
  final Value<int?> startMinute;
  final Value<String?> startBucket;
  final Value<String?> startTzId;
  final Value<int?> startUtcOffsetMin;
  final Value<int?> startSortUtcMs;
  final Value<String?> endKind;
  final Value<String?> endLocalDate;
  final Value<int?> endMinute;
  final Value<String?> endBucket;
  final Value<String?> endTzId;
  final Value<int?> endUtcOffsetMin;
  final Value<int?> endSortUtcMs;
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> reasonType;
  final Value<String?> reasonText;
  final Value<String?> hospitalName;
  final Value<String?> hospitalNorm;
  final Value<String?> doctorName;
  final Value<String?> doctorNorm;
  final Value<String?> notes;
  final Value<int> rowid;
  const DoctorVisitsCompanion({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.reasonType = const Value.absent(),
    this.reasonText = const Value.absent(),
    this.hospitalName = const Value.absent(),
    this.hospitalNorm = const Value.absent(),
    this.doctorName = const Value.absent(),
    this.doctorNorm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DoctorVisitsCompanion.insert({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    this.reasonType = const Value.absent(),
    this.reasonText = const Value.absent(),
    this.hospitalName = const Value.absent(),
    this.hospitalNorm = const Value.absent(),
    this.doctorName = const Value.absent(),
    this.doctorNorm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId);
  static Insertable<DoctorVisitRow> custom({
    Expression<String>? startKind,
    Expression<String>? startLocalDate,
    Expression<int>? startMinute,
    Expression<String>? startBucket,
    Expression<String>? startTzId,
    Expression<int>? startUtcOffsetMin,
    Expression<int>? startSortUtcMs,
    Expression<String>? endKind,
    Expression<String>? endLocalDate,
    Expression<int>? endMinute,
    Expression<String>? endBucket,
    Expression<String>? endTzId,
    Expression<int>? endUtcOffsetMin,
    Expression<int>? endSortUtcMs,
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? reasonType,
    Expression<String>? reasonText,
    Expression<String>? hospitalName,
    Expression<String>? hospitalNorm,
    Expression<String>? doctorName,
    Expression<String>? doctorNorm,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startKind != null) 'start_kind': startKind,
      if (startLocalDate != null) 'start_local_date': startLocalDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (startBucket != null) 'start_bucket': startBucket,
      if (startTzId != null) 'start_tz_id': startTzId,
      if (startUtcOffsetMin != null) 'start_utc_offset_min': startUtcOffsetMin,
      if (startSortUtcMs != null) 'start_sort_utc_ms': startSortUtcMs,
      if (endKind != null) 'end_kind': endKind,
      if (endLocalDate != null) 'end_local_date': endLocalDate,
      if (endMinute != null) 'end_minute': endMinute,
      if (endBucket != null) 'end_bucket': endBucket,
      if (endTzId != null) 'end_tz_id': endTzId,
      if (endUtcOffsetMin != null) 'end_utc_offset_min': endUtcOffsetMin,
      if (endSortUtcMs != null) 'end_sort_utc_ms': endSortUtcMs,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (reasonType != null) 'reason_type': reasonType,
      if (reasonText != null) 'reason_text': reasonText,
      if (hospitalName != null) 'hospital_name': hospitalName,
      if (hospitalNorm != null) 'hospital_norm': hospitalNorm,
      if (doctorName != null) 'doctor_name': doctorName,
      if (doctorNorm != null) 'doctor_norm': doctorNorm,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DoctorVisitsCompanion copyWith({
    Value<String?>? startKind,
    Value<String?>? startLocalDate,
    Value<int?>? startMinute,
    Value<String?>? startBucket,
    Value<String?>? startTzId,
    Value<int?>? startUtcOffsetMin,
    Value<int?>? startSortUtcMs,
    Value<String?>? endKind,
    Value<String?>? endLocalDate,
    Value<int?>? endMinute,
    Value<String?>? endBucket,
    Value<String?>? endTzId,
    Value<int?>? endUtcOffsetMin,
    Value<int?>? endSortUtcMs,
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? reasonType,
    Value<String?>? reasonText,
    Value<String?>? hospitalName,
    Value<String?>? hospitalNorm,
    Value<String?>? doctorName,
    Value<String?>? doctorNorm,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return DoctorVisitsCompanion(
      startKind: startKind ?? this.startKind,
      startLocalDate: startLocalDate ?? this.startLocalDate,
      startMinute: startMinute ?? this.startMinute,
      startBucket: startBucket ?? this.startBucket,
      startTzId: startTzId ?? this.startTzId,
      startUtcOffsetMin: startUtcOffsetMin ?? this.startUtcOffsetMin,
      startSortUtcMs: startSortUtcMs ?? this.startSortUtcMs,
      endKind: endKind ?? this.endKind,
      endLocalDate: endLocalDate ?? this.endLocalDate,
      endMinute: endMinute ?? this.endMinute,
      endBucket: endBucket ?? this.endBucket,
      endTzId: endTzId ?? this.endTzId,
      endUtcOffsetMin: endUtcOffsetMin ?? this.endUtcOffsetMin,
      endSortUtcMs: endSortUtcMs ?? this.endSortUtcMs,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      reasonType: reasonType ?? this.reasonType,
      reasonText: reasonText ?? this.reasonText,
      hospitalName: hospitalName ?? this.hospitalName,
      hospitalNorm: hospitalNorm ?? this.hospitalNorm,
      doctorName: doctorName ?? this.doctorName,
      doctorNorm: doctorNorm ?? this.doctorNorm,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startKind.present) {
      map['start_kind'] = Variable<String>(startKind.value);
    }
    if (startLocalDate.present) {
      map['start_local_date'] = Variable<String>(startLocalDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (startBucket.present) {
      map['start_bucket'] = Variable<String>(startBucket.value);
    }
    if (startTzId.present) {
      map['start_tz_id'] = Variable<String>(startTzId.value);
    }
    if (startUtcOffsetMin.present) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin.value);
    }
    if (startSortUtcMs.present) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs.value);
    }
    if (endKind.present) {
      map['end_kind'] = Variable<String>(endKind.value);
    }
    if (endLocalDate.present) {
      map['end_local_date'] = Variable<String>(endLocalDate.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (endBucket.present) {
      map['end_bucket'] = Variable<String>(endBucket.value);
    }
    if (endTzId.present) {
      map['end_tz_id'] = Variable<String>(endTzId.value);
    }
    if (endUtcOffsetMin.present) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin.value);
    }
    if (endSortUtcMs.present) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (reasonType.present) {
      map['reason_type'] = Variable<String>(reasonType.value);
    }
    if (reasonText.present) {
      map['reason_text'] = Variable<String>(reasonText.value);
    }
    if (hospitalName.present) {
      map['hospital_name'] = Variable<String>(hospitalName.value);
    }
    if (hospitalNorm.present) {
      map['hospital_norm'] = Variable<String>(hospitalNorm.value);
    }
    if (doctorName.present) {
      map['doctor_name'] = Variable<String>(doctorName.value);
    }
    if (doctorNorm.present) {
      map['doctor_norm'] = Variable<String>(doctorNorm.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoctorVisitsCompanion(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('reasonType: $reasonType, ')
          ..write('reasonText: $reasonText, ')
          ..write('hospitalName: $hospitalName, ')
          ..write('hospitalNorm: $hospitalNorm, ')
          ..write('doctorName: $doctorName, ')
          ..write('doctorNorm: $doctorNorm, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SymptomsTable extends Symptoms
    with TableInfo<$SymptomsTable, SymptomRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startKindMeta = const VerificationMeta(
    'startKind',
  );
  @override
  late final GeneratedColumn<String> startKind = GeneratedColumn<String>(
    'start_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLocalDateMeta = const VerificationMeta(
    'startLocalDate',
  );
  @override
  late final GeneratedColumn<String> startLocalDate = GeneratedColumn<String>(
    'start_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startBucketMeta = const VerificationMeta(
    'startBucket',
  );
  @override
  late final GeneratedColumn<String> startBucket = GeneratedColumn<String>(
    'start_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTzIdMeta = const VerificationMeta(
    'startTzId',
  );
  @override
  late final GeneratedColumn<String> startTzId = GeneratedColumn<String>(
    'start_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcOffsetMinMeta = const VerificationMeta(
    'startUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> startUtcOffsetMin = GeneratedColumn<int>(
    'start_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSortUtcMsMeta = const VerificationMeta(
    'startSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> startSortUtcMs = GeneratedColumn<int>(
    'start_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endKindMeta = const VerificationMeta(
    'endKind',
  );
  @override
  late final GeneratedColumn<String> endKind = GeneratedColumn<String>(
    'end_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endLocalDateMeta = const VerificationMeta(
    'endLocalDate',
  );
  @override
  late final GeneratedColumn<String> endLocalDate = GeneratedColumn<String>(
    'end_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endBucketMeta = const VerificationMeta(
    'endBucket',
  );
  @override
  late final GeneratedColumn<String> endBucket = GeneratedColumn<String>(
    'end_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTzIdMeta = const VerificationMeta(
    'endTzId',
  );
  @override
  late final GeneratedColumn<String> endTzId = GeneratedColumn<String>(
    'end_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcOffsetMinMeta = const VerificationMeta(
    'endUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> endUtcOffsetMin = GeneratedColumn<int>(
    'end_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endSortUtcMsMeta = const VerificationMeta(
    'endSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> endSortUtcMs = GeneratedColumn<int>(
    'end_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyAreaMeta = const VerificationMeta(
    'bodyArea',
  );
  @override
  late final GeneratedColumn<String> bodyArea = GeneratedColumn<String>(
    'body_area',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
    'severity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOngoingMeta = const VerificationMeta(
    'isOngoing',
  );
  @override
  late final GeneratedColumn<bool> isOngoing = GeneratedColumn<bool>(
    'is_ongoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ongoing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    description,
    bodyArea,
    severity,
    isOngoing,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptoms';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_kind')) {
      context.handle(
        _startKindMeta,
        startKind.isAcceptableOrUnknown(data['start_kind']!, _startKindMeta),
      );
    }
    if (data.containsKey('start_local_date')) {
      context.handle(
        _startLocalDateMeta,
        startLocalDate.isAcceptableOrUnknown(
          data['start_local_date']!,
          _startLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('start_bucket')) {
      context.handle(
        _startBucketMeta,
        startBucket.isAcceptableOrUnknown(
          data['start_bucket']!,
          _startBucketMeta,
        ),
      );
    }
    if (data.containsKey('start_tz_id')) {
      context.handle(
        _startTzIdMeta,
        startTzId.isAcceptableOrUnknown(data['start_tz_id']!, _startTzIdMeta),
      );
    }
    if (data.containsKey('start_utc_offset_min')) {
      context.handle(
        _startUtcOffsetMinMeta,
        startUtcOffsetMin.isAcceptableOrUnknown(
          data['start_utc_offset_min']!,
          _startUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('start_sort_utc_ms')) {
      context.handle(
        _startSortUtcMsMeta,
        startSortUtcMs.isAcceptableOrUnknown(
          data['start_sort_utc_ms']!,
          _startSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('end_kind')) {
      context.handle(
        _endKindMeta,
        endKind.isAcceptableOrUnknown(data['end_kind']!, _endKindMeta),
      );
    }
    if (data.containsKey('end_local_date')) {
      context.handle(
        _endLocalDateMeta,
        endLocalDate.isAcceptableOrUnknown(
          data['end_local_date']!,
          _endLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    }
    if (data.containsKey('end_bucket')) {
      context.handle(
        _endBucketMeta,
        endBucket.isAcceptableOrUnknown(data['end_bucket']!, _endBucketMeta),
      );
    }
    if (data.containsKey('end_tz_id')) {
      context.handle(
        _endTzIdMeta,
        endTzId.isAcceptableOrUnknown(data['end_tz_id']!, _endTzIdMeta),
      );
    }
    if (data.containsKey('end_utc_offset_min')) {
      context.handle(
        _endUtcOffsetMinMeta,
        endUtcOffsetMin.isAcceptableOrUnknown(
          data['end_utc_offset_min']!,
          _endUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('end_sort_utc_ms')) {
      context.handle(
        _endSortUtcMsMeta,
        endSortUtcMs.isAcceptableOrUnknown(
          data['end_sort_utc_ms']!,
          _endSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('body_area')) {
      context.handle(
        _bodyAreaMeta,
        bodyArea.isAcceptableOrUnknown(data['body_area']!, _bodyAreaMeta),
      );
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('is_ongoing')) {
      context.handle(
        _isOngoingMeta,
        isOngoing.isAcceptableOrUnknown(data['is_ongoing']!, _isOngoingMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SymptomRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomRow(
      startKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_kind'],
      ),
      startLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_local_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      startBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_bucket'],
      ),
      startTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_tz_id'],
      ),
      startUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_min'],
      ),
      startSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sort_utc_ms'],
      ),
      endKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_kind'],
      ),
      endLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_local_date'],
      ),
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      ),
      endBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_bucket'],
      ),
      endTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_tz_id'],
      ),
      endUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_min'],
      ),
      endSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_sort_utc_ms'],
      ),
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      bodyArea: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_area'],
      ),
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity'],
      ),
      isOngoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ongoing'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $SymptomsTable createAlias(String alias) {
    return $SymptomsTable(attachedDatabase, alias);
  }
}

class SymptomRow extends DataClass implements Insertable<SymptomRow> {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? startKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? startLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? startMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? startBucket;

  /// The IANA zone the time was recorded in.
  final String? startTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? startUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? startSortUtcMs;

  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? endKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? endLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? endMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? endBucket;

  /// The IANA zone the time was recorded in.
  final String? endTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? endUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? endSortUtcMs;

  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// What the user noticed, up to 2000 characters.
  final String? description;

  /// Where on the body, up to 120 characters.
  final String? bodyArea;

  /// Severity 1–10, or NULL.
  final int? severity;

  /// True while a "Started now" timer runs.
  final bool isOngoing;

  /// Free-text notes.
  final String? notes;
  const SymptomRow({
    this.startKind,
    this.startLocalDate,
    this.startMinute,
    this.startBucket,
    this.startTzId,
    this.startUtcOffsetMin,
    this.startSortUtcMs,
    this.endKind,
    this.endLocalDate,
    this.endMinute,
    this.endBucket,
    this.endTzId,
    this.endUtcOffsetMin,
    this.endSortUtcMs,
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    this.description,
    this.bodyArea,
    this.severity,
    required this.isOngoing,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(startKind);
    }
    if (!nullToAbsent || startLocalDate != null) {
      map['start_local_date'] = Variable<String>(startLocalDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || startBucket != null) {
      map['start_bucket'] = Variable<String>(startBucket);
    }
    if (!nullToAbsent || startTzId != null) {
      map['start_tz_id'] = Variable<String>(startTzId);
    }
    if (!nullToAbsent || startUtcOffsetMin != null) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin);
    }
    if (!nullToAbsent || startSortUtcMs != null) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs);
    }
    if (!nullToAbsent || endKind != null) {
      map['end_kind'] = Variable<String>(endKind);
    }
    if (!nullToAbsent || endLocalDate != null) {
      map['end_local_date'] = Variable<String>(endLocalDate);
    }
    if (!nullToAbsent || endMinute != null) {
      map['end_minute'] = Variable<int>(endMinute);
    }
    if (!nullToAbsent || endBucket != null) {
      map['end_bucket'] = Variable<String>(endBucket);
    }
    if (!nullToAbsent || endTzId != null) {
      map['end_tz_id'] = Variable<String>(endTzId);
    }
    if (!nullToAbsent || endUtcOffsetMin != null) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin);
    }
    if (!nullToAbsent || endSortUtcMs != null) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs);
    }
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || bodyArea != null) {
      map['body_area'] = Variable<String>(bodyArea);
    }
    if (!nullToAbsent || severity != null) {
      map['severity'] = Variable<int>(severity);
    }
    map['is_ongoing'] = Variable<bool>(isOngoing);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SymptomsCompanion toCompanion(bool nullToAbsent) {
    return SymptomsCompanion(
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startLocalDate: startLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startLocalDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      startBucket: startBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(startBucket),
      startTzId: startTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(startTzId),
      startUtcOffsetMin: startUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtcOffsetMin),
      startSortUtcMs: startSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startSortUtcMs),
      endKind: endKind == null && nullToAbsent
          ? const Value.absent()
          : Value(endKind),
      endLocalDate: endLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endLocalDate),
      endMinute: endMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(endMinute),
      endBucket: endBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(endBucket),
      endTzId: endTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(endTzId),
      endUtcOffsetMin: endUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtcOffsetMin),
      endSortUtcMs: endSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endSortUtcMs),
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      bodyArea: bodyArea == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyArea),
      severity: severity == null && nullToAbsent
          ? const Value.absent()
          : Value(severity),
      isOngoing: Value(isOngoing),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory SymptomRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomRow(
      startKind: serializer.fromJson<String?>(json['startKind']),
      startLocalDate: serializer.fromJson<String?>(json['startLocalDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      startBucket: serializer.fromJson<String?>(json['startBucket']),
      startTzId: serializer.fromJson<String?>(json['startTzId']),
      startUtcOffsetMin: serializer.fromJson<int?>(json['startUtcOffsetMin']),
      startSortUtcMs: serializer.fromJson<int?>(json['startSortUtcMs']),
      endKind: serializer.fromJson<String?>(json['endKind']),
      endLocalDate: serializer.fromJson<String?>(json['endLocalDate']),
      endMinute: serializer.fromJson<int?>(json['endMinute']),
      endBucket: serializer.fromJson<String?>(json['endBucket']),
      endTzId: serializer.fromJson<String?>(json['endTzId']),
      endUtcOffsetMin: serializer.fromJson<int?>(json['endUtcOffsetMin']),
      endSortUtcMs: serializer.fromJson<int?>(json['endSortUtcMs']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      description: serializer.fromJson<String?>(json['description']),
      bodyArea: serializer.fromJson<String?>(json['bodyArea']),
      severity: serializer.fromJson<int?>(json['severity']),
      isOngoing: serializer.fromJson<bool>(json['isOngoing']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startKind': serializer.toJson<String?>(startKind),
      'startLocalDate': serializer.toJson<String?>(startLocalDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'startBucket': serializer.toJson<String?>(startBucket),
      'startTzId': serializer.toJson<String?>(startTzId),
      'startUtcOffsetMin': serializer.toJson<int?>(startUtcOffsetMin),
      'startSortUtcMs': serializer.toJson<int?>(startSortUtcMs),
      'endKind': serializer.toJson<String?>(endKind),
      'endLocalDate': serializer.toJson<String?>(endLocalDate),
      'endMinute': serializer.toJson<int?>(endMinute),
      'endBucket': serializer.toJson<String?>(endBucket),
      'endTzId': serializer.toJson<String?>(endTzId),
      'endUtcOffsetMin': serializer.toJson<int?>(endUtcOffsetMin),
      'endSortUtcMs': serializer.toJson<int?>(endSortUtcMs),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'description': serializer.toJson<String?>(description),
      'bodyArea': serializer.toJson<String?>(bodyArea),
      'severity': serializer.toJson<int?>(severity),
      'isOngoing': serializer.toJson<bool>(isOngoing),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  SymptomRow copyWith({
    Value<String?> startKind = const Value.absent(),
    Value<String?> startLocalDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<String?> startBucket = const Value.absent(),
    Value<String?> startTzId = const Value.absent(),
    Value<int?> startUtcOffsetMin = const Value.absent(),
    Value<int?> startSortUtcMs = const Value.absent(),
    Value<String?> endKind = const Value.absent(),
    Value<String?> endLocalDate = const Value.absent(),
    Value<int?> endMinute = const Value.absent(),
    Value<String?> endBucket = const Value.absent(),
    Value<String?> endTzId = const Value.absent(),
    Value<int?> endUtcOffsetMin = const Value.absent(),
    Value<int?> endSortUtcMs = const Value.absent(),
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    Value<String?> description = const Value.absent(),
    Value<String?> bodyArea = const Value.absent(),
    Value<int?> severity = const Value.absent(),
    bool? isOngoing,
    Value<String?> notes = const Value.absent(),
  }) => SymptomRow(
    startKind: startKind.present ? startKind.value : this.startKind,
    startLocalDate: startLocalDate.present
        ? startLocalDate.value
        : this.startLocalDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    startBucket: startBucket.present ? startBucket.value : this.startBucket,
    startTzId: startTzId.present ? startTzId.value : this.startTzId,
    startUtcOffsetMin: startUtcOffsetMin.present
        ? startUtcOffsetMin.value
        : this.startUtcOffsetMin,
    startSortUtcMs: startSortUtcMs.present
        ? startSortUtcMs.value
        : this.startSortUtcMs,
    endKind: endKind.present ? endKind.value : this.endKind,
    endLocalDate: endLocalDate.present ? endLocalDate.value : this.endLocalDate,
    endMinute: endMinute.present ? endMinute.value : this.endMinute,
    endBucket: endBucket.present ? endBucket.value : this.endBucket,
    endTzId: endTzId.present ? endTzId.value : this.endTzId,
    endUtcOffsetMin: endUtcOffsetMin.present
        ? endUtcOffsetMin.value
        : this.endUtcOffsetMin,
    endSortUtcMs: endSortUtcMs.present ? endSortUtcMs.value : this.endSortUtcMs,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    description: description.present ? description.value : this.description,
    bodyArea: bodyArea.present ? bodyArea.value : this.bodyArea,
    severity: severity.present ? severity.value : this.severity,
    isOngoing: isOngoing ?? this.isOngoing,
    notes: notes.present ? notes.value : this.notes,
  );
  SymptomRow copyWithCompanion(SymptomsCompanion data) {
    return SymptomRow(
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startLocalDate: data.startLocalDate.present
          ? data.startLocalDate.value
          : this.startLocalDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      startBucket: data.startBucket.present
          ? data.startBucket.value
          : this.startBucket,
      startTzId: data.startTzId.present ? data.startTzId.value : this.startTzId,
      startUtcOffsetMin: data.startUtcOffsetMin.present
          ? data.startUtcOffsetMin.value
          : this.startUtcOffsetMin,
      startSortUtcMs: data.startSortUtcMs.present
          ? data.startSortUtcMs.value
          : this.startSortUtcMs,
      endKind: data.endKind.present ? data.endKind.value : this.endKind,
      endLocalDate: data.endLocalDate.present
          ? data.endLocalDate.value
          : this.endLocalDate,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      endBucket: data.endBucket.present ? data.endBucket.value : this.endBucket,
      endTzId: data.endTzId.present ? data.endTzId.value : this.endTzId,
      endUtcOffsetMin: data.endUtcOffsetMin.present
          ? data.endUtcOffsetMin.value
          : this.endUtcOffsetMin,
      endSortUtcMs: data.endSortUtcMs.present
          ? data.endSortUtcMs.value
          : this.endSortUtcMs,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      description: data.description.present
          ? data.description.value
          : this.description,
      bodyArea: data.bodyArea.present ? data.bodyArea.value : this.bodyArea,
      severity: data.severity.present ? data.severity.value : this.severity,
      isOngoing: data.isOngoing.present ? data.isOngoing.value : this.isOngoing,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomRow(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('description: $description, ')
          ..write('bodyArea: $bodyArea, ')
          ..write('severity: $severity, ')
          ..write('isOngoing: $isOngoing, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    description,
    bodyArea,
    severity,
    isOngoing,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomRow &&
          other.startKind == this.startKind &&
          other.startLocalDate == this.startLocalDate &&
          other.startMinute == this.startMinute &&
          other.startBucket == this.startBucket &&
          other.startTzId == this.startTzId &&
          other.startUtcOffsetMin == this.startUtcOffsetMin &&
          other.startSortUtcMs == this.startSortUtcMs &&
          other.endKind == this.endKind &&
          other.endLocalDate == this.endLocalDate &&
          other.endMinute == this.endMinute &&
          other.endBucket == this.endBucket &&
          other.endTzId == this.endTzId &&
          other.endUtcOffsetMin == this.endUtcOffsetMin &&
          other.endSortUtcMs == this.endSortUtcMs &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.description == this.description &&
          other.bodyArea == this.bodyArea &&
          other.severity == this.severity &&
          other.isOngoing == this.isOngoing &&
          other.notes == this.notes);
}

class SymptomsCompanion extends UpdateCompanion<SymptomRow> {
  final Value<String?> startKind;
  final Value<String?> startLocalDate;
  final Value<int?> startMinute;
  final Value<String?> startBucket;
  final Value<String?> startTzId;
  final Value<int?> startUtcOffsetMin;
  final Value<int?> startSortUtcMs;
  final Value<String?> endKind;
  final Value<String?> endLocalDate;
  final Value<int?> endMinute;
  final Value<String?> endBucket;
  final Value<String?> endTzId;
  final Value<int?> endUtcOffsetMin;
  final Value<int?> endSortUtcMs;
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> description;
  final Value<String?> bodyArea;
  final Value<int?> severity;
  final Value<bool> isOngoing;
  final Value<String?> notes;
  final Value<int> rowid;
  const SymptomsCompanion({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.description = const Value.absent(),
    this.bodyArea = const Value.absent(),
    this.severity = const Value.absent(),
    this.isOngoing = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SymptomsCompanion.insert({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    this.description = const Value.absent(),
    this.bodyArea = const Value.absent(),
    this.severity = const Value.absent(),
    this.isOngoing = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId);
  static Insertable<SymptomRow> custom({
    Expression<String>? startKind,
    Expression<String>? startLocalDate,
    Expression<int>? startMinute,
    Expression<String>? startBucket,
    Expression<String>? startTzId,
    Expression<int>? startUtcOffsetMin,
    Expression<int>? startSortUtcMs,
    Expression<String>? endKind,
    Expression<String>? endLocalDate,
    Expression<int>? endMinute,
    Expression<String>? endBucket,
    Expression<String>? endTzId,
    Expression<int>? endUtcOffsetMin,
    Expression<int>? endSortUtcMs,
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? description,
    Expression<String>? bodyArea,
    Expression<int>? severity,
    Expression<bool>? isOngoing,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startKind != null) 'start_kind': startKind,
      if (startLocalDate != null) 'start_local_date': startLocalDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (startBucket != null) 'start_bucket': startBucket,
      if (startTzId != null) 'start_tz_id': startTzId,
      if (startUtcOffsetMin != null) 'start_utc_offset_min': startUtcOffsetMin,
      if (startSortUtcMs != null) 'start_sort_utc_ms': startSortUtcMs,
      if (endKind != null) 'end_kind': endKind,
      if (endLocalDate != null) 'end_local_date': endLocalDate,
      if (endMinute != null) 'end_minute': endMinute,
      if (endBucket != null) 'end_bucket': endBucket,
      if (endTzId != null) 'end_tz_id': endTzId,
      if (endUtcOffsetMin != null) 'end_utc_offset_min': endUtcOffsetMin,
      if (endSortUtcMs != null) 'end_sort_utc_ms': endSortUtcMs,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (description != null) 'description': description,
      if (bodyArea != null) 'body_area': bodyArea,
      if (severity != null) 'severity': severity,
      if (isOngoing != null) 'is_ongoing': isOngoing,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SymptomsCompanion copyWith({
    Value<String?>? startKind,
    Value<String?>? startLocalDate,
    Value<int?>? startMinute,
    Value<String?>? startBucket,
    Value<String?>? startTzId,
    Value<int?>? startUtcOffsetMin,
    Value<int?>? startSortUtcMs,
    Value<String?>? endKind,
    Value<String?>? endLocalDate,
    Value<int?>? endMinute,
    Value<String?>? endBucket,
    Value<String?>? endTzId,
    Value<int?>? endUtcOffsetMin,
    Value<int?>? endSortUtcMs,
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? description,
    Value<String?>? bodyArea,
    Value<int?>? severity,
    Value<bool>? isOngoing,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return SymptomsCompanion(
      startKind: startKind ?? this.startKind,
      startLocalDate: startLocalDate ?? this.startLocalDate,
      startMinute: startMinute ?? this.startMinute,
      startBucket: startBucket ?? this.startBucket,
      startTzId: startTzId ?? this.startTzId,
      startUtcOffsetMin: startUtcOffsetMin ?? this.startUtcOffsetMin,
      startSortUtcMs: startSortUtcMs ?? this.startSortUtcMs,
      endKind: endKind ?? this.endKind,
      endLocalDate: endLocalDate ?? this.endLocalDate,
      endMinute: endMinute ?? this.endMinute,
      endBucket: endBucket ?? this.endBucket,
      endTzId: endTzId ?? this.endTzId,
      endUtcOffsetMin: endUtcOffsetMin ?? this.endUtcOffsetMin,
      endSortUtcMs: endSortUtcMs ?? this.endSortUtcMs,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      description: description ?? this.description,
      bodyArea: bodyArea ?? this.bodyArea,
      severity: severity ?? this.severity,
      isOngoing: isOngoing ?? this.isOngoing,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startKind.present) {
      map['start_kind'] = Variable<String>(startKind.value);
    }
    if (startLocalDate.present) {
      map['start_local_date'] = Variable<String>(startLocalDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (startBucket.present) {
      map['start_bucket'] = Variable<String>(startBucket.value);
    }
    if (startTzId.present) {
      map['start_tz_id'] = Variable<String>(startTzId.value);
    }
    if (startUtcOffsetMin.present) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin.value);
    }
    if (startSortUtcMs.present) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs.value);
    }
    if (endKind.present) {
      map['end_kind'] = Variable<String>(endKind.value);
    }
    if (endLocalDate.present) {
      map['end_local_date'] = Variable<String>(endLocalDate.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (endBucket.present) {
      map['end_bucket'] = Variable<String>(endBucket.value);
    }
    if (endTzId.present) {
      map['end_tz_id'] = Variable<String>(endTzId.value);
    }
    if (endUtcOffsetMin.present) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin.value);
    }
    if (endSortUtcMs.present) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (bodyArea.present) {
      map['body_area'] = Variable<String>(bodyArea.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
    }
    if (isOngoing.present) {
      map['is_ongoing'] = Variable<bool>(isOngoing.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomsCompanion(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('description: $description, ')
          ..write('bodyArea: $bodyArea, ')
          ..write('severity: $severity, ')
          ..write('isOngoing: $isOngoing, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DoctorVisitSymptomsTable extends DoctorVisitSymptoms
    with TableInfo<$DoctorVisitSymptomsTable, DoctorVisitSymptomRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoctorVisitSymptomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES doctor_visits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _symptomIdMeta = const VerificationMeta(
    'symptomId',
  );
  @override
  late final GeneratedColumn<String> symptomId = GeneratedColumn<String>(
    'symptom_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES symptoms (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [visitId, symptomId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doctor_visit_symptoms';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoctorVisitSymptomRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('symptom_id')) {
      context.handle(
        _symptomIdMeta,
        symptomId.isAcceptableOrUnknown(data['symptom_id']!, _symptomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {visitId, symptomId};
  @override
  DoctorVisitSymptomRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoctorVisitSymptomRow(
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      symptomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_id'],
      )!,
    );
  }

  @override
  $DoctorVisitSymptomsTable createAlias(String alias) {
    return $DoctorVisitSymptomsTable(attachedDatabase, alias);
  }
}

class DoctorVisitSymptomRow extends DataClass
    implements Insertable<DoctorVisitSymptomRow> {
  /// The visit.
  final String visitId;

  /// The linked symptom.
  final String symptomId;
  const DoctorVisitSymptomRow({required this.visitId, required this.symptomId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['visit_id'] = Variable<String>(visitId);
    map['symptom_id'] = Variable<String>(symptomId);
    return map;
  }

  DoctorVisitSymptomsCompanion toCompanion(bool nullToAbsent) {
    return DoctorVisitSymptomsCompanion(
      visitId: Value(visitId),
      symptomId: Value(symptomId),
    );
  }

  factory DoctorVisitSymptomRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoctorVisitSymptomRow(
      visitId: serializer.fromJson<String>(json['visitId']),
      symptomId: serializer.fromJson<String>(json['symptomId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'visitId': serializer.toJson<String>(visitId),
      'symptomId': serializer.toJson<String>(symptomId),
    };
  }

  DoctorVisitSymptomRow copyWith({String? visitId, String? symptomId}) =>
      DoctorVisitSymptomRow(
        visitId: visitId ?? this.visitId,
        symptomId: symptomId ?? this.symptomId,
      );
  DoctorVisitSymptomRow copyWithCompanion(DoctorVisitSymptomsCompanion data) {
    return DoctorVisitSymptomRow(
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      symptomId: data.symptomId.present ? data.symptomId.value : this.symptomId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoctorVisitSymptomRow(')
          ..write('visitId: $visitId, ')
          ..write('symptomId: $symptomId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(visitId, symptomId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoctorVisitSymptomRow &&
          other.visitId == this.visitId &&
          other.symptomId == this.symptomId);
}

class DoctorVisitSymptomsCompanion
    extends UpdateCompanion<DoctorVisitSymptomRow> {
  final Value<String> visitId;
  final Value<String> symptomId;
  final Value<int> rowid;
  const DoctorVisitSymptomsCompanion({
    this.visitId = const Value.absent(),
    this.symptomId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DoctorVisitSymptomsCompanion.insert({
    required String visitId,
    required String symptomId,
    this.rowid = const Value.absent(),
  }) : visitId = Value(visitId),
       symptomId = Value(symptomId);
  static Insertable<DoctorVisitSymptomRow> custom({
    Expression<String>? visitId,
    Expression<String>? symptomId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (visitId != null) 'visit_id': visitId,
      if (symptomId != null) 'symptom_id': symptomId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DoctorVisitSymptomsCompanion copyWith({
    Value<String>? visitId,
    Value<String>? symptomId,
    Value<int>? rowid,
  }) {
    return DoctorVisitSymptomsCompanion(
      visitId: visitId ?? this.visitId,
      symptomId: symptomId ?? this.symptomId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (symptomId.present) {
      map['symptom_id'] = Variable<String>(symptomId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoctorVisitSymptomsCompanion(')
          ..write('visitId: $visitId, ')
          ..write('symptomId: $symptomId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicinesTable extends Medicines
    with TableInfo<$MedicinesTable, MedicineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameNormMeta = const VerificationMeta(
    'nameNorm',
  );
  @override
  late final GeneratedColumn<String> nameNorm = GeneratedColumn<String>(
    'name_norm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _strengthMeta = const VerificationMeta(
    'strength',
  );
  @override
  late final GeneratedColumn<String> strength = GeneratedColumn<String>(
    'strength',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseAmountMeta = const VerificationMeta(
    'doseAmount',
  );
  @override
  late final GeneratedColumn<String> doseAmount = GeneratedColumn<String>(
    'dose_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrescribedMeta = const VerificationMeta(
    'isPrescribed',
  );
  @override
  late final GeneratedColumn<bool> isPrescribed = GeneratedColumn<bool>(
    'is_prescribed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_prescribed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _prescribedVisitIdMeta = const VerificationMeta(
    'prescribedVisitId',
  );
  @override
  late final GeneratedColumn<String> prescribedVisitId =
      GeneratedColumn<String>(
        'prescribed_visit_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES doctor_visits (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _courseStartDateMeta = const VerificationMeta(
    'courseStartDate',
  );
  @override
  late final GeneratedColumn<String> courseStartDate = GeneratedColumn<String>(
    'course_start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courseEndDateMeta = const VerificationMeta(
    'courseEndDate',
  );
  @override
  late final GeneratedColumn<String> courseEndDate = GeneratedColumn<String>(
    'course_end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    name,
    nameNorm,
    strength,
    form,
    doseAmount,
    isPrescribed,
    prescribedVisitId,
    courseStartDate,
    courseEndDate,
    status,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicines';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('name_norm')) {
      context.handle(
        _nameNormMeta,
        nameNorm.isAcceptableOrUnknown(data['name_norm']!, _nameNormMeta),
      );
    }
    if (data.containsKey('strength')) {
      context.handle(
        _strengthMeta,
        strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta),
      );
    }
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    }
    if (data.containsKey('dose_amount')) {
      context.handle(
        _doseAmountMeta,
        doseAmount.isAcceptableOrUnknown(data['dose_amount']!, _doseAmountMeta),
      );
    }
    if (data.containsKey('is_prescribed')) {
      context.handle(
        _isPrescribedMeta,
        isPrescribed.isAcceptableOrUnknown(
          data['is_prescribed']!,
          _isPrescribedMeta,
        ),
      );
    }
    if (data.containsKey('prescribed_visit_id')) {
      context.handle(
        _prescribedVisitIdMeta,
        prescribedVisitId.isAcceptableOrUnknown(
          data['prescribed_visit_id']!,
          _prescribedVisitIdMeta,
        ),
      );
    }
    if (data.containsKey('course_start_date')) {
      context.handle(
        _courseStartDateMeta,
        courseStartDate.isAcceptableOrUnknown(
          data['course_start_date']!,
          _courseStartDateMeta,
        ),
      );
    }
    if (data.containsKey('course_end_date')) {
      context.handle(
        _courseEndDateMeta,
        courseEndDate.isAcceptableOrUnknown(
          data['course_end_date']!,
          _courseEndDateMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineRow(
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      nameNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_norm'],
      ),
      strength: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strength'],
      ),
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      ),
      doseAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_amount'],
      ),
      isPrescribed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_prescribed'],
      ),
      prescribedVisitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prescribed_visit_id'],
      ),
      courseStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_start_date'],
      ),
      courseEndDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_end_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MedicinesTable createAlias(String alias) {
    return $MedicinesTable(attachedDatabase, alias);
  }
}

class MedicineRow extends DataClass implements Insertable<MedicineRow> {
  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// Name as written on the strip (a label copy).
  final String? name;

  /// Normalised name.
  final String? nameNorm;

  /// Strength, for example "650 mg".
  final String? strength;

  /// Form: tablet, capsule, … (PD-06).
  final String? form;

  /// Amount per dose, for example "1 tablet".
  final String? doseAmount;

  /// Prescribed by a doctor: 1, 0, or NULL = not stated.
  final bool? isPrescribed;

  /// The visit it was prescribed at.
  final String? prescribedVisitId;

  /// Course start date `YYYY-MM-DD`.
  final String? courseStartDate;

  /// Course end date `YYYY-MM-DD`.
  final String? courseEndDate;

  /// `active` | `stopped`.
  final String status;

  /// Free-text notes.
  final String? notes;
  const MedicineRow({
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    this.name,
    this.nameNorm,
    this.strength,
    this.form,
    this.doseAmount,
    this.isPrescribed,
    this.prescribedVisitId,
    this.courseStartDate,
    this.courseEndDate,
    required this.status,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || nameNorm != null) {
      map['name_norm'] = Variable<String>(nameNorm);
    }
    if (!nullToAbsent || strength != null) {
      map['strength'] = Variable<String>(strength);
    }
    if (!nullToAbsent || form != null) {
      map['form'] = Variable<String>(form);
    }
    if (!nullToAbsent || doseAmount != null) {
      map['dose_amount'] = Variable<String>(doseAmount);
    }
    if (!nullToAbsent || isPrescribed != null) {
      map['is_prescribed'] = Variable<bool>(isPrescribed);
    }
    if (!nullToAbsent || prescribedVisitId != null) {
      map['prescribed_visit_id'] = Variable<String>(prescribedVisitId);
    }
    if (!nullToAbsent || courseStartDate != null) {
      map['course_start_date'] = Variable<String>(courseStartDate);
    }
    if (!nullToAbsent || courseEndDate != null) {
      map['course_end_date'] = Variable<String>(courseEndDate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MedicinesCompanion toCompanion(bool nullToAbsent) {
    return MedicinesCompanion(
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      nameNorm: nameNorm == null && nullToAbsent
          ? const Value.absent()
          : Value(nameNorm),
      strength: strength == null && nullToAbsent
          ? const Value.absent()
          : Value(strength),
      form: form == null && nullToAbsent ? const Value.absent() : Value(form),
      doseAmount: doseAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(doseAmount),
      isPrescribed: isPrescribed == null && nullToAbsent
          ? const Value.absent()
          : Value(isPrescribed),
      prescribedVisitId: prescribedVisitId == null && nullToAbsent
          ? const Value.absent()
          : Value(prescribedVisitId),
      courseStartDate: courseStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(courseStartDate),
      courseEndDate: courseEndDate == null && nullToAbsent
          ? const Value.absent()
          : Value(courseEndDate),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MedicineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineRow(
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String?>(json['name']),
      nameNorm: serializer.fromJson<String?>(json['nameNorm']),
      strength: serializer.fromJson<String?>(json['strength']),
      form: serializer.fromJson<String?>(json['form']),
      doseAmount: serializer.fromJson<String?>(json['doseAmount']),
      isPrescribed: serializer.fromJson<bool?>(json['isPrescribed']),
      prescribedVisitId: serializer.fromJson<String?>(
        json['prescribedVisitId'],
      ),
      courseStartDate: serializer.fromJson<String?>(json['courseStartDate']),
      courseEndDate: serializer.fromJson<String?>(json['courseEndDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String?>(name),
      'nameNorm': serializer.toJson<String?>(nameNorm),
      'strength': serializer.toJson<String?>(strength),
      'form': serializer.toJson<String?>(form),
      'doseAmount': serializer.toJson<String?>(doseAmount),
      'isPrescribed': serializer.toJson<bool?>(isPrescribed),
      'prescribedVisitId': serializer.toJson<String?>(prescribedVisitId),
      'courseStartDate': serializer.toJson<String?>(courseStartDate),
      'courseEndDate': serializer.toJson<String?>(courseEndDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MedicineRow copyWith({
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    Value<String?> name = const Value.absent(),
    Value<String?> nameNorm = const Value.absent(),
    Value<String?> strength = const Value.absent(),
    Value<String?> form = const Value.absent(),
    Value<String?> doseAmount = const Value.absent(),
    Value<bool?> isPrescribed = const Value.absent(),
    Value<String?> prescribedVisitId = const Value.absent(),
    Value<String?> courseStartDate = const Value.absent(),
    Value<String?> courseEndDate = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
  }) => MedicineRow(
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name.present ? name.value : this.name,
    nameNorm: nameNorm.present ? nameNorm.value : this.nameNorm,
    strength: strength.present ? strength.value : this.strength,
    form: form.present ? form.value : this.form,
    doseAmount: doseAmount.present ? doseAmount.value : this.doseAmount,
    isPrescribed: isPrescribed.present ? isPrescribed.value : this.isPrescribed,
    prescribedVisitId: prescribedVisitId.present
        ? prescribedVisitId.value
        : this.prescribedVisitId,
    courseStartDate: courseStartDate.present
        ? courseStartDate.value
        : this.courseStartDate,
    courseEndDate: courseEndDate.present
        ? courseEndDate.value
        : this.courseEndDate,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
  );
  MedicineRow copyWithCompanion(MedicinesCompanion data) {
    return MedicineRow(
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      nameNorm: data.nameNorm.present ? data.nameNorm.value : this.nameNorm,
      strength: data.strength.present ? data.strength.value : this.strength,
      form: data.form.present ? data.form.value : this.form,
      doseAmount: data.doseAmount.present
          ? data.doseAmount.value
          : this.doseAmount,
      isPrescribed: data.isPrescribed.present
          ? data.isPrescribed.value
          : this.isPrescribed,
      prescribedVisitId: data.prescribedVisitId.present
          ? data.prescribedVisitId.value
          : this.prescribedVisitId,
      courseStartDate: data.courseStartDate.present
          ? data.courseStartDate.value
          : this.courseStartDate,
      courseEndDate: data.courseEndDate.present
          ? data.courseEndDate.value
          : this.courseEndDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineRow(')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('strength: $strength, ')
          ..write('form: $form, ')
          ..write('doseAmount: $doseAmount, ')
          ..write('isPrescribed: $isPrescribed, ')
          ..write('prescribedVisitId: $prescribedVisitId, ')
          ..write('courseStartDate: $courseStartDate, ')
          ..write('courseEndDate: $courseEndDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    name,
    nameNorm,
    strength,
    form,
    doseAmount,
    isPrescribed,
    prescribedVisitId,
    courseStartDate,
    courseEndDate,
    status,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineRow &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.nameNorm == this.nameNorm &&
          other.strength == this.strength &&
          other.form == this.form &&
          other.doseAmount == this.doseAmount &&
          other.isPrescribed == this.isPrescribed &&
          other.prescribedVisitId == this.prescribedVisitId &&
          other.courseStartDate == this.courseStartDate &&
          other.courseEndDate == this.courseEndDate &&
          other.status == this.status &&
          other.notes == this.notes);
}

class MedicinesCompanion extends UpdateCompanion<MedicineRow> {
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> name;
  final Value<String?> nameNorm;
  final Value<String?> strength;
  final Value<String?> form;
  final Value<String?> doseAmount;
  final Value<bool?> isPrescribed;
  final Value<String?> prescribedVisitId;
  final Value<String?> courseStartDate;
  final Value<String?> courseEndDate;
  final Value<String> status;
  final Value<String?> notes;
  final Value<int> rowid;
  const MedicinesCompanion({
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.nameNorm = const Value.absent(),
    this.strength = const Value.absent(),
    this.form = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.isPrescribed = const Value.absent(),
    this.prescribedVisitId = const Value.absent(),
    this.courseStartDate = const Value.absent(),
    this.courseEndDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicinesCompanion.insert({
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    this.name = const Value.absent(),
    this.nameNorm = const Value.absent(),
    this.strength = const Value.absent(),
    this.form = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.isPrescribed = const Value.absent(),
    this.prescribedVisitId = const Value.absent(),
    this.courseStartDate = const Value.absent(),
    this.courseEndDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId);
  static Insertable<MedicineRow> custom({
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<String>? nameNorm,
    Expression<String>? strength,
    Expression<String>? form,
    Expression<String>? doseAmount,
    Expression<bool>? isPrescribed,
    Expression<String>? prescribedVisitId,
    Expression<String>? courseStartDate,
    Expression<String>? courseEndDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (nameNorm != null) 'name_norm': nameNorm,
      if (strength != null) 'strength': strength,
      if (form != null) 'form': form,
      if (doseAmount != null) 'dose_amount': doseAmount,
      if (isPrescribed != null) 'is_prescribed': isPrescribed,
      if (prescribedVisitId != null) 'prescribed_visit_id': prescribedVisitId,
      if (courseStartDate != null) 'course_start_date': courseStartDate,
      if (courseEndDate != null) 'course_end_date': courseEndDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicinesCompanion copyWith({
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? name,
    Value<String?>? nameNorm,
    Value<String?>? strength,
    Value<String?>? form,
    Value<String?>? doseAmount,
    Value<bool?>? isPrescribed,
    Value<String?>? prescribedVisitId,
    Value<String?>? courseStartDate,
    Value<String?>? courseEndDate,
    Value<String>? status,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return MedicinesCompanion(
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      nameNorm: nameNorm ?? this.nameNorm,
      strength: strength ?? this.strength,
      form: form ?? this.form,
      doseAmount: doseAmount ?? this.doseAmount,
      isPrescribed: isPrescribed ?? this.isPrescribed,
      prescribedVisitId: prescribedVisitId ?? this.prescribedVisitId,
      courseStartDate: courseStartDate ?? this.courseStartDate,
      courseEndDate: courseEndDate ?? this.courseEndDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameNorm.present) {
      map['name_norm'] = Variable<String>(nameNorm.value);
    }
    if (strength.present) {
      map['strength'] = Variable<String>(strength.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (doseAmount.present) {
      map['dose_amount'] = Variable<String>(doseAmount.value);
    }
    if (isPrescribed.present) {
      map['is_prescribed'] = Variable<bool>(isPrescribed.value);
    }
    if (prescribedVisitId.present) {
      map['prescribed_visit_id'] = Variable<String>(prescribedVisitId.value);
    }
    if (courseStartDate.present) {
      map['course_start_date'] = Variable<String>(courseStartDate.value);
    }
    if (courseEndDate.present) {
      map['course_end_date'] = Variable<String>(courseEndDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicinesCompanion(')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('strength: $strength, ')
          ..write('form: $form, ')
          ..write('doseAmount: $doseAmount, ')
          ..write('isPrescribed: $isPrescribed, ')
          ..write('prescribedVisitId: $prescribedVisitId, ')
          ..write('courseStartDate: $courseStartDate, ')
          ..write('courseEndDate: $courseEndDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicineScheduleTimesTable extends MedicineScheduleTimes
    with TableInfo<$MedicineScheduleTimesTable, MedicineScheduleTimeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicineScheduleTimesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timeKindMeta = const VerificationMeta(
    'timeKind',
  );
  @override
  late final GeneratedColumn<String> timeKind = GeneratedColumn<String>(
    'time_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<String> bucket = GeneratedColumn<String>(
    'bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foodRelationMeta = const VerificationMeta(
    'foodRelation',
  );
  @override
  late final GeneratedColumn<String> foodRelation = GeneratedColumn<String>(
    'food_relation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountOverrideMeta = const VerificationMeta(
    'amountOverride',
  );
  @override
  late final GeneratedColumn<String> amountOverride = GeneratedColumn<String>(
    'amount_override',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    medicineId,
    timeKind,
    minute,
    bucket,
    foodRelation,
    amountOverride,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicine_schedule_times';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineScheduleTimeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('time_kind')) {
      context.handle(
        _timeKindMeta,
        timeKind.isAcceptableOrUnknown(data['time_kind']!, _timeKindMeta),
      );
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    if (data.containsKey('bucket')) {
      context.handle(
        _bucketMeta,
        bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta),
      );
    }
    if (data.containsKey('food_relation')) {
      context.handle(
        _foodRelationMeta,
        foodRelation.isAcceptableOrUnknown(
          data['food_relation']!,
          _foodRelationMeta,
        ),
      );
    }
    if (data.containsKey('amount_override')) {
      context.handle(
        _amountOverrideMeta,
        amountOverride.isAcceptableOrUnknown(
          data['amount_override']!,
          _amountOverrideMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicineScheduleTimeRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineScheduleTimeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      )!,
      timeKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_kind'],
      ),
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      ),
      bucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bucket'],
      ),
      foodRelation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_relation'],
      ),
      amountOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_override'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $MedicineScheduleTimesTable createAlias(String alias) {
    return $MedicineScheduleTimesTable(attachedDatabase, alias);
  }
}

class MedicineScheduleTimeRow extends DataClass
    implements Insertable<MedicineScheduleTimeRow> {
  /// Random UUID v4.
  final String id;

  /// The medicine.
  final String medicineId;

  /// `approx` | `bucket`; NULL = time not given.
  final String? timeKind;

  /// Minute of the day (0–1439) for `approx`.
  final int? minute;

  /// Bucket key for `bucket`.
  final String? bucket;

  /// Food relation instruction.
  final String? foodRelation;

  /// Amount that differs from the medicine's usual amount.
  final String? amountOverride;

  /// Order in the schedule.
  final int sortOrder;
  const MedicineScheduleTimeRow({
    required this.id,
    required this.medicineId,
    this.timeKind,
    this.minute,
    this.bucket,
    this.foodRelation,
    this.amountOverride,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['medicine_id'] = Variable<String>(medicineId);
    if (!nullToAbsent || timeKind != null) {
      map['time_kind'] = Variable<String>(timeKind);
    }
    if (!nullToAbsent || minute != null) {
      map['minute'] = Variable<int>(minute);
    }
    if (!nullToAbsent || bucket != null) {
      map['bucket'] = Variable<String>(bucket);
    }
    if (!nullToAbsent || foodRelation != null) {
      map['food_relation'] = Variable<String>(foodRelation);
    }
    if (!nullToAbsent || amountOverride != null) {
      map['amount_override'] = Variable<String>(amountOverride);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  MedicineScheduleTimesCompanion toCompanion(bool nullToAbsent) {
    return MedicineScheduleTimesCompanion(
      id: Value(id),
      medicineId: Value(medicineId),
      timeKind: timeKind == null && nullToAbsent
          ? const Value.absent()
          : Value(timeKind),
      minute: minute == null && nullToAbsent
          ? const Value.absent()
          : Value(minute),
      bucket: bucket == null && nullToAbsent
          ? const Value.absent()
          : Value(bucket),
      foodRelation: foodRelation == null && nullToAbsent
          ? const Value.absent()
          : Value(foodRelation),
      amountOverride: amountOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(amountOverride),
      sortOrder: Value(sortOrder),
    );
  }

  factory MedicineScheduleTimeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineScheduleTimeRow(
      id: serializer.fromJson<String>(json['id']),
      medicineId: serializer.fromJson<String>(json['medicineId']),
      timeKind: serializer.fromJson<String?>(json['timeKind']),
      minute: serializer.fromJson<int?>(json['minute']),
      bucket: serializer.fromJson<String?>(json['bucket']),
      foodRelation: serializer.fromJson<String?>(json['foodRelation']),
      amountOverride: serializer.fromJson<String?>(json['amountOverride']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'medicineId': serializer.toJson<String>(medicineId),
      'timeKind': serializer.toJson<String?>(timeKind),
      'minute': serializer.toJson<int?>(minute),
      'bucket': serializer.toJson<String?>(bucket),
      'foodRelation': serializer.toJson<String?>(foodRelation),
      'amountOverride': serializer.toJson<String?>(amountOverride),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  MedicineScheduleTimeRow copyWith({
    String? id,
    String? medicineId,
    Value<String?> timeKind = const Value.absent(),
    Value<int?> minute = const Value.absent(),
    Value<String?> bucket = const Value.absent(),
    Value<String?> foodRelation = const Value.absent(),
    Value<String?> amountOverride = const Value.absent(),
    int? sortOrder,
  }) => MedicineScheduleTimeRow(
    id: id ?? this.id,
    medicineId: medicineId ?? this.medicineId,
    timeKind: timeKind.present ? timeKind.value : this.timeKind,
    minute: minute.present ? minute.value : this.minute,
    bucket: bucket.present ? bucket.value : this.bucket,
    foodRelation: foodRelation.present ? foodRelation.value : this.foodRelation,
    amountOverride: amountOverride.present
        ? amountOverride.value
        : this.amountOverride,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  MedicineScheduleTimeRow copyWithCompanion(
    MedicineScheduleTimesCompanion data,
  ) {
    return MedicineScheduleTimeRow(
      id: data.id.present ? data.id.value : this.id,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      timeKind: data.timeKind.present ? data.timeKind.value : this.timeKind,
      minute: data.minute.present ? data.minute.value : this.minute,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      foodRelation: data.foodRelation.present
          ? data.foodRelation.value
          : this.foodRelation,
      amountOverride: data.amountOverride.present
          ? data.amountOverride.value
          : this.amountOverride,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineScheduleTimeRow(')
          ..write('id: $id, ')
          ..write('medicineId: $medicineId, ')
          ..write('timeKind: $timeKind, ')
          ..write('minute: $minute, ')
          ..write('bucket: $bucket, ')
          ..write('foodRelation: $foodRelation, ')
          ..write('amountOverride: $amountOverride, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    medicineId,
    timeKind,
    minute,
    bucket,
    foodRelation,
    amountOverride,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineScheduleTimeRow &&
          other.id == this.id &&
          other.medicineId == this.medicineId &&
          other.timeKind == this.timeKind &&
          other.minute == this.minute &&
          other.bucket == this.bucket &&
          other.foodRelation == this.foodRelation &&
          other.amountOverride == this.amountOverride &&
          other.sortOrder == this.sortOrder);
}

class MedicineScheduleTimesCompanion
    extends UpdateCompanion<MedicineScheduleTimeRow> {
  final Value<String> id;
  final Value<String> medicineId;
  final Value<String?> timeKind;
  final Value<int?> minute;
  final Value<String?> bucket;
  final Value<String?> foodRelation;
  final Value<String?> amountOverride;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const MedicineScheduleTimesCompanion({
    this.id = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.timeKind = const Value.absent(),
    this.minute = const Value.absent(),
    this.bucket = const Value.absent(),
    this.foodRelation = const Value.absent(),
    this.amountOverride = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicineScheduleTimesCompanion.insert({
    required String id,
    required String medicineId,
    this.timeKind = const Value.absent(),
    this.minute = const Value.absent(),
    this.bucket = const Value.absent(),
    this.foodRelation = const Value.absent(),
    this.amountOverride = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       medicineId = Value(medicineId);
  static Insertable<MedicineScheduleTimeRow> custom({
    Expression<String>? id,
    Expression<String>? medicineId,
    Expression<String>? timeKind,
    Expression<int>? minute,
    Expression<String>? bucket,
    Expression<String>? foodRelation,
    Expression<String>? amountOverride,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicineId != null) 'medicine_id': medicineId,
      if (timeKind != null) 'time_kind': timeKind,
      if (minute != null) 'minute': minute,
      if (bucket != null) 'bucket': bucket,
      if (foodRelation != null) 'food_relation': foodRelation,
      if (amountOverride != null) 'amount_override': amountOverride,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicineScheduleTimesCompanion copyWith({
    Value<String>? id,
    Value<String>? medicineId,
    Value<String?>? timeKind,
    Value<int?>? minute,
    Value<String?>? bucket,
    Value<String?>? foodRelation,
    Value<String?>? amountOverride,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return MedicineScheduleTimesCompanion(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      timeKind: timeKind ?? this.timeKind,
      minute: minute ?? this.minute,
      bucket: bucket ?? this.bucket,
      foodRelation: foodRelation ?? this.foodRelation,
      amountOverride: amountOverride ?? this.amountOverride,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (timeKind.present) {
      map['time_kind'] = Variable<String>(timeKind.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(bucket.value);
    }
    if (foodRelation.present) {
      map['food_relation'] = Variable<String>(foodRelation.value);
    }
    if (amountOverride.present) {
      map['amount_override'] = Variable<String>(amountOverride.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicineScheduleTimesCompanion(')
          ..write('id: $id, ')
          ..write('medicineId: $medicineId, ')
          ..write('timeKind: $timeKind, ')
          ..write('minute: $minute, ')
          ..write('bucket: $bucket, ')
          ..write('foodRelation: $foodRelation, ')
          ..write('amountOverride: $amountOverride, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicineDosesTable extends MedicineDoses
    with TableInfo<$MedicineDosesTable, MedicineDoseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicineDosesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startKindMeta = const VerificationMeta(
    'startKind',
  );
  @override
  late final GeneratedColumn<String> startKind = GeneratedColumn<String>(
    'start_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLocalDateMeta = const VerificationMeta(
    'startLocalDate',
  );
  @override
  late final GeneratedColumn<String> startLocalDate = GeneratedColumn<String>(
    'start_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startBucketMeta = const VerificationMeta(
    'startBucket',
  );
  @override
  late final GeneratedColumn<String> startBucket = GeneratedColumn<String>(
    'start_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTzIdMeta = const VerificationMeta(
    'startTzId',
  );
  @override
  late final GeneratedColumn<String> startTzId = GeneratedColumn<String>(
    'start_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcOffsetMinMeta = const VerificationMeta(
    'startUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> startUtcOffsetMin = GeneratedColumn<int>(
    'start_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSortUtcMsMeta = const VerificationMeta(
    'startSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> startSortUtcMs = GeneratedColumn<int>(
    'start_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _isSubstitutionMeta = const VerificationMeta(
    'isSubstitution',
  );
  @override
  late final GeneratedColumn<bool> isSubstitution = GeneratedColumn<bool>(
    'is_substitution',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_substitution" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    isSubstitution,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicine_doses';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineDoseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_kind')) {
      context.handle(
        _startKindMeta,
        startKind.isAcceptableOrUnknown(data['start_kind']!, _startKindMeta),
      );
    }
    if (data.containsKey('start_local_date')) {
      context.handle(
        _startLocalDateMeta,
        startLocalDate.isAcceptableOrUnknown(
          data['start_local_date']!,
          _startLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('start_bucket')) {
      context.handle(
        _startBucketMeta,
        startBucket.isAcceptableOrUnknown(
          data['start_bucket']!,
          _startBucketMeta,
        ),
      );
    }
    if (data.containsKey('start_tz_id')) {
      context.handle(
        _startTzIdMeta,
        startTzId.isAcceptableOrUnknown(data['start_tz_id']!, _startTzIdMeta),
      );
    }
    if (data.containsKey('start_utc_offset_min')) {
      context.handle(
        _startUtcOffsetMinMeta,
        startUtcOffsetMin.isAcceptableOrUnknown(
          data['start_utc_offset_min']!,
          _startUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('start_sort_utc_ms')) {
      context.handle(
        _startSortUtcMsMeta,
        startSortUtcMs.isAcceptableOrUnknown(
          data['start_sort_utc_ms']!,
          _startSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('is_substitution')) {
      context.handle(
        _isSubstitutionMeta,
        isSubstitution.isAcceptableOrUnknown(
          data['is_substitution']!,
          _isSubstitutionMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicineDoseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineDoseRow(
      startKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_kind'],
      ),
      startLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_local_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      startBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_bucket'],
      ),
      startTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_tz_id'],
      ),
      startUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_min'],
      ),
      startSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sort_utc_ms'],
      ),
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      isSubstitution: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_substitution'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MedicineDosesTable createAlias(String alias) {
    return $MedicineDosesTable(attachedDatabase, alias);
  }
}

class MedicineDoseRow extends DataClass implements Insertable<MedicineDoseRow> {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? startKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? startLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? startMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? startBucket;

  /// The IANA zone the time was recorded in.
  final String? startTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? startUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? startSortUtcMs;

  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// True when a substitute was taken (D-23).
  final bool isSubstitution;

  /// Free-text notes.
  final String? notes;
  const MedicineDoseRow({
    this.startKind,
    this.startLocalDate,
    this.startMinute,
    this.startBucket,
    this.startTzId,
    this.startUtcOffsetMin,
    this.startSortUtcMs,
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    required this.isSubstitution,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(startKind);
    }
    if (!nullToAbsent || startLocalDate != null) {
      map['start_local_date'] = Variable<String>(startLocalDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || startBucket != null) {
      map['start_bucket'] = Variable<String>(startBucket);
    }
    if (!nullToAbsent || startTzId != null) {
      map['start_tz_id'] = Variable<String>(startTzId);
    }
    if (!nullToAbsent || startUtcOffsetMin != null) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin);
    }
    if (!nullToAbsent || startSortUtcMs != null) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs);
    }
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['is_substitution'] = Variable<bool>(isSubstitution);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MedicineDosesCompanion toCompanion(bool nullToAbsent) {
    return MedicineDosesCompanion(
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startLocalDate: startLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startLocalDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      startBucket: startBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(startBucket),
      startTzId: startTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(startTzId),
      startUtcOffsetMin: startUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtcOffsetMin),
      startSortUtcMs: startSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startSortUtcMs),
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      isSubstitution: Value(isSubstitution),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MedicineDoseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineDoseRow(
      startKind: serializer.fromJson<String?>(json['startKind']),
      startLocalDate: serializer.fromJson<String?>(json['startLocalDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      startBucket: serializer.fromJson<String?>(json['startBucket']),
      startTzId: serializer.fromJson<String?>(json['startTzId']),
      startUtcOffsetMin: serializer.fromJson<int?>(json['startUtcOffsetMin']),
      startSortUtcMs: serializer.fromJson<int?>(json['startSortUtcMs']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      isSubstitution: serializer.fromJson<bool>(json['isSubstitution']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startKind': serializer.toJson<String?>(startKind),
      'startLocalDate': serializer.toJson<String?>(startLocalDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'startBucket': serializer.toJson<String?>(startBucket),
      'startTzId': serializer.toJson<String?>(startTzId),
      'startUtcOffsetMin': serializer.toJson<int?>(startUtcOffsetMin),
      'startSortUtcMs': serializer.toJson<int?>(startSortUtcMs),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'isSubstitution': serializer.toJson<bool>(isSubstitution),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MedicineDoseRow copyWith({
    Value<String?> startKind = const Value.absent(),
    Value<String?> startLocalDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<String?> startBucket = const Value.absent(),
    Value<String?> startTzId = const Value.absent(),
    Value<int?> startUtcOffsetMin = const Value.absent(),
    Value<int?> startSortUtcMs = const Value.absent(),
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    bool? isSubstitution,
    Value<String?> notes = const Value.absent(),
  }) => MedicineDoseRow(
    startKind: startKind.present ? startKind.value : this.startKind,
    startLocalDate: startLocalDate.present
        ? startLocalDate.value
        : this.startLocalDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    startBucket: startBucket.present ? startBucket.value : this.startBucket,
    startTzId: startTzId.present ? startTzId.value : this.startTzId,
    startUtcOffsetMin: startUtcOffsetMin.present
        ? startUtcOffsetMin.value
        : this.startUtcOffsetMin,
    startSortUtcMs: startSortUtcMs.present
        ? startSortUtcMs.value
        : this.startSortUtcMs,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    isSubstitution: isSubstitution ?? this.isSubstitution,
    notes: notes.present ? notes.value : this.notes,
  );
  MedicineDoseRow copyWithCompanion(MedicineDosesCompanion data) {
    return MedicineDoseRow(
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startLocalDate: data.startLocalDate.present
          ? data.startLocalDate.value
          : this.startLocalDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      startBucket: data.startBucket.present
          ? data.startBucket.value
          : this.startBucket,
      startTzId: data.startTzId.present ? data.startTzId.value : this.startTzId,
      startUtcOffsetMin: data.startUtcOffsetMin.present
          ? data.startUtcOffsetMin.value
          : this.startUtcOffsetMin,
      startSortUtcMs: data.startSortUtcMs.present
          ? data.startSortUtcMs.value
          : this.startSortUtcMs,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      isSubstitution: data.isSubstitution.present
          ? data.isSubstitution.value
          : this.isSubstitution,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineDoseRow(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('isSubstitution: $isSubstitution, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    isSubstitution,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineDoseRow &&
          other.startKind == this.startKind &&
          other.startLocalDate == this.startLocalDate &&
          other.startMinute == this.startMinute &&
          other.startBucket == this.startBucket &&
          other.startTzId == this.startTzId &&
          other.startUtcOffsetMin == this.startUtcOffsetMin &&
          other.startSortUtcMs == this.startSortUtcMs &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.isSubstitution == this.isSubstitution &&
          other.notes == this.notes);
}

class MedicineDosesCompanion extends UpdateCompanion<MedicineDoseRow> {
  final Value<String?> startKind;
  final Value<String?> startLocalDate;
  final Value<int?> startMinute;
  final Value<String?> startBucket;
  final Value<String?> startTzId;
  final Value<int?> startUtcOffsetMin;
  final Value<int?> startSortUtcMs;
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<bool> isSubstitution;
  final Value<String?> notes;
  final Value<int> rowid;
  const MedicineDosesCompanion({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.isSubstitution = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicineDosesCompanion.insert({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    this.isSubstitution = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId);
  static Insertable<MedicineDoseRow> custom({
    Expression<String>? startKind,
    Expression<String>? startLocalDate,
    Expression<int>? startMinute,
    Expression<String>? startBucket,
    Expression<String>? startTzId,
    Expression<int>? startUtcOffsetMin,
    Expression<int>? startSortUtcMs,
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<bool>? isSubstitution,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startKind != null) 'start_kind': startKind,
      if (startLocalDate != null) 'start_local_date': startLocalDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (startBucket != null) 'start_bucket': startBucket,
      if (startTzId != null) 'start_tz_id': startTzId,
      if (startUtcOffsetMin != null) 'start_utc_offset_min': startUtcOffsetMin,
      if (startSortUtcMs != null) 'start_sort_utc_ms': startSortUtcMs,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (isSubstitution != null) 'is_substitution': isSubstitution,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicineDosesCompanion copyWith({
    Value<String?>? startKind,
    Value<String?>? startLocalDate,
    Value<int?>? startMinute,
    Value<String?>? startBucket,
    Value<String?>? startTzId,
    Value<int?>? startUtcOffsetMin,
    Value<int?>? startSortUtcMs,
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<bool>? isSubstitution,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return MedicineDosesCompanion(
      startKind: startKind ?? this.startKind,
      startLocalDate: startLocalDate ?? this.startLocalDate,
      startMinute: startMinute ?? this.startMinute,
      startBucket: startBucket ?? this.startBucket,
      startTzId: startTzId ?? this.startTzId,
      startUtcOffsetMin: startUtcOffsetMin ?? this.startUtcOffsetMin,
      startSortUtcMs: startSortUtcMs ?? this.startSortUtcMs,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      isSubstitution: isSubstitution ?? this.isSubstitution,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startKind.present) {
      map['start_kind'] = Variable<String>(startKind.value);
    }
    if (startLocalDate.present) {
      map['start_local_date'] = Variable<String>(startLocalDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (startBucket.present) {
      map['start_bucket'] = Variable<String>(startBucket.value);
    }
    if (startTzId.present) {
      map['start_tz_id'] = Variable<String>(startTzId.value);
    }
    if (startUtcOffsetMin.present) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin.value);
    }
    if (startSortUtcMs.present) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (isSubstitution.present) {
      map['is_substitution'] = Variable<bool>(isSubstitution.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicineDosesCompanion(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('isSubstitution: $isSubstitution, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicineDoseItemsTable extends MedicineDoseItems
    with TableInfo<$MedicineDoseItemsTable, MedicineDoseItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicineDoseItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseIdMeta = const VerificationMeta('doseId');
  @override
  late final GeneratedColumn<String> doseId = GeneratedColumn<String>(
    'dose_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicine_doses (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _medicineNameSnapshotMeta =
      const VerificationMeta('medicineNameSnapshot');
  @override
  late final GeneratedColumn<String> medicineNameSnapshot =
      GeneratedColumn<String>(
        'medicine_name_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualFoodRelationMeta =
      const VerificationMeta('actualFoodRelation');
  @override
  late final GeneratedColumn<String> actualFoodRelation =
      GeneratedColumn<String>(
        'actual_food_relation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isSubstituteMeta = const VerificationMeta(
    'isSubstitute',
  );
  @override
  late final GeneratedColumn<bool> isSubstitute = GeneratedColumn<bool>(
    'is_substitute',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_substitute" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    doseId,
    medicineId,
    medicineNameSnapshot,
    amount,
    actualFoodRelation,
    isSubstitute,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicine_dose_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineDoseItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('dose_id')) {
      context.handle(
        _doseIdMeta,
        doseId.isAcceptableOrUnknown(data['dose_id']!, _doseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_doseIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    }
    if (data.containsKey('medicine_name_snapshot')) {
      context.handle(
        _medicineNameSnapshotMeta,
        medicineNameSnapshot.isAcceptableOrUnknown(
          data['medicine_name_snapshot']!,
          _medicineNameSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('actual_food_relation')) {
      context.handle(
        _actualFoodRelationMeta,
        actualFoodRelation.isAcceptableOrUnknown(
          data['actual_food_relation']!,
          _actualFoodRelationMeta,
        ),
      );
    }
    if (data.containsKey('is_substitute')) {
      context.handle(
        _isSubstituteMeta,
        isSubstitute.isAcceptableOrUnknown(
          data['is_substitute']!,
          _isSubstituteMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicineDoseItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineDoseItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      doseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      ),
      medicineNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_name_snapshot'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      ),
      actualFoodRelation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actual_food_relation'],
      ),
      isSubstitute: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_substitute'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $MedicineDoseItemsTable createAlias(String alias) {
    return $MedicineDoseItemsTable(attachedDatabase, alias);
  }
}

class MedicineDoseItemRow extends DataClass
    implements Insertable<MedicineDoseItemRow> {
  /// Random UUID v4.
  final String id;

  /// The dose.
  final String doseId;

  /// The medicine; NULL once the medicine is erased.
  final String? medicineId;

  /// Name and strength at save time; NULL = no medicine was picked for this
  /// item (`05` §2.5, v2).
  final String? medicineNameSnapshot;

  /// Amount taken.
  final String? amount;

  /// The food relation the user says applied (PD-28).
  final String? actualFoodRelation;

  /// True when this item is a substitute.
  final bool isSubstitute;

  /// Order in the dose.
  final int sortOrder;
  const MedicineDoseItemRow({
    required this.id,
    required this.doseId,
    this.medicineId,
    this.medicineNameSnapshot,
    this.amount,
    this.actualFoodRelation,
    required this.isSubstitute,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['dose_id'] = Variable<String>(doseId);
    if (!nullToAbsent || medicineId != null) {
      map['medicine_id'] = Variable<String>(medicineId);
    }
    if (!nullToAbsent || medicineNameSnapshot != null) {
      map['medicine_name_snapshot'] = Variable<String>(medicineNameSnapshot);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<String>(amount);
    }
    if (!nullToAbsent || actualFoodRelation != null) {
      map['actual_food_relation'] = Variable<String>(actualFoodRelation);
    }
    map['is_substitute'] = Variable<bool>(isSubstitute);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  MedicineDoseItemsCompanion toCompanion(bool nullToAbsent) {
    return MedicineDoseItemsCompanion(
      id: Value(id),
      doseId: Value(doseId),
      medicineId: medicineId == null && nullToAbsent
          ? const Value.absent()
          : Value(medicineId),
      medicineNameSnapshot: medicineNameSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(medicineNameSnapshot),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      actualFoodRelation: actualFoodRelation == null && nullToAbsent
          ? const Value.absent()
          : Value(actualFoodRelation),
      isSubstitute: Value(isSubstitute),
      sortOrder: Value(sortOrder),
    );
  }

  factory MedicineDoseItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineDoseItemRow(
      id: serializer.fromJson<String>(json['id']),
      doseId: serializer.fromJson<String>(json['doseId']),
      medicineId: serializer.fromJson<String?>(json['medicineId']),
      medicineNameSnapshot: serializer.fromJson<String?>(
        json['medicineNameSnapshot'],
      ),
      amount: serializer.fromJson<String?>(json['amount']),
      actualFoodRelation: serializer.fromJson<String?>(
        json['actualFoodRelation'],
      ),
      isSubstitute: serializer.fromJson<bool>(json['isSubstitute']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'doseId': serializer.toJson<String>(doseId),
      'medicineId': serializer.toJson<String?>(medicineId),
      'medicineNameSnapshot': serializer.toJson<String?>(medicineNameSnapshot),
      'amount': serializer.toJson<String?>(amount),
      'actualFoodRelation': serializer.toJson<String?>(actualFoodRelation),
      'isSubstitute': serializer.toJson<bool>(isSubstitute),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  MedicineDoseItemRow copyWith({
    String? id,
    String? doseId,
    Value<String?> medicineId = const Value.absent(),
    Value<String?> medicineNameSnapshot = const Value.absent(),
    Value<String?> amount = const Value.absent(),
    Value<String?> actualFoodRelation = const Value.absent(),
    bool? isSubstitute,
    int? sortOrder,
  }) => MedicineDoseItemRow(
    id: id ?? this.id,
    doseId: doseId ?? this.doseId,
    medicineId: medicineId.present ? medicineId.value : this.medicineId,
    medicineNameSnapshot: medicineNameSnapshot.present
        ? medicineNameSnapshot.value
        : this.medicineNameSnapshot,
    amount: amount.present ? amount.value : this.amount,
    actualFoodRelation: actualFoodRelation.present
        ? actualFoodRelation.value
        : this.actualFoodRelation,
    isSubstitute: isSubstitute ?? this.isSubstitute,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  MedicineDoseItemRow copyWithCompanion(MedicineDoseItemsCompanion data) {
    return MedicineDoseItemRow(
      id: data.id.present ? data.id.value : this.id,
      doseId: data.doseId.present ? data.doseId.value : this.doseId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      medicineNameSnapshot: data.medicineNameSnapshot.present
          ? data.medicineNameSnapshot.value
          : this.medicineNameSnapshot,
      amount: data.amount.present ? data.amount.value : this.amount,
      actualFoodRelation: data.actualFoodRelation.present
          ? data.actualFoodRelation.value
          : this.actualFoodRelation,
      isSubstitute: data.isSubstitute.present
          ? data.isSubstitute.value
          : this.isSubstitute,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineDoseItemRow(')
          ..write('id: $id, ')
          ..write('doseId: $doseId, ')
          ..write('medicineId: $medicineId, ')
          ..write('medicineNameSnapshot: $medicineNameSnapshot, ')
          ..write('amount: $amount, ')
          ..write('actualFoodRelation: $actualFoodRelation, ')
          ..write('isSubstitute: $isSubstitute, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    doseId,
    medicineId,
    medicineNameSnapshot,
    amount,
    actualFoodRelation,
    isSubstitute,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineDoseItemRow &&
          other.id == this.id &&
          other.doseId == this.doseId &&
          other.medicineId == this.medicineId &&
          other.medicineNameSnapshot == this.medicineNameSnapshot &&
          other.amount == this.amount &&
          other.actualFoodRelation == this.actualFoodRelation &&
          other.isSubstitute == this.isSubstitute &&
          other.sortOrder == this.sortOrder);
}

class MedicineDoseItemsCompanion extends UpdateCompanion<MedicineDoseItemRow> {
  final Value<String> id;
  final Value<String> doseId;
  final Value<String?> medicineId;
  final Value<String?> medicineNameSnapshot;
  final Value<String?> amount;
  final Value<String?> actualFoodRelation;
  final Value<bool> isSubstitute;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const MedicineDoseItemsCompanion({
    this.id = const Value.absent(),
    this.doseId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.medicineNameSnapshot = const Value.absent(),
    this.amount = const Value.absent(),
    this.actualFoodRelation = const Value.absent(),
    this.isSubstitute = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicineDoseItemsCompanion.insert({
    required String id,
    required String doseId,
    this.medicineId = const Value.absent(),
    this.medicineNameSnapshot = const Value.absent(),
    this.amount = const Value.absent(),
    this.actualFoodRelation = const Value.absent(),
    this.isSubstitute = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       doseId = Value(doseId);
  static Insertable<MedicineDoseItemRow> custom({
    Expression<String>? id,
    Expression<String>? doseId,
    Expression<String>? medicineId,
    Expression<String>? medicineNameSnapshot,
    Expression<String>? amount,
    Expression<String>? actualFoodRelation,
    Expression<bool>? isSubstitute,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (doseId != null) 'dose_id': doseId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (medicineNameSnapshot != null)
        'medicine_name_snapshot': medicineNameSnapshot,
      if (amount != null) 'amount': amount,
      if (actualFoodRelation != null)
        'actual_food_relation': actualFoodRelation,
      if (isSubstitute != null) 'is_substitute': isSubstitute,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicineDoseItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? doseId,
    Value<String?>? medicineId,
    Value<String?>? medicineNameSnapshot,
    Value<String?>? amount,
    Value<String?>? actualFoodRelation,
    Value<bool>? isSubstitute,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return MedicineDoseItemsCompanion(
      id: id ?? this.id,
      doseId: doseId ?? this.doseId,
      medicineId: medicineId ?? this.medicineId,
      medicineNameSnapshot: medicineNameSnapshot ?? this.medicineNameSnapshot,
      amount: amount ?? this.amount,
      actualFoodRelation: actualFoodRelation ?? this.actualFoodRelation,
      isSubstitute: isSubstitute ?? this.isSubstitute,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (doseId.present) {
      map['dose_id'] = Variable<String>(doseId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (medicineNameSnapshot.present) {
      map['medicine_name_snapshot'] = Variable<String>(
        medicineNameSnapshot.value,
      );
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (actualFoodRelation.present) {
      map['actual_food_relation'] = Variable<String>(actualFoodRelation.value);
    }
    if (isSubstitute.present) {
      map['is_substitute'] = Variable<bool>(isSubstitute.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicineDoseItemsCompanion(')
          ..write('id: $id, ')
          ..write('doseId: $doseId, ')
          ..write('medicineId: $medicineId, ')
          ..write('medicineNameSnapshot: $medicineNameSnapshot, ')
          ..write('amount: $amount, ')
          ..write('actualFoodRelation: $actualFoodRelation, ')
          ..write('isSubstitute: $isSubstitute, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicineDoseItemReplacedTable extends MedicineDoseItemReplaced
    with
        TableInfo<$MedicineDoseItemReplacedTable, MedicineDoseItemReplacedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicineDoseItemReplacedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicine_dose_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _medicineNameSnapshotMeta =
      const VerificationMeta('medicineNameSnapshot');
  @override
  late final GeneratedColumn<String> medicineNameSnapshot =
      GeneratedColumn<String>(
        'medicine_name_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    medicineId,
    medicineNameSnapshot,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicine_dose_item_replaced';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineDoseItemReplacedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    }
    if (data.containsKey('medicine_name_snapshot')) {
      context.handle(
        _medicineNameSnapshotMeta,
        medicineNameSnapshot.isAcceptableOrUnknown(
          data['medicine_name_snapshot']!,
          _medicineNameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicineNameSnapshotMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicineDoseItemReplacedRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineDoseItemReplacedRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      ),
      medicineNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_name_snapshot'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $MedicineDoseItemReplacedTable createAlias(String alias) {
    return $MedicineDoseItemReplacedTable(attachedDatabase, alias);
  }
}

class MedicineDoseItemReplacedRow extends DataClass
    implements Insertable<MedicineDoseItemReplacedRow> {
  /// Random UUID v4.
  final String id;

  /// The dose item.
  final String itemId;

  /// The replaced medicine; NULL once it is erased.
  final String? medicineId;

  /// Name and strength at save time.
  final String medicineNameSnapshot;

  /// Order in the item's list.
  final int sortOrder;
  const MedicineDoseItemReplacedRow({
    required this.id,
    required this.itemId,
    this.medicineId,
    required this.medicineNameSnapshot,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    if (!nullToAbsent || medicineId != null) {
      map['medicine_id'] = Variable<String>(medicineId);
    }
    map['medicine_name_snapshot'] = Variable<String>(medicineNameSnapshot);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  MedicineDoseItemReplacedCompanion toCompanion(bool nullToAbsent) {
    return MedicineDoseItemReplacedCompanion(
      id: Value(id),
      itemId: Value(itemId),
      medicineId: medicineId == null && nullToAbsent
          ? const Value.absent()
          : Value(medicineId),
      medicineNameSnapshot: Value(medicineNameSnapshot),
      sortOrder: Value(sortOrder),
    );
  }

  factory MedicineDoseItemReplacedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineDoseItemReplacedRow(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      medicineId: serializer.fromJson<String?>(json['medicineId']),
      medicineNameSnapshot: serializer.fromJson<String>(
        json['medicineNameSnapshot'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'medicineId': serializer.toJson<String?>(medicineId),
      'medicineNameSnapshot': serializer.toJson<String>(medicineNameSnapshot),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  MedicineDoseItemReplacedRow copyWith({
    String? id,
    String? itemId,
    Value<String?> medicineId = const Value.absent(),
    String? medicineNameSnapshot,
    int? sortOrder,
  }) => MedicineDoseItemReplacedRow(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    medicineId: medicineId.present ? medicineId.value : this.medicineId,
    medicineNameSnapshot: medicineNameSnapshot ?? this.medicineNameSnapshot,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  MedicineDoseItemReplacedRow copyWithCompanion(
    MedicineDoseItemReplacedCompanion data,
  ) {
    return MedicineDoseItemReplacedRow(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      medicineNameSnapshot: data.medicineNameSnapshot.present
          ? data.medicineNameSnapshot.value
          : this.medicineNameSnapshot,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineDoseItemReplacedRow(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('medicineId: $medicineId, ')
          ..write('medicineNameSnapshot: $medicineNameSnapshot, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, itemId, medicineId, medicineNameSnapshot, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineDoseItemReplacedRow &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.medicineId == this.medicineId &&
          other.medicineNameSnapshot == this.medicineNameSnapshot &&
          other.sortOrder == this.sortOrder);
}

class MedicineDoseItemReplacedCompanion
    extends UpdateCompanion<MedicineDoseItemReplacedRow> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String?> medicineId;
  final Value<String> medicineNameSnapshot;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const MedicineDoseItemReplacedCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.medicineNameSnapshot = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicineDoseItemReplacedCompanion.insert({
    required String id,
    required String itemId,
    this.medicineId = const Value.absent(),
    required String medicineNameSnapshot,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       medicineNameSnapshot = Value(medicineNameSnapshot);
  static Insertable<MedicineDoseItemReplacedRow> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? medicineId,
    Expression<String>? medicineNameSnapshot,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (medicineNameSnapshot != null)
        'medicine_name_snapshot': medicineNameSnapshot,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicineDoseItemReplacedCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String?>? medicineId,
    Value<String>? medicineNameSnapshot,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return MedicineDoseItemReplacedCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      medicineId: medicineId ?? this.medicineId,
      medicineNameSnapshot: medicineNameSnapshot ?? this.medicineNameSnapshot,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (medicineNameSnapshot.present) {
      map['medicine_name_snapshot'] = Variable<String>(
        medicineNameSnapshot.value,
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicineDoseItemReplacedCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('medicineId: $medicineId, ')
          ..write('medicineNameSnapshot: $medicineNameSnapshot, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodEntriesTable extends FoodEntries
    with TableInfo<$FoodEntriesTable, FoodEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startKindMeta = const VerificationMeta(
    'startKind',
  );
  @override
  late final GeneratedColumn<String> startKind = GeneratedColumn<String>(
    'start_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLocalDateMeta = const VerificationMeta(
    'startLocalDate',
  );
  @override
  late final GeneratedColumn<String> startLocalDate = GeneratedColumn<String>(
    'start_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startBucketMeta = const VerificationMeta(
    'startBucket',
  );
  @override
  late final GeneratedColumn<String> startBucket = GeneratedColumn<String>(
    'start_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTzIdMeta = const VerificationMeta(
    'startTzId',
  );
  @override
  late final GeneratedColumn<String> startTzId = GeneratedColumn<String>(
    'start_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcOffsetMinMeta = const VerificationMeta(
    'startUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> startUtcOffsetMin = GeneratedColumn<int>(
    'start_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSortUtcMsMeta = const VerificationMeta(
    'startSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> startSortUtcMs = GeneratedColumn<int>(
    'start_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endKindMeta = const VerificationMeta(
    'endKind',
  );
  @override
  late final GeneratedColumn<String> endKind = GeneratedColumn<String>(
    'end_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endLocalDateMeta = const VerificationMeta(
    'endLocalDate',
  );
  @override
  late final GeneratedColumn<String> endLocalDate = GeneratedColumn<String>(
    'end_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endBucketMeta = const VerificationMeta(
    'endBucket',
  );
  @override
  late final GeneratedColumn<String> endBucket = GeneratedColumn<String>(
    'end_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTzIdMeta = const VerificationMeta(
    'endTzId',
  );
  @override
  late final GeneratedColumn<String> endTzId = GeneratedColumn<String>(
    'end_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcOffsetMinMeta = const VerificationMeta(
    'endUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> endUtcOffsetMin = GeneratedColumn<int>(
    'end_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endSortUtcMsMeta = const VerificationMeta(
    'endSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> endSortUtcMs = GeneratedColumn<int>(
    'end_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    description,
    category,
    quantity,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_kind')) {
      context.handle(
        _startKindMeta,
        startKind.isAcceptableOrUnknown(data['start_kind']!, _startKindMeta),
      );
    }
    if (data.containsKey('start_local_date')) {
      context.handle(
        _startLocalDateMeta,
        startLocalDate.isAcceptableOrUnknown(
          data['start_local_date']!,
          _startLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('start_bucket')) {
      context.handle(
        _startBucketMeta,
        startBucket.isAcceptableOrUnknown(
          data['start_bucket']!,
          _startBucketMeta,
        ),
      );
    }
    if (data.containsKey('start_tz_id')) {
      context.handle(
        _startTzIdMeta,
        startTzId.isAcceptableOrUnknown(data['start_tz_id']!, _startTzIdMeta),
      );
    }
    if (data.containsKey('start_utc_offset_min')) {
      context.handle(
        _startUtcOffsetMinMeta,
        startUtcOffsetMin.isAcceptableOrUnknown(
          data['start_utc_offset_min']!,
          _startUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('start_sort_utc_ms')) {
      context.handle(
        _startSortUtcMsMeta,
        startSortUtcMs.isAcceptableOrUnknown(
          data['start_sort_utc_ms']!,
          _startSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('end_kind')) {
      context.handle(
        _endKindMeta,
        endKind.isAcceptableOrUnknown(data['end_kind']!, _endKindMeta),
      );
    }
    if (data.containsKey('end_local_date')) {
      context.handle(
        _endLocalDateMeta,
        endLocalDate.isAcceptableOrUnknown(
          data['end_local_date']!,
          _endLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    }
    if (data.containsKey('end_bucket')) {
      context.handle(
        _endBucketMeta,
        endBucket.isAcceptableOrUnknown(data['end_bucket']!, _endBucketMeta),
      );
    }
    if (data.containsKey('end_tz_id')) {
      context.handle(
        _endTzIdMeta,
        endTzId.isAcceptableOrUnknown(data['end_tz_id']!, _endTzIdMeta),
      );
    }
    if (data.containsKey('end_utc_offset_min')) {
      context.handle(
        _endUtcOffsetMinMeta,
        endUtcOffsetMin.isAcceptableOrUnknown(
          data['end_utc_offset_min']!,
          _endUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('end_sort_utc_ms')) {
      context.handle(
        _endSortUtcMsMeta,
        endSortUtcMs.isAcceptableOrUnknown(
          data['end_sort_utc_ms']!,
          _endSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodEntryRow(
      startKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_kind'],
      ),
      startLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_local_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      startBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_bucket'],
      ),
      startTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_tz_id'],
      ),
      startUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_min'],
      ),
      startSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sort_utc_ms'],
      ),
      endKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_kind'],
      ),
      endLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_local_date'],
      ),
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      ),
      endBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_bucket'],
      ),
      endTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_tz_id'],
      ),
      endUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_min'],
      ),
      endSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_sort_utc_ms'],
      ),
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $FoodEntriesTable createAlias(String alias) {
    return $FoodEntriesTable(attachedDatabase, alias);
  }
}

class FoodEntryRow extends DataClass implements Insertable<FoodEntryRow> {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? startKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? startLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? startMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? startBucket;

  /// The IANA zone the time was recorded in.
  final String? startTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? startUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? startSortUtcMs;

  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? endKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? endLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? endMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? endBucket;

  /// The IANA zone the time was recorded in.
  final String? endTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? endUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? endSortUtcMs;

  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// What was eaten or drunk, up to 500 characters.
  final String? description;

  /// `meal` | `snack` | `drink` | `water`.
  final String? category;

  /// Quantity, up to 60 characters.
  final String? quantity;

  /// Free-text notes.
  final String? notes;
  const FoodEntryRow({
    this.startKind,
    this.startLocalDate,
    this.startMinute,
    this.startBucket,
    this.startTzId,
    this.startUtcOffsetMin,
    this.startSortUtcMs,
    this.endKind,
    this.endLocalDate,
    this.endMinute,
    this.endBucket,
    this.endTzId,
    this.endUtcOffsetMin,
    this.endSortUtcMs,
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    this.description,
    this.category,
    this.quantity,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(startKind);
    }
    if (!nullToAbsent || startLocalDate != null) {
      map['start_local_date'] = Variable<String>(startLocalDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || startBucket != null) {
      map['start_bucket'] = Variable<String>(startBucket);
    }
    if (!nullToAbsent || startTzId != null) {
      map['start_tz_id'] = Variable<String>(startTzId);
    }
    if (!nullToAbsent || startUtcOffsetMin != null) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin);
    }
    if (!nullToAbsent || startSortUtcMs != null) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs);
    }
    if (!nullToAbsent || endKind != null) {
      map['end_kind'] = Variable<String>(endKind);
    }
    if (!nullToAbsent || endLocalDate != null) {
      map['end_local_date'] = Variable<String>(endLocalDate);
    }
    if (!nullToAbsent || endMinute != null) {
      map['end_minute'] = Variable<int>(endMinute);
    }
    if (!nullToAbsent || endBucket != null) {
      map['end_bucket'] = Variable<String>(endBucket);
    }
    if (!nullToAbsent || endTzId != null) {
      map['end_tz_id'] = Variable<String>(endTzId);
    }
    if (!nullToAbsent || endUtcOffsetMin != null) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin);
    }
    if (!nullToAbsent || endSortUtcMs != null) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs);
    }
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<String>(quantity);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  FoodEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodEntriesCompanion(
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startLocalDate: startLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startLocalDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      startBucket: startBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(startBucket),
      startTzId: startTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(startTzId),
      startUtcOffsetMin: startUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtcOffsetMin),
      startSortUtcMs: startSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startSortUtcMs),
      endKind: endKind == null && nullToAbsent
          ? const Value.absent()
          : Value(endKind),
      endLocalDate: endLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endLocalDate),
      endMinute: endMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(endMinute),
      endBucket: endBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(endBucket),
      endTzId: endTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(endTzId),
      endUtcOffsetMin: endUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtcOffsetMin),
      endSortUtcMs: endSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endSortUtcMs),
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory FoodEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodEntryRow(
      startKind: serializer.fromJson<String?>(json['startKind']),
      startLocalDate: serializer.fromJson<String?>(json['startLocalDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      startBucket: serializer.fromJson<String?>(json['startBucket']),
      startTzId: serializer.fromJson<String?>(json['startTzId']),
      startUtcOffsetMin: serializer.fromJson<int?>(json['startUtcOffsetMin']),
      startSortUtcMs: serializer.fromJson<int?>(json['startSortUtcMs']),
      endKind: serializer.fromJson<String?>(json['endKind']),
      endLocalDate: serializer.fromJson<String?>(json['endLocalDate']),
      endMinute: serializer.fromJson<int?>(json['endMinute']),
      endBucket: serializer.fromJson<String?>(json['endBucket']),
      endTzId: serializer.fromJson<String?>(json['endTzId']),
      endUtcOffsetMin: serializer.fromJson<int?>(json['endUtcOffsetMin']),
      endSortUtcMs: serializer.fromJson<int?>(json['endSortUtcMs']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      description: serializer.fromJson<String?>(json['description']),
      category: serializer.fromJson<String?>(json['category']),
      quantity: serializer.fromJson<String?>(json['quantity']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startKind': serializer.toJson<String?>(startKind),
      'startLocalDate': serializer.toJson<String?>(startLocalDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'startBucket': serializer.toJson<String?>(startBucket),
      'startTzId': serializer.toJson<String?>(startTzId),
      'startUtcOffsetMin': serializer.toJson<int?>(startUtcOffsetMin),
      'startSortUtcMs': serializer.toJson<int?>(startSortUtcMs),
      'endKind': serializer.toJson<String?>(endKind),
      'endLocalDate': serializer.toJson<String?>(endLocalDate),
      'endMinute': serializer.toJson<int?>(endMinute),
      'endBucket': serializer.toJson<String?>(endBucket),
      'endTzId': serializer.toJson<String?>(endTzId),
      'endUtcOffsetMin': serializer.toJson<int?>(endUtcOffsetMin),
      'endSortUtcMs': serializer.toJson<int?>(endSortUtcMs),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String?>(category),
      'quantity': serializer.toJson<String?>(quantity),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  FoodEntryRow copyWith({
    Value<String?> startKind = const Value.absent(),
    Value<String?> startLocalDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<String?> startBucket = const Value.absent(),
    Value<String?> startTzId = const Value.absent(),
    Value<int?> startUtcOffsetMin = const Value.absent(),
    Value<int?> startSortUtcMs = const Value.absent(),
    Value<String?> endKind = const Value.absent(),
    Value<String?> endLocalDate = const Value.absent(),
    Value<int?> endMinute = const Value.absent(),
    Value<String?> endBucket = const Value.absent(),
    Value<String?> endTzId = const Value.absent(),
    Value<int?> endUtcOffsetMin = const Value.absent(),
    Value<int?> endSortUtcMs = const Value.absent(),
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    Value<String?> description = const Value.absent(),
    Value<String?> category = const Value.absent(),
    Value<String?> quantity = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => FoodEntryRow(
    startKind: startKind.present ? startKind.value : this.startKind,
    startLocalDate: startLocalDate.present
        ? startLocalDate.value
        : this.startLocalDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    startBucket: startBucket.present ? startBucket.value : this.startBucket,
    startTzId: startTzId.present ? startTzId.value : this.startTzId,
    startUtcOffsetMin: startUtcOffsetMin.present
        ? startUtcOffsetMin.value
        : this.startUtcOffsetMin,
    startSortUtcMs: startSortUtcMs.present
        ? startSortUtcMs.value
        : this.startSortUtcMs,
    endKind: endKind.present ? endKind.value : this.endKind,
    endLocalDate: endLocalDate.present ? endLocalDate.value : this.endLocalDate,
    endMinute: endMinute.present ? endMinute.value : this.endMinute,
    endBucket: endBucket.present ? endBucket.value : this.endBucket,
    endTzId: endTzId.present ? endTzId.value : this.endTzId,
    endUtcOffsetMin: endUtcOffsetMin.present
        ? endUtcOffsetMin.value
        : this.endUtcOffsetMin,
    endSortUtcMs: endSortUtcMs.present ? endSortUtcMs.value : this.endSortUtcMs,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    description: description.present ? description.value : this.description,
    category: category.present ? category.value : this.category,
    quantity: quantity.present ? quantity.value : this.quantity,
    notes: notes.present ? notes.value : this.notes,
  );
  FoodEntryRow copyWithCompanion(FoodEntriesCompanion data) {
    return FoodEntryRow(
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startLocalDate: data.startLocalDate.present
          ? data.startLocalDate.value
          : this.startLocalDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      startBucket: data.startBucket.present
          ? data.startBucket.value
          : this.startBucket,
      startTzId: data.startTzId.present ? data.startTzId.value : this.startTzId,
      startUtcOffsetMin: data.startUtcOffsetMin.present
          ? data.startUtcOffsetMin.value
          : this.startUtcOffsetMin,
      startSortUtcMs: data.startSortUtcMs.present
          ? data.startSortUtcMs.value
          : this.startSortUtcMs,
      endKind: data.endKind.present ? data.endKind.value : this.endKind,
      endLocalDate: data.endLocalDate.present
          ? data.endLocalDate.value
          : this.endLocalDate,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      endBucket: data.endBucket.present ? data.endBucket.value : this.endBucket,
      endTzId: data.endTzId.present ? data.endTzId.value : this.endTzId,
      endUtcOffsetMin: data.endUtcOffsetMin.present
          ? data.endUtcOffsetMin.value
          : this.endUtcOffsetMin,
      endSortUtcMs: data.endSortUtcMs.present
          ? data.endSortUtcMs.value
          : this.endSortUtcMs,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntryRow(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    description,
    category,
    quantity,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodEntryRow &&
          other.startKind == this.startKind &&
          other.startLocalDate == this.startLocalDate &&
          other.startMinute == this.startMinute &&
          other.startBucket == this.startBucket &&
          other.startTzId == this.startTzId &&
          other.startUtcOffsetMin == this.startUtcOffsetMin &&
          other.startSortUtcMs == this.startSortUtcMs &&
          other.endKind == this.endKind &&
          other.endLocalDate == this.endLocalDate &&
          other.endMinute == this.endMinute &&
          other.endBucket == this.endBucket &&
          other.endTzId == this.endTzId &&
          other.endUtcOffsetMin == this.endUtcOffsetMin &&
          other.endSortUtcMs == this.endSortUtcMs &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.description == this.description &&
          other.category == this.category &&
          other.quantity == this.quantity &&
          other.notes == this.notes);
}

class FoodEntriesCompanion extends UpdateCompanion<FoodEntryRow> {
  final Value<String?> startKind;
  final Value<String?> startLocalDate;
  final Value<int?> startMinute;
  final Value<String?> startBucket;
  final Value<String?> startTzId;
  final Value<int?> startUtcOffsetMin;
  final Value<int?> startSortUtcMs;
  final Value<String?> endKind;
  final Value<String?> endLocalDate;
  final Value<int?> endMinute;
  final Value<String?> endBucket;
  final Value<String?> endTzId;
  final Value<int?> endUtcOffsetMin;
  final Value<int?> endSortUtcMs;
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> description;
  final Value<String?> category;
  final Value<String?> quantity;
  final Value<String?> notes;
  final Value<int> rowid;
  const FoodEntriesCompanion({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.quantity = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodEntriesCompanion.insert({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.quantity = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId);
  static Insertable<FoodEntryRow> custom({
    Expression<String>? startKind,
    Expression<String>? startLocalDate,
    Expression<int>? startMinute,
    Expression<String>? startBucket,
    Expression<String>? startTzId,
    Expression<int>? startUtcOffsetMin,
    Expression<int>? startSortUtcMs,
    Expression<String>? endKind,
    Expression<String>? endLocalDate,
    Expression<int>? endMinute,
    Expression<String>? endBucket,
    Expression<String>? endTzId,
    Expression<int>? endUtcOffsetMin,
    Expression<int>? endSortUtcMs,
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? quantity,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startKind != null) 'start_kind': startKind,
      if (startLocalDate != null) 'start_local_date': startLocalDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (startBucket != null) 'start_bucket': startBucket,
      if (startTzId != null) 'start_tz_id': startTzId,
      if (startUtcOffsetMin != null) 'start_utc_offset_min': startUtcOffsetMin,
      if (startSortUtcMs != null) 'start_sort_utc_ms': startSortUtcMs,
      if (endKind != null) 'end_kind': endKind,
      if (endLocalDate != null) 'end_local_date': endLocalDate,
      if (endMinute != null) 'end_minute': endMinute,
      if (endBucket != null) 'end_bucket': endBucket,
      if (endTzId != null) 'end_tz_id': endTzId,
      if (endUtcOffsetMin != null) 'end_utc_offset_min': endUtcOffsetMin,
      if (endSortUtcMs != null) 'end_sort_utc_ms': endSortUtcMs,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (quantity != null) 'quantity': quantity,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodEntriesCompanion copyWith({
    Value<String?>? startKind,
    Value<String?>? startLocalDate,
    Value<int?>? startMinute,
    Value<String?>? startBucket,
    Value<String?>? startTzId,
    Value<int?>? startUtcOffsetMin,
    Value<int?>? startSortUtcMs,
    Value<String?>? endKind,
    Value<String?>? endLocalDate,
    Value<int?>? endMinute,
    Value<String?>? endBucket,
    Value<String?>? endTzId,
    Value<int?>? endUtcOffsetMin,
    Value<int?>? endSortUtcMs,
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? description,
    Value<String?>? category,
    Value<String?>? quantity,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return FoodEntriesCompanion(
      startKind: startKind ?? this.startKind,
      startLocalDate: startLocalDate ?? this.startLocalDate,
      startMinute: startMinute ?? this.startMinute,
      startBucket: startBucket ?? this.startBucket,
      startTzId: startTzId ?? this.startTzId,
      startUtcOffsetMin: startUtcOffsetMin ?? this.startUtcOffsetMin,
      startSortUtcMs: startSortUtcMs ?? this.startSortUtcMs,
      endKind: endKind ?? this.endKind,
      endLocalDate: endLocalDate ?? this.endLocalDate,
      endMinute: endMinute ?? this.endMinute,
      endBucket: endBucket ?? this.endBucket,
      endTzId: endTzId ?? this.endTzId,
      endUtcOffsetMin: endUtcOffsetMin ?? this.endUtcOffsetMin,
      endSortUtcMs: endSortUtcMs ?? this.endSortUtcMs,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startKind.present) {
      map['start_kind'] = Variable<String>(startKind.value);
    }
    if (startLocalDate.present) {
      map['start_local_date'] = Variable<String>(startLocalDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (startBucket.present) {
      map['start_bucket'] = Variable<String>(startBucket.value);
    }
    if (startTzId.present) {
      map['start_tz_id'] = Variable<String>(startTzId.value);
    }
    if (startUtcOffsetMin.present) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin.value);
    }
    if (startSortUtcMs.present) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs.value);
    }
    if (endKind.present) {
      map['end_kind'] = Variable<String>(endKind.value);
    }
    if (endLocalDate.present) {
      map['end_local_date'] = Variable<String>(endLocalDate.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (endBucket.present) {
      map['end_bucket'] = Variable<String>(endBucket.value);
    }
    if (endTzId.present) {
      map['end_tz_id'] = Variable<String>(endTzId.value);
    }
    if (endUtcOffsetMin.present) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin.value);
    }
    if (endSortUtcMs.present) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntriesCompanion(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startKindMeta = const VerificationMeta(
    'startKind',
  );
  @override
  late final GeneratedColumn<String> startKind = GeneratedColumn<String>(
    'start_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLocalDateMeta = const VerificationMeta(
    'startLocalDate',
  );
  @override
  late final GeneratedColumn<String> startLocalDate = GeneratedColumn<String>(
    'start_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startBucketMeta = const VerificationMeta(
    'startBucket',
  );
  @override
  late final GeneratedColumn<String> startBucket = GeneratedColumn<String>(
    'start_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTzIdMeta = const VerificationMeta(
    'startTzId',
  );
  @override
  late final GeneratedColumn<String> startTzId = GeneratedColumn<String>(
    'start_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcOffsetMinMeta = const VerificationMeta(
    'startUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> startUtcOffsetMin = GeneratedColumn<int>(
    'start_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSortUtcMsMeta = const VerificationMeta(
    'startSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> startSortUtcMs = GeneratedColumn<int>(
    'start_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endKindMeta = const VerificationMeta(
    'endKind',
  );
  @override
  late final GeneratedColumn<String> endKind = GeneratedColumn<String>(
    'end_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endLocalDateMeta = const VerificationMeta(
    'endLocalDate',
  );
  @override
  late final GeneratedColumn<String> endLocalDate = GeneratedColumn<String>(
    'end_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endBucketMeta = const VerificationMeta(
    'endBucket',
  );
  @override
  late final GeneratedColumn<String> endBucket = GeneratedColumn<String>(
    'end_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTzIdMeta = const VerificationMeta(
    'endTzId',
  );
  @override
  late final GeneratedColumn<String> endTzId = GeneratedColumn<String>(
    'end_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcOffsetMinMeta = const VerificationMeta(
    'endUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> endUtcOffsetMin = GeneratedColumn<int>(
    'end_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endSortUtcMsMeta = const VerificationMeta(
    'endSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> endSortUtcMs = GeneratedColumn<int>(
    'end_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customNameNormMeta = const VerificationMeta(
    'customNameNorm',
  );
  @override
  late final GeneratedColumn<String> customNameNorm = GeneratedColumn<String>(
    'custom_name_norm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOngoingMeta = const VerificationMeta(
    'isOngoing',
  );
  @override
  late final GeneratedColumn<bool> isOngoing = GeneratedColumn<bool>(
    'is_ongoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ongoing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    activityType,
    customName,
    customNameNorm,
    isOngoing,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_kind')) {
      context.handle(
        _startKindMeta,
        startKind.isAcceptableOrUnknown(data['start_kind']!, _startKindMeta),
      );
    }
    if (data.containsKey('start_local_date')) {
      context.handle(
        _startLocalDateMeta,
        startLocalDate.isAcceptableOrUnknown(
          data['start_local_date']!,
          _startLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('start_bucket')) {
      context.handle(
        _startBucketMeta,
        startBucket.isAcceptableOrUnknown(
          data['start_bucket']!,
          _startBucketMeta,
        ),
      );
    }
    if (data.containsKey('start_tz_id')) {
      context.handle(
        _startTzIdMeta,
        startTzId.isAcceptableOrUnknown(data['start_tz_id']!, _startTzIdMeta),
      );
    }
    if (data.containsKey('start_utc_offset_min')) {
      context.handle(
        _startUtcOffsetMinMeta,
        startUtcOffsetMin.isAcceptableOrUnknown(
          data['start_utc_offset_min']!,
          _startUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('start_sort_utc_ms')) {
      context.handle(
        _startSortUtcMsMeta,
        startSortUtcMs.isAcceptableOrUnknown(
          data['start_sort_utc_ms']!,
          _startSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('end_kind')) {
      context.handle(
        _endKindMeta,
        endKind.isAcceptableOrUnknown(data['end_kind']!, _endKindMeta),
      );
    }
    if (data.containsKey('end_local_date')) {
      context.handle(
        _endLocalDateMeta,
        endLocalDate.isAcceptableOrUnknown(
          data['end_local_date']!,
          _endLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    }
    if (data.containsKey('end_bucket')) {
      context.handle(
        _endBucketMeta,
        endBucket.isAcceptableOrUnknown(data['end_bucket']!, _endBucketMeta),
      );
    }
    if (data.containsKey('end_tz_id')) {
      context.handle(
        _endTzIdMeta,
        endTzId.isAcceptableOrUnknown(data['end_tz_id']!, _endTzIdMeta),
      );
    }
    if (data.containsKey('end_utc_offset_min')) {
      context.handle(
        _endUtcOffsetMinMeta,
        endUtcOffsetMin.isAcceptableOrUnknown(
          data['end_utc_offset_min']!,
          _endUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('end_sort_utc_ms')) {
      context.handle(
        _endSortUtcMsMeta,
        endSortUtcMs.isAcceptableOrUnknown(
          data['end_sort_utc_ms']!,
          _endSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('custom_name_norm')) {
      context.handle(
        _customNameNormMeta,
        customNameNorm.isAcceptableOrUnknown(
          data['custom_name_norm']!,
          _customNameNormMeta,
        ),
      );
    }
    if (data.containsKey('is_ongoing')) {
      context.handle(
        _isOngoingMeta,
        isOngoing.isAcceptableOrUnknown(data['is_ongoing']!, _isOngoingMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      startKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_kind'],
      ),
      startLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_local_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      startBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_bucket'],
      ),
      startTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_tz_id'],
      ),
      startUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_min'],
      ),
      startSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sort_utc_ms'],
      ),
      endKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_kind'],
      ),
      endLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_local_date'],
      ),
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      ),
      endBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_bucket'],
      ),
      endTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_tz_id'],
      ),
      endUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_min'],
      ),
      endSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_sort_utc_ms'],
      ),
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      ),
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      customNameNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name_norm'],
      ),
      isOngoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ongoing'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? startKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? startLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? startMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? startBucket;

  /// The IANA zone the time was recorded in.
  final String? startTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? startUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? startSortUtcMs;

  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? endKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? endLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? endMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? endBucket;

  /// The IANA zone the time was recorded in.
  final String? endTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? endUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? endSortUtcMs;

  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// Preset type: wake_up, sleep, walk, … other.
  final String? activityType;

  /// Custom name (a label copy), meaningful when the type is `other`.
  final String? customName;

  /// Normalised custom name.
  final String? customNameNorm;

  /// True while a "Starting now" timer runs.
  final bool isOngoing;

  /// Free-text notes.
  final String? notes;
  const ActivityRow({
    this.startKind,
    this.startLocalDate,
    this.startMinute,
    this.startBucket,
    this.startTzId,
    this.startUtcOffsetMin,
    this.startSortUtcMs,
    this.endKind,
    this.endLocalDate,
    this.endMinute,
    this.endBucket,
    this.endTzId,
    this.endUtcOffsetMin,
    this.endSortUtcMs,
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    this.activityType,
    this.customName,
    this.customNameNorm,
    required this.isOngoing,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(startKind);
    }
    if (!nullToAbsent || startLocalDate != null) {
      map['start_local_date'] = Variable<String>(startLocalDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || startBucket != null) {
      map['start_bucket'] = Variable<String>(startBucket);
    }
    if (!nullToAbsent || startTzId != null) {
      map['start_tz_id'] = Variable<String>(startTzId);
    }
    if (!nullToAbsent || startUtcOffsetMin != null) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin);
    }
    if (!nullToAbsent || startSortUtcMs != null) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs);
    }
    if (!nullToAbsent || endKind != null) {
      map['end_kind'] = Variable<String>(endKind);
    }
    if (!nullToAbsent || endLocalDate != null) {
      map['end_local_date'] = Variable<String>(endLocalDate);
    }
    if (!nullToAbsent || endMinute != null) {
      map['end_minute'] = Variable<int>(endMinute);
    }
    if (!nullToAbsent || endBucket != null) {
      map['end_bucket'] = Variable<String>(endBucket);
    }
    if (!nullToAbsent || endTzId != null) {
      map['end_tz_id'] = Variable<String>(endTzId);
    }
    if (!nullToAbsent || endUtcOffsetMin != null) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin);
    }
    if (!nullToAbsent || endSortUtcMs != null) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs);
    }
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || activityType != null) {
      map['activity_type'] = Variable<String>(activityType);
    }
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    if (!nullToAbsent || customNameNorm != null) {
      map['custom_name_norm'] = Variable<String>(customNameNorm);
    }
    map['is_ongoing'] = Variable<bool>(isOngoing);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startLocalDate: startLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startLocalDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      startBucket: startBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(startBucket),
      startTzId: startTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(startTzId),
      startUtcOffsetMin: startUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtcOffsetMin),
      startSortUtcMs: startSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startSortUtcMs),
      endKind: endKind == null && nullToAbsent
          ? const Value.absent()
          : Value(endKind),
      endLocalDate: endLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endLocalDate),
      endMinute: endMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(endMinute),
      endBucket: endBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(endBucket),
      endTzId: endTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(endTzId),
      endUtcOffsetMin: endUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtcOffsetMin),
      endSortUtcMs: endSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endSortUtcMs),
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      activityType: activityType == null && nullToAbsent
          ? const Value.absent()
          : Value(activityType),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      customNameNorm: customNameNorm == null && nullToAbsent
          ? const Value.absent()
          : Value(customNameNorm),
      isOngoing: Value(isOngoing),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      startKind: serializer.fromJson<String?>(json['startKind']),
      startLocalDate: serializer.fromJson<String?>(json['startLocalDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      startBucket: serializer.fromJson<String?>(json['startBucket']),
      startTzId: serializer.fromJson<String?>(json['startTzId']),
      startUtcOffsetMin: serializer.fromJson<int?>(json['startUtcOffsetMin']),
      startSortUtcMs: serializer.fromJson<int?>(json['startSortUtcMs']),
      endKind: serializer.fromJson<String?>(json['endKind']),
      endLocalDate: serializer.fromJson<String?>(json['endLocalDate']),
      endMinute: serializer.fromJson<int?>(json['endMinute']),
      endBucket: serializer.fromJson<String?>(json['endBucket']),
      endTzId: serializer.fromJson<String?>(json['endTzId']),
      endUtcOffsetMin: serializer.fromJson<int?>(json['endUtcOffsetMin']),
      endSortUtcMs: serializer.fromJson<int?>(json['endSortUtcMs']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      activityType: serializer.fromJson<String?>(json['activityType']),
      customName: serializer.fromJson<String?>(json['customName']),
      customNameNorm: serializer.fromJson<String?>(json['customNameNorm']),
      isOngoing: serializer.fromJson<bool>(json['isOngoing']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startKind': serializer.toJson<String?>(startKind),
      'startLocalDate': serializer.toJson<String?>(startLocalDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'startBucket': serializer.toJson<String?>(startBucket),
      'startTzId': serializer.toJson<String?>(startTzId),
      'startUtcOffsetMin': serializer.toJson<int?>(startUtcOffsetMin),
      'startSortUtcMs': serializer.toJson<int?>(startSortUtcMs),
      'endKind': serializer.toJson<String?>(endKind),
      'endLocalDate': serializer.toJson<String?>(endLocalDate),
      'endMinute': serializer.toJson<int?>(endMinute),
      'endBucket': serializer.toJson<String?>(endBucket),
      'endTzId': serializer.toJson<String?>(endTzId),
      'endUtcOffsetMin': serializer.toJson<int?>(endUtcOffsetMin),
      'endSortUtcMs': serializer.toJson<int?>(endSortUtcMs),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'activityType': serializer.toJson<String?>(activityType),
      'customName': serializer.toJson<String?>(customName),
      'customNameNorm': serializer.toJson<String?>(customNameNorm),
      'isOngoing': serializer.toJson<bool>(isOngoing),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  ActivityRow copyWith({
    Value<String?> startKind = const Value.absent(),
    Value<String?> startLocalDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<String?> startBucket = const Value.absent(),
    Value<String?> startTzId = const Value.absent(),
    Value<int?> startUtcOffsetMin = const Value.absent(),
    Value<int?> startSortUtcMs = const Value.absent(),
    Value<String?> endKind = const Value.absent(),
    Value<String?> endLocalDate = const Value.absent(),
    Value<int?> endMinute = const Value.absent(),
    Value<String?> endBucket = const Value.absent(),
    Value<String?> endTzId = const Value.absent(),
    Value<int?> endUtcOffsetMin = const Value.absent(),
    Value<int?> endSortUtcMs = const Value.absent(),
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    Value<String?> activityType = const Value.absent(),
    Value<String?> customName = const Value.absent(),
    Value<String?> customNameNorm = const Value.absent(),
    bool? isOngoing,
    Value<String?> notes = const Value.absent(),
  }) => ActivityRow(
    startKind: startKind.present ? startKind.value : this.startKind,
    startLocalDate: startLocalDate.present
        ? startLocalDate.value
        : this.startLocalDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    startBucket: startBucket.present ? startBucket.value : this.startBucket,
    startTzId: startTzId.present ? startTzId.value : this.startTzId,
    startUtcOffsetMin: startUtcOffsetMin.present
        ? startUtcOffsetMin.value
        : this.startUtcOffsetMin,
    startSortUtcMs: startSortUtcMs.present
        ? startSortUtcMs.value
        : this.startSortUtcMs,
    endKind: endKind.present ? endKind.value : this.endKind,
    endLocalDate: endLocalDate.present ? endLocalDate.value : this.endLocalDate,
    endMinute: endMinute.present ? endMinute.value : this.endMinute,
    endBucket: endBucket.present ? endBucket.value : this.endBucket,
    endTzId: endTzId.present ? endTzId.value : this.endTzId,
    endUtcOffsetMin: endUtcOffsetMin.present
        ? endUtcOffsetMin.value
        : this.endUtcOffsetMin,
    endSortUtcMs: endSortUtcMs.present ? endSortUtcMs.value : this.endSortUtcMs,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    activityType: activityType.present ? activityType.value : this.activityType,
    customName: customName.present ? customName.value : this.customName,
    customNameNorm: customNameNorm.present
        ? customNameNorm.value
        : this.customNameNorm,
    isOngoing: isOngoing ?? this.isOngoing,
    notes: notes.present ? notes.value : this.notes,
  );
  ActivityRow copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRow(
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startLocalDate: data.startLocalDate.present
          ? data.startLocalDate.value
          : this.startLocalDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      startBucket: data.startBucket.present
          ? data.startBucket.value
          : this.startBucket,
      startTzId: data.startTzId.present ? data.startTzId.value : this.startTzId,
      startUtcOffsetMin: data.startUtcOffsetMin.present
          ? data.startUtcOffsetMin.value
          : this.startUtcOffsetMin,
      startSortUtcMs: data.startSortUtcMs.present
          ? data.startSortUtcMs.value
          : this.startSortUtcMs,
      endKind: data.endKind.present ? data.endKind.value : this.endKind,
      endLocalDate: data.endLocalDate.present
          ? data.endLocalDate.value
          : this.endLocalDate,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      endBucket: data.endBucket.present ? data.endBucket.value : this.endBucket,
      endTzId: data.endTzId.present ? data.endTzId.value : this.endTzId,
      endUtcOffsetMin: data.endUtcOffsetMin.present
          ? data.endUtcOffsetMin.value
          : this.endUtcOffsetMin,
      endSortUtcMs: data.endSortUtcMs.present
          ? data.endSortUtcMs.value
          : this.endSortUtcMs,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      customNameNorm: data.customNameNorm.present
          ? data.customNameNorm.value
          : this.customNameNorm,
      isOngoing: data.isOngoing.present ? data.isOngoing.value : this.isOngoing,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('activityType: $activityType, ')
          ..write('customName: $customName, ')
          ..write('customNameNorm: $customNameNorm, ')
          ..write('isOngoing: $isOngoing, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    endKind,
    endLocalDate,
    endMinute,
    endBucket,
    endTzId,
    endUtcOffsetMin,
    endSortUtcMs,
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    activityType,
    customName,
    customNameNorm,
    isOngoing,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.startKind == this.startKind &&
          other.startLocalDate == this.startLocalDate &&
          other.startMinute == this.startMinute &&
          other.startBucket == this.startBucket &&
          other.startTzId == this.startTzId &&
          other.startUtcOffsetMin == this.startUtcOffsetMin &&
          other.startSortUtcMs == this.startSortUtcMs &&
          other.endKind == this.endKind &&
          other.endLocalDate == this.endLocalDate &&
          other.endMinute == this.endMinute &&
          other.endBucket == this.endBucket &&
          other.endTzId == this.endTzId &&
          other.endUtcOffsetMin == this.endUtcOffsetMin &&
          other.endSortUtcMs == this.endSortUtcMs &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.activityType == this.activityType &&
          other.customName == this.customName &&
          other.customNameNorm == this.customNameNorm &&
          other.isOngoing == this.isOngoing &&
          other.notes == this.notes);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRow> {
  final Value<String?> startKind;
  final Value<String?> startLocalDate;
  final Value<int?> startMinute;
  final Value<String?> startBucket;
  final Value<String?> startTzId;
  final Value<int?> startUtcOffsetMin;
  final Value<int?> startSortUtcMs;
  final Value<String?> endKind;
  final Value<String?> endLocalDate;
  final Value<int?> endMinute;
  final Value<String?> endBucket;
  final Value<String?> endTzId;
  final Value<int?> endUtcOffsetMin;
  final Value<int?> endSortUtcMs;
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> activityType;
  final Value<String?> customName;
  final Value<String?> customNameNorm;
  final Value<bool> isOngoing;
  final Value<String?> notes;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.activityType = const Value.absent(),
    this.customName = const Value.absent(),
    this.customNameNorm = const Value.absent(),
    this.isOngoing = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.endKind = const Value.absent(),
    this.endLocalDate = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.endBucket = const Value.absent(),
    this.endTzId = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.endSortUtcMs = const Value.absent(),
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    this.activityType = const Value.absent(),
    this.customName = const Value.absent(),
    this.customNameNorm = const Value.absent(),
    this.isOngoing = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId);
  static Insertable<ActivityRow> custom({
    Expression<String>? startKind,
    Expression<String>? startLocalDate,
    Expression<int>? startMinute,
    Expression<String>? startBucket,
    Expression<String>? startTzId,
    Expression<int>? startUtcOffsetMin,
    Expression<int>? startSortUtcMs,
    Expression<String>? endKind,
    Expression<String>? endLocalDate,
    Expression<int>? endMinute,
    Expression<String>? endBucket,
    Expression<String>? endTzId,
    Expression<int>? endUtcOffsetMin,
    Expression<int>? endSortUtcMs,
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? activityType,
    Expression<String>? customName,
    Expression<String>? customNameNorm,
    Expression<bool>? isOngoing,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startKind != null) 'start_kind': startKind,
      if (startLocalDate != null) 'start_local_date': startLocalDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (startBucket != null) 'start_bucket': startBucket,
      if (startTzId != null) 'start_tz_id': startTzId,
      if (startUtcOffsetMin != null) 'start_utc_offset_min': startUtcOffsetMin,
      if (startSortUtcMs != null) 'start_sort_utc_ms': startSortUtcMs,
      if (endKind != null) 'end_kind': endKind,
      if (endLocalDate != null) 'end_local_date': endLocalDate,
      if (endMinute != null) 'end_minute': endMinute,
      if (endBucket != null) 'end_bucket': endBucket,
      if (endTzId != null) 'end_tz_id': endTzId,
      if (endUtcOffsetMin != null) 'end_utc_offset_min': endUtcOffsetMin,
      if (endSortUtcMs != null) 'end_sort_utc_ms': endSortUtcMs,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (activityType != null) 'activity_type': activityType,
      if (customName != null) 'custom_name': customName,
      if (customNameNorm != null) 'custom_name_norm': customNameNorm,
      if (isOngoing != null) 'is_ongoing': isOngoing,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String?>? startKind,
    Value<String?>? startLocalDate,
    Value<int?>? startMinute,
    Value<String?>? startBucket,
    Value<String?>? startTzId,
    Value<int?>? startUtcOffsetMin,
    Value<int?>? startSortUtcMs,
    Value<String?>? endKind,
    Value<String?>? endLocalDate,
    Value<int?>? endMinute,
    Value<String?>? endBucket,
    Value<String?>? endTzId,
    Value<int?>? endUtcOffsetMin,
    Value<int?>? endSortUtcMs,
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? activityType,
    Value<String?>? customName,
    Value<String?>? customNameNorm,
    Value<bool>? isOngoing,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      startKind: startKind ?? this.startKind,
      startLocalDate: startLocalDate ?? this.startLocalDate,
      startMinute: startMinute ?? this.startMinute,
      startBucket: startBucket ?? this.startBucket,
      startTzId: startTzId ?? this.startTzId,
      startUtcOffsetMin: startUtcOffsetMin ?? this.startUtcOffsetMin,
      startSortUtcMs: startSortUtcMs ?? this.startSortUtcMs,
      endKind: endKind ?? this.endKind,
      endLocalDate: endLocalDate ?? this.endLocalDate,
      endMinute: endMinute ?? this.endMinute,
      endBucket: endBucket ?? this.endBucket,
      endTzId: endTzId ?? this.endTzId,
      endUtcOffsetMin: endUtcOffsetMin ?? this.endUtcOffsetMin,
      endSortUtcMs: endSortUtcMs ?? this.endSortUtcMs,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      activityType: activityType ?? this.activityType,
      customName: customName ?? this.customName,
      customNameNorm: customNameNorm ?? this.customNameNorm,
      isOngoing: isOngoing ?? this.isOngoing,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startKind.present) {
      map['start_kind'] = Variable<String>(startKind.value);
    }
    if (startLocalDate.present) {
      map['start_local_date'] = Variable<String>(startLocalDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (startBucket.present) {
      map['start_bucket'] = Variable<String>(startBucket.value);
    }
    if (startTzId.present) {
      map['start_tz_id'] = Variable<String>(startTzId.value);
    }
    if (startUtcOffsetMin.present) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin.value);
    }
    if (startSortUtcMs.present) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs.value);
    }
    if (endKind.present) {
      map['end_kind'] = Variable<String>(endKind.value);
    }
    if (endLocalDate.present) {
      map['end_local_date'] = Variable<String>(endLocalDate.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (endBucket.present) {
      map['end_bucket'] = Variable<String>(endBucket.value);
    }
    if (endTzId.present) {
      map['end_tz_id'] = Variable<String>(endTzId.value);
    }
    if (endUtcOffsetMin.present) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin.value);
    }
    if (endSortUtcMs.present) {
      map['end_sort_utc_ms'] = Variable<int>(endSortUtcMs.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (customNameNorm.present) {
      map['custom_name_norm'] = Variable<String>(customNameNorm.value);
    }
    if (isOngoing.present) {
      map['is_ongoing'] = Variable<bool>(isOngoing.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('endKind: $endKind, ')
          ..write('endLocalDate: $endLocalDate, ')
          ..write('endMinute: $endMinute, ')
          ..write('endBucket: $endBucket, ')
          ..write('endTzId: $endTzId, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('endSortUtcMs: $endSortUtcMs, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('activityType: $activityType, ')
          ..write('customName: $customName, ')
          ..write('customNameNorm: $customNameNorm, ')
          ..write('isOngoing: $isOngoing, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SymptomSectionsTable extends SymptomSections
    with TableInfo<$SymptomSectionsTable, SymptomSectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomSectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symptomIdMeta = const VerificationMeta(
    'symptomId',
  );
  @override
  late final GeneratedColumn<String> symptomId = GeneratedColumn<String>(
    'symptom_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES symptoms (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, symptomId, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptom_sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomSectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('symptom_id')) {
      context.handle(
        _symptomIdMeta,
        symptomId.isAcceptableOrUnknown(data['symptom_id']!, _symptomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SymptomSectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomSectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      symptomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SymptomSectionsTable createAlias(String alias) {
    return $SymptomSectionsTable(attachedDatabase, alias);
  }
}

class SymptomSectionRow extends DataClass
    implements Insertable<SymptomSectionRow> {
  /// Random UUID v4.
  final String id;

  /// The symptom.
  final String symptomId;

  /// The section name, up to 60 characters.
  final String name;

  /// Order in the symptom.
  final int sortOrder;
  const SymptomSectionRow({
    required this.id,
    required this.symptomId,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['symptom_id'] = Variable<String>(symptomId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SymptomSectionsCompanion toCompanion(bool nullToAbsent) {
    return SymptomSectionsCompanion(
      id: Value(id),
      symptomId: Value(symptomId),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory SymptomSectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomSectionRow(
      id: serializer.fromJson<String>(json['id']),
      symptomId: serializer.fromJson<String>(json['symptomId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'symptomId': serializer.toJson<String>(symptomId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SymptomSectionRow copyWith({
    String? id,
    String? symptomId,
    String? name,
    int? sortOrder,
  }) => SymptomSectionRow(
    id: id ?? this.id,
    symptomId: symptomId ?? this.symptomId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SymptomSectionRow copyWithCompanion(SymptomSectionsCompanion data) {
    return SymptomSectionRow(
      id: data.id.present ? data.id.value : this.id,
      symptomId: data.symptomId.present ? data.symptomId.value : this.symptomId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomSectionRow(')
          ..write('id: $id, ')
          ..write('symptomId: $symptomId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, symptomId, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomSectionRow &&
          other.id == this.id &&
          other.symptomId == this.symptomId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class SymptomSectionsCompanion extends UpdateCompanion<SymptomSectionRow> {
  final Value<String> id;
  final Value<String> symptomId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SymptomSectionsCompanion({
    this.id = const Value.absent(),
    this.symptomId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SymptomSectionsCompanion.insert({
    required String id,
    required String symptomId,
    required String name,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       symptomId = Value(symptomId),
       name = Value(name);
  static Insertable<SymptomSectionRow> custom({
    Expression<String>? id,
    Expression<String>? symptomId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (symptomId != null) 'symptom_id': symptomId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SymptomSectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? symptomId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SymptomSectionsCompanion(
      id: id ?? this.id,
      symptomId: symptomId ?? this.symptomId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (symptomId.present) {
      map['symptom_id'] = Variable<String>(symptomId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomSectionsCompanion(')
          ..write('id: $id, ')
          ..write('symptomId: $symptomId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SymptomEntriesTable extends SymptomEntries
    with TableInfo<$SymptomEntriesTable, SymptomEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startKindMeta = const VerificationMeta(
    'startKind',
  );
  @override
  late final GeneratedColumn<String> startKind = GeneratedColumn<String>(
    'start_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLocalDateMeta = const VerificationMeta(
    'startLocalDate',
  );
  @override
  late final GeneratedColumn<String> startLocalDate = GeneratedColumn<String>(
    'start_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startBucketMeta = const VerificationMeta(
    'startBucket',
  );
  @override
  late final GeneratedColumn<String> startBucket = GeneratedColumn<String>(
    'start_bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTzIdMeta = const VerificationMeta(
    'startTzId',
  );
  @override
  late final GeneratedColumn<String> startTzId = GeneratedColumn<String>(
    'start_tz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcOffsetMinMeta = const VerificationMeta(
    'startUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> startUtcOffsetMin = GeneratedColumn<int>(
    'start_utc_offset_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSortUtcMsMeta = const VerificationMeta(
    'startSortUtcMs',
  );
  @override
  late final GeneratedColumn<int> startSortUtcMs = GeneratedColumn<int>(
    'start_sort_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symptomIdMeta = const VerificationMeta(
    'symptomId',
  );
  @override
  late final GeneratedColumn<String> symptomId = GeneratedColumn<String>(
    'symptom_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES symptoms (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _entryKindMeta = const VerificationMeta(
    'entryKind',
  );
  @override
  late final GeneratedColumn<String> entryKind = GeneratedColumn<String>(
    'entry_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES symptom_sections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    id,
    symptomId,
    entryKind,
    sectionId,
    description,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptom_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_kind')) {
      context.handle(
        _startKindMeta,
        startKind.isAcceptableOrUnknown(data['start_kind']!, _startKindMeta),
      );
    }
    if (data.containsKey('start_local_date')) {
      context.handle(
        _startLocalDateMeta,
        startLocalDate.isAcceptableOrUnknown(
          data['start_local_date']!,
          _startLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('start_bucket')) {
      context.handle(
        _startBucketMeta,
        startBucket.isAcceptableOrUnknown(
          data['start_bucket']!,
          _startBucketMeta,
        ),
      );
    }
    if (data.containsKey('start_tz_id')) {
      context.handle(
        _startTzIdMeta,
        startTzId.isAcceptableOrUnknown(data['start_tz_id']!, _startTzIdMeta),
      );
    }
    if (data.containsKey('start_utc_offset_min')) {
      context.handle(
        _startUtcOffsetMinMeta,
        startUtcOffsetMin.isAcceptableOrUnknown(
          data['start_utc_offset_min']!,
          _startUtcOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('start_sort_utc_ms')) {
      context.handle(
        _startSortUtcMsMeta,
        startSortUtcMs.isAcceptableOrUnknown(
          data['start_sort_utc_ms']!,
          _startSortUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('symptom_id')) {
      context.handle(
        _symptomIdMeta,
        symptomId.isAcceptableOrUnknown(data['symptom_id']!, _symptomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomIdMeta);
    }
    if (data.containsKey('entry_kind')) {
      context.handle(
        _entryKindMeta,
        entryKind.isAcceptableOrUnknown(data['entry_kind']!, _entryKindMeta),
      );
    } else if (isInserting) {
      context.missing(_entryKindMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SymptomEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomEntryRow(
      startKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_kind'],
      ),
      startLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_local_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      startBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_bucket'],
      ),
      startTzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_tz_id'],
      ),
      startUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_min'],
      ),
      startSortUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sort_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      symptomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_id'],
      )!,
      entryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_kind'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SymptomEntriesTable createAlias(String alias) {
    return $SymptomEntriesTable(attachedDatabase, alias);
  }
}

class SymptomEntryRow extends DataClass implements Insertable<SymptomEntryRow> {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  final String? startKind;

  /// Local calendar date `YYYY-MM-DD`.
  final String? startLocalDate;

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  final int? startMinute;

  /// The time-of-day bucket key for `bucket`.
  final String? startBucket;

  /// The IANA zone the time was recorded in.
  final String? startTzId;

  /// The zone's UTC offset in minutes when recorded.
  final int? startUtcOffsetMin;

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  final int? startSortUtcMs;

  /// Random UUID v4.
  final String id;

  /// The symptom.
  final String symptomId;

  /// `remedy` | `relief` | `custom`.
  final String entryKind;

  /// The section of a `custom` entry.
  final String? sectionId;

  /// The entry text, up to 500 characters.
  final String? description;

  /// Order in its list.
  final int sortOrder;
  const SymptomEntryRow({
    this.startKind,
    this.startLocalDate,
    this.startMinute,
    this.startBucket,
    this.startTzId,
    this.startUtcOffsetMin,
    this.startSortUtcMs,
    required this.id,
    required this.symptomId,
    required this.entryKind,
    this.sectionId,
    this.description,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(startKind);
    }
    if (!nullToAbsent || startLocalDate != null) {
      map['start_local_date'] = Variable<String>(startLocalDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || startBucket != null) {
      map['start_bucket'] = Variable<String>(startBucket);
    }
    if (!nullToAbsent || startTzId != null) {
      map['start_tz_id'] = Variable<String>(startTzId);
    }
    if (!nullToAbsent || startUtcOffsetMin != null) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin);
    }
    if (!nullToAbsent || startSortUtcMs != null) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['symptom_id'] = Variable<String>(symptomId);
    map['entry_kind'] = Variable<String>(entryKind);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SymptomEntriesCompanion toCompanion(bool nullToAbsent) {
    return SymptomEntriesCompanion(
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startLocalDate: startLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startLocalDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      startBucket: startBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(startBucket),
      startTzId: startTzId == null && nullToAbsent
          ? const Value.absent()
          : Value(startTzId),
      startUtcOffsetMin: startUtcOffsetMin == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtcOffsetMin),
      startSortUtcMs: startSortUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startSortUtcMs),
      id: Value(id),
      symptomId: Value(symptomId),
      entryKind: Value(entryKind),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sortOrder: Value(sortOrder),
    );
  }

  factory SymptomEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomEntryRow(
      startKind: serializer.fromJson<String?>(json['startKind']),
      startLocalDate: serializer.fromJson<String?>(json['startLocalDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      startBucket: serializer.fromJson<String?>(json['startBucket']),
      startTzId: serializer.fromJson<String?>(json['startTzId']),
      startUtcOffsetMin: serializer.fromJson<int?>(json['startUtcOffsetMin']),
      startSortUtcMs: serializer.fromJson<int?>(json['startSortUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      symptomId: serializer.fromJson<String>(json['symptomId']),
      entryKind: serializer.fromJson<String>(json['entryKind']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      description: serializer.fromJson<String?>(json['description']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startKind': serializer.toJson<String?>(startKind),
      'startLocalDate': serializer.toJson<String?>(startLocalDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'startBucket': serializer.toJson<String?>(startBucket),
      'startTzId': serializer.toJson<String?>(startTzId),
      'startUtcOffsetMin': serializer.toJson<int?>(startUtcOffsetMin),
      'startSortUtcMs': serializer.toJson<int?>(startSortUtcMs),
      'id': serializer.toJson<String>(id),
      'symptomId': serializer.toJson<String>(symptomId),
      'entryKind': serializer.toJson<String>(entryKind),
      'sectionId': serializer.toJson<String?>(sectionId),
      'description': serializer.toJson<String?>(description),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SymptomEntryRow copyWith({
    Value<String?> startKind = const Value.absent(),
    Value<String?> startLocalDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<String?> startBucket = const Value.absent(),
    Value<String?> startTzId = const Value.absent(),
    Value<int?> startUtcOffsetMin = const Value.absent(),
    Value<int?> startSortUtcMs = const Value.absent(),
    String? id,
    String? symptomId,
    String? entryKind,
    Value<String?> sectionId = const Value.absent(),
    Value<String?> description = const Value.absent(),
    int? sortOrder,
  }) => SymptomEntryRow(
    startKind: startKind.present ? startKind.value : this.startKind,
    startLocalDate: startLocalDate.present
        ? startLocalDate.value
        : this.startLocalDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    startBucket: startBucket.present ? startBucket.value : this.startBucket,
    startTzId: startTzId.present ? startTzId.value : this.startTzId,
    startUtcOffsetMin: startUtcOffsetMin.present
        ? startUtcOffsetMin.value
        : this.startUtcOffsetMin,
    startSortUtcMs: startSortUtcMs.present
        ? startSortUtcMs.value
        : this.startSortUtcMs,
    id: id ?? this.id,
    symptomId: symptomId ?? this.symptomId,
    entryKind: entryKind ?? this.entryKind,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    description: description.present ? description.value : this.description,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SymptomEntryRow copyWithCompanion(SymptomEntriesCompanion data) {
    return SymptomEntryRow(
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startLocalDate: data.startLocalDate.present
          ? data.startLocalDate.value
          : this.startLocalDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      startBucket: data.startBucket.present
          ? data.startBucket.value
          : this.startBucket,
      startTzId: data.startTzId.present ? data.startTzId.value : this.startTzId,
      startUtcOffsetMin: data.startUtcOffsetMin.present
          ? data.startUtcOffsetMin.value
          : this.startUtcOffsetMin,
      startSortUtcMs: data.startSortUtcMs.present
          ? data.startSortUtcMs.value
          : this.startSortUtcMs,
      id: data.id.present ? data.id.value : this.id,
      symptomId: data.symptomId.present ? data.symptomId.value : this.symptomId,
      entryKind: data.entryKind.present ? data.entryKind.value : this.entryKind,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      description: data.description.present
          ? data.description.value
          : this.description,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomEntryRow(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('id: $id, ')
          ..write('symptomId: $symptomId, ')
          ..write('entryKind: $entryKind, ')
          ..write('sectionId: $sectionId, ')
          ..write('description: $description, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    startKind,
    startLocalDate,
    startMinute,
    startBucket,
    startTzId,
    startUtcOffsetMin,
    startSortUtcMs,
    id,
    symptomId,
    entryKind,
    sectionId,
    description,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomEntryRow &&
          other.startKind == this.startKind &&
          other.startLocalDate == this.startLocalDate &&
          other.startMinute == this.startMinute &&
          other.startBucket == this.startBucket &&
          other.startTzId == this.startTzId &&
          other.startUtcOffsetMin == this.startUtcOffsetMin &&
          other.startSortUtcMs == this.startSortUtcMs &&
          other.id == this.id &&
          other.symptomId == this.symptomId &&
          other.entryKind == this.entryKind &&
          other.sectionId == this.sectionId &&
          other.description == this.description &&
          other.sortOrder == this.sortOrder);
}

class SymptomEntriesCompanion extends UpdateCompanion<SymptomEntryRow> {
  final Value<String?> startKind;
  final Value<String?> startLocalDate;
  final Value<int?> startMinute;
  final Value<String?> startBucket;
  final Value<String?> startTzId;
  final Value<int?> startUtcOffsetMin;
  final Value<int?> startSortUtcMs;
  final Value<String> id;
  final Value<String> symptomId;
  final Value<String> entryKind;
  final Value<String?> sectionId;
  final Value<String?> description;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SymptomEntriesCompanion({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.symptomId = const Value.absent(),
    this.entryKind = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.description = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SymptomEntriesCompanion.insert({
    this.startKind = const Value.absent(),
    this.startLocalDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.startBucket = const Value.absent(),
    this.startTzId = const Value.absent(),
    this.startUtcOffsetMin = const Value.absent(),
    this.startSortUtcMs = const Value.absent(),
    required String id,
    required String symptomId,
    required String entryKind,
    this.sectionId = const Value.absent(),
    this.description = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       symptomId = Value(symptomId),
       entryKind = Value(entryKind);
  static Insertable<SymptomEntryRow> custom({
    Expression<String>? startKind,
    Expression<String>? startLocalDate,
    Expression<int>? startMinute,
    Expression<String>? startBucket,
    Expression<String>? startTzId,
    Expression<int>? startUtcOffsetMin,
    Expression<int>? startSortUtcMs,
    Expression<String>? id,
    Expression<String>? symptomId,
    Expression<String>? entryKind,
    Expression<String>? sectionId,
    Expression<String>? description,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startKind != null) 'start_kind': startKind,
      if (startLocalDate != null) 'start_local_date': startLocalDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (startBucket != null) 'start_bucket': startBucket,
      if (startTzId != null) 'start_tz_id': startTzId,
      if (startUtcOffsetMin != null) 'start_utc_offset_min': startUtcOffsetMin,
      if (startSortUtcMs != null) 'start_sort_utc_ms': startSortUtcMs,
      if (id != null) 'id': id,
      if (symptomId != null) 'symptom_id': symptomId,
      if (entryKind != null) 'entry_kind': entryKind,
      if (sectionId != null) 'section_id': sectionId,
      if (description != null) 'description': description,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SymptomEntriesCompanion copyWith({
    Value<String?>? startKind,
    Value<String?>? startLocalDate,
    Value<int?>? startMinute,
    Value<String?>? startBucket,
    Value<String?>? startTzId,
    Value<int?>? startUtcOffsetMin,
    Value<int?>? startSortUtcMs,
    Value<String>? id,
    Value<String>? symptomId,
    Value<String>? entryKind,
    Value<String?>? sectionId,
    Value<String?>? description,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SymptomEntriesCompanion(
      startKind: startKind ?? this.startKind,
      startLocalDate: startLocalDate ?? this.startLocalDate,
      startMinute: startMinute ?? this.startMinute,
      startBucket: startBucket ?? this.startBucket,
      startTzId: startTzId ?? this.startTzId,
      startUtcOffsetMin: startUtcOffsetMin ?? this.startUtcOffsetMin,
      startSortUtcMs: startSortUtcMs ?? this.startSortUtcMs,
      id: id ?? this.id,
      symptomId: symptomId ?? this.symptomId,
      entryKind: entryKind ?? this.entryKind,
      sectionId: sectionId ?? this.sectionId,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startKind.present) {
      map['start_kind'] = Variable<String>(startKind.value);
    }
    if (startLocalDate.present) {
      map['start_local_date'] = Variable<String>(startLocalDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (startBucket.present) {
      map['start_bucket'] = Variable<String>(startBucket.value);
    }
    if (startTzId.present) {
      map['start_tz_id'] = Variable<String>(startTzId.value);
    }
    if (startUtcOffsetMin.present) {
      map['start_utc_offset_min'] = Variable<int>(startUtcOffsetMin.value);
    }
    if (startSortUtcMs.present) {
      map['start_sort_utc_ms'] = Variable<int>(startSortUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (symptomId.present) {
      map['symptom_id'] = Variable<String>(symptomId.value);
    }
    if (entryKind.present) {
      map['entry_kind'] = Variable<String>(entryKind.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomEntriesCompanion(')
          ..write('startKind: $startKind, ')
          ..write('startLocalDate: $startLocalDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('startBucket: $startBucket, ')
          ..write('startTzId: $startTzId, ')
          ..write('startUtcOffsetMin: $startUtcOffsetMin, ')
          ..write('startSortUtcMs: $startSortUtcMs, ')
          ..write('id: $id, ')
          ..write('symptomId: $symptomId, ')
          ..write('entryKind: $entryKind, ')
          ..write('sectionId: $sectionId, ')
          ..write('description: $description, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, AttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ownerTypeMeta = const VerificationMeta(
    'ownerType',
  );
  @override
  late final GeneratedColumn<String> ownerType = GeneratedColumn<String>(
    'owner_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256HexMeta = const VerificationMeta(
    'sha256Hex',
  );
  @override
  late final GeneratedColumn<String> sha256Hex = GeneratedColumn<String>(
    'sha256_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthPxMeta = const VerificationMeta(
    'widthPx',
  );
  @override
  late final GeneratedColumn<int> widthPx = GeneratedColumn<int>(
    'width_px',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightPxMeta = const VerificationMeta(
    'heightPx',
  );
  @override
  late final GeneratedColumn<int> heightPx = GeneratedColumn<int>(
    'height_px',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataMissingMeta = const VerificationMeta(
    'dataMissing',
  );
  @override
  late final GeneratedColumn<bool> dataMissing = GeneratedColumn<bool>(
    'data_missing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("data_missing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    ownerType,
    ownerId,
    label,
    fileName,
    mimeType,
    sizeBytes,
    sha256Hex,
    widthPx,
    heightPx,
    pageCount,
    dataMissing,
    sortOrder,
    createdUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('owner_type')) {
      context.handle(
        _ownerTypeMeta,
        ownerType.isAcceptableOrUnknown(data['owner_type']!, _ownerTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerTypeMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256_hex')) {
      context.handle(
        _sha256HexMeta,
        sha256Hex.isAcceptableOrUnknown(data['sha256_hex']!, _sha256HexMeta),
      );
    } else if (isInserting) {
      context.missing(_sha256HexMeta);
    }
    if (data.containsKey('width_px')) {
      context.handle(
        _widthPxMeta,
        widthPx.isAcceptableOrUnknown(data['width_px']!, _widthPxMeta),
      );
    }
    if (data.containsKey('height_px')) {
      context.handle(
        _heightPxMeta,
        heightPx.isAcceptableOrUnknown(data['height_px']!, _heightPxMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('data_missing')) {
      context.handle(
        _dataMissingMeta,
        dataMissing.isAcceptableOrUnknown(
          data['data_missing']!,
          _dataMissingMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      ownerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_type'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256Hex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256_hex'],
      )!,
      widthPx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width_px'],
      ),
      heightPx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_px'],
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
      dataMissing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}data_missing'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class AttachmentRow extends DataClass implements Insertable<AttachmentRow> {
  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// The record type that owns the attachment.
  final String ownerType;

  /// The owner record's id.
  final String ownerId;

  /// `report` | `prescription` | `medicine_strip` | `photo` | `other`.
  final String label;

  /// The file name shown to the user, up to 120 characters.
  final String fileName;

  /// `image/jpeg` | `image/png` | `application/pdf`.
  final String mimeType;

  /// Size of the stored bytes.
  final int sizeBytes;

  /// SHA-256 of the stored bytes, lowercase hex.
  final String sha256Hex;

  /// Image width in pixels.
  final int? widthPx;

  /// Image height in pixels.
  final int? heightPx;

  /// PDF page count, if it could be read.
  final int? pageCount;

  /// True when restored from a backup without the attachment data.
  final bool dataMissing;

  /// Order within the owner.
  final int sortOrder;

  /// When the attachment was added (UTC ms).
  final int createdUtcMs;
  const AttachmentRow({
    required this.id,
    required this.profileId,
    required this.ownerType,
    required this.ownerId,
    required this.label,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256Hex,
    this.widthPx,
    this.heightPx,
    this.pageCount,
    required this.dataMissing,
    required this.sortOrder,
    required this.createdUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['owner_type'] = Variable<String>(ownerType);
    map['owner_id'] = Variable<String>(ownerId);
    map['label'] = Variable<String>(label);
    map['file_name'] = Variable<String>(fileName);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256_hex'] = Variable<String>(sha256Hex);
    if (!nullToAbsent || widthPx != null) {
      map['width_px'] = Variable<int>(widthPx);
    }
    if (!nullToAbsent || heightPx != null) {
      map['height_px'] = Variable<int>(heightPx);
    }
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    map['data_missing'] = Variable<bool>(dataMissing);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      ownerType: Value(ownerType),
      ownerId: Value(ownerId),
      label: Value(label),
      fileName: Value(fileName),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      sha256Hex: Value(sha256Hex),
      widthPx: widthPx == null && nullToAbsent
          ? const Value.absent()
          : Value(widthPx),
      heightPx: heightPx == null && nullToAbsent
          ? const Value.absent()
          : Value(heightPx),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      dataMissing: Value(dataMissing),
      sortOrder: Value(sortOrder),
      createdUtcMs: Value(createdUtcMs),
    );
  }

  factory AttachmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentRow(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      ownerType: serializer.fromJson<String>(json['ownerType']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      label: serializer.fromJson<String>(json['label']),
      fileName: serializer.fromJson<String>(json['fileName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256Hex: serializer.fromJson<String>(json['sha256Hex']),
      widthPx: serializer.fromJson<int?>(json['widthPx']),
      heightPx: serializer.fromJson<int?>(json['heightPx']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      dataMissing: serializer.fromJson<bool>(json['dataMissing']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'ownerType': serializer.toJson<String>(ownerType),
      'ownerId': serializer.toJson<String>(ownerId),
      'label': serializer.toJson<String>(label),
      'fileName': serializer.toJson<String>(fileName),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256Hex': serializer.toJson<String>(sha256Hex),
      'widthPx': serializer.toJson<int?>(widthPx),
      'heightPx': serializer.toJson<int?>(heightPx),
      'pageCount': serializer.toJson<int?>(pageCount),
      'dataMissing': serializer.toJson<bool>(dataMissing),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
    };
  }

  AttachmentRow copyWith({
    String? id,
    String? profileId,
    String? ownerType,
    String? ownerId,
    String? label,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    String? sha256Hex,
    Value<int?> widthPx = const Value.absent(),
    Value<int?> heightPx = const Value.absent(),
    Value<int?> pageCount = const Value.absent(),
    bool? dataMissing,
    int? sortOrder,
    int? createdUtcMs,
  }) => AttachmentRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    ownerType: ownerType ?? this.ownerType,
    ownerId: ownerId ?? this.ownerId,
    label: label ?? this.label,
    fileName: fileName ?? this.fileName,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256Hex: sha256Hex ?? this.sha256Hex,
    widthPx: widthPx.present ? widthPx.value : this.widthPx,
    heightPx: heightPx.present ? heightPx.value : this.heightPx,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    dataMissing: dataMissing ?? this.dataMissing,
    sortOrder: sortOrder ?? this.sortOrder,
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
  );
  AttachmentRow copyWithCompanion(AttachmentsCompanion data) {
    return AttachmentRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      ownerType: data.ownerType.present ? data.ownerType.value : this.ownerType,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      label: data.label.present ? data.label.value : this.label,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256Hex: data.sha256Hex.present ? data.sha256Hex.value : this.sha256Hex,
      widthPx: data.widthPx.present ? data.widthPx.value : this.widthPx,
      heightPx: data.heightPx.present ? data.heightPx.value : this.heightPx,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      dataMissing: data.dataMissing.present
          ? data.dataMissing.value
          : this.dataMissing,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('label: $label, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256Hex: $sha256Hex, ')
          ..write('widthPx: $widthPx, ')
          ..write('heightPx: $heightPx, ')
          ..write('pageCount: $pageCount, ')
          ..write('dataMissing: $dataMissing, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdUtcMs: $createdUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    ownerType,
    ownerId,
    label,
    fileName,
    mimeType,
    sizeBytes,
    sha256Hex,
    widthPx,
    heightPx,
    pageCount,
    dataMissing,
    sortOrder,
    createdUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.ownerType == this.ownerType &&
          other.ownerId == this.ownerId &&
          other.label == this.label &&
          other.fileName == this.fileName &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256Hex == this.sha256Hex &&
          other.widthPx == this.widthPx &&
          other.heightPx == this.heightPx &&
          other.pageCount == this.pageCount &&
          other.dataMissing == this.dataMissing &&
          other.sortOrder == this.sortOrder &&
          other.createdUtcMs == this.createdUtcMs);
}

class AttachmentsCompanion extends UpdateCompanion<AttachmentRow> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> ownerType;
  final Value<String> ownerId;
  final Value<String> label;
  final Value<String> fileName;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<String> sha256Hex;
  final Value<int?> widthPx;
  final Value<int?> heightPx;
  final Value<int?> pageCount;
  final Value<bool> dataMissing;
  final Value<int> sortOrder;
  final Value<int> createdUtcMs;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.ownerType = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.label = const Value.absent(),
    this.fileName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256Hex = const Value.absent(),
    this.widthPx = const Value.absent(),
    this.heightPx = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.dataMissing = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdUtcMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String profileId,
    required String ownerType,
    required String ownerId,
    this.label = const Value.absent(),
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required String sha256Hex,
    this.widthPx = const Value.absent(),
    this.heightPx = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.dataMissing = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdUtcMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       ownerType = Value(ownerType),
       ownerId = Value(ownerId),
       fileName = Value(fileName),
       mimeType = Value(mimeType),
       sizeBytes = Value(sizeBytes),
       sha256Hex = Value(sha256Hex),
       createdUtcMs = Value(createdUtcMs);
  static Insertable<AttachmentRow> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? ownerType,
    Expression<String>? ownerId,
    Expression<String>? label,
    Expression<String>? fileName,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? sha256Hex,
    Expression<int>? widthPx,
    Expression<int>? heightPx,
    Expression<int>? pageCount,
    Expression<bool>? dataMissing,
    Expression<int>? sortOrder,
    Expression<int>? createdUtcMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (ownerType != null) 'owner_type': ownerType,
      if (ownerId != null) 'owner_id': ownerId,
      if (label != null) 'label': label,
      if (fileName != null) 'file_name': fileName,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256Hex != null) 'sha256_hex': sha256Hex,
      if (widthPx != null) 'width_px': widthPx,
      if (heightPx != null) 'height_px': heightPx,
      if (pageCount != null) 'page_count': pageCount,
      if (dataMissing != null) 'data_missing': dataMissing,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? ownerType,
    Value<String>? ownerId,
    Value<String>? label,
    Value<String>? fileName,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<String>? sha256Hex,
    Value<int?>? widthPx,
    Value<int?>? heightPx,
    Value<int?>? pageCount,
    Value<bool>? dataMissing,
    Value<int>? sortOrder,
    Value<int>? createdUtcMs,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      ownerType: ownerType ?? this.ownerType,
      ownerId: ownerId ?? this.ownerId,
      label: label ?? this.label,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256Hex: sha256Hex ?? this.sha256Hex,
      widthPx: widthPx ?? this.widthPx,
      heightPx: heightPx ?? this.heightPx,
      pageCount: pageCount ?? this.pageCount,
      dataMissing: dataMissing ?? this.dataMissing,
      sortOrder: sortOrder ?? this.sortOrder,
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (ownerType.present) {
      map['owner_type'] = Variable<String>(ownerType.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256Hex.present) {
      map['sha256_hex'] = Variable<String>(sha256Hex.value);
    }
    if (widthPx.present) {
      map['width_px'] = Variable<int>(widthPx.value);
    }
    if (heightPx.present) {
      map['height_px'] = Variable<int>(heightPx.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (dataMissing.present) {
      map['data_missing'] = Variable<bool>(dataMissing.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('label: $label, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256Hex: $sha256Hex, ')
          ..write('widthPx: $widthPx, ')
          ..write('heightPx: $heightPx, ')
          ..write('pageCount: $pageCount, ')
          ..write('dataMissing: $dataMissing, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentDataTable extends AttachmentData
    with TableInfo<$AttachmentDataTable, AttachmentBlobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _attachmentIdMeta = const VerificationMeta(
    'attachmentId',
  );
  @override
  late final GeneratedColumn<String> attachmentId = GeneratedColumn<String>(
    'attachment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES attachments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [attachmentId, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachment_data';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentBlobRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('attachment_id')) {
      context.handle(
        _attachmentIdMeta,
        attachmentId.isAcceptableOrUnknown(
          data['attachment_id']!,
          _attachmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attachmentIdMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {attachmentId};
  @override
  AttachmentBlobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentBlobRow(
      attachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_id'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $AttachmentDataTable createAlias(String alias) {
    return $AttachmentDataTable(attachedDatabase, alias);
  }
}

class AttachmentBlobRow extends DataClass
    implements Insertable<AttachmentBlobRow> {
  /// The attachment.
  final String attachmentId;

  /// The file bytes.
  final Uint8List bytes;
  const AttachmentBlobRow({required this.attachmentId, required this.bytes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['attachment_id'] = Variable<String>(attachmentId);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  AttachmentDataCompanion toCompanion(bool nullToAbsent) {
    return AttachmentDataCompanion(
      attachmentId: Value(attachmentId),
      bytes: Value(bytes),
    );
  }

  factory AttachmentBlobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentBlobRow(
      attachmentId: serializer.fromJson<String>(json['attachmentId']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attachmentId': serializer.toJson<String>(attachmentId),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  AttachmentBlobRow copyWith({String? attachmentId, Uint8List? bytes}) =>
      AttachmentBlobRow(
        attachmentId: attachmentId ?? this.attachmentId,
        bytes: bytes ?? this.bytes,
      );
  AttachmentBlobRow copyWithCompanion(AttachmentDataCompanion data) {
    return AttachmentBlobRow(
      attachmentId: data.attachmentId.present
          ? data.attachmentId.value
          : this.attachmentId,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentBlobRow(')
          ..write('attachmentId: $attachmentId, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(attachmentId, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentBlobRow &&
          other.attachmentId == this.attachmentId &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class AttachmentDataCompanion extends UpdateCompanion<AttachmentBlobRow> {
  final Value<String> attachmentId;
  final Value<Uint8List> bytes;
  final Value<int> rowid;
  const AttachmentDataCompanion({
    this.attachmentId = const Value.absent(),
    this.bytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentDataCompanion.insert({
    required String attachmentId,
    required Uint8List bytes,
    this.rowid = const Value.absent(),
  }) : attachmentId = Value(attachmentId),
       bytes = Value(bytes);
  static Insertable<AttachmentBlobRow> custom({
    Expression<String>? attachmentId,
    Expression<Uint8List>? bytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attachmentId != null) 'attachment_id': attachmentId,
      if (bytes != null) 'bytes': bytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentDataCompanion copyWith({
    Value<String>? attachmentId,
    Value<Uint8List>? bytes,
    Value<int>? rowid,
  }) {
    return AttachmentDataCompanion(
      attachmentId: attachmentId ?? this.attachmentId,
      bytes: bytes ?? this.bytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attachmentId.present) {
      map['attachment_id'] = Variable<String>(attachmentId.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentDataCompanion(')
          ..write('attachmentId: $attachmentId, ')
          ..write('bytes: $bytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentThumbsTable extends AttachmentThumbs
    with TableInfo<$AttachmentThumbsTable, AttachmentThumbRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentThumbsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _attachmentIdMeta = const VerificationMeta(
    'attachmentId',
  );
  @override
  late final GeneratedColumn<String> attachmentId = GeneratedColumn<String>(
    'attachment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES attachments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jpegMeta = const VerificationMeta('jpeg');
  @override
  late final GeneratedColumn<Uint8List> jpeg = GeneratedColumn<Uint8List>(
    'jpeg',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [attachmentId, jpeg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachment_thumbs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentThumbRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('attachment_id')) {
      context.handle(
        _attachmentIdMeta,
        attachmentId.isAcceptableOrUnknown(
          data['attachment_id']!,
          _attachmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attachmentIdMeta);
    }
    if (data.containsKey('jpeg')) {
      context.handle(
        _jpegMeta,
        jpeg.isAcceptableOrUnknown(data['jpeg']!, _jpegMeta),
      );
    } else if (isInserting) {
      context.missing(_jpegMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {attachmentId};
  @override
  AttachmentThumbRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentThumbRow(
      attachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_id'],
      )!,
      jpeg: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}jpeg'],
      )!,
    );
  }

  @override
  $AttachmentThumbsTable createAlias(String alias) {
    return $AttachmentThumbsTable(attachedDatabase, alias);
  }
}

class AttachmentThumbRow extends DataClass
    implements Insertable<AttachmentThumbRow> {
  /// The attachment.
  final String attachmentId;

  /// The thumbnail JPEG bytes.
  final Uint8List jpeg;
  const AttachmentThumbRow({required this.attachmentId, required this.jpeg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['attachment_id'] = Variable<String>(attachmentId);
    map['jpeg'] = Variable<Uint8List>(jpeg);
    return map;
  }

  AttachmentThumbsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentThumbsCompanion(
      attachmentId: Value(attachmentId),
      jpeg: Value(jpeg),
    );
  }

  factory AttachmentThumbRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentThumbRow(
      attachmentId: serializer.fromJson<String>(json['attachmentId']),
      jpeg: serializer.fromJson<Uint8List>(json['jpeg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attachmentId': serializer.toJson<String>(attachmentId),
      'jpeg': serializer.toJson<Uint8List>(jpeg),
    };
  }

  AttachmentThumbRow copyWith({String? attachmentId, Uint8List? jpeg}) =>
      AttachmentThumbRow(
        attachmentId: attachmentId ?? this.attachmentId,
        jpeg: jpeg ?? this.jpeg,
      );
  AttachmentThumbRow copyWithCompanion(AttachmentThumbsCompanion data) {
    return AttachmentThumbRow(
      attachmentId: data.attachmentId.present
          ? data.attachmentId.value
          : this.attachmentId,
      jpeg: data.jpeg.present ? data.jpeg.value : this.jpeg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentThumbRow(')
          ..write('attachmentId: $attachmentId, ')
          ..write('jpeg: $jpeg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(attachmentId, $driftBlobEquality.hash(jpeg));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentThumbRow &&
          other.attachmentId == this.attachmentId &&
          $driftBlobEquality.equals(other.jpeg, this.jpeg));
}

class AttachmentThumbsCompanion extends UpdateCompanion<AttachmentThumbRow> {
  final Value<String> attachmentId;
  final Value<Uint8List> jpeg;
  final Value<int> rowid;
  const AttachmentThumbsCompanion({
    this.attachmentId = const Value.absent(),
    this.jpeg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentThumbsCompanion.insert({
    required String attachmentId,
    required Uint8List jpeg,
    this.rowid = const Value.absent(),
  }) : attachmentId = Value(attachmentId),
       jpeg = Value(jpeg);
  static Insertable<AttachmentThumbRow> custom({
    Expression<String>? attachmentId,
    Expression<Uint8List>? jpeg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attachmentId != null) 'attachment_id': attachmentId,
      if (jpeg != null) 'jpeg': jpeg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentThumbsCompanion copyWith({
    Value<String>? attachmentId,
    Value<Uint8List>? jpeg,
    Value<int>? rowid,
  }) {
    return AttachmentThumbsCompanion(
      attachmentId: attachmentId ?? this.attachmentId,
      jpeg: jpeg ?? this.jpeg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attachmentId.present) {
      map['attachment_id'] = Variable<String>(attachmentId.value);
    }
    if (jpeg.present) {
      map['jpeg'] = Variable<Uint8List>(jpeg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentThumbsCompanion(')
          ..write('attachmentId: $attachmentId, ')
          ..write('jpeg: $jpeg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdUtcMsMeta = const VerificationMeta(
    'createdUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdUtcMs = GeneratedColumn<int>(
    'created_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUtcMsMeta = const VerificationMeta(
    'updatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedUtcMs = GeneratedColumn<int>(
    'updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedUtcMsMeta = const VerificationMeta(
    'deletedUtcMs',
  );
  @override
  late final GeneratedColumn<int> deletedUtcMs = GeneratedColumn<int>(
    'deleted_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reminderTypeMeta = const VerificationMeta(
    'reminderType',
  );
  @override
  late final GeneratedColumn<String> reminderType = GeneratedColumn<String>(
    'reminder_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleTimeIdMeta = const VerificationMeta(
    'scheduleTimeId',
  );
  @override
  late final GeneratedColumn<String> scheduleTimeId = GeneratedColumn<String>(
    'schedule_time_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicine_schedule_times (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<String> bucket = GeneratedColumn<String>(
    'bucket',
    aliasedName,
    true,
    check: () => bucket.isIn([
      'late_night',
      'early_morning',
      'morning',
      'afternoon',
      'evening',
      'night',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windowStartMinuteMeta = const VerificationMeta(
    'windowStartMinute',
  );
  @override
  late final GeneratedColumn<int> windowStartMinute = GeneratedColumn<int>(
    'window_start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windowEndMinuteMeta = const VerificationMeta(
    'windowEndMinute',
  );
  @override
  late final GeneratedColumn<int> windowEndMinute = GeneratedColumn<int>(
    'window_end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalMinutesMeta = const VerificationMeta(
    'intervalMinutes',
  );
  @override
  late final GeneratedColumn<int> intervalMinutes = GeneratedColumn<int>(
    'interval_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    reminderType,
    scheduleTimeId,
    label,
    minute,
    bucket,
    windowStartMinute,
    windowEndMinute,
    intervalMinutes,
    weekdaysMask,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_utc_ms')) {
      context.handle(
        _createdUtcMsMeta,
        createdUtcMs.isAcceptableOrUnknown(
          data['created_utc_ms']!,
          _createdUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcMsMeta);
    }
    if (data.containsKey('updated_utc_ms')) {
      context.handle(
        _updatedUtcMsMeta,
        updatedUtcMs.isAcceptableOrUnknown(
          data['updated_utc_ms']!,
          _updatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedUtcMsMeta);
    }
    if (data.containsKey('deleted_utc_ms')) {
      context.handle(
        _deletedUtcMsMeta,
        deletedUtcMs.isAcceptableOrUnknown(
          data['deleted_utc_ms']!,
          _deletedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('reminder_type')) {
      context.handle(
        _reminderTypeMeta,
        reminderType.isAcceptableOrUnknown(
          data['reminder_type']!,
          _reminderTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderTypeMeta);
    }
    if (data.containsKey('schedule_time_id')) {
      context.handle(
        _scheduleTimeIdMeta,
        scheduleTimeId.isAcceptableOrUnknown(
          data['schedule_time_id']!,
          _scheduleTimeIdMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    if (data.containsKey('bucket')) {
      context.handle(
        _bucketMeta,
        bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta),
      );
    }
    if (data.containsKey('window_start_minute')) {
      context.handle(
        _windowStartMinuteMeta,
        windowStartMinute.isAcceptableOrUnknown(
          data['window_start_minute']!,
          _windowStartMinuteMeta,
        ),
      );
    }
    if (data.containsKey('window_end_minute')) {
      context.handle(
        _windowEndMinuteMeta,
        windowEndMinute.isAcceptableOrUnknown(
          data['window_end_minute']!,
          _windowEndMinuteMeta,
        ),
      );
    }
    if (data.containsKey('interval_hours')) {
      context.handle(
        _intervalMinutesMeta,
        intervalMinutes.isAcceptableOrUnknown(
          data['interval_hours']!,
          _intervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      createdUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_ms'],
      )!,
      updatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_utc_ms'],
      )!,
      deletedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_utc_ms'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      reminderType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_type'],
      )!,
      scheduleTimeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_time_id'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      ),
      bucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bucket'],
      ),
      windowStartMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}window_start_minute'],
      ),
      windowEndMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}window_end_minute'],
      ),
      intervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_hours'],
      ),
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  /// When the row was created (UTC ms).
  final int createdUtcMs;

  /// When the row was last changed (UTC ms).
  final int updatedUtcMs;

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  final int? deletedUtcMs;

  /// Random UUID v4.
  final String id;

  /// The owning profile.
  final String profileId;

  /// `medicine` | `water` | `food` | `sleep` | `exercise`.
  final String reminderType;

  /// The schedule time of a medicine reminder.
  final String? scheduleTimeId;

  /// Optional label.
  final String? label;

  /// Minute of the day for fixed-time reminders.
  final int? minute;

  /// The time of day (bucket key) of a food, sleep, exercise or list
  /// medicine reminder given as a period; it fires at the bucket's start
  /// minute. NULL when `minute` is used (owner Q-86, schema 3, `05` §2.10).
  final String? bucket;

  /// Water window start (minute of the day).
  final int? windowStartMinute;

  /// Water window end (minute of the day).
  final int? windowEndMinute;

  /// Water interval in **minutes** (15–120, PD-25). The column keeps its old
  /// name `interval_hours`, so there is no migration and the backup format is
  /// unchanged (owner Q-79, `05` §2.10).
  final int? intervalMinutes;

  /// Bit 0 = Monday … bit 6 = Sunday; 127 = every day.
  final int weekdaysMask;

  /// True when the reminder is switched on.
  final bool enabled;
  const ReminderRow({
    required this.createdUtcMs,
    required this.updatedUtcMs,
    this.deletedUtcMs,
    required this.id,
    required this.profileId,
    required this.reminderType,
    this.scheduleTimeId,
    this.label,
    this.minute,
    this.bucket,
    this.windowStartMinute,
    this.windowEndMinute,
    this.intervalMinutes,
    required this.weekdaysMask,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_utc_ms'] = Variable<int>(createdUtcMs);
    map['updated_utc_ms'] = Variable<int>(updatedUtcMs);
    if (!nullToAbsent || deletedUtcMs != null) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs);
    }
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['reminder_type'] = Variable<String>(reminderType);
    if (!nullToAbsent || scheduleTimeId != null) {
      map['schedule_time_id'] = Variable<String>(scheduleTimeId);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || minute != null) {
      map['minute'] = Variable<int>(minute);
    }
    if (!nullToAbsent || bucket != null) {
      map['bucket'] = Variable<String>(bucket);
    }
    if (!nullToAbsent || windowStartMinute != null) {
      map['window_start_minute'] = Variable<int>(windowStartMinute);
    }
    if (!nullToAbsent || windowEndMinute != null) {
      map['window_end_minute'] = Variable<int>(windowEndMinute);
    }
    if (!nullToAbsent || intervalMinutes != null) {
      map['interval_hours'] = Variable<int>(intervalMinutes);
    }
    map['weekdays_mask'] = Variable<int>(weekdaysMask);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      createdUtcMs: Value(createdUtcMs),
      updatedUtcMs: Value(updatedUtcMs),
      deletedUtcMs: deletedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUtcMs),
      id: Value(id),
      profileId: Value(profileId),
      reminderType: Value(reminderType),
      scheduleTimeId: scheduleTimeId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleTimeId),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      minute: minute == null && nullToAbsent
          ? const Value.absent()
          : Value(minute),
      bucket: bucket == null && nullToAbsent
          ? const Value.absent()
          : Value(bucket),
      windowStartMinute: windowStartMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(windowStartMinute),
      windowEndMinute: windowEndMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(windowEndMinute),
      intervalMinutes: intervalMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalMinutes),
      weekdaysMask: Value(weekdaysMask),
      enabled: Value(enabled),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      createdUtcMs: serializer.fromJson<int>(json['createdUtcMs']),
      updatedUtcMs: serializer.fromJson<int>(json['updatedUtcMs']),
      deletedUtcMs: serializer.fromJson<int?>(json['deletedUtcMs']),
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      reminderType: serializer.fromJson<String>(json['reminderType']),
      scheduleTimeId: serializer.fromJson<String?>(json['scheduleTimeId']),
      label: serializer.fromJson<String?>(json['label']),
      minute: serializer.fromJson<int?>(json['minute']),
      bucket: serializer.fromJson<String?>(json['bucket']),
      windowStartMinute: serializer.fromJson<int?>(json['windowStartMinute']),
      windowEndMinute: serializer.fromJson<int?>(json['windowEndMinute']),
      intervalMinutes: serializer.fromJson<int?>(json['intervalMinutes']),
      weekdaysMask: serializer.fromJson<int>(json['weekdaysMask']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdUtcMs': serializer.toJson<int>(createdUtcMs),
      'updatedUtcMs': serializer.toJson<int>(updatedUtcMs),
      'deletedUtcMs': serializer.toJson<int?>(deletedUtcMs),
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'reminderType': serializer.toJson<String>(reminderType),
      'scheduleTimeId': serializer.toJson<String?>(scheduleTimeId),
      'label': serializer.toJson<String?>(label),
      'minute': serializer.toJson<int?>(minute),
      'bucket': serializer.toJson<String?>(bucket),
      'windowStartMinute': serializer.toJson<int?>(windowStartMinute),
      'windowEndMinute': serializer.toJson<int?>(windowEndMinute),
      'intervalMinutes': serializer.toJson<int?>(intervalMinutes),
      'weekdaysMask': serializer.toJson<int>(weekdaysMask),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  ReminderRow copyWith({
    int? createdUtcMs,
    int? updatedUtcMs,
    Value<int?> deletedUtcMs = const Value.absent(),
    String? id,
    String? profileId,
    String? reminderType,
    Value<String?> scheduleTimeId = const Value.absent(),
    Value<String?> label = const Value.absent(),
    Value<int?> minute = const Value.absent(),
    Value<String?> bucket = const Value.absent(),
    Value<int?> windowStartMinute = const Value.absent(),
    Value<int?> windowEndMinute = const Value.absent(),
    Value<int?> intervalMinutes = const Value.absent(),
    int? weekdaysMask,
    bool? enabled,
  }) => ReminderRow(
    createdUtcMs: createdUtcMs ?? this.createdUtcMs,
    updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
    deletedUtcMs: deletedUtcMs.present ? deletedUtcMs.value : this.deletedUtcMs,
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    reminderType: reminderType ?? this.reminderType,
    scheduleTimeId: scheduleTimeId.present
        ? scheduleTimeId.value
        : this.scheduleTimeId,
    label: label.present ? label.value : this.label,
    minute: minute.present ? minute.value : this.minute,
    bucket: bucket.present ? bucket.value : this.bucket,
    windowStartMinute: windowStartMinute.present
        ? windowStartMinute.value
        : this.windowStartMinute,
    windowEndMinute: windowEndMinute.present
        ? windowEndMinute.value
        : this.windowEndMinute,
    intervalMinutes: intervalMinutes.present
        ? intervalMinutes.value
        : this.intervalMinutes,
    weekdaysMask: weekdaysMask ?? this.weekdaysMask,
    enabled: enabled ?? this.enabled,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      createdUtcMs: data.createdUtcMs.present
          ? data.createdUtcMs.value
          : this.createdUtcMs,
      updatedUtcMs: data.updatedUtcMs.present
          ? data.updatedUtcMs.value
          : this.updatedUtcMs,
      deletedUtcMs: data.deletedUtcMs.present
          ? data.deletedUtcMs.value
          : this.deletedUtcMs,
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      reminderType: data.reminderType.present
          ? data.reminderType.value
          : this.reminderType,
      scheduleTimeId: data.scheduleTimeId.present
          ? data.scheduleTimeId.value
          : this.scheduleTimeId,
      label: data.label.present ? data.label.value : this.label,
      minute: data.minute.present ? data.minute.value : this.minute,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      windowStartMinute: data.windowStartMinute.present
          ? data.windowStartMinute.value
          : this.windowStartMinute,
      windowEndMinute: data.windowEndMinute.present
          ? data.windowEndMinute.value
          : this.windowEndMinute,
      intervalMinutes: data.intervalMinutes.present
          ? data.intervalMinutes.value
          : this.intervalMinutes,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('reminderType: $reminderType, ')
          ..write('scheduleTimeId: $scheduleTimeId, ')
          ..write('label: $label, ')
          ..write('minute: $minute, ')
          ..write('bucket: $bucket, ')
          ..write('windowStartMinute: $windowStartMinute, ')
          ..write('windowEndMinute: $windowEndMinute, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdUtcMs,
    updatedUtcMs,
    deletedUtcMs,
    id,
    profileId,
    reminderType,
    scheduleTimeId,
    label,
    minute,
    bucket,
    windowStartMinute,
    windowEndMinute,
    intervalMinutes,
    weekdaysMask,
    enabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.createdUtcMs == this.createdUtcMs &&
          other.updatedUtcMs == this.updatedUtcMs &&
          other.deletedUtcMs == this.deletedUtcMs &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.reminderType == this.reminderType &&
          other.scheduleTimeId == this.scheduleTimeId &&
          other.label == this.label &&
          other.minute == this.minute &&
          other.bucket == this.bucket &&
          other.windowStartMinute == this.windowStartMinute &&
          other.windowEndMinute == this.windowEndMinute &&
          other.intervalMinutes == this.intervalMinutes &&
          other.weekdaysMask == this.weekdaysMask &&
          other.enabled == this.enabled);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<int> createdUtcMs;
  final Value<int> updatedUtcMs;
  final Value<int?> deletedUtcMs;
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> reminderType;
  final Value<String?> scheduleTimeId;
  final Value<String?> label;
  final Value<int?> minute;
  final Value<String?> bucket;
  final Value<int?> windowStartMinute;
  final Value<int?> windowEndMinute;
  final Value<int?> intervalMinutes;
  final Value<int> weekdaysMask;
  final Value<bool> enabled;
  final Value<int> rowid;
  const RemindersCompanion({
    this.createdUtcMs = const Value.absent(),
    this.updatedUtcMs = const Value.absent(),
    this.deletedUtcMs = const Value.absent(),
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.reminderType = const Value.absent(),
    this.scheduleTimeId = const Value.absent(),
    this.label = const Value.absent(),
    this.minute = const Value.absent(),
    this.bucket = const Value.absent(),
    this.windowStartMinute = const Value.absent(),
    this.windowEndMinute = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required int createdUtcMs,
    required int updatedUtcMs,
    this.deletedUtcMs = const Value.absent(),
    required String id,
    required String profileId,
    required String reminderType,
    this.scheduleTimeId = const Value.absent(),
    this.label = const Value.absent(),
    this.minute = const Value.absent(),
    this.bucket = const Value.absent(),
    this.windowStartMinute = const Value.absent(),
    this.windowEndMinute = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdUtcMs = Value(createdUtcMs),
       updatedUtcMs = Value(updatedUtcMs),
       id = Value(id),
       profileId = Value(profileId),
       reminderType = Value(reminderType);
  static Insertable<ReminderRow> custom({
    Expression<int>? createdUtcMs,
    Expression<int>? updatedUtcMs,
    Expression<int>? deletedUtcMs,
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? reminderType,
    Expression<String>? scheduleTimeId,
    Expression<String>? label,
    Expression<int>? minute,
    Expression<String>? bucket,
    Expression<int>? windowStartMinute,
    Expression<int>? windowEndMinute,
    Expression<int>? intervalMinutes,
    Expression<int>? weekdaysMask,
    Expression<bool>? enabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdUtcMs != null) 'created_utc_ms': createdUtcMs,
      if (updatedUtcMs != null) 'updated_utc_ms': updatedUtcMs,
      if (deletedUtcMs != null) 'deleted_utc_ms': deletedUtcMs,
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (reminderType != null) 'reminder_type': reminderType,
      if (scheduleTimeId != null) 'schedule_time_id': scheduleTimeId,
      if (label != null) 'label': label,
      if (minute != null) 'minute': minute,
      if (bucket != null) 'bucket': bucket,
      if (windowStartMinute != null) 'window_start_minute': windowStartMinute,
      if (windowEndMinute != null) 'window_end_minute': windowEndMinute,
      if (intervalMinutes != null) 'interval_hours': intervalMinutes,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (enabled != null) 'enabled': enabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? createdUtcMs,
    Value<int>? updatedUtcMs,
    Value<int?>? deletedUtcMs,
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? reminderType,
    Value<String?>? scheduleTimeId,
    Value<String?>? label,
    Value<int?>? minute,
    Value<String?>? bucket,
    Value<int?>? windowStartMinute,
    Value<int?>? windowEndMinute,
    Value<int?>? intervalMinutes,
    Value<int>? weekdaysMask,
    Value<bool>? enabled,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      createdUtcMs: createdUtcMs ?? this.createdUtcMs,
      updatedUtcMs: updatedUtcMs ?? this.updatedUtcMs,
      deletedUtcMs: deletedUtcMs ?? this.deletedUtcMs,
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      reminderType: reminderType ?? this.reminderType,
      scheduleTimeId: scheduleTimeId ?? this.scheduleTimeId,
      label: label ?? this.label,
      minute: minute ?? this.minute,
      bucket: bucket ?? this.bucket,
      windowStartMinute: windowStartMinute ?? this.windowStartMinute,
      windowEndMinute: windowEndMinute ?? this.windowEndMinute,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      enabled: enabled ?? this.enabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdUtcMs.present) {
      map['created_utc_ms'] = Variable<int>(createdUtcMs.value);
    }
    if (updatedUtcMs.present) {
      map['updated_utc_ms'] = Variable<int>(updatedUtcMs.value);
    }
    if (deletedUtcMs.present) {
      map['deleted_utc_ms'] = Variable<int>(deletedUtcMs.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (reminderType.present) {
      map['reminder_type'] = Variable<String>(reminderType.value);
    }
    if (scheduleTimeId.present) {
      map['schedule_time_id'] = Variable<String>(scheduleTimeId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(bucket.value);
    }
    if (windowStartMinute.present) {
      map['window_start_minute'] = Variable<int>(windowStartMinute.value);
    }
    if (windowEndMinute.present) {
      map['window_end_minute'] = Variable<int>(windowEndMinute.value);
    }
    if (intervalMinutes.present) {
      map['interval_hours'] = Variable<int>(intervalMinutes.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('createdUtcMs: $createdUtcMs, ')
          ..write('updatedUtcMs: $updatedUtcMs, ')
          ..write('deletedUtcMs: $deletedUtcMs, ')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('reminderType: $reminderType, ')
          ..write('scheduleTimeId: $scheduleTimeId, ')
          ..write('label: $label, ')
          ..write('minute: $minute, ')
          ..write('bucket: $bucket, ')
          ..write('windowStartMinute: $windowStartMinute, ')
          ..write('windowEndMinute: $windowEndMinute, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('enabled: $enabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderMedicinesTable extends ReminderMedicines
    with TableInfo<$ReminderMedicinesTable, ReminderMedicine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderMedicinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<String> reminderId = GeneratedColumn<String>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reminders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [reminderId, medicineId, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_medicines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderMedicine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {reminderId, medicineId};
  @override
  ReminderMedicine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderMedicine(
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ReminderMedicinesTable createAlias(String alias) {
    return $ReminderMedicinesTable(attachedDatabase, alias);
  }
}

class ReminderMedicine extends DataClass
    implements Insertable<ReminderMedicine> {
  /// The reminder.
  final String reminderId;

  /// The medicine.
  final String medicineId;

  /// Order in the reminder's list.
  final int sortOrder;
  const ReminderMedicine({
    required this.reminderId,
    required this.medicineId,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['reminder_id'] = Variable<String>(reminderId);
    map['medicine_id'] = Variable<String>(medicineId);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ReminderMedicinesCompanion toCompanion(bool nullToAbsent) {
    return ReminderMedicinesCompanion(
      reminderId: Value(reminderId),
      medicineId: Value(medicineId),
      sortOrder: Value(sortOrder),
    );
  }

  factory ReminderMedicine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderMedicine(
      reminderId: serializer.fromJson<String>(json['reminderId']),
      medicineId: serializer.fromJson<String>(json['medicineId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'reminderId': serializer.toJson<String>(reminderId),
      'medicineId': serializer.toJson<String>(medicineId),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ReminderMedicine copyWith({
    String? reminderId,
    String? medicineId,
    int? sortOrder,
  }) => ReminderMedicine(
    reminderId: reminderId ?? this.reminderId,
    medicineId: medicineId ?? this.medicineId,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ReminderMedicine copyWithCompanion(ReminderMedicinesCompanion data) {
    return ReminderMedicine(
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderMedicine(')
          ..write('reminderId: $reminderId, ')
          ..write('medicineId: $medicineId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(reminderId, medicineId, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderMedicine &&
          other.reminderId == this.reminderId &&
          other.medicineId == this.medicineId &&
          other.sortOrder == this.sortOrder);
}

class ReminderMedicinesCompanion extends UpdateCompanion<ReminderMedicine> {
  final Value<String> reminderId;
  final Value<String> medicineId;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ReminderMedicinesCompanion({
    this.reminderId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderMedicinesCompanion.insert({
    required String reminderId,
    required String medicineId,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : reminderId = Value(reminderId),
       medicineId = Value(medicineId);
  static Insertable<ReminderMedicine> custom({
    Expression<String>? reminderId,
    Expression<String>? medicineId,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (reminderId != null) 'reminder_id': reminderId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderMedicinesCompanion copyWith({
    Value<String>? reminderId,
    Value<String>? medicineId,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ReminderMedicinesCompanion(
      reminderId: reminderId ?? this.reminderId,
      medicineId: medicineId ?? this.medicineId,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (reminderId.present) {
      map['reminder_id'] = Variable<String>(reminderId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderMedicinesCompanion(')
          ..write('reminderId: $reminderId, ')
          ..write('medicineId: $medicineId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderNotificationsTable extends ReminderNotifications
    with TableInfo<$ReminderNotificationsTable, ReminderNotificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<String> reminderId = GeneratedColumn<String>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reminders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fireMinuteMeta = const VerificationMeta(
    'fireMinute',
  );
  @override
  late final GeneratedColumn<int> fireMinute = GeneratedColumn<int>(
    'fire_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    notificationId,
    reminderId,
    fireMinute,
    weekday,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderNotificationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('fire_minute')) {
      context.handle(
        _fireMinuteMeta,
        fireMinute.isAcceptableOrUnknown(data['fire_minute']!, _fireMinuteMeta),
      );
    } else if (isInserting) {
      context.missing(_fireMinuteMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {notificationId};
  @override
  ReminderNotificationRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderNotificationRow(
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_id'],
      )!,
      fireMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fire_minute'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      ),
    );
  }

  @override
  $ReminderNotificationsTable createAlias(String alias) {
    return $ReminderNotificationsTable(attachedDatabase, alias);
  }
}

class ReminderNotificationRow extends DataClass
    implements Insertable<ReminderNotificationRow> {
  /// Positive 31-bit id, allocated sequentially.
  final int notificationId;

  /// The reminder.
  final String reminderId;

  /// The minute of the day the notification fires.
  final int fireMinute;

  /// The weekday, or NULL for every day.
  final int? weekday;
  const ReminderNotificationRow({
    required this.notificationId,
    required this.reminderId,
    required this.fireMinute,
    this.weekday,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['notification_id'] = Variable<int>(notificationId);
    map['reminder_id'] = Variable<String>(reminderId);
    map['fire_minute'] = Variable<int>(fireMinute);
    if (!nullToAbsent || weekday != null) {
      map['weekday'] = Variable<int>(weekday);
    }
    return map;
  }

  ReminderNotificationsCompanion toCompanion(bool nullToAbsent) {
    return ReminderNotificationsCompanion(
      notificationId: Value(notificationId),
      reminderId: Value(reminderId),
      fireMinute: Value(fireMinute),
      weekday: weekday == null && nullToAbsent
          ? const Value.absent()
          : Value(weekday),
    );
  }

  factory ReminderNotificationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderNotificationRow(
      notificationId: serializer.fromJson<int>(json['notificationId']),
      reminderId: serializer.fromJson<String>(json['reminderId']),
      fireMinute: serializer.fromJson<int>(json['fireMinute']),
      weekday: serializer.fromJson<int?>(json['weekday']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'notificationId': serializer.toJson<int>(notificationId),
      'reminderId': serializer.toJson<String>(reminderId),
      'fireMinute': serializer.toJson<int>(fireMinute),
      'weekday': serializer.toJson<int?>(weekday),
    };
  }

  ReminderNotificationRow copyWith({
    int? notificationId,
    String? reminderId,
    int? fireMinute,
    Value<int?> weekday = const Value.absent(),
  }) => ReminderNotificationRow(
    notificationId: notificationId ?? this.notificationId,
    reminderId: reminderId ?? this.reminderId,
    fireMinute: fireMinute ?? this.fireMinute,
    weekday: weekday.present ? weekday.value : this.weekday,
  );
  ReminderNotificationRow copyWithCompanion(
    ReminderNotificationsCompanion data,
  ) {
    return ReminderNotificationRow(
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      fireMinute: data.fireMinute.present
          ? data.fireMinute.value
          : this.fireMinute,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderNotificationRow(')
          ..write('notificationId: $notificationId, ')
          ..write('reminderId: $reminderId, ')
          ..write('fireMinute: $fireMinute, ')
          ..write('weekday: $weekday')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(notificationId, reminderId, fireMinute, weekday);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderNotificationRow &&
          other.notificationId == this.notificationId &&
          other.reminderId == this.reminderId &&
          other.fireMinute == this.fireMinute &&
          other.weekday == this.weekday);
}

class ReminderNotificationsCompanion
    extends UpdateCompanion<ReminderNotificationRow> {
  final Value<int> notificationId;
  final Value<String> reminderId;
  final Value<int> fireMinute;
  final Value<int?> weekday;
  const ReminderNotificationsCompanion({
    this.notificationId = const Value.absent(),
    this.reminderId = const Value.absent(),
    this.fireMinute = const Value.absent(),
    this.weekday = const Value.absent(),
  });
  ReminderNotificationsCompanion.insert({
    this.notificationId = const Value.absent(),
    required String reminderId,
    required int fireMinute,
    this.weekday = const Value.absent(),
  }) : reminderId = Value(reminderId),
       fireMinute = Value(fireMinute);
  static Insertable<ReminderNotificationRow> custom({
    Expression<int>? notificationId,
    Expression<String>? reminderId,
    Expression<int>? fireMinute,
    Expression<int>? weekday,
  }) {
    return RawValuesInsertable({
      if (notificationId != null) 'notification_id': notificationId,
      if (reminderId != null) 'reminder_id': reminderId,
      if (fireMinute != null) 'fire_minute': fireMinute,
      if (weekday != null) 'weekday': weekday,
    });
  }

  ReminderNotificationsCompanion copyWith({
    Value<int>? notificationId,
    Value<String>? reminderId,
    Value<int>? fireMinute,
    Value<int?>? weekday,
  }) {
    return ReminderNotificationsCompanion(
      notificationId: notificationId ?? this.notificationId,
      reminderId: reminderId ?? this.reminderId,
      fireMinute: fireMinute ?? this.fireMinute,
      weekday: weekday ?? this.weekday,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (reminderId.present) {
      map['reminder_id'] = Variable<String>(reminderId.value);
    }
    if (fireMinute.present) {
      map['fire_minute'] = Variable<int>(fireMinute.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderNotificationsCompanion(')
          ..write('notificationId: $notificationId, ')
          ..write('reminderId: $reminderId, ')
          ..write('fireMinute: $fireMinute, ')
          ..write('weekday: $weekday')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $LabelsTable labels = $LabelsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $DoctorVisitsTable doctorVisits = $DoctorVisitsTable(this);
  late final $SymptomsTable symptoms = $SymptomsTable(this);
  late final $DoctorVisitSymptomsTable doctorVisitSymptoms =
      $DoctorVisitSymptomsTable(this);
  late final $MedicinesTable medicines = $MedicinesTable(this);
  late final $MedicineScheduleTimesTable medicineScheduleTimes =
      $MedicineScheduleTimesTable(this);
  late final $MedicineDosesTable medicineDoses = $MedicineDosesTable(this);
  late final $MedicineDoseItemsTable medicineDoseItems =
      $MedicineDoseItemsTable(this);
  late final $MedicineDoseItemReplacedTable medicineDoseItemReplaced =
      $MedicineDoseItemReplacedTable(this);
  late final $FoodEntriesTable foodEntries = $FoodEntriesTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $SymptomSectionsTable symptomSections = $SymptomSectionsTable(
    this,
  );
  late final $SymptomEntriesTable symptomEntries = $SymptomEntriesTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $AttachmentDataTable attachmentData = $AttachmentDataTable(this);
  late final $AttachmentThumbsTable attachmentThumbs = $AttachmentThumbsTable(
    this,
  );
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $ReminderMedicinesTable reminderMedicines =
      $ReminderMedicinesTable(this);
  late final $ReminderNotificationsTable reminderNotifications =
      $ReminderNotificationsTable(this);
  late final Index idxDoctorVisitsStart = Index(
    'idx_doctor_visits_start',
    'CREATE INDEX idx_doctor_visits_start ON doctor_visits (profile_id, deleted_utc_ms, start_sort_utc_ms)',
  );
  late final Index idxDoctorVisitsEnd = Index(
    'idx_doctor_visits_end',
    'CREATE INDEX idx_doctor_visits_end ON doctor_visits (profile_id, deleted_utc_ms, end_sort_utc_ms)',
  );
  late final Index idxDoctorVisitsCreated = Index(
    'idx_doctor_visits_created',
    'CREATE INDEX idx_doctor_visits_created ON doctor_visits (profile_id, deleted_utc_ms, created_utc_ms)',
  );
  late final Index idxMedicinesName = Index(
    'idx_medicines_name',
    'CREATE INDEX idx_medicines_name ON medicines (profile_id, name_norm)',
  );
  late final Index idxMedicineDosesStart = Index(
    'idx_medicine_doses_start',
    'CREATE INDEX idx_medicine_doses_start ON medicine_doses (profile_id, deleted_utc_ms, start_sort_utc_ms)',
  );
  late final Index idxMedicineDosesCreated = Index(
    'idx_medicine_doses_created',
    'CREATE INDEX idx_medicine_doses_created ON medicine_doses (profile_id, deleted_utc_ms, created_utc_ms)',
  );
  late final Index idxFoodEntriesStart = Index(
    'idx_food_entries_start',
    'CREATE INDEX idx_food_entries_start ON food_entries (profile_id, deleted_utc_ms, start_sort_utc_ms)',
  );
  late final Index idxFoodEntriesEnd = Index(
    'idx_food_entries_end',
    'CREATE INDEX idx_food_entries_end ON food_entries (profile_id, deleted_utc_ms, end_sort_utc_ms)',
  );
  late final Index idxFoodEntriesCreated = Index(
    'idx_food_entries_created',
    'CREATE INDEX idx_food_entries_created ON food_entries (profile_id, deleted_utc_ms, created_utc_ms)',
  );
  late final Index idxActivitiesStart = Index(
    'idx_activities_start',
    'CREATE INDEX idx_activities_start ON activities (profile_id, deleted_utc_ms, start_sort_utc_ms)',
  );
  late final Index idxActivitiesEnd = Index(
    'idx_activities_end',
    'CREATE INDEX idx_activities_end ON activities (profile_id, deleted_utc_ms, end_sort_utc_ms)',
  );
  late final Index idxActivitiesCreated = Index(
    'idx_activities_created',
    'CREATE INDEX idx_activities_created ON activities (profile_id, deleted_utc_ms, created_utc_ms)',
  );
  late final Index idxSymptomsStart = Index(
    'idx_symptoms_start',
    'CREATE INDEX idx_symptoms_start ON symptoms (profile_id, deleted_utc_ms, start_sort_utc_ms)',
  );
  late final Index idxSymptomsEnd = Index(
    'idx_symptoms_end',
    'CREATE INDEX idx_symptoms_end ON symptoms (profile_id, deleted_utc_ms, end_sort_utc_ms)',
  );
  late final Index idxSymptomsCreated = Index(
    'idx_symptoms_created',
    'CREATE INDEX idx_symptoms_created ON symptoms (profile_id, deleted_utc_ms, created_utc_ms)',
  );
  late final Index idxAttachmentsOwner = Index(
    'idx_attachments_owner',
    'CREATE INDEX idx_attachments_owner ON attachments (owner_type, owner_id)',
  );
  late final ProfilesDao profilesDao = ProfilesDao(this as AppDatabase);
  late final LabelsDao labelsDao = LabelsDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final DoctorVisitsDao doctorVisitsDao = DoctorVisitsDao(
    this as AppDatabase,
  );
  late final MedicinesDao medicinesDao = MedicinesDao(this as AppDatabase);
  late final DosesDao dosesDao = DosesDao(this as AppDatabase);
  late final FoodDao foodDao = FoodDao(this as AppDatabase);
  late final ActivitiesDao activitiesDao = ActivitiesDao(this as AppDatabase);
  late final SymptomsDao symptomsDao = SymptomsDao(this as AppDatabase);
  late final AttachmentsDao attachmentsDao = AttachmentsDao(
    this as AppDatabase,
  );
  late final RemindersDao remindersDao = RemindersDao(this as AppDatabase);
  late final BinDao binDao = BinDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    labels,
    settings,
    doctorVisits,
    symptoms,
    doctorVisitSymptoms,
    medicines,
    medicineScheduleTimes,
    medicineDoses,
    medicineDoseItems,
    medicineDoseItemReplaced,
    foodEntries,
    activities,
    symptomSections,
    symptomEntries,
    attachments,
    attachmentData,
    attachmentThumbs,
    reminders,
    reminderMedicines,
    reminderNotifications,
    idxDoctorVisitsStart,
    idxDoctorVisitsEnd,
    idxDoctorVisitsCreated,
    idxMedicinesName,
    idxMedicineDosesStart,
    idxMedicineDosesCreated,
    idxFoodEntriesStart,
    idxFoodEntriesEnd,
    idxFoodEntriesCreated,
    idxActivitiesStart,
    idxActivitiesEnd,
    idxActivitiesCreated,
    idxSymptomsStart,
    idxSymptomsEnd,
    idxSymptomsCreated,
    idxAttachmentsOwner,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('doctor_visits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('symptoms', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'doctor_visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('doctor_visit_symptoms', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'symptoms',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('doctor_visit_symptoms', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medicines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'doctor_visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medicines', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medicine_schedule_times', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medicine_doses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicine_doses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medicine_dose_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medicine_dose_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicine_dose_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('medicine_dose_item_replaced', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('medicine_dose_item_replaced', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activities', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'symptoms',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('symptom_sections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'symptoms',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('symptom_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'symptom_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('symptom_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attachments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachment_data', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attachments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachment_thumbs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicine_schedule_times',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_medicines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_medicines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_notifications', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required int createdUtcMs,
  required int updatedUtcMs,
  Value<int?> deletedUtcMs,
  required String id,
  required String name,
  required String nameNorm,
  Value<String?> dateOfBirth,
  Value<String?> doctorNotes,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<int> createdUtcMs,
  Value<int> updatedUtcMs,
  Value<int?> deletedUtcMs,
  Value<String> id,
  Value<String> name,
  Value<String> nameNorm,
  Value<String?> dateOfBirth,
  Value<String?> doctorNotes,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DoctorVisitsTable, List<DoctorVisitRow>>
  _doctorVisitsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doctorVisits,
    aliasName: 'profiles__id__doctor_visits__profile_id',
  );

  $$DoctorVisitsTableProcessedTableManager get doctorVisitsRefs {
    final manager = $$DoctorVisitsTableTableManager(
      $_db,
      $_db.doctorVisits,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_doctorVisitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SymptomsTable, List<SymptomRow>>
  _symptomsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.symptoms,
    aliasName: 'profiles__id__symptoms__profile_id',
  );

  $$SymptomsTableProcessedTableManager get symptomsRefs {
    final manager = $$SymptomsTableTableManager(
      $_db,
      $_db.symptoms,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_symptomsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicinesTable, List<MedicineRow>>
  _medicinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medicines,
    aliasName: 'profiles__id__medicines__profile_id',
  );

  $$MedicinesTableProcessedTableManager get medicinesRefs {
    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicineDosesTable, List<MedicineDoseRow>>
  _medicineDosesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medicineDoses,
    aliasName: 'profiles__id__medicine_doses__profile_id',
  );

  $$MedicineDosesTableProcessedTableManager get medicineDosesRefs {
    final manager = $$MedicineDosesTableTableManager(
      $_db,
      $_db.medicineDoses,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicineDosesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FoodEntriesTable, List<FoodEntryRow>>
  _foodEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodEntries,
    aliasName: 'profiles__id__food_entries__profile_id',
  );

  $$FoodEntriesTableProcessedTableManager get foodEntriesRefs {
    final manager = $$FoodEntriesTableTableManager(
      $_db,
      $_db.foodEntries,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActivitiesTable, List<ActivityRow>>
  _activitiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activities,
    aliasName: 'profiles__id__activities__profile_id',
  );

  $$ActivitiesTableProcessedTableManager get activitiesRefs {
    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_activitiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<AttachmentRow>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'profiles__id__attachments__profile_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<ReminderRow>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'profiles__id__reminders__profile_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameNorm => $composableBuilder(
    column: $table.nameNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doctorNotes => $composableBuilder(
    column: $table.doctorNotes,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> doctorVisitsRefs(
    Expression<bool> Function($$DoctorVisitsTableFilterComposer f) f,
  ) {
    final $$DoctorVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableFilterComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> symptomsRefs(
    Expression<bool> Function($$SymptomsTableFilterComposer f) f,
  ) {
    final $$SymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableFilterComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicinesRefs(
    Expression<bool> Function($$MedicinesTableFilterComposer f) f,
  ) {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicineDosesRefs(
    Expression<bool> Function($$MedicineDosesTableFilterComposer f) f,
  ) {
    final $$MedicineDosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicineDoses,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDosesTableFilterComposer(
            $db: $db,
            $table: $db.medicineDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> foodEntriesRefs(
    Expression<bool> Function($$FoodEntriesTableFilterComposer f) f,
  ) {
    final $$FoodEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activitiesRefs(
    Expression<bool> Function($$ActivitiesTableFilterComposer f) f,
  ) {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameNorm => $composableBuilder(
    column: $table.nameNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorNotes => $composableBuilder(
    column: $table.doctorNotes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameNorm =>
      $composableBuilder(column: $table.nameNorm, builder: (column) => column);

  GeneratedColumn<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doctorNotes => $composableBuilder(
    column: $table.doctorNotes,
    builder: (column) => column,
  );

  Expression<T> doctorVisitsRefs<T extends Object>(
    Expression<T> Function($$DoctorVisitsTableAnnotationComposer a) f,
  ) {
    final $$DoctorVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> symptomsRefs<T extends Object>(
    Expression<T> Function($$SymptomsTableAnnotationComposer a) f,
  ) {
    final $$SymptomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicinesRefs<T extends Object>(
    Expression<T> Function($$MedicinesTableAnnotationComposer a) f,
  ) {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicineDosesRefs<T extends Object>(
    Expression<T> Function($$MedicineDosesTableAnnotationComposer a) f,
  ) {
    final $$MedicineDosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicineDoses,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDosesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicineDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> foodEntriesRefs<T extends Object>(
    Expression<T> Function($$FoodEntriesTableAnnotationComposer a) f,
  ) {
    final $$FoodEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activitiesRefs<T extends Object>(
    Expression<T> Function($$ActivitiesTableAnnotationComposer a) f,
  ) {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (ProfileRow, $$ProfilesTableReferences),
          ProfileRow,
          PrefetchHooks Function({
            bool doctorVisitsRefs,
            bool symptomsRefs,
            bool medicinesRefs,
            bool medicineDosesRefs,
            bool foodEntriesRefs,
            bool activitiesRefs,
            bool attachmentsRefs,
            bool remindersRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameNorm = const Value.absent(),
                Value<String?> dateOfBirth = const Value.absent(),
                Value<String?> doctorNotes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                name: name,
                nameNorm: nameNorm,
                dateOfBirth: dateOfBirth,
                doctorNotes: doctorNotes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String name,
                required String nameNorm,
                Value<String?> dateOfBirth = const Value.absent(),
                Value<String?> doctorNotes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                name: name,
                nameNorm: nameNorm,
                dateOfBirth: dateOfBirth,
                doctorNotes: doctorNotes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                doctorVisitsRefs = false,
                symptomsRefs = false,
                medicinesRefs = false,
                medicineDosesRefs = false,
                foodEntriesRefs = false,
                activitiesRefs = false,
                attachmentsRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (doctorVisitsRefs) db.doctorVisits,
                    if (symptomsRefs) db.symptoms,
                    if (medicinesRefs) db.medicines,
                    if (medicineDosesRefs) db.medicineDoses,
                    if (foodEntriesRefs) db.foodEntries,
                    if (activitiesRefs) db.activities,
                    if (attachmentsRefs) db.attachments,
                    if (remindersRefs) db.reminders,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (doctorVisitsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          DoctorVisitRow,
                          $DoctorVisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._doctorVisitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).doctorVisitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (symptomsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          SymptomRow,
                          $SymptomsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._symptomsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).symptomsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (medicinesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          MedicineRow,
                          $MedicinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._medicinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (medicineDosesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          MedicineDoseRow,
                          $MedicineDosesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._medicineDosesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicineDosesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (foodEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          FoodEntryRow,
                          $FoodEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._foodEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).foodEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (activitiesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          ActivityRow,
                          $ActivitiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._activitiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).activitiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          AttachmentRow,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          ReminderRow,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, $$ProfilesTableReferences),
      ProfileRow,
      PrefetchHooks Function({
        bool doctorVisitsRefs,
        bool symptomsRefs,
        bool medicinesRefs,
        bool medicineDosesRefs,
        bool foodEntriesRefs,
        bool activitiesRefs,
        bool attachmentsRefs,
        bool remindersRefs,
      })
    >;
typedef $$LabelsTableCreateCompanionBuilder = LabelsCompanion Function({
  required String id,
  required String labelType,
  required String value,
  required String valueNorm,
  required int createdUtcMs,
  required int updatedUtcMs,
  Value<int> rowid,
});
typedef $$LabelsTableUpdateCompanionBuilder = LabelsCompanion Function({
  Value<String> id,
  Value<String> labelType,
  Value<String> value,
  Value<String> valueNorm,
  Value<int> createdUtcMs,
  Value<int> updatedUtcMs,
  Value<int> rowid,
});

class $$LabelsTableFilterComposer
    extends Composer<_$AppDatabase, $LabelsTable> {
  $$LabelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelType => $composableBuilder(
    column: $table.labelType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueNorm => $composableBuilder(
    column: $table.valueNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LabelsTableOrderingComposer
    extends Composer<_$AppDatabase, $LabelsTable> {
  $$LabelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelType => $composableBuilder(
    column: $table.labelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueNorm => $composableBuilder(
    column: $table.valueNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LabelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LabelsTable> {
  $$LabelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get labelType =>
      $composableBuilder(column: $table.labelType, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get valueNorm =>
      $composableBuilder(column: $table.valueNorm, builder: (column) => column);

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );
}

class $$LabelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LabelsTable,
          LabelRow,
          $$LabelsTableFilterComposer,
          $$LabelsTableOrderingComposer,
          $$LabelsTableAnnotationComposer,
          $$LabelsTableCreateCompanionBuilder,
          $$LabelsTableUpdateCompanionBuilder,
          (LabelRow, BaseReferences<_$AppDatabase, $LabelsTable, LabelRow>),
          LabelRow,
          PrefetchHooks Function()
        > {
  $$LabelsTableTableManager(_$AppDatabase db, $LabelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LabelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LabelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LabelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> labelType = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<String> valueNorm = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabelsCompanion(
                id: id,
                labelType: labelType,
                value: value,
                valueNorm: valueNorm,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String labelType,
                required String value,
                required String valueNorm,
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int> rowid = const Value.absent(),
              }) => LabelsCompanion.insert(
                id: id,
                labelType: labelType,
                value: value,
                valueNorm: valueNorm,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LabelsTable, LabelRow>(table),
                  BaseReferences<_$AppDatabase, $LabelsTable, LabelRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LabelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LabelsTable,
      LabelRow,
      $$LabelsTableFilterComposer,
      $$LabelsTableOrderingComposer,
      $$LabelsTableAnnotationComposer,
      $$LabelsTableCreateCompanionBuilder,
      $$LabelsTableUpdateCompanionBuilder,
      (LabelRow, BaseReferences<_$AppDatabase, $LabelsTable, LabelRow>),
      LabelRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$DoctorVisitsTableCreateCompanionBuilder =
    DoctorVisitsCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      Value<String?> endKind,
      Value<String?> endLocalDate,
      Value<int?> endMinute,
      Value<String?> endBucket,
      Value<String?> endTzId,
      Value<int?> endUtcOffsetMin,
      Value<int?> endSortUtcMs,
      required int createdUtcMs,
      required int updatedUtcMs,
      Value<int?> deletedUtcMs,
      required String id,
      required String profileId,
      Value<String?> reasonType,
      Value<String?> reasonText,
      Value<String?> hospitalName,
      Value<String?> hospitalNorm,
      Value<String?> doctorName,
      Value<String?> doctorNorm,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$DoctorVisitsTableUpdateCompanionBuilder =
    DoctorVisitsCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      Value<String?> endKind,
      Value<String?> endLocalDate,
      Value<int?> endMinute,
      Value<String?> endBucket,
      Value<String?> endTzId,
      Value<int?> endUtcOffsetMin,
      Value<int?> endSortUtcMs,
      Value<int> createdUtcMs,
      Value<int> updatedUtcMs,
      Value<int?> deletedUtcMs,
      Value<String> id,
      Value<String> profileId,
      Value<String?> reasonType,
      Value<String?> reasonText,
      Value<String?> hospitalName,
      Value<String?> hospitalNorm,
      Value<String?> doctorName,
      Value<String?> doctorNorm,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$DoctorVisitsTableReferences
    extends BaseReferences<_$AppDatabase, $DoctorVisitsTable, DoctorVisitRow> {
  $$DoctorVisitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('doctor_visits__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $DoctorVisitSymptomsTable,
    List<DoctorVisitSymptomRow>
  >
  _doctorVisitSymptomsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.doctorVisitSymptoms,
        aliasName: 'doctor_visits__id__doctor_visit_symptoms__visit_id',
      );

  $$DoctorVisitSymptomsTableProcessedTableManager get doctorVisitSymptomsRefs {
    final manager = $$DoctorVisitSymptomsTableTableManager(
      $_db,
      $_db.doctorVisitSymptoms,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _doctorVisitSymptomsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicinesTable, List<MedicineRow>>
  _medicinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medicines,
    aliasName: 'doctor_visits__id__medicines__prescribed_visit_id',
  );

  $$MedicinesTableProcessedTableManager get medicinesRefs {
    final manager = $$MedicinesTableTableManager($_db, $_db.medicines).filter(
      (f) => f.prescribedVisitId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_medicinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DoctorVisitsTableFilterComposer
    extends Composer<_$AppDatabase, $DoctorVisitsTable> {
  $$DoctorVisitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonType => $composableBuilder(
    column: $table.reasonType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonText => $composableBuilder(
    column: $table.reasonText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hospitalName => $composableBuilder(
    column: $table.hospitalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hospitalNorm => $composableBuilder(
    column: $table.hospitalNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doctorName => $composableBuilder(
    column: $table.doctorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doctorNorm => $composableBuilder(
    column: $table.doctorNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> doctorVisitSymptomsRefs(
    Expression<bool> Function($$DoctorVisitSymptomsTableFilterComposer f) f,
  ) {
    final $$DoctorVisitSymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doctorVisitSymptoms,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitSymptomsTableFilterComposer(
            $db: $db,
            $table: $db.doctorVisitSymptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicinesRefs(
    Expression<bool> Function($$MedicinesTableFilterComposer f) f,
  ) {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.prescribedVisitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DoctorVisitsTableOrderingComposer
    extends Composer<_$AppDatabase, $DoctorVisitsTable> {
  $$DoctorVisitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonType => $composableBuilder(
    column: $table.reasonType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonText => $composableBuilder(
    column: $table.reasonText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hospitalName => $composableBuilder(
    column: $table.hospitalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hospitalNorm => $composableBuilder(
    column: $table.hospitalNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorName => $composableBuilder(
    column: $table.doctorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorNorm => $composableBuilder(
    column: $table.doctorNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoctorVisitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoctorVisitsTable> {
  $$DoctorVisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTzId =>
      $composableBuilder(column: $table.startTzId, builder: (column) => column);

  GeneratedColumn<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endKind =>
      $composableBuilder(column: $table.endKind, builder: (column) => column);

  GeneratedColumn<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<String> get endBucket =>
      $composableBuilder(column: $table.endBucket, builder: (column) => column);

  GeneratedColumn<String> get endTzId =>
      $composableBuilder(column: $table.endTzId, builder: (column) => column);

  GeneratedColumn<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reasonType => $composableBuilder(
    column: $table.reasonType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonText => $composableBuilder(
    column: $table.reasonText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hospitalName => $composableBuilder(
    column: $table.hospitalName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hospitalNorm => $composableBuilder(
    column: $table.hospitalNorm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doctorName => $composableBuilder(
    column: $table.doctorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doctorNorm => $composableBuilder(
    column: $table.doctorNorm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> doctorVisitSymptomsRefs<T extends Object>(
    Expression<T> Function($$DoctorVisitSymptomsTableAnnotationComposer a) f,
  ) {
    final $$DoctorVisitSymptomsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.doctorVisitSymptoms,
          getReferencedColumn: (t) => t.visitId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DoctorVisitSymptomsTableAnnotationComposer(
                $db: $db,
                $table: $db.doctorVisitSymptoms,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> medicinesRefs<T extends Object>(
    Expression<T> Function($$MedicinesTableAnnotationComposer a) f,
  ) {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.prescribedVisitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DoctorVisitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoctorVisitsTable,
          DoctorVisitRow,
          $$DoctorVisitsTableFilterComposer,
          $$DoctorVisitsTableOrderingComposer,
          $$DoctorVisitsTableAnnotationComposer,
          $$DoctorVisitsTableCreateCompanionBuilder,
          $$DoctorVisitsTableUpdateCompanionBuilder,
          (DoctorVisitRow, $$DoctorVisitsTableReferences),
          DoctorVisitRow,
          PrefetchHooks Function({
            bool profileId,
            bool doctorVisitSymptomsRefs,
            bool medicinesRefs,
          })
        > {
  $$DoctorVisitsTableTableManager(_$AppDatabase db, $DoctorVisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoctorVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoctorVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoctorVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> reasonType = const Value.absent(),
                Value<String?> reasonText = const Value.absent(),
                Value<String?> hospitalName = const Value.absent(),
                Value<String?> hospitalNorm = const Value.absent(),
                Value<String?> doctorName = const Value.absent(),
                Value<String?> doctorNorm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoctorVisitsCompanion(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                reasonType: reasonType,
                reasonText: reasonText,
                hospitalName: hospitalName,
                hospitalNorm: hospitalNorm,
                doctorName: doctorName,
                doctorNorm: doctorNorm,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                Value<String?> reasonType = const Value.absent(),
                Value<String?> reasonText = const Value.absent(),
                Value<String?> hospitalName = const Value.absent(),
                Value<String?> hospitalNorm = const Value.absent(),
                Value<String?> doctorName = const Value.absent(),
                Value<String?> doctorNorm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoctorVisitsCompanion.insert(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                reasonType: reasonType,
                reasonText: reasonText,
                hospitalName: hospitalName,
                hospitalNorm: hospitalNorm,
                doctorName: doctorName,
                doctorNorm: doctorNorm,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoctorVisitsTable, DoctorVisitRow>(table),
                  $$DoctorVisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                doctorVisitSymptomsRefs = false,
                medicinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (doctorVisitSymptomsRefs) db.doctorVisitSymptoms,
                    if (medicinesRefs) db.medicines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$DoctorVisitsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$DoctorVisitsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (doctorVisitSymptomsRefs)
                        await $_getPrefetchedDataByColumns<
                          DoctorVisitRow,
                          $DoctorVisitsTable,
                          DoctorVisitSymptomRow,
                          $DoctorVisitSymptomsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DoctorVisitsTableReferences
                              ._doctorVisitSymptomsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DoctorVisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).doctorVisitSymptomsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (medicinesRefs)
                        await $_getPrefetchedDataByColumns<
                          DoctorVisitRow,
                          $DoctorVisitsTable,
                          MedicineRow,
                          $MedicinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DoctorVisitsTableReferences
                              ._medicinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DoctorVisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'prescribed_visit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DoctorVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoctorVisitsTable,
      DoctorVisitRow,
      $$DoctorVisitsTableFilterComposer,
      $$DoctorVisitsTableOrderingComposer,
      $$DoctorVisitsTableAnnotationComposer,
      $$DoctorVisitsTableCreateCompanionBuilder,
      $$DoctorVisitsTableUpdateCompanionBuilder,
      (DoctorVisitRow, $$DoctorVisitsTableReferences),
      DoctorVisitRow,
      PrefetchHooks Function({
        bool profileId,
        bool doctorVisitSymptomsRefs,
        bool medicinesRefs,
      })
    >;
typedef $$SymptomsTableCreateCompanionBuilder = SymptomsCompanion Function({
  Value<String?> startKind,
  Value<String?> startLocalDate,
  Value<int?> startMinute,
  Value<String?> startBucket,
  Value<String?> startTzId,
  Value<int?> startUtcOffsetMin,
  Value<int?> startSortUtcMs,
  Value<String?> endKind,
  Value<String?> endLocalDate,
  Value<int?> endMinute,
  Value<String?> endBucket,
  Value<String?> endTzId,
  Value<int?> endUtcOffsetMin,
  Value<int?> endSortUtcMs,
  required int createdUtcMs,
  required int updatedUtcMs,
  Value<int?> deletedUtcMs,
  required String id,
  required String profileId,
  Value<String?> description,
  Value<String?> bodyArea,
  Value<int?> severity,
  Value<bool> isOngoing,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$SymptomsTableUpdateCompanionBuilder = SymptomsCompanion Function({
  Value<String?> startKind,
  Value<String?> startLocalDate,
  Value<int?> startMinute,
  Value<String?> startBucket,
  Value<String?> startTzId,
  Value<int?> startUtcOffsetMin,
  Value<int?> startSortUtcMs,
  Value<String?> endKind,
  Value<String?> endLocalDate,
  Value<int?> endMinute,
  Value<String?> endBucket,
  Value<String?> endTzId,
  Value<int?> endUtcOffsetMin,
  Value<int?> endSortUtcMs,
  Value<int> createdUtcMs,
  Value<int> updatedUtcMs,
  Value<int?> deletedUtcMs,
  Value<String> id,
  Value<String> profileId,
  Value<String?> description,
  Value<String?> bodyArea,
  Value<int?> severity,
  Value<bool> isOngoing,
  Value<String?> notes,
  Value<int> rowid,
});

final class $$SymptomsTableReferences
    extends BaseReferences<_$AppDatabase, $SymptomsTable, SymptomRow> {
  $$SymptomsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('symptoms__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $DoctorVisitSymptomsTable,
    List<DoctorVisitSymptomRow>
  >
  _doctorVisitSymptomsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.doctorVisitSymptoms,
        aliasName: 'symptoms__id__doctor_visit_symptoms__symptom_id',
      );

  $$DoctorVisitSymptomsTableProcessedTableManager get doctorVisitSymptomsRefs {
    final manager = $$DoctorVisitSymptomsTableTableManager(
      $_db,
      $_db.doctorVisitSymptoms,
    ).filter((f) => f.symptomId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _doctorVisitSymptomsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SymptomSectionsTable, List<SymptomSectionRow>>
  _symptomSectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.symptomSections,
    aliasName: 'symptoms__id__symptom_sections__symptom_id',
  );

  $$SymptomSectionsTableProcessedTableManager get symptomSectionsRefs {
    final manager = $$SymptomSectionsTableTableManager(
      $_db,
      $_db.symptomSections,
    ).filter((f) => f.symptomId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _symptomSectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SymptomEntriesTable, List<SymptomEntryRow>>
  _symptomEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.symptomEntries,
    aliasName: 'symptoms__id__symptom_entries__symptom_id',
  );

  $$SymptomEntriesTableProcessedTableManager get symptomEntriesRefs {
    final manager = $$SymptomEntriesTableTableManager(
      $_db,
      $_db.symptomEntries,
    ).filter((f) => f.symptomId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_symptomEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SymptomsTableFilterComposer
    extends Composer<_$AppDatabase, $SymptomsTable> {
  $$SymptomsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyArea => $composableBuilder(
    column: $table.bodyArea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOngoing => $composableBuilder(
    column: $table.isOngoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> doctorVisitSymptomsRefs(
    Expression<bool> Function($$DoctorVisitSymptomsTableFilterComposer f) f,
  ) {
    final $$DoctorVisitSymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doctorVisitSymptoms,
      getReferencedColumn: (t) => t.symptomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitSymptomsTableFilterComposer(
            $db: $db,
            $table: $db.doctorVisitSymptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> symptomSectionsRefs(
    Expression<bool> Function($$SymptomSectionsTableFilterComposer f) f,
  ) {
    final $$SymptomSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomSections,
      getReferencedColumn: (t) => t.symptomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomSectionsTableFilterComposer(
            $db: $db,
            $table: $db.symptomSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> symptomEntriesRefs(
    Expression<bool> Function($$SymptomEntriesTableFilterComposer f) f,
  ) {
    final $$SymptomEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomEntries,
      getReferencedColumn: (t) => t.symptomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomEntriesTableFilterComposer(
            $db: $db,
            $table: $db.symptomEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SymptomsTableOrderingComposer
    extends Composer<_$AppDatabase, $SymptomsTable> {
  $$SymptomsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyArea => $composableBuilder(
    column: $table.bodyArea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOngoing => $composableBuilder(
    column: $table.isOngoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SymptomsTable> {
  $$SymptomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTzId =>
      $composableBuilder(column: $table.startTzId, builder: (column) => column);

  GeneratedColumn<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endKind =>
      $composableBuilder(column: $table.endKind, builder: (column) => column);

  GeneratedColumn<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<String> get endBucket =>
      $composableBuilder(column: $table.endBucket, builder: (column) => column);

  GeneratedColumn<String> get endTzId =>
      $composableBuilder(column: $table.endTzId, builder: (column) => column);

  GeneratedColumn<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bodyArea =>
      $composableBuilder(column: $table.bodyArea, builder: (column) => column);

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<bool> get isOngoing =>
      $composableBuilder(column: $table.isOngoing, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> doctorVisitSymptomsRefs<T extends Object>(
    Expression<T> Function($$DoctorVisitSymptomsTableAnnotationComposer a) f,
  ) {
    final $$DoctorVisitSymptomsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.doctorVisitSymptoms,
          getReferencedColumn: (t) => t.symptomId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DoctorVisitSymptomsTableAnnotationComposer(
                $db: $db,
                $table: $db.doctorVisitSymptoms,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> symptomSectionsRefs<T extends Object>(
    Expression<T> Function($$SymptomSectionsTableAnnotationComposer a) f,
  ) {
    final $$SymptomSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomSections,
      getReferencedColumn: (t) => t.symptomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> symptomEntriesRefs<T extends Object>(
    Expression<T> Function($$SymptomEntriesTableAnnotationComposer a) f,
  ) {
    final $$SymptomEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomEntries,
      getReferencedColumn: (t) => t.symptomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SymptomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SymptomsTable,
          SymptomRow,
          $$SymptomsTableFilterComposer,
          $$SymptomsTableOrderingComposer,
          $$SymptomsTableAnnotationComposer,
          $$SymptomsTableCreateCompanionBuilder,
          $$SymptomsTableUpdateCompanionBuilder,
          (SymptomRow, $$SymptomsTableReferences),
          SymptomRow,
          PrefetchHooks Function({
            bool profileId,
            bool doctorVisitSymptomsRefs,
            bool symptomSectionsRefs,
            bool symptomEntriesRefs,
          })
        > {
  $$SymptomsTableTableManager(_$AppDatabase db, $SymptomsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> bodyArea = const Value.absent(),
                Value<int?> severity = const Value.absent(),
                Value<bool> isOngoing = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomsCompanion(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                description: description,
                bodyArea: bodyArea,
                severity: severity,
                isOngoing: isOngoing,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                Value<String?> description = const Value.absent(),
                Value<String?> bodyArea = const Value.absent(),
                Value<int?> severity = const Value.absent(),
                Value<bool> isOngoing = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomsCompanion.insert(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                description: description,
                bodyArea: bodyArea,
                severity: severity,
                isOngoing: isOngoing,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SymptomsTable, SymptomRow>(table),
                  $$SymptomsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                doctorVisitSymptomsRefs = false,
                symptomSectionsRefs = false,
                symptomEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (doctorVisitSymptomsRefs) db.doctorVisitSymptoms,
                    if (symptomSectionsRefs) db.symptomSections,
                    if (symptomEntriesRefs) db.symptomEntries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$SymptomsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$SymptomsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (doctorVisitSymptomsRefs)
                        await $_getPrefetchedDataByColumns<
                          SymptomRow,
                          $SymptomsTable,
                          DoctorVisitSymptomRow,
                          $DoctorVisitSymptomsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SymptomsTableReferences
                              ._doctorVisitSymptomsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SymptomsTableReferences(
                                db,
                                table,
                                p0,
                              ).doctorVisitSymptomsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'symptom_id',
                          typedResults: items,
                        ),
                      if (symptomSectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          SymptomRow,
                          $SymptomsTable,
                          SymptomSectionRow,
                          $SymptomSectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SymptomsTableReferences
                              ._symptomSectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SymptomsTableReferences(
                                db,
                                table,
                                p0,
                              ).symptomSectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'symptom_id',
                          typedResults: items,
                        ),
                      if (symptomEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SymptomRow,
                          $SymptomsTable,
                          SymptomEntryRow,
                          $SymptomEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SymptomsTableReferences
                              ._symptomEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SymptomsTableReferences(
                                db,
                                table,
                                p0,
                              ).symptomEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'symptom_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SymptomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SymptomsTable,
      SymptomRow,
      $$SymptomsTableFilterComposer,
      $$SymptomsTableOrderingComposer,
      $$SymptomsTableAnnotationComposer,
      $$SymptomsTableCreateCompanionBuilder,
      $$SymptomsTableUpdateCompanionBuilder,
      (SymptomRow, $$SymptomsTableReferences),
      SymptomRow,
      PrefetchHooks Function({
        bool profileId,
        bool doctorVisitSymptomsRefs,
        bool symptomSectionsRefs,
        bool symptomEntriesRefs,
      })
    >;
typedef $$DoctorVisitSymptomsTableCreateCompanionBuilder =
    DoctorVisitSymptomsCompanion Function({
      required String visitId,
      required String symptomId,
      Value<int> rowid,
    });
typedef $$DoctorVisitSymptomsTableUpdateCompanionBuilder =
    DoctorVisitSymptomsCompanion Function({
      Value<String> visitId,
      Value<String> symptomId,
      Value<int> rowid,
    });

final class $$DoctorVisitSymptomsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DoctorVisitSymptomsTable,
          DoctorVisitSymptomRow
        > {
  $$DoctorVisitSymptomsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DoctorVisitsTable _visitIdTable(_$AppDatabase db) => db.doctorVisits
      .createAlias('doctor_visit_symptoms__visit_id__doctor_visits__id');

  $$DoctorVisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$DoctorVisitsTableTableManager(
      $_db,
      $_db.doctorVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SymptomsTable _symptomIdTable(_$AppDatabase db) => db.symptoms
      .createAlias('doctor_visit_symptoms__symptom_id__symptoms__id');

  $$SymptomsTableProcessedTableManager get symptomId {
    final $_column = $_itemColumn<String>('symptom_id')!;

    final manager = $$SymptomsTableTableManager(
      $_db,
      $_db.symptoms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_symptomIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DoctorVisitSymptomsTableFilterComposer
    extends Composer<_$AppDatabase, $DoctorVisitSymptomsTable> {
  $$DoctorVisitSymptomsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DoctorVisitsTableFilterComposer get visitId {
    final $$DoctorVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableFilterComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SymptomsTableFilterComposer get symptomId {
    final $$SymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableFilterComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoctorVisitSymptomsTableOrderingComposer
    extends Composer<_$AppDatabase, $DoctorVisitSymptomsTable> {
  $$DoctorVisitSymptomsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DoctorVisitsTableOrderingComposer get visitId {
    final $$DoctorVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SymptomsTableOrderingComposer get symptomId {
    final $$SymptomsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableOrderingComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoctorVisitSymptomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoctorVisitSymptomsTable> {
  $$DoctorVisitSymptomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DoctorVisitsTableAnnotationComposer get visitId {
    final $$DoctorVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SymptomsTableAnnotationComposer get symptomId {
    final $$SymptomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoctorVisitSymptomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoctorVisitSymptomsTable,
          DoctorVisitSymptomRow,
          $$DoctorVisitSymptomsTableFilterComposer,
          $$DoctorVisitSymptomsTableOrderingComposer,
          $$DoctorVisitSymptomsTableAnnotationComposer,
          $$DoctorVisitSymptomsTableCreateCompanionBuilder,
          $$DoctorVisitSymptomsTableUpdateCompanionBuilder,
          (DoctorVisitSymptomRow, $$DoctorVisitSymptomsTableReferences),
          DoctorVisitSymptomRow,
          PrefetchHooks Function({bool visitId, bool symptomId})
        > {
  $$DoctorVisitSymptomsTableTableManager(
    _$AppDatabase db,
    $DoctorVisitSymptomsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoctorVisitSymptomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoctorVisitSymptomsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DoctorVisitSymptomsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> visitId = const Value.absent(),
                Value<String> symptomId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoctorVisitSymptomsCompanion(
                visitId: visitId,
                symptomId: symptomId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String visitId,
                required String symptomId,
                Value<int> rowid = const Value.absent(),
              }) => DoctorVisitSymptomsCompanion.insert(
                visitId: visitId,
                symptomId: symptomId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoctorVisitSymptomsTable, DoctorVisitSymptomRow>(
                    table,
                  ),
                  $$DoctorVisitSymptomsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false, symptomId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$DoctorVisitSymptomsTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$DoctorVisitSymptomsTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (symptomId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.symptomId,
                        referencedTable: $$DoctorVisitSymptomsTableReferences
                            ._symptomIdTable(db),
                        referencedColumn: $$DoctorVisitSymptomsTableReferences
                            ._symptomIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DoctorVisitSymptomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoctorVisitSymptomsTable,
      DoctorVisitSymptomRow,
      $$DoctorVisitSymptomsTableFilterComposer,
      $$DoctorVisitSymptomsTableOrderingComposer,
      $$DoctorVisitSymptomsTableAnnotationComposer,
      $$DoctorVisitSymptomsTableCreateCompanionBuilder,
      $$DoctorVisitSymptomsTableUpdateCompanionBuilder,
      (DoctorVisitSymptomRow, $$DoctorVisitSymptomsTableReferences),
      DoctorVisitSymptomRow,
      PrefetchHooks Function({bool visitId, bool symptomId})
    >;
typedef $$MedicinesTableCreateCompanionBuilder = MedicinesCompanion Function({
  required int createdUtcMs,
  required int updatedUtcMs,
  Value<int?> deletedUtcMs,
  required String id,
  required String profileId,
  Value<String?> name,
  Value<String?> nameNorm,
  Value<String?> strength,
  Value<String?> form,
  Value<String?> doseAmount,
  Value<bool?> isPrescribed,
  Value<String?> prescribedVisitId,
  Value<String?> courseStartDate,
  Value<String?> courseEndDate,
  Value<String> status,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$MedicinesTableUpdateCompanionBuilder = MedicinesCompanion Function({
  Value<int> createdUtcMs,
  Value<int> updatedUtcMs,
  Value<int?> deletedUtcMs,
  Value<String> id,
  Value<String> profileId,
  Value<String?> name,
  Value<String?> nameNorm,
  Value<String?> strength,
  Value<String?> form,
  Value<String?> doseAmount,
  Value<bool?> isPrescribed,
  Value<String?> prescribedVisitId,
  Value<String?> courseStartDate,
  Value<String?> courseEndDate,
  Value<String> status,
  Value<String?> notes,
  Value<int> rowid,
});

final class $$MedicinesTableReferences
    extends BaseReferences<_$AppDatabase, $MedicinesTable, MedicineRow> {
  $$MedicinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('medicines__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DoctorVisitsTable _prescribedVisitIdTable(_$AppDatabase db) => db
      .doctorVisits
      .createAlias('medicines__prescribed_visit_id__doctor_visits__id');

  $$DoctorVisitsTableProcessedTableManager? get prescribedVisitId {
    final $_column = $_itemColumn<String>('prescribed_visit_id');
    if ($_column == null) return null;
    final manager = $$DoctorVisitsTableTableManager(
      $_db,
      $_db.doctorVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prescribedVisitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MedicineScheduleTimesTable,
    List<MedicineScheduleTimeRow>
  >
  _medicineScheduleTimesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicineScheduleTimes,
        aliasName: 'medicines__id__medicine_schedule_times__medicine_id',
      );

  $$MedicineScheduleTimesTableProcessedTableManager
  get medicineScheduleTimesRefs {
    final manager = $$MedicineScheduleTimesTableTableManager(
      $_db,
      $_db.medicineScheduleTimes,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicineScheduleTimesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicineDoseItemsTable, List<MedicineDoseItemRow>>
  _medicineDoseItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicineDoseItems,
        aliasName: 'medicines__id__medicine_dose_items__medicine_id',
      );

  $$MedicineDoseItemsTableProcessedTableManager get medicineDoseItemsRefs {
    final manager = $$MedicineDoseItemsTableTableManager(
      $_db,
      $_db.medicineDoseItems,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicineDoseItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MedicineDoseItemReplacedTable,
    List<MedicineDoseItemReplacedRow>
  >
  _medicineDoseItemReplacedRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicineDoseItemReplaced,
        aliasName: 'medicines__id__medicine_dose_item_replaced__medicine_id',
      );

  $$MedicineDoseItemReplacedTableProcessedTableManager
  get medicineDoseItemReplacedRefs {
    final manager = $$MedicineDoseItemReplacedTableTableManager(
      $_db,
      $_db.medicineDoseItemReplaced,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicineDoseItemReplacedRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReminderMedicinesTable, List<ReminderMedicine>>
  _reminderMedicinesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderMedicines,
        aliasName: 'medicines__id__reminder_medicines__medicine_id',
      );

  $$ReminderMedicinesTableProcessedTableManager get reminderMedicinesRefs {
    final manager = $$ReminderMedicinesTableTableManager(
      $_db,
      $_db.reminderMedicines,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderMedicinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicinesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameNorm => $composableBuilder(
    column: $table.nameNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrescribed => $composableBuilder(
    column: $table.isPrescribed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseStartDate => $composableBuilder(
    column: $table.courseStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseEndDate => $composableBuilder(
    column: $table.courseEndDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DoctorVisitsTableFilterComposer get prescribedVisitId {
    final $$DoctorVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prescribedVisitId,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableFilterComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicineScheduleTimesRefs(
    Expression<bool> Function($$MedicineScheduleTimesTableFilterComposer f) f,
  ) {
    final $$MedicineScheduleTimesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineScheduleTimes,
          getReferencedColumn: (t) => t.medicineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineScheduleTimesTableFilterComposer(
                $db: $db,
                $table: $db.medicineScheduleTimes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> medicineDoseItemsRefs(
    Expression<bool> Function($$MedicineDoseItemsTableFilterComposer f) f,
  ) {
    final $$MedicineDoseItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicineDoseItems,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDoseItemsTableFilterComposer(
            $db: $db,
            $table: $db.medicineDoseItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicineDoseItemReplacedRefs(
    Expression<bool> Function($$MedicineDoseItemReplacedTableFilterComposer f)
    f,
  ) {
    final $$MedicineDoseItemReplacedTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineDoseItemReplaced,
          getReferencedColumn: (t) => t.medicineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemReplacedTableFilterComposer(
                $db: $db,
                $table: $db.medicineDoseItemReplaced,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> reminderMedicinesRefs(
    Expression<bool> Function($$ReminderMedicinesTableFilterComposer f) f,
  ) {
    final $$ReminderMedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderMedicines,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderMedicinesTableFilterComposer(
            $db: $db,
            $table: $db.reminderMedicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicinesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameNorm => $composableBuilder(
    column: $table.nameNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrescribed => $composableBuilder(
    column: $table.isPrescribed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseStartDate => $composableBuilder(
    column: $table.courseStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseEndDate => $composableBuilder(
    column: $table.courseEndDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DoctorVisitsTableOrderingComposer get prescribedVisitId {
    final $$DoctorVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prescribedVisitId,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameNorm =>
      $composableBuilder(column: $table.nameNorm, builder: (column) => column);

  GeneratedColumn<String> get strength =>
      $composableBuilder(column: $table.strength, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrescribed => $composableBuilder(
    column: $table.isPrescribed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courseStartDate => $composableBuilder(
    column: $table.courseStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courseEndDate => $composableBuilder(
    column: $table.courseEndDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DoctorVisitsTableAnnotationComposer get prescribedVisitId {
    final $$DoctorVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prescribedVisitId,
      referencedTable: $db.doctorVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoctorVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.doctorVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicineScheduleTimesRefs<T extends Object>(
    Expression<T> Function($$MedicineScheduleTimesTableAnnotationComposer a) f,
  ) {
    final $$MedicineScheduleTimesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineScheduleTimes,
          getReferencedColumn: (t) => t.medicineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineScheduleTimesTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineScheduleTimes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> medicineDoseItemsRefs<T extends Object>(
    Expression<T> Function($$MedicineDoseItemsTableAnnotationComposer a) f,
  ) {
    final $$MedicineDoseItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineDoseItems,
          getReferencedColumn: (t) => t.medicineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineDoseItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> medicineDoseItemReplacedRefs<T extends Object>(
    Expression<T> Function($$MedicineDoseItemReplacedTableAnnotationComposer a)
    f,
  ) {
    final $$MedicineDoseItemReplacedTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineDoseItemReplaced,
          getReferencedColumn: (t) => t.medicineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemReplacedTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineDoseItemReplaced,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> reminderMedicinesRefs<T extends Object>(
    Expression<T> Function($$ReminderMedicinesTableAnnotationComposer a) f,
  ) {
    final $$ReminderMedicinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderMedicines,
          getReferencedColumn: (t) => t.medicineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderMedicinesTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderMedicines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicinesTable,
          MedicineRow,
          $$MedicinesTableFilterComposer,
          $$MedicinesTableOrderingComposer,
          $$MedicinesTableAnnotationComposer,
          $$MedicinesTableCreateCompanionBuilder,
          $$MedicinesTableUpdateCompanionBuilder,
          (MedicineRow, $$MedicinesTableReferences),
          MedicineRow,
          PrefetchHooks Function({
            bool profileId,
            bool prescribedVisitId,
            bool medicineScheduleTimesRefs,
            bool medicineDoseItemsRefs,
            bool medicineDoseItemReplacedRefs,
            bool reminderMedicinesRefs,
          })
        > {
  $$MedicinesTableTableManager(_$AppDatabase db, $MedicinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> nameNorm = const Value.absent(),
                Value<String?> strength = const Value.absent(),
                Value<String?> form = const Value.absent(),
                Value<String?> doseAmount = const Value.absent(),
                Value<bool?> isPrescribed = const Value.absent(),
                Value<String?> prescribedVisitId = const Value.absent(),
                Value<String?> courseStartDate = const Value.absent(),
                Value<String?> courseEndDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicinesCompanion(
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                name: name,
                nameNorm: nameNorm,
                strength: strength,
                form: form,
                doseAmount: doseAmount,
                isPrescribed: isPrescribed,
                prescribedVisitId: prescribedVisitId,
                courseStartDate: courseStartDate,
                courseEndDate: courseEndDate,
                status: status,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                Value<String?> name = const Value.absent(),
                Value<String?> nameNorm = const Value.absent(),
                Value<String?> strength = const Value.absent(),
                Value<String?> form = const Value.absent(),
                Value<String?> doseAmount = const Value.absent(),
                Value<bool?> isPrescribed = const Value.absent(),
                Value<String?> prescribedVisitId = const Value.absent(),
                Value<String?> courseStartDate = const Value.absent(),
                Value<String?> courseEndDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicinesCompanion.insert(
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                name: name,
                nameNorm: nameNorm,
                strength: strength,
                form: form,
                doseAmount: doseAmount,
                isPrescribed: isPrescribed,
                prescribedVisitId: prescribedVisitId,
                courseStartDate: courseStartDate,
                courseEndDate: courseEndDate,
                status: status,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicinesTable, MedicineRow>(table),
                  $$MedicinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                prescribedVisitId = false,
                medicineScheduleTimesRefs = false,
                medicineDoseItemsRefs = false,
                medicineDoseItemReplacedRefs = false,
                reminderMedicinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicineScheduleTimesRefs) db.medicineScheduleTimes,
                    if (medicineDoseItemsRefs) db.medicineDoseItems,
                    if (medicineDoseItemReplacedRefs)
                      db.medicineDoseItemReplaced,
                    if (reminderMedicinesRefs) db.reminderMedicines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$MedicinesTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$MedicinesTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (prescribedVisitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.prescribedVisitId,
                            referencedTable: $$MedicinesTableReferences
                                ._prescribedVisitIdTable(db),
                            referencedColumn: $$MedicinesTableReferences
                                ._prescribedVisitIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicineScheduleTimesRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicineRow,
                          $MedicinesTable,
                          MedicineScheduleTimeRow,
                          $MedicineScheduleTimesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._medicineScheduleTimesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicineScheduleTimesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'medicine_id',
                          typedResults: items,
                        ),
                      if (medicineDoseItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicineRow,
                          $MedicinesTable,
                          MedicineDoseItemRow,
                          $MedicineDoseItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._medicineDoseItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicineDoseItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'medicine_id',
                          typedResults: items,
                        ),
                      if (medicineDoseItemReplacedRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicineRow,
                          $MedicinesTable,
                          MedicineDoseItemReplacedRow,
                          $MedicineDoseItemReplacedTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._medicineDoseItemReplacedRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicineDoseItemReplacedRefs,
                          currentColumn: 'id',
                          referencedColumn: 'medicine_id',
                          typedResults: items,
                        ),
                      if (reminderMedicinesRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicineRow,
                          $MedicinesTable,
                          ReminderMedicine,
                          $ReminderMedicinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._reminderMedicinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderMedicinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'medicine_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicinesTable,
      MedicineRow,
      $$MedicinesTableFilterComposer,
      $$MedicinesTableOrderingComposer,
      $$MedicinesTableAnnotationComposer,
      $$MedicinesTableCreateCompanionBuilder,
      $$MedicinesTableUpdateCompanionBuilder,
      (MedicineRow, $$MedicinesTableReferences),
      MedicineRow,
      PrefetchHooks Function({
        bool profileId,
        bool prescribedVisitId,
        bool medicineScheduleTimesRefs,
        bool medicineDoseItemsRefs,
        bool medicineDoseItemReplacedRefs,
        bool reminderMedicinesRefs,
      })
    >;
typedef $$MedicineScheduleTimesTableCreateCompanionBuilder =
    MedicineScheduleTimesCompanion Function({
      required String id,
      required String medicineId,
      Value<String?> timeKind,
      Value<int?> minute,
      Value<String?> bucket,
      Value<String?> foodRelation,
      Value<String?> amountOverride,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$MedicineScheduleTimesTableUpdateCompanionBuilder =
    MedicineScheduleTimesCompanion Function({
      Value<String> id,
      Value<String> medicineId,
      Value<String?> timeKind,
      Value<int?> minute,
      Value<String?> bucket,
      Value<String?> foodRelation,
      Value<String?> amountOverride,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$MedicineScheduleTimesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MedicineScheduleTimesTable,
          MedicineScheduleTimeRow
        > {
  $$MedicineScheduleTimesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) => db.medicines
      .createAlias('medicine_schedule_times__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager get medicineId {
    final $_column = $_itemColumn<String>('medicine_id')!;

    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<ReminderRow>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'medicine_schedule_times__id__reminders__schedule_time_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.scheduleTimeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicineScheduleTimesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicineScheduleTimesTable> {
  $$MedicineScheduleTimesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeKind => $composableBuilder(
    column: $table.timeKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodRelation => $composableBuilder(
    column: $table.foodRelation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountOverride => $composableBuilder(
    column: $table.amountOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.scheduleTimeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicineScheduleTimesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicineScheduleTimesTable> {
  $$MedicineScheduleTimesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeKind => $composableBuilder(
    column: $table.timeKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodRelation => $composableBuilder(
    column: $table.foodRelation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountOverride => $composableBuilder(
    column: $table.amountOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicineScheduleTimesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicineScheduleTimesTable> {
  $$MedicineScheduleTimesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get timeKind =>
      $composableBuilder(column: $table.timeKind, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<String> get foodRelation => $composableBuilder(
    column: $table.foodRelation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amountOverride => $composableBuilder(
    column: $table.amountOverride,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.scheduleTimeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicineScheduleTimesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicineScheduleTimesTable,
          MedicineScheduleTimeRow,
          $$MedicineScheduleTimesTableFilterComposer,
          $$MedicineScheduleTimesTableOrderingComposer,
          $$MedicineScheduleTimesTableAnnotationComposer,
          $$MedicineScheduleTimesTableCreateCompanionBuilder,
          $$MedicineScheduleTimesTableUpdateCompanionBuilder,
          (MedicineScheduleTimeRow, $$MedicineScheduleTimesTableReferences),
          MedicineScheduleTimeRow,
          PrefetchHooks Function({bool medicineId, bool remindersRefs})
        > {
  $$MedicineScheduleTimesTableTableManager(
    _$AppDatabase db,
    $MedicineScheduleTimesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicineScheduleTimesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MedicineScheduleTimesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MedicineScheduleTimesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> medicineId = const Value.absent(),
                Value<String?> timeKind = const Value.absent(),
                Value<int?> minute = const Value.absent(),
                Value<String?> bucket = const Value.absent(),
                Value<String?> foodRelation = const Value.absent(),
                Value<String?> amountOverride = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineScheduleTimesCompanion(
                id: id,
                medicineId: medicineId,
                timeKind: timeKind,
                minute: minute,
                bucket: bucket,
                foodRelation: foodRelation,
                amountOverride: amountOverride,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String medicineId,
                Value<String?> timeKind = const Value.absent(),
                Value<int?> minute = const Value.absent(),
                Value<String?> bucket = const Value.absent(),
                Value<String?> foodRelation = const Value.absent(),
                Value<String?> amountOverride = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineScheduleTimesCompanion.insert(
                id: id,
                medicineId: medicineId,
                timeKind: timeKind,
                minute: minute,
                bucket: bucket,
                foodRelation: foodRelation,
                amountOverride: amountOverride,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MedicineScheduleTimesTable,
                    MedicineScheduleTimeRow
                  >(table),
                  $$MedicineScheduleTimesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({medicineId = false, remindersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (remindersRefs) db.reminders],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (medicineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.medicineId,
                        referencedTable: $$MedicineScheduleTimesTableReferences
                            ._medicineIdTable(db),
                        referencedColumn: $$MedicineScheduleTimesTableReferences
                            ._medicineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (remindersRefs)
                    await $_getPrefetchedDataByColumns<
                      MedicineScheduleTimeRow,
                      $MedicineScheduleTimesTable,
                      ReminderRow,
                      $RemindersTable
                    >(
                      currentTable: table,
                      referencedTable: $$MedicineScheduleTimesTableReferences
                          ._remindersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MedicineScheduleTimesTableReferences(
                            db,
                            table,
                            p0,
                          ).remindersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'schedule_time_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MedicineScheduleTimesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicineScheduleTimesTable,
      MedicineScheduleTimeRow,
      $$MedicineScheduleTimesTableFilterComposer,
      $$MedicineScheduleTimesTableOrderingComposer,
      $$MedicineScheduleTimesTableAnnotationComposer,
      $$MedicineScheduleTimesTableCreateCompanionBuilder,
      $$MedicineScheduleTimesTableUpdateCompanionBuilder,
      (MedicineScheduleTimeRow, $$MedicineScheduleTimesTableReferences),
      MedicineScheduleTimeRow,
      PrefetchHooks Function({bool medicineId, bool remindersRefs})
    >;
typedef $$MedicineDosesTableCreateCompanionBuilder =
    MedicineDosesCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      required int createdUtcMs,
      required int updatedUtcMs,
      Value<int?> deletedUtcMs,
      required String id,
      required String profileId,
      Value<bool> isSubstitution,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$MedicineDosesTableUpdateCompanionBuilder =
    MedicineDosesCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      Value<int> createdUtcMs,
      Value<int> updatedUtcMs,
      Value<int?> deletedUtcMs,
      Value<String> id,
      Value<String> profileId,
      Value<bool> isSubstitution,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$MedicineDosesTableReferences
    extends
        BaseReferences<_$AppDatabase, $MedicineDosesTable, MedicineDoseRow> {
  $$MedicineDosesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('medicine_doses__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MedicineDoseItemsTable, List<MedicineDoseItemRow>>
  _medicineDoseItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicineDoseItems,
        aliasName: 'medicine_doses__id__medicine_dose_items__dose_id',
      );

  $$MedicineDoseItemsTableProcessedTableManager get medicineDoseItemsRefs {
    final manager = $$MedicineDoseItemsTableTableManager(
      $_db,
      $_db.medicineDoseItems,
    ).filter((f) => f.doseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicineDoseItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicineDosesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicineDosesTable> {
  $$MedicineDosesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSubstitution => $composableBuilder(
    column: $table.isSubstitution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicineDoseItemsRefs(
    Expression<bool> Function($$MedicineDoseItemsTableFilterComposer f) f,
  ) {
    final $$MedicineDoseItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicineDoseItems,
      getReferencedColumn: (t) => t.doseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDoseItemsTableFilterComposer(
            $db: $db,
            $table: $db.medicineDoseItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicineDosesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicineDosesTable> {
  $$MedicineDosesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSubstitution => $composableBuilder(
    column: $table.isSubstitution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicineDosesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicineDosesTable> {
  $$MedicineDosesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTzId =>
      $composableBuilder(column: $table.startTzId, builder: (column) => column);

  GeneratedColumn<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isSubstitution => $composableBuilder(
    column: $table.isSubstitution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicineDoseItemsRefs<T extends Object>(
    Expression<T> Function($$MedicineDoseItemsTableAnnotationComposer a) f,
  ) {
    final $$MedicineDoseItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineDoseItems,
          getReferencedColumn: (t) => t.doseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineDoseItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicineDosesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicineDosesTable,
          MedicineDoseRow,
          $$MedicineDosesTableFilterComposer,
          $$MedicineDosesTableOrderingComposer,
          $$MedicineDosesTableAnnotationComposer,
          $$MedicineDosesTableCreateCompanionBuilder,
          $$MedicineDosesTableUpdateCompanionBuilder,
          (MedicineDoseRow, $$MedicineDosesTableReferences),
          MedicineDoseRow,
          PrefetchHooks Function({bool profileId, bool medicineDoseItemsRefs})
        > {
  $$MedicineDosesTableTableManager(_$AppDatabase db, $MedicineDosesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicineDosesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicineDosesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicineDosesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<bool> isSubstitution = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineDosesCompanion(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                isSubstitution: isSubstitution,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                Value<bool> isSubstitution = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineDosesCompanion.insert(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                isSubstitution: isSubstitution,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicineDosesTable, MedicineDoseRow>(table),
                  $$MedicineDosesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, medicineDoseItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicineDoseItemsRefs) db.medicineDoseItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$MedicineDosesTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$MedicineDosesTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicineDoseItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicineDoseRow,
                          $MedicineDosesTable,
                          MedicineDoseItemRow,
                          $MedicineDoseItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicineDosesTableReferences
                              ._medicineDoseItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicineDosesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicineDoseItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dose_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicineDosesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicineDosesTable,
      MedicineDoseRow,
      $$MedicineDosesTableFilterComposer,
      $$MedicineDosesTableOrderingComposer,
      $$MedicineDosesTableAnnotationComposer,
      $$MedicineDosesTableCreateCompanionBuilder,
      $$MedicineDosesTableUpdateCompanionBuilder,
      (MedicineDoseRow, $$MedicineDosesTableReferences),
      MedicineDoseRow,
      PrefetchHooks Function({bool profileId, bool medicineDoseItemsRefs})
    >;
typedef $$MedicineDoseItemsTableCreateCompanionBuilder =
    MedicineDoseItemsCompanion Function({
      required String id,
      required String doseId,
      Value<String?> medicineId,
      Value<String?> medicineNameSnapshot,
      Value<String?> amount,
      Value<String?> actualFoodRelation,
      Value<bool> isSubstitute,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$MedicineDoseItemsTableUpdateCompanionBuilder =
    MedicineDoseItemsCompanion Function({
      Value<String> id,
      Value<String> doseId,
      Value<String?> medicineId,
      Value<String?> medicineNameSnapshot,
      Value<String?> amount,
      Value<String?> actualFoodRelation,
      Value<bool> isSubstitute,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$MedicineDoseItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MedicineDoseItemsTable,
          MedicineDoseItemRow
        > {
  $$MedicineDoseItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicineDosesTable _doseIdTable(_$AppDatabase db) => db.medicineDoses
      .createAlias('medicine_dose_items__dose_id__medicine_doses__id');

  $$MedicineDosesTableProcessedTableManager get doseId {
    final $_column = $_itemColumn<String>('dose_id')!;

    final manager = $$MedicineDosesTableTableManager(
      $_db,
      $_db.medicineDoses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_doseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) => db.medicines
      .createAlias('medicine_dose_items__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager? get medicineId {
    final $_column = $_itemColumn<String>('medicine_id');
    if ($_column == null) return null;
    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MedicineDoseItemReplacedTable,
    List<MedicineDoseItemReplacedRow>
  >
  _medicineDoseItemReplacedRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicineDoseItemReplaced,
        aliasName:
            'medicine_dose_items__id__medicine_dose_item_replaced__item_id',
      );

  $$MedicineDoseItemReplacedTableProcessedTableManager
  get medicineDoseItemReplacedRefs {
    final manager = $$MedicineDoseItemReplacedTableTableManager(
      $_db,
      $_db.medicineDoseItemReplaced,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicineDoseItemReplacedRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicineDoseItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicineDoseItemsTable> {
  $$MedicineDoseItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineNameSnapshot => $composableBuilder(
    column: $table.medicineNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualFoodRelation => $composableBuilder(
    column: $table.actualFoodRelation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSubstitute => $composableBuilder(
    column: $table.isSubstitute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicineDosesTableFilterComposer get doseId {
    final $$MedicineDosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doseId,
      referencedTable: $db.medicineDoses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDosesTableFilterComposer(
            $db: $db,
            $table: $db.medicineDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicineDoseItemReplacedRefs(
    Expression<bool> Function($$MedicineDoseItemReplacedTableFilterComposer f)
    f,
  ) {
    final $$MedicineDoseItemReplacedTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineDoseItemReplaced,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemReplacedTableFilterComposer(
                $db: $db,
                $table: $db.medicineDoseItemReplaced,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicineDoseItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicineDoseItemsTable> {
  $$MedicineDoseItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineNameSnapshot => $composableBuilder(
    column: $table.medicineNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualFoodRelation => $composableBuilder(
    column: $table.actualFoodRelation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSubstitute => $composableBuilder(
    column: $table.isSubstitute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicineDosesTableOrderingComposer get doseId {
    final $$MedicineDosesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doseId,
      referencedTable: $db.medicineDoses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDosesTableOrderingComposer(
            $db: $db,
            $table: $db.medicineDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicineDoseItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicineDoseItemsTable> {
  $$MedicineDoseItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get medicineNameSnapshot => $composableBuilder(
    column: $table.medicineNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get actualFoodRelation => $composableBuilder(
    column: $table.actualFoodRelation,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSubstitute => $composableBuilder(
    column: $table.isSubstitute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MedicineDosesTableAnnotationComposer get doseId {
    final $$MedicineDosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doseId,
      referencedTable: $db.medicineDoses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDosesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicineDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicineDoseItemReplacedRefs<T extends Object>(
    Expression<T> Function($$MedicineDoseItemReplacedTableAnnotationComposer a)
    f,
  ) {
    final $$MedicineDoseItemReplacedTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicineDoseItemReplaced,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemReplacedTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineDoseItemReplaced,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicineDoseItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicineDoseItemsTable,
          MedicineDoseItemRow,
          $$MedicineDoseItemsTableFilterComposer,
          $$MedicineDoseItemsTableOrderingComposer,
          $$MedicineDoseItemsTableAnnotationComposer,
          $$MedicineDoseItemsTableCreateCompanionBuilder,
          $$MedicineDoseItemsTableUpdateCompanionBuilder,
          (MedicineDoseItemRow, $$MedicineDoseItemsTableReferences),
          MedicineDoseItemRow,
          PrefetchHooks Function({
            bool doseId,
            bool medicineId,
            bool medicineDoseItemReplacedRefs,
          })
        > {
  $$MedicineDoseItemsTableTableManager(
    _$AppDatabase db,
    $MedicineDoseItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicineDoseItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicineDoseItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicineDoseItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> doseId = const Value.absent(),
                Value<String?> medicineId = const Value.absent(),
                Value<String?> medicineNameSnapshot = const Value.absent(),
                Value<String?> amount = const Value.absent(),
                Value<String?> actualFoodRelation = const Value.absent(),
                Value<bool> isSubstitute = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineDoseItemsCompanion(
                id: id,
                doseId: doseId,
                medicineId: medicineId,
                medicineNameSnapshot: medicineNameSnapshot,
                amount: amount,
                actualFoodRelation: actualFoodRelation,
                isSubstitute: isSubstitute,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String doseId,
                Value<String?> medicineId = const Value.absent(),
                Value<String?> medicineNameSnapshot = const Value.absent(),
                Value<String?> amount = const Value.absent(),
                Value<String?> actualFoodRelation = const Value.absent(),
                Value<bool> isSubstitute = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineDoseItemsCompanion.insert(
                id: id,
                doseId: doseId,
                medicineId: medicineId,
                medicineNameSnapshot: medicineNameSnapshot,
                amount: amount,
                actualFoodRelation: actualFoodRelation,
                isSubstitute: isSubstitute,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicineDoseItemsTable, MedicineDoseItemRow>(
                    table,
                  ),
                  $$MedicineDoseItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                doseId = false,
                medicineId = false,
                medicineDoseItemReplacedRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicineDoseItemReplacedRefs)
                      db.medicineDoseItemReplaced,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (doseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.doseId,
                            referencedTable: $$MedicineDoseItemsTableReferences
                                ._doseIdTable(db),
                            referencedColumn: $$MedicineDoseItemsTableReferences
                                ._doseIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (medicineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.medicineId,
                            referencedTable: $$MedicineDoseItemsTableReferences
                                ._medicineIdTable(db),
                            referencedColumn: $$MedicineDoseItemsTableReferences
                                ._medicineIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicineDoseItemReplacedRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicineDoseItemRow,
                          $MedicineDoseItemsTable,
                          MedicineDoseItemReplacedRow,
                          $MedicineDoseItemReplacedTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicineDoseItemsTableReferences
                              ._medicineDoseItemReplacedRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicineDoseItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicineDoseItemReplacedRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicineDoseItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicineDoseItemsTable,
      MedicineDoseItemRow,
      $$MedicineDoseItemsTableFilterComposer,
      $$MedicineDoseItemsTableOrderingComposer,
      $$MedicineDoseItemsTableAnnotationComposer,
      $$MedicineDoseItemsTableCreateCompanionBuilder,
      $$MedicineDoseItemsTableUpdateCompanionBuilder,
      (MedicineDoseItemRow, $$MedicineDoseItemsTableReferences),
      MedicineDoseItemRow,
      PrefetchHooks Function({
        bool doseId,
        bool medicineId,
        bool medicineDoseItemReplacedRefs,
      })
    >;
typedef $$MedicineDoseItemReplacedTableCreateCompanionBuilder =
    MedicineDoseItemReplacedCompanion Function({
      required String id,
      required String itemId,
      Value<String?> medicineId,
      required String medicineNameSnapshot,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$MedicineDoseItemReplacedTableUpdateCompanionBuilder =
    MedicineDoseItemReplacedCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String?> medicineId,
      Value<String> medicineNameSnapshot,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$MedicineDoseItemReplacedTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MedicineDoseItemReplacedTable,
          MedicineDoseItemReplacedRow
        > {
  $$MedicineDoseItemReplacedTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicineDoseItemsTable _itemIdTable(_$AppDatabase db) =>
      db.medicineDoseItems.createAlias(
        'medicine_dose_item_replaced__item_id__medicine_dose_items__id',
      );

  $$MedicineDoseItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$MedicineDoseItemsTableTableManager(
      $_db,
      $_db.medicineDoseItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) => db.medicines
      .createAlias('medicine_dose_item_replaced__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager? get medicineId {
    final $_column = $_itemColumn<String>('medicine_id');
    if ($_column == null) return null;
    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedicineDoseItemReplacedTableFilterComposer
    extends Composer<_$AppDatabase, $MedicineDoseItemReplacedTable> {
  $$MedicineDoseItemReplacedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineNameSnapshot => $composableBuilder(
    column: $table.medicineNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicineDoseItemsTableFilterComposer get itemId {
    final $$MedicineDoseItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.medicineDoseItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDoseItemsTableFilterComposer(
            $db: $db,
            $table: $db.medicineDoseItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicineDoseItemReplacedTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicineDoseItemReplacedTable> {
  $$MedicineDoseItemReplacedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineNameSnapshot => $composableBuilder(
    column: $table.medicineNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicineDoseItemsTableOrderingComposer get itemId {
    final $$MedicineDoseItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.medicineDoseItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicineDoseItemsTableOrderingComposer(
            $db: $db,
            $table: $db.medicineDoseItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicineDoseItemReplacedTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicineDoseItemReplacedTable> {
  $$MedicineDoseItemReplacedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get medicineNameSnapshot => $composableBuilder(
    column: $table.medicineNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MedicineDoseItemsTableAnnotationComposer get itemId {
    final $$MedicineDoseItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.itemId,
          referencedTable: $db.medicineDoseItems,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineDoseItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineDoseItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicineDoseItemReplacedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicineDoseItemReplacedTable,
          MedicineDoseItemReplacedRow,
          $$MedicineDoseItemReplacedTableFilterComposer,
          $$MedicineDoseItemReplacedTableOrderingComposer,
          $$MedicineDoseItemReplacedTableAnnotationComposer,
          $$MedicineDoseItemReplacedTableCreateCompanionBuilder,
          $$MedicineDoseItemReplacedTableUpdateCompanionBuilder,
          (
            MedicineDoseItemReplacedRow,
            $$MedicineDoseItemReplacedTableReferences,
          ),
          MedicineDoseItemReplacedRow,
          PrefetchHooks Function({bool itemId, bool medicineId})
        > {
  $$MedicineDoseItemReplacedTableTableManager(
    _$AppDatabase db,
    $MedicineDoseItemReplacedTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicineDoseItemReplacedTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MedicineDoseItemReplacedTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MedicineDoseItemReplacedTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String?> medicineId = const Value.absent(),
                Value<String> medicineNameSnapshot = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineDoseItemReplacedCompanion(
                id: id,
                itemId: itemId,
                medicineId: medicineId,
                medicineNameSnapshot: medicineNameSnapshot,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                Value<String?> medicineId = const Value.absent(),
                required String medicineNameSnapshot,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineDoseItemReplacedCompanion.insert(
                id: id,
                itemId: itemId,
                medicineId: medicineId,
                medicineNameSnapshot: medicineNameSnapshot,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MedicineDoseItemReplacedTable,
                    MedicineDoseItemReplacedRow
                  >(table),
                  $$MedicineDoseItemReplacedTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false, medicineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable:
                            $$MedicineDoseItemReplacedTableReferences
                                ._itemIdTable(db),
                        referencedColumn:
                            $$MedicineDoseItemReplacedTableReferences
                                ._itemIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (medicineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.medicineId,
                        referencedTable:
                            $$MedicineDoseItemReplacedTableReferences
                                ._medicineIdTable(db),
                        referencedColumn:
                            $$MedicineDoseItemReplacedTableReferences
                                ._medicineIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MedicineDoseItemReplacedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicineDoseItemReplacedTable,
      MedicineDoseItemReplacedRow,
      $$MedicineDoseItemReplacedTableFilterComposer,
      $$MedicineDoseItemReplacedTableOrderingComposer,
      $$MedicineDoseItemReplacedTableAnnotationComposer,
      $$MedicineDoseItemReplacedTableCreateCompanionBuilder,
      $$MedicineDoseItemReplacedTableUpdateCompanionBuilder,
      (MedicineDoseItemReplacedRow, $$MedicineDoseItemReplacedTableReferences),
      MedicineDoseItemReplacedRow,
      PrefetchHooks Function({bool itemId, bool medicineId})
    >;
typedef $$FoodEntriesTableCreateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      Value<String?> endKind,
      Value<String?> endLocalDate,
      Value<int?> endMinute,
      Value<String?> endBucket,
      Value<String?> endTzId,
      Value<int?> endUtcOffsetMin,
      Value<int?> endSortUtcMs,
      required int createdUtcMs,
      required int updatedUtcMs,
      Value<int?> deletedUtcMs,
      required String id,
      required String profileId,
      Value<String?> description,
      Value<String?> category,
      Value<String?> quantity,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$FoodEntriesTableUpdateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      Value<String?> endKind,
      Value<String?> endLocalDate,
      Value<int?> endMinute,
      Value<String?> endBucket,
      Value<String?> endTzId,
      Value<int?> endUtcOffsetMin,
      Value<int?> endSortUtcMs,
      Value<int> createdUtcMs,
      Value<int> updatedUtcMs,
      Value<int?> deletedUtcMs,
      Value<String> id,
      Value<String> profileId,
      Value<String?> description,
      Value<String?> category,
      Value<String?> quantity,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$FoodEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntryRow> {
  $$FoodEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('food_entries__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FoodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTzId =>
      $composableBuilder(column: $table.startTzId, builder: (column) => column);

  GeneratedColumn<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endKind =>
      $composableBuilder(column: $table.endKind, builder: (column) => column);

  GeneratedColumn<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<String> get endBucket =>
      $composableBuilder(column: $table.endBucket, builder: (column) => column);

  GeneratedColumn<String> get endTzId =>
      $composableBuilder(column: $table.endTzId, builder: (column) => column);

  GeneratedColumn<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodEntriesTable,
          FoodEntryRow,
          $$FoodEntriesTableFilterComposer,
          $$FoodEntriesTableOrderingComposer,
          $$FoodEntriesTableAnnotationComposer,
          $$FoodEntriesTableCreateCompanionBuilder,
          $$FoodEntriesTableUpdateCompanionBuilder,
          (FoodEntryRow, $$FoodEntriesTableReferences),
          FoodEntryRow,
          PrefetchHooks Function({bool profileId})
        > {
  $$FoodEntriesTableTableManager(_$AppDatabase db, $FoodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodEntriesCompanion(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                description: description,
                category: category,
                quantity: quantity,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                Value<String?> description = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodEntriesCompanion.insert(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                description: description,
                category: category,
                quantity: quantity,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodEntriesTable, FoodEntryRow>(table),
                  $$FoodEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$FoodEntriesTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$FoodEntriesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FoodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodEntriesTable,
      FoodEntryRow,
      $$FoodEntriesTableFilterComposer,
      $$FoodEntriesTableOrderingComposer,
      $$FoodEntriesTableAnnotationComposer,
      $$FoodEntriesTableCreateCompanionBuilder,
      $$FoodEntriesTableUpdateCompanionBuilder,
      (FoodEntryRow, $$FoodEntriesTableReferences),
      FoodEntryRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  Value<String?> startKind,
  Value<String?> startLocalDate,
  Value<int?> startMinute,
  Value<String?> startBucket,
  Value<String?> startTzId,
  Value<int?> startUtcOffsetMin,
  Value<int?> startSortUtcMs,
  Value<String?> endKind,
  Value<String?> endLocalDate,
  Value<int?> endMinute,
  Value<String?> endBucket,
  Value<String?> endTzId,
  Value<int?> endUtcOffsetMin,
  Value<int?> endSortUtcMs,
  required int createdUtcMs,
  required int updatedUtcMs,
  Value<int?> deletedUtcMs,
  required String id,
  required String profileId,
  Value<String?> activityType,
  Value<String?> customName,
  Value<String?> customNameNorm,
  Value<bool> isOngoing,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String?> startKind,
  Value<String?> startLocalDate,
  Value<int?> startMinute,
  Value<String?> startBucket,
  Value<String?> startTzId,
  Value<int?> startUtcOffsetMin,
  Value<int?> startSortUtcMs,
  Value<String?> endKind,
  Value<String?> endLocalDate,
  Value<int?> endMinute,
  Value<String?> endBucket,
  Value<String?> endTzId,
  Value<int?> endUtcOffsetMin,
  Value<int?> endSortUtcMs,
  Value<int> createdUtcMs,
  Value<int> updatedUtcMs,
  Value<int?> deletedUtcMs,
  Value<String> id,
  Value<String> profileId,
  Value<String?> activityType,
  Value<String?> customName,
  Value<String?> customNameNorm,
  Value<bool> isOngoing,
  Value<String?> notes,
  Value<int> rowid,
});

final class $$ActivitiesTableReferences
    extends BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow> {
  $$ActivitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('activities__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customNameNorm => $composableBuilder(
    column: $table.customNameNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOngoing => $composableBuilder(
    column: $table.isOngoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endKind => $composableBuilder(
    column: $table.endKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endBucket => $composableBuilder(
    column: $table.endBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTzId => $composableBuilder(
    column: $table.endTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customNameNorm => $composableBuilder(
    column: $table.customNameNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOngoing => $composableBuilder(
    column: $table.isOngoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTzId =>
      $composableBuilder(column: $table.startTzId, builder: (column) => column);

  GeneratedColumn<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endKind =>
      $composableBuilder(column: $table.endKind, builder: (column) => column);

  GeneratedColumn<String> get endLocalDate => $composableBuilder(
    column: $table.endLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<String> get endBucket =>
      $composableBuilder(column: $table.endBucket, builder: (column) => column);

  GeneratedColumn<String> get endTzId =>
      $composableBuilder(column: $table.endTzId, builder: (column) => column);

  GeneratedColumn<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSortUtcMs => $composableBuilder(
    column: $table.endSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customNameNorm => $composableBuilder(
    column: $table.customNameNorm,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOngoing =>
      $composableBuilder(column: $table.isOngoing, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRow,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (ActivityRow, $$ActivitiesTableReferences),
          ActivityRow,
          PrefetchHooks Function({bool profileId})
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> activityType = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<String?> customNameNorm = const Value.absent(),
                Value<bool> isOngoing = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                activityType: activityType,
                customName: customName,
                customNameNorm: customNameNorm,
                isOngoing: isOngoing,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String?> endKind = const Value.absent(),
                Value<String?> endLocalDate = const Value.absent(),
                Value<int?> endMinute = const Value.absent(),
                Value<String?> endBucket = const Value.absent(),
                Value<String?> endTzId = const Value.absent(),
                Value<int?> endUtcOffsetMin = const Value.absent(),
                Value<int?> endSortUtcMs = const Value.absent(),
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                Value<String?> activityType = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<String?> customNameNorm = const Value.absent(),
                Value<bool> isOngoing = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                endKind: endKind,
                endLocalDate: endLocalDate,
                endMinute: endMinute,
                endBucket: endBucket,
                endTzId: endTzId,
                endUtcOffsetMin: endUtcOffsetMin,
                endSortUtcMs: endSortUtcMs,
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                activityType: activityType,
                customName: customName,
                customNameNorm: customNameNorm,
                isOngoing: isOngoing,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, ActivityRow>(table),
                  $$ActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$ActivitiesTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$ActivitiesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRow,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (ActivityRow, $$ActivitiesTableReferences),
      ActivityRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$SymptomSectionsTableCreateCompanionBuilder =
    SymptomSectionsCompanion Function({
      required String id,
      required String symptomId,
      required String name,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$SymptomSectionsTableUpdateCompanionBuilder =
    SymptomSectionsCompanion Function({
      Value<String> id,
      Value<String> symptomId,
      Value<String> name,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$SymptomSectionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SymptomSectionsTable,
          SymptomSectionRow
        > {
  $$SymptomSectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SymptomsTable _symptomIdTable(_$AppDatabase db) =>
      db.symptoms.createAlias('symptom_sections__symptom_id__symptoms__id');

  $$SymptomsTableProcessedTableManager get symptomId {
    final $_column = $_itemColumn<String>('symptom_id')!;

    final manager = $$SymptomsTableTableManager(
      $_db,
      $_db.symptoms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_symptomIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SymptomEntriesTable, List<SymptomEntryRow>>
  _symptomEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.symptomEntries,
    aliasName: 'symptom_sections__id__symptom_entries__section_id',
  );

  $$SymptomEntriesTableProcessedTableManager get symptomEntriesRefs {
    final manager = $$SymptomEntriesTableTableManager(
      $_db,
      $_db.symptomEntries,
    ).filter((f) => f.sectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_symptomEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SymptomSectionsTableFilterComposer
    extends Composer<_$AppDatabase, $SymptomSectionsTable> {
  $$SymptomSectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$SymptomsTableFilterComposer get symptomId {
    final $$SymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableFilterComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> symptomEntriesRefs(
    Expression<bool> Function($$SymptomEntriesTableFilterComposer f) f,
  ) {
    final $$SymptomEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomEntries,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomEntriesTableFilterComposer(
            $db: $db,
            $table: $db.symptomEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SymptomSectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SymptomSectionsTable> {
  $$SymptomSectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$SymptomsTableOrderingComposer get symptomId {
    final $$SymptomsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableOrderingComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomSectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SymptomSectionsTable> {
  $$SymptomSectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$SymptomsTableAnnotationComposer get symptomId {
    final $$SymptomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> symptomEntriesRefs<T extends Object>(
    Expression<T> Function($$SymptomEntriesTableAnnotationComposer a) f,
  ) {
    final $$SymptomEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomEntries,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SymptomSectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SymptomSectionsTable,
          SymptomSectionRow,
          $$SymptomSectionsTableFilterComposer,
          $$SymptomSectionsTableOrderingComposer,
          $$SymptomSectionsTableAnnotationComposer,
          $$SymptomSectionsTableCreateCompanionBuilder,
          $$SymptomSectionsTableUpdateCompanionBuilder,
          (SymptomSectionRow, $$SymptomSectionsTableReferences),
          SymptomSectionRow,
          PrefetchHooks Function({bool symptomId, bool symptomEntriesRefs})
        > {
  $$SymptomSectionsTableTableManager(
    _$AppDatabase db,
    $SymptomSectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomSectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomSectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomSectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> symptomId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomSectionsCompanion(
                id: id,
                symptomId: symptomId,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String symptomId,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomSectionsCompanion.insert(
                id: id,
                symptomId: symptomId,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SymptomSectionsTable, SymptomSectionRow>(table),
                  $$SymptomSectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({symptomId = false, symptomEntriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (symptomEntriesRefs) db.symptomEntries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (symptomId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.symptomId,
                            referencedTable: $$SymptomSectionsTableReferences
                                ._symptomIdTable(db),
                            referencedColumn: $$SymptomSectionsTableReferences
                                ._symptomIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (symptomEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SymptomSectionRow,
                          $SymptomSectionsTable,
                          SymptomEntryRow,
                          $SymptomEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SymptomSectionsTableReferences
                              ._symptomEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SymptomSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).symptomEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'section_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SymptomSectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SymptomSectionsTable,
      SymptomSectionRow,
      $$SymptomSectionsTableFilterComposer,
      $$SymptomSectionsTableOrderingComposer,
      $$SymptomSectionsTableAnnotationComposer,
      $$SymptomSectionsTableCreateCompanionBuilder,
      $$SymptomSectionsTableUpdateCompanionBuilder,
      (SymptomSectionRow, $$SymptomSectionsTableReferences),
      SymptomSectionRow,
      PrefetchHooks Function({bool symptomId, bool symptomEntriesRefs})
    >;
typedef $$SymptomEntriesTableCreateCompanionBuilder =
    SymptomEntriesCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      required String id,
      required String symptomId,
      required String entryKind,
      Value<String?> sectionId,
      Value<String?> description,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$SymptomEntriesTableUpdateCompanionBuilder =
    SymptomEntriesCompanion Function({
      Value<String?> startKind,
      Value<String?> startLocalDate,
      Value<int?> startMinute,
      Value<String?> startBucket,
      Value<String?> startTzId,
      Value<int?> startUtcOffsetMin,
      Value<int?> startSortUtcMs,
      Value<String> id,
      Value<String> symptomId,
      Value<String> entryKind,
      Value<String?> sectionId,
      Value<String?> description,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$SymptomEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SymptomEntriesTable, SymptomEntryRow> {
  $$SymptomEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SymptomsTable _symptomIdTable(_$AppDatabase db) =>
      db.symptoms.createAlias('symptom_entries__symptom_id__symptoms__id');

  $$SymptomsTableProcessedTableManager get symptomId {
    final $_column = $_itemColumn<String>('symptom_id')!;

    final manager = $$SymptomsTableTableManager(
      $_db,
      $_db.symptoms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_symptomIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SymptomSectionsTable _sectionIdTable(_$AppDatabase db) => db
      .symptomSections
      .createAlias('symptom_entries__section_id__symptom_sections__id');

  $$SymptomSectionsTableProcessedTableManager? get sectionId {
    final $_column = $_itemColumn<String>('section_id');
    if ($_column == null) return null;
    final manager = $$SymptomSectionsTableTableManager(
      $_db,
      $_db.symptomSections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SymptomEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SymptomEntriesTable> {
  $$SymptomEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryKind => $composableBuilder(
    column: $table.entryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$SymptomsTableFilterComposer get symptomId {
    final $$SymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableFilterComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SymptomSectionsTableFilterComposer get sectionId {
    final $$SymptomSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.symptomSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomSectionsTableFilterComposer(
            $db: $db,
            $table: $db.symptomSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SymptomEntriesTable> {
  $$SymptomEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTzId => $composableBuilder(
    column: $table.startTzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryKind => $composableBuilder(
    column: $table.entryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$SymptomsTableOrderingComposer get symptomId {
    final $$SymptomsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableOrderingComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SymptomSectionsTableOrderingComposer get sectionId {
    final $$SymptomSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.symptomSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.symptomSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SymptomEntriesTable> {
  $$SymptomEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startLocalDate => $composableBuilder(
    column: $table.startLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startBucket => $composableBuilder(
    column: $table.startBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTzId =>
      $composableBuilder(column: $table.startTzId, builder: (column) => column);

  GeneratedColumn<int> get startUtcOffsetMin => $composableBuilder(
    column: $table.startUtcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSortUtcMs => $composableBuilder(
    column: $table.startSortUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryKind =>
      $composableBuilder(column: $table.entryKind, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$SymptomsTableAnnotationComposer get symptomId {
    final $$SymptomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomId,
      referencedTable: $db.symptoms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SymptomSectionsTableAnnotationComposer get sectionId {
    final $$SymptomSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.symptomSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SymptomEntriesTable,
          SymptomEntryRow,
          $$SymptomEntriesTableFilterComposer,
          $$SymptomEntriesTableOrderingComposer,
          $$SymptomEntriesTableAnnotationComposer,
          $$SymptomEntriesTableCreateCompanionBuilder,
          $$SymptomEntriesTableUpdateCompanionBuilder,
          (SymptomEntryRow, $$SymptomEntriesTableReferences),
          SymptomEntryRow,
          PrefetchHooks Function({bool symptomId, bool sectionId})
        > {
  $$SymptomEntriesTableTableManager(
    _$AppDatabase db,
    $SymptomEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> symptomId = const Value.absent(),
                Value<String> entryKind = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomEntriesCompanion(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                id: id,
                symptomId: symptomId,
                entryKind: entryKind,
                sectionId: sectionId,
                description: description,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> startKind = const Value.absent(),
                Value<String?> startLocalDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> startBucket = const Value.absent(),
                Value<String?> startTzId = const Value.absent(),
                Value<int?> startUtcOffsetMin = const Value.absent(),
                Value<int?> startSortUtcMs = const Value.absent(),
                required String id,
                required String symptomId,
                required String entryKind,
                Value<String?> sectionId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomEntriesCompanion.insert(
                startKind: startKind,
                startLocalDate: startLocalDate,
                startMinute: startMinute,
                startBucket: startBucket,
                startTzId: startTzId,
                startUtcOffsetMin: startUtcOffsetMin,
                startSortUtcMs: startSortUtcMs,
                id: id,
                symptomId: symptomId,
                entryKind: entryKind,
                sectionId: sectionId,
                description: description,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SymptomEntriesTable, SymptomEntryRow>(table),
                  $$SymptomEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({symptomId = false, sectionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (symptomId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.symptomId,
                        referencedTable: $$SymptomEntriesTableReferences
                            ._symptomIdTable(db),
                        referencedColumn: $$SymptomEntriesTableReferences
                            ._symptomIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sectionId,
                        referencedTable: $$SymptomEntriesTableReferences
                            ._sectionIdTable(db),
                        referencedColumn: $$SymptomEntriesTableReferences
                            ._sectionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SymptomEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SymptomEntriesTable,
      SymptomEntryRow,
      $$SymptomEntriesTableFilterComposer,
      $$SymptomEntriesTableOrderingComposer,
      $$SymptomEntriesTableAnnotationComposer,
      $$SymptomEntriesTableCreateCompanionBuilder,
      $$SymptomEntriesTableUpdateCompanionBuilder,
      (SymptomEntryRow, $$SymptomEntriesTableReferences),
      SymptomEntryRow,
      PrefetchHooks Function({bool symptomId, bool sectionId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String profileId,
      required String ownerType,
      required String ownerId,
      Value<String> label,
      required String fileName,
      required String mimeType,
      required int sizeBytes,
      required String sha256Hex,
      Value<int?> widthPx,
      Value<int?> heightPx,
      Value<int?> pageCount,
      Value<bool> dataMissing,
      Value<int> sortOrder,
      required int createdUtcMs,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> ownerType,
      Value<String> ownerId,
      Value<String> label,
      Value<String> fileName,
      Value<String> mimeType,
      Value<int> sizeBytes,
      Value<String> sha256Hex,
      Value<int?> widthPx,
      Value<int?> heightPx,
      Value<int?> pageCount,
      Value<bool> dataMissing,
      Value<int> sortOrder,
      Value<int> createdUtcMs,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, AttachmentRow> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('attachments__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AttachmentDataTable, List<AttachmentBlobRow>>
  _attachmentDataRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachmentData,
    aliasName: 'attachments__id__attachment_data__attachment_id',
  );

  $$AttachmentDataTableProcessedTableManager get attachmentDataRefs {
    final manager = $$AttachmentDataTableTableManager(
      $_db,
      $_db.attachmentData,
    ).filter((f) => f.attachmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentDataRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentThumbsTable, List<AttachmentThumbRow>>
  _attachmentThumbsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachmentThumbs,
    aliasName: 'attachments__id__attachment_thumbs__attachment_id',
  );

  $$AttachmentThumbsTableProcessedTableManager get attachmentThumbsRefs {
    final manager = $$AttachmentThumbsTableTableManager(
      $_db,
      $_db.attachmentThumbs,
    ).filter((f) => f.attachmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attachmentThumbsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256Hex => $composableBuilder(
    column: $table.sha256Hex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get widthPx => $composableBuilder(
    column: $table.widthPx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightPx => $composableBuilder(
    column: $table.heightPx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dataMissing => $composableBuilder(
    column: $table.dataMissing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attachmentDataRefs(
    Expression<bool> Function($$AttachmentDataTableFilterComposer f) f,
  ) {
    final $$AttachmentDataTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentData,
      getReferencedColumn: (t) => t.attachmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentDataTableFilterComposer(
            $db: $db,
            $table: $db.attachmentData,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentThumbsRefs(
    Expression<bool> Function($$AttachmentThumbsTableFilterComposer f) f,
  ) {
    final $$AttachmentThumbsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentThumbs,
      getReferencedColumn: (t) => t.attachmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentThumbsTableFilterComposer(
            $db: $db,
            $table: $db.attachmentThumbs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256Hex => $composableBuilder(
    column: $table.sha256Hex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get widthPx => $composableBuilder(
    column: $table.widthPx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightPx => $composableBuilder(
    column: $table.heightPx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dataMissing => $composableBuilder(
    column: $table.dataMissing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerType =>
      $composableBuilder(column: $table.ownerType, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256Hex =>
      $composableBuilder(column: $table.sha256Hex, builder: (column) => column);

  GeneratedColumn<int> get widthPx =>
      $composableBuilder(column: $table.widthPx, builder: (column) => column);

  GeneratedColumn<int> get heightPx =>
      $composableBuilder(column: $table.heightPx, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<bool> get dataMissing => $composableBuilder(
    column: $table.dataMissing,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attachmentDataRefs<T extends Object>(
    Expression<T> Function($$AttachmentDataTableAnnotationComposer a) f,
  ) {
    final $$AttachmentDataTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentData,
      getReferencedColumn: (t) => t.attachmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentDataTableAnnotationComposer(
            $db: $db,
            $table: $db.attachmentData,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentThumbsRefs<T extends Object>(
    Expression<T> Function($$AttachmentThumbsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentThumbsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentThumbs,
      getReferencedColumn: (t) => t.attachmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentThumbsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachmentThumbs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          AttachmentRow,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (AttachmentRow, $$AttachmentsTableReferences),
          AttachmentRow,
          PrefetchHooks Function({
            bool profileId,
            bool attachmentDataRefs,
            bool attachmentThumbsRefs,
          })
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> ownerType = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256Hex = const Value.absent(),
                Value<int?> widthPx = const Value.absent(),
                Value<int?> heightPx = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<bool> dataMissing = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                profileId: profileId,
                ownerType: ownerType,
                ownerId: ownerId,
                label: label,
                fileName: fileName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                sha256Hex: sha256Hex,
                widthPx: widthPx,
                heightPx: heightPx,
                pageCount: pageCount,
                dataMissing: dataMissing,
                sortOrder: sortOrder,
                createdUtcMs: createdUtcMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String ownerType,
                required String ownerId,
                Value<String> label = const Value.absent(),
                required String fileName,
                required String mimeType,
                required int sizeBytes,
                required String sha256Hex,
                Value<int?> widthPx = const Value.absent(),
                Value<int?> heightPx = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<bool> dataMissing = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdUtcMs,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                profileId: profileId,
                ownerType: ownerType,
                ownerId: ownerId,
                label: label,
                fileName: fileName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                sha256Hex: sha256Hex,
                widthPx: widthPx,
                heightPx: heightPx,
                pageCount: pageCount,
                dataMissing: dataMissing,
                sortOrder: sortOrder,
                createdUtcMs: createdUtcMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, AttachmentRow>(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                attachmentDataRefs = false,
                attachmentThumbsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attachmentDataRefs) db.attachmentData,
                    if (attachmentThumbsRefs) db.attachmentThumbs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$AttachmentsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attachmentDataRefs)
                        await $_getPrefetchedDataByColumns<
                          AttachmentRow,
                          $AttachmentsTable,
                          AttachmentBlobRow,
                          $AttachmentDataTable
                        >(
                          currentTable: table,
                          referencedTable: $$AttachmentsTableReferences
                              ._attachmentDataRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AttachmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentDataRefs,
                          currentColumn: 'id',
                          referencedColumn: 'attachment_id',
                          typedResults: items,
                        ),
                      if (attachmentThumbsRefs)
                        await $_getPrefetchedDataByColumns<
                          AttachmentRow,
                          $AttachmentsTable,
                          AttachmentThumbRow,
                          $AttachmentThumbsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AttachmentsTableReferences
                              ._attachmentThumbsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AttachmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentThumbsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'attachment_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      AttachmentRow,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (AttachmentRow, $$AttachmentsTableReferences),
      AttachmentRow,
      PrefetchHooks Function({
        bool profileId,
        bool attachmentDataRefs,
        bool attachmentThumbsRefs,
      })
    >;
typedef $$AttachmentDataTableCreateCompanionBuilder =
    AttachmentDataCompanion Function({
      required String attachmentId,
      required Uint8List bytes,
      Value<int> rowid,
    });
typedef $$AttachmentDataTableUpdateCompanionBuilder =
    AttachmentDataCompanion Function({
      Value<String> attachmentId,
      Value<Uint8List> bytes,
      Value<int> rowid,
    });

final class $$AttachmentDataTableReferences
    extends
        BaseReferences<_$AppDatabase, $AttachmentDataTable, AttachmentBlobRow> {
  $$AttachmentDataTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AttachmentsTable _attachmentIdTable(_$AppDatabase db) => db
      .attachments
      .createAlias('attachment_data__attachment_id__attachments__id');

  $$AttachmentsTableProcessedTableManager get attachmentId {
    final $_column = $_itemColumn<String>('attachment_id')!;

    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attachmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentDataTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentDataTable> {
  $$AttachmentDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  $$AttachmentsTableFilterComposer get attachmentId {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attachmentId,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentDataTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentDataTable> {
  $$AttachmentDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  $$AttachmentsTableOrderingComposer get attachmentId {
    final $$AttachmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attachmentId,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableOrderingComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentDataTable> {
  $$AttachmentDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  $$AttachmentsTableAnnotationComposer get attachmentId {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attachmentId,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentDataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentDataTable,
          AttachmentBlobRow,
          $$AttachmentDataTableFilterComposer,
          $$AttachmentDataTableOrderingComposer,
          $$AttachmentDataTableAnnotationComposer,
          $$AttachmentDataTableCreateCompanionBuilder,
          $$AttachmentDataTableUpdateCompanionBuilder,
          (AttachmentBlobRow, $$AttachmentDataTableReferences),
          AttachmentBlobRow,
          PrefetchHooks Function({bool attachmentId})
        > {
  $$AttachmentDataTableTableManager(
    _$AppDatabase db,
    $AttachmentDataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> attachmentId = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentDataCompanion(
                attachmentId: attachmentId,
                bytes: bytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String attachmentId,
                required Uint8List bytes,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentDataCompanion.insert(
                attachmentId: attachmentId,
                bytes: bytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentDataTable, AttachmentBlobRow>(table),
                  $$AttachmentDataTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({attachmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (attachmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.attachmentId,
                        referencedTable: $$AttachmentDataTableReferences
                            ._attachmentIdTable(db),
                        referencedColumn: $$AttachmentDataTableReferences
                            ._attachmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttachmentDataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentDataTable,
      AttachmentBlobRow,
      $$AttachmentDataTableFilterComposer,
      $$AttachmentDataTableOrderingComposer,
      $$AttachmentDataTableAnnotationComposer,
      $$AttachmentDataTableCreateCompanionBuilder,
      $$AttachmentDataTableUpdateCompanionBuilder,
      (AttachmentBlobRow, $$AttachmentDataTableReferences),
      AttachmentBlobRow,
      PrefetchHooks Function({bool attachmentId})
    >;
typedef $$AttachmentThumbsTableCreateCompanionBuilder =
    AttachmentThumbsCompanion Function({
      required String attachmentId,
      required Uint8List jpeg,
      Value<int> rowid,
    });
typedef $$AttachmentThumbsTableUpdateCompanionBuilder =
    AttachmentThumbsCompanion Function({
      Value<String> attachmentId,
      Value<Uint8List> jpeg,
      Value<int> rowid,
    });

final class $$AttachmentThumbsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AttachmentThumbsTable,
          AttachmentThumbRow
        > {
  $$AttachmentThumbsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AttachmentsTable _attachmentIdTable(_$AppDatabase db) => db
      .attachments
      .createAlias('attachment_thumbs__attachment_id__attachments__id');

  $$AttachmentsTableProcessedTableManager get attachmentId {
    final $_column = $_itemColumn<String>('attachment_id')!;

    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attachmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentThumbsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentThumbsTable> {
  $$AttachmentThumbsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<Uint8List> get jpeg => $composableBuilder(
    column: $table.jpeg,
    builder: (column) => ColumnFilters(column),
  );

  $$AttachmentsTableFilterComposer get attachmentId {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attachmentId,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentThumbsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentThumbsTable> {
  $$AttachmentThumbsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get jpeg => $composableBuilder(
    column: $table.jpeg,
    builder: (column) => ColumnOrderings(column),
  );

  $$AttachmentsTableOrderingComposer get attachmentId {
    final $$AttachmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attachmentId,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableOrderingComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentThumbsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentThumbsTable> {
  $$AttachmentThumbsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<Uint8List> get jpeg =>
      $composableBuilder(column: $table.jpeg, builder: (column) => column);

  $$AttachmentsTableAnnotationComposer get attachmentId {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attachmentId,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentThumbsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentThumbsTable,
          AttachmentThumbRow,
          $$AttachmentThumbsTableFilterComposer,
          $$AttachmentThumbsTableOrderingComposer,
          $$AttachmentThumbsTableAnnotationComposer,
          $$AttachmentThumbsTableCreateCompanionBuilder,
          $$AttachmentThumbsTableUpdateCompanionBuilder,
          (AttachmentThumbRow, $$AttachmentThumbsTableReferences),
          AttachmentThumbRow,
          PrefetchHooks Function({bool attachmentId})
        > {
  $$AttachmentThumbsTableTableManager(
    _$AppDatabase db,
    $AttachmentThumbsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentThumbsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentThumbsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentThumbsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> attachmentId = const Value.absent(),
                Value<Uint8List> jpeg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentThumbsCompanion(
                attachmentId: attachmentId,
                jpeg: jpeg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String attachmentId,
                required Uint8List jpeg,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentThumbsCompanion.insert(
                attachmentId: attachmentId,
                jpeg: jpeg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentThumbsTable, AttachmentThumbRow>(
                    table,
                  ),
                  $$AttachmentThumbsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({attachmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (attachmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.attachmentId,
                        referencedTable: $$AttachmentThumbsTableReferences
                            ._attachmentIdTable(db),
                        referencedColumn: $$AttachmentThumbsTableReferences
                            ._attachmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttachmentThumbsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentThumbsTable,
      AttachmentThumbRow,
      $$AttachmentThumbsTableFilterComposer,
      $$AttachmentThumbsTableOrderingComposer,
      $$AttachmentThumbsTableAnnotationComposer,
      $$AttachmentThumbsTableCreateCompanionBuilder,
      $$AttachmentThumbsTableUpdateCompanionBuilder,
      (AttachmentThumbRow, $$AttachmentThumbsTableReferences),
      AttachmentThumbRow,
      PrefetchHooks Function({bool attachmentId})
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required int createdUtcMs,
  required int updatedUtcMs,
  Value<int?> deletedUtcMs,
  required String id,
  required String profileId,
  required String reminderType,
  Value<String?> scheduleTimeId,
  Value<String?> label,
  Value<int?> minute,
  Value<String?> bucket,
  Value<int?> windowStartMinute,
  Value<int?> windowEndMinute,
  Value<int?> intervalMinutes,
  Value<int> weekdaysMask,
  Value<bool> enabled,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<int> createdUtcMs,
  Value<int> updatedUtcMs,
  Value<int?> deletedUtcMs,
  Value<String> id,
  Value<String> profileId,
  Value<String> reminderType,
  Value<String?> scheduleTimeId,
  Value<String?> label,
  Value<int?> minute,
  Value<String?> bucket,
  Value<int?> windowStartMinute,
  Value<int?> windowEndMinute,
  Value<int?> intervalMinutes,
  Value<int> weekdaysMask,
  Value<bool> enabled,
  Value<int> rowid,
});

final class $$RemindersTableReferences
    extends BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('reminders__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicineScheduleTimesTable _scheduleTimeIdTable(_$AppDatabase db) =>
      db.medicineScheduleTimes.createAlias(
        'reminders__schedule_time_id__medicine_schedule_times__id',
      );

  $$MedicineScheduleTimesTableProcessedTableManager? get scheduleTimeId {
    final $_column = $_itemColumn<String>('schedule_time_id');
    if ($_column == null) return null;
    final manager = $$MedicineScheduleTimesTableTableManager(
      $_db,
      $_db.medicineScheduleTimes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleTimeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReminderMedicinesTable, List<ReminderMedicine>>
  _reminderMedicinesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderMedicines,
        aliasName: 'reminders__id__reminder_medicines__reminder_id',
      );

  $$ReminderMedicinesTableProcessedTableManager get reminderMedicinesRefs {
    final manager = $$ReminderMedicinesTableTableManager(
      $_db,
      $_db.reminderMedicines,
    ).filter((f) => f.reminderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderMedicinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReminderNotificationsTable,
    List<ReminderNotificationRow>
  >
  _reminderNotificationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderNotifications,
        aliasName: 'reminders__id__reminder_notifications__reminder_id',
      );

  $$ReminderNotificationsTableProcessedTableManager
  get reminderNotificationsRefs {
    final manager = $$ReminderNotificationsTableTableManager(
      $_db,
      $_db.reminderNotifications,
    ).filter((f) => f.reminderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderNotificationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowStartMinute => $composableBuilder(
    column: $table.windowStartMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowEndMinute => $composableBuilder(
    column: $table.windowEndMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicineScheduleTimesTableFilterComposer get scheduleTimeId {
    final $$MedicineScheduleTimesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleTimeId,
          referencedTable: $db.medicineScheduleTimes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineScheduleTimesTableFilterComposer(
                $db: $db,
                $table: $db.medicineScheduleTimes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> reminderMedicinesRefs(
    Expression<bool> Function($$ReminderMedicinesTableFilterComposer f) f,
  ) {
    final $$ReminderMedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderMedicines,
      getReferencedColumn: (t) => t.reminderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderMedicinesTableFilterComposer(
            $db: $db,
            $table: $db.reminderMedicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reminderNotificationsRefs(
    Expression<bool> Function($$ReminderNotificationsTableFilterComposer f) f,
  ) {
    final $$ReminderNotificationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderNotifications,
          getReferencedColumn: (t) => t.reminderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderNotificationsTableFilterComposer(
                $db: $db,
                $table: $db.reminderNotifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowStartMinute => $composableBuilder(
    column: $table.windowStartMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowEndMinute => $composableBuilder(
    column: $table.windowEndMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicineScheduleTimesTableOrderingComposer get scheduleTimeId {
    final $$MedicineScheduleTimesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleTimeId,
          referencedTable: $db.medicineScheduleTimes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineScheduleTimesTableOrderingComposer(
                $db: $db,
                $table: $db.medicineScheduleTimes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdUtcMs => $composableBuilder(
    column: $table.createdUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedUtcMs => $composableBuilder(
    column: $table.updatedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUtcMs => $composableBuilder(
    column: $table.deletedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<int> get windowStartMinute => $composableBuilder(
    column: $table.windowStartMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windowEndMinute => $composableBuilder(
    column: $table.windowEndMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicineScheduleTimesTableAnnotationComposer get scheduleTimeId {
    final $$MedicineScheduleTimesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleTimeId,
          referencedTable: $db.medicineScheduleTimes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicineScheduleTimesTableAnnotationComposer(
                $db: $db,
                $table: $db.medicineScheduleTimes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> reminderMedicinesRefs<T extends Object>(
    Expression<T> Function($$ReminderMedicinesTableAnnotationComposer a) f,
  ) {
    final $$ReminderMedicinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderMedicines,
          getReferencedColumn: (t) => t.reminderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderMedicinesTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderMedicines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> reminderNotificationsRefs<T extends Object>(
    Expression<T> Function($$ReminderNotificationsTableAnnotationComposer a) f,
  ) {
    final $$ReminderNotificationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderNotifications,
          getReferencedColumn: (t) => t.reminderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderNotificationsTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderNotifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({
            bool profileId,
            bool scheduleTimeId,
            bool reminderMedicinesRefs,
            bool reminderNotificationsRefs,
          })
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdUtcMs = const Value.absent(),
                Value<int> updatedUtcMs = const Value.absent(),
                Value<int?> deletedUtcMs = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> reminderType = const Value.absent(),
                Value<String?> scheduleTimeId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<int?> minute = const Value.absent(),
                Value<String?> bucket = const Value.absent(),
                Value<int?> windowStartMinute = const Value.absent(),
                Value<int?> windowEndMinute = const Value.absent(),
                Value<int?> intervalMinutes = const Value.absent(),
                Value<int> weekdaysMask = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                reminderType: reminderType,
                scheduleTimeId: scheduleTimeId,
                label: label,
                minute: minute,
                bucket: bucket,
                windowStartMinute: windowStartMinute,
                windowEndMinute: windowEndMinute,
                intervalMinutes: intervalMinutes,
                weekdaysMask: weekdaysMask,
                enabled: enabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int createdUtcMs,
                required int updatedUtcMs,
                Value<int?> deletedUtcMs = const Value.absent(),
                required String id,
                required String profileId,
                required String reminderType,
                Value<String?> scheduleTimeId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<int?> minute = const Value.absent(),
                Value<String?> bucket = const Value.absent(),
                Value<int?> windowStartMinute = const Value.absent(),
                Value<int?> windowEndMinute = const Value.absent(),
                Value<int?> intervalMinutes = const Value.absent(),
                Value<int> weekdaysMask = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                createdUtcMs: createdUtcMs,
                updatedUtcMs: updatedUtcMs,
                deletedUtcMs: deletedUtcMs,
                id: id,
                profileId: profileId,
                reminderType: reminderType,
                scheduleTimeId: scheduleTimeId,
                label: label,
                minute: minute,
                bucket: bucket,
                windowStartMinute: windowStartMinute,
                windowEndMinute: windowEndMinute,
                intervalMinutes: intervalMinutes,
                weekdaysMask: weekdaysMask,
                enabled: enabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                scheduleTimeId = false,
                reminderMedicinesRefs = false,
                reminderNotificationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reminderMedicinesRefs) db.reminderMedicines,
                    if (reminderNotificationsRefs) db.reminderNotifications,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$RemindersTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (scheduleTimeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.scheduleTimeId,
                            referencedTable: $$RemindersTableReferences
                                ._scheduleTimeIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._scheduleTimeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reminderMedicinesRefs)
                        await $_getPrefetchedDataByColumns<
                          ReminderRow,
                          $RemindersTable,
                          ReminderMedicine,
                          $ReminderMedicinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemindersTableReferences
                              ._reminderMedicinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemindersTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderMedicinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'reminder_id',
                          typedResults: items,
                        ),
                      if (reminderNotificationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReminderRow,
                          $RemindersTable,
                          ReminderNotificationRow,
                          $ReminderNotificationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RemindersTableReferences
                              ._reminderNotificationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RemindersTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderNotificationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'reminder_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({
        bool profileId,
        bool scheduleTimeId,
        bool reminderMedicinesRefs,
        bool reminderNotificationsRefs,
      })
    >;
typedef $$ReminderMedicinesTableCreateCompanionBuilder =
    ReminderMedicinesCompanion Function({
      required String reminderId,
      required String medicineId,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$ReminderMedicinesTableUpdateCompanionBuilder =
    ReminderMedicinesCompanion Function({
      Value<String> reminderId,
      Value<String> medicineId,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$ReminderMedicinesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReminderMedicinesTable,
          ReminderMedicine
        > {
  $$ReminderMedicinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RemindersTable _reminderIdTable(_$AppDatabase db) => db.reminders
      .createAlias('reminder_medicines__reminder_id__reminders__id');

  $$RemindersTableProcessedTableManager get reminderId {
    final $_column = $_itemColumn<String>('reminder_id')!;

    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reminderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) => db.medicines
      .createAlias('reminder_medicines__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager get medicineId {
    final $_column = $_itemColumn<String>('medicine_id')!;

    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderMedicinesTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderMedicinesTable> {
  $$ReminderMedicinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$RemindersTableFilterComposer get reminderId {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderMedicinesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderMedicinesTable> {
  $$ReminderMedicinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemindersTableOrderingComposer get reminderId {
    final $$RemindersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableOrderingComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderMedicinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderMedicinesTable> {
  $$ReminderMedicinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$RemindersTableAnnotationComposer get reminderId {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderMedicinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderMedicinesTable,
          ReminderMedicine,
          $$ReminderMedicinesTableFilterComposer,
          $$ReminderMedicinesTableOrderingComposer,
          $$ReminderMedicinesTableAnnotationComposer,
          $$ReminderMedicinesTableCreateCompanionBuilder,
          $$ReminderMedicinesTableUpdateCompanionBuilder,
          (ReminderMedicine, $$ReminderMedicinesTableReferences),
          ReminderMedicine,
          PrefetchHooks Function({bool reminderId, bool medicineId})
        > {
  $$ReminderMedicinesTableTableManager(
    _$AppDatabase db,
    $ReminderMedicinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderMedicinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderMedicinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderMedicinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> reminderId = const Value.absent(),
                Value<String> medicineId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderMedicinesCompanion(
                reminderId: reminderId,
                medicineId: medicineId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String reminderId,
                required String medicineId,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderMedicinesCompanion.insert(
                reminderId: reminderId,
                medicineId: medicineId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderMedicinesTable, ReminderMedicine>(table),
                  $$ReminderMedicinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reminderId = false, medicineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (reminderId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reminderId,
                        referencedTable: $$ReminderMedicinesTableReferences
                            ._reminderIdTable(db),
                        referencedColumn: $$ReminderMedicinesTableReferences
                            ._reminderIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (medicineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.medicineId,
                        referencedTable: $$ReminderMedicinesTableReferences
                            ._medicineIdTable(db),
                        referencedColumn: $$ReminderMedicinesTableReferences
                            ._medicineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReminderMedicinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderMedicinesTable,
      ReminderMedicine,
      $$ReminderMedicinesTableFilterComposer,
      $$ReminderMedicinesTableOrderingComposer,
      $$ReminderMedicinesTableAnnotationComposer,
      $$ReminderMedicinesTableCreateCompanionBuilder,
      $$ReminderMedicinesTableUpdateCompanionBuilder,
      (ReminderMedicine, $$ReminderMedicinesTableReferences),
      ReminderMedicine,
      PrefetchHooks Function({bool reminderId, bool medicineId})
    >;
typedef $$ReminderNotificationsTableCreateCompanionBuilder =
    ReminderNotificationsCompanion Function({
      Value<int> notificationId,
      required String reminderId,
      required int fireMinute,
      Value<int?> weekday,
    });
typedef $$ReminderNotificationsTableUpdateCompanionBuilder =
    ReminderNotificationsCompanion Function({
      Value<int> notificationId,
      Value<String> reminderId,
      Value<int> fireMinute,
      Value<int?> weekday,
    });

final class $$ReminderNotificationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReminderNotificationsTable,
          ReminderNotificationRow
        > {
  $$ReminderNotificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RemindersTable _reminderIdTable(_$AppDatabase db) => db.reminders
      .createAlias('reminder_notifications__reminder_id__reminders__id');

  $$RemindersTableProcessedTableManager get reminderId {
    final $_column = $_itemColumn<String>('reminder_id')!;

    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reminderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderNotificationsTable> {
  $$ReminderNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fireMinute => $composableBuilder(
    column: $table.fireMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  $$RemindersTableFilterComposer get reminderId {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderNotificationsTable> {
  $$ReminderNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fireMinute => $composableBuilder(
    column: $table.fireMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemindersTableOrderingComposer get reminderId {
    final $$RemindersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableOrderingComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderNotificationsTable> {
  $$ReminderNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fireMinute => $composableBuilder(
    column: $table.fireMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  $$RemindersTableAnnotationComposer get reminderId {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderNotificationsTable,
          ReminderNotificationRow,
          $$ReminderNotificationsTableFilterComposer,
          $$ReminderNotificationsTableOrderingComposer,
          $$ReminderNotificationsTableAnnotationComposer,
          $$ReminderNotificationsTableCreateCompanionBuilder,
          $$ReminderNotificationsTableUpdateCompanionBuilder,
          (ReminderNotificationRow, $$ReminderNotificationsTableReferences),
          ReminderNotificationRow,
          PrefetchHooks Function({bool reminderId})
        > {
  $$ReminderNotificationsTableTableManager(
    _$AppDatabase db,
    $ReminderNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderNotificationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReminderNotificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReminderNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> notificationId = const Value.absent(),
                Value<String> reminderId = const Value.absent(),
                Value<int> fireMinute = const Value.absent(),
                Value<int?> weekday = const Value.absent(),
              }) => ReminderNotificationsCompanion(
                notificationId: notificationId,
                reminderId: reminderId,
                fireMinute: fireMinute,
                weekday: weekday,
              ),
          createCompanionCallback:
              ({
                Value<int> notificationId = const Value.absent(),
                required String reminderId,
                required int fireMinute,
                Value<int?> weekday = const Value.absent(),
              }) => ReminderNotificationsCompanion.insert(
                notificationId: notificationId,
                reminderId: reminderId,
                fireMinute: fireMinute,
                weekday: weekday,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReminderNotificationsTable,
                    ReminderNotificationRow
                  >(table),
                  $$ReminderNotificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reminderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (reminderId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reminderId,
                        referencedTable: $$ReminderNotificationsTableReferences
                            ._reminderIdTable(db),
                        referencedColumn: $$ReminderNotificationsTableReferences
                            ._reminderIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReminderNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderNotificationsTable,
      ReminderNotificationRow,
      $$ReminderNotificationsTableFilterComposer,
      $$ReminderNotificationsTableOrderingComposer,
      $$ReminderNotificationsTableAnnotationComposer,
      $$ReminderNotificationsTableCreateCompanionBuilder,
      $$ReminderNotificationsTableUpdateCompanionBuilder,
      (ReminderNotificationRow, $$ReminderNotificationsTableReferences),
      ReminderNotificationRow,
      PrefetchHooks Function({bool reminderId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$LabelsTableTableManager get labels =>
      $$LabelsTableTableManager(_db, _db.labels);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$DoctorVisitsTableTableManager get doctorVisits =>
      $$DoctorVisitsTableTableManager(_db, _db.doctorVisits);
  $$SymptomsTableTableManager get symptoms =>
      $$SymptomsTableTableManager(_db, _db.symptoms);
  $$DoctorVisitSymptomsTableTableManager get doctorVisitSymptoms =>
      $$DoctorVisitSymptomsTableTableManager(_db, _db.doctorVisitSymptoms);
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db, _db.medicines);
  $$MedicineScheduleTimesTableTableManager get medicineScheduleTimes =>
      $$MedicineScheduleTimesTableTableManager(_db, _db.medicineScheduleTimes);
  $$MedicineDosesTableTableManager get medicineDoses =>
      $$MedicineDosesTableTableManager(_db, _db.medicineDoses);
  $$MedicineDoseItemsTableTableManager get medicineDoseItems =>
      $$MedicineDoseItemsTableTableManager(_db, _db.medicineDoseItems);
  $$MedicineDoseItemReplacedTableTableManager get medicineDoseItemReplaced =>
      $$MedicineDoseItemReplacedTableTableManager(
        _db,
        _db.medicineDoseItemReplaced,
      );
  $$FoodEntriesTableTableManager get foodEntries =>
      $$FoodEntriesTableTableManager(_db, _db.foodEntries);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$SymptomSectionsTableTableManager get symptomSections =>
      $$SymptomSectionsTableTableManager(_db, _db.symptomSections);
  $$SymptomEntriesTableTableManager get symptomEntries =>
      $$SymptomEntriesTableTableManager(_db, _db.symptomEntries);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$AttachmentDataTableTableManager get attachmentData =>
      $$AttachmentDataTableTableManager(_db, _db.attachmentData);
  $$AttachmentThumbsTableTableManager get attachmentThumbs =>
      $$AttachmentThumbsTableTableManager(_db, _db.attachmentThumbs);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$ReminderMedicinesTableTableManager get reminderMedicines =>
      $$ReminderMedicinesTableTableManager(_db, _db.reminderMedicines);
  $$ReminderNotificationsTableTableManager get reminderNotifications =>
      $$ReminderNotificationsTableTableManager(_db, _db.reminderNotifications);
}
