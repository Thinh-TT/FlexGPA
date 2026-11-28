// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CustomGradeScalesTable extends CustomGradeScales
    with TableInfo<$CustomGradeScalesTable, CustomGradeScaleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomGradeScalesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _defaultProcessWeightMeta =
      const VerificationMeta('defaultProcessWeight');
  @override
  late final GeneratedColumn<double> defaultProcessWeight =
      GeneratedColumn<double>(
        'default_process_weight',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.5),
      );
  static const VerificationMeta _roundToHalfMeta = const VerificationMeta(
    'roundToHalf',
  );
  @override
  late final GeneratedColumn<bool> roundToHalf = GeneratedColumn<bool>(
    'round_to_half',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("round_to_half" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    defaultProcessWeight,
    roundToHalf,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_grade_scales';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomGradeScaleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('default_process_weight')) {
      context.handle(
        _defaultProcessWeightMeta,
        defaultProcessWeight.isAcceptableOrUnknown(
          data['default_process_weight']!,
          _defaultProcessWeightMeta,
        ),
      );
    }
    if (data.containsKey('round_to_half')) {
      context.handle(
        _roundToHalfMeta,
        roundToHalf.isAcceptableOrUnknown(
          data['round_to_half']!,
          _roundToHalfMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomGradeScaleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomGradeScaleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      defaultProcessWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_process_weight'],
      )!,
      roundToHalf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}round_to_half'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CustomGradeScalesTable createAlias(String alias) {
    return $CustomGradeScalesTable(attachedDatabase, alias);
  }
}

class CustomGradeScaleRow extends DataClass
    implements Insertable<CustomGradeScaleRow> {
  final String id;
  final String name;
  final double defaultProcessWeight;
  final bool roundToHalf;
  final DateTime updatedAt;
  const CustomGradeScaleRow({
    required this.id,
    required this.name,
    required this.defaultProcessWeight,
    required this.roundToHalf,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['default_process_weight'] = Variable<double>(defaultProcessWeight);
    map['round_to_half'] = Variable<bool>(roundToHalf);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomGradeScalesCompanion toCompanion(bool nullToAbsent) {
    return CustomGradeScalesCompanion(
      id: Value(id),
      name: Value(name),
      defaultProcessWeight: Value(defaultProcessWeight),
      roundToHalf: Value(roundToHalf),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomGradeScaleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomGradeScaleRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      defaultProcessWeight: serializer.fromJson<double>(
        json['defaultProcessWeight'],
      ),
      roundToHalf: serializer.fromJson<bool>(json['roundToHalf']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'defaultProcessWeight': serializer.toJson<double>(defaultProcessWeight),
      'roundToHalf': serializer.toJson<bool>(roundToHalf),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CustomGradeScaleRow copyWith({
    String? id,
    String? name,
    double? defaultProcessWeight,
    bool? roundToHalf,
    DateTime? updatedAt,
  }) => CustomGradeScaleRow(
    id: id ?? this.id,
    name: name ?? this.name,
    defaultProcessWeight: defaultProcessWeight ?? this.defaultProcessWeight,
    roundToHalf: roundToHalf ?? this.roundToHalf,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CustomGradeScaleRow copyWithCompanion(CustomGradeScalesCompanion data) {
    return CustomGradeScaleRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      defaultProcessWeight: data.defaultProcessWeight.present
          ? data.defaultProcessWeight.value
          : this.defaultProcessWeight,
      roundToHalf: data.roundToHalf.present
          ? data.roundToHalf.value
          : this.roundToHalf,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomGradeScaleRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('defaultProcessWeight: $defaultProcessWeight, ')
          ..write('roundToHalf: $roundToHalf, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, defaultProcessWeight, roundToHalf, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomGradeScaleRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.defaultProcessWeight == this.defaultProcessWeight &&
          other.roundToHalf == this.roundToHalf &&
          other.updatedAt == this.updatedAt);
}

class CustomGradeScalesCompanion extends UpdateCompanion<CustomGradeScaleRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> defaultProcessWeight;
  final Value<bool> roundToHalf;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomGradeScalesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.defaultProcessWeight = const Value.absent(),
    this.roundToHalf = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomGradeScalesCompanion.insert({
    required String id,
    required String name,
    this.defaultProcessWeight = const Value.absent(),
    this.roundToHalf = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<CustomGradeScaleRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? defaultProcessWeight,
    Expression<bool>? roundToHalf,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (defaultProcessWeight != null)
        'default_process_weight': defaultProcessWeight,
      if (roundToHalf != null) 'round_to_half': roundToHalf,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomGradeScalesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? defaultProcessWeight,
    Value<bool>? roundToHalf,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomGradeScalesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      defaultProcessWeight: defaultProcessWeight ?? this.defaultProcessWeight,
      roundToHalf: roundToHalf ?? this.roundToHalf,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (defaultProcessWeight.present) {
      map['default_process_weight'] = Variable<double>(
        defaultProcessWeight.value,
      );
    }
    if (roundToHalf.present) {
      map['round_to_half'] = Variable<bool>(roundToHalf.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomGradeScalesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('defaultProcessWeight: $defaultProcessWeight, ')
          ..write('roundToHalf: $roundToHalf, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomGradeTiersTable extends CustomGradeTiers
    with TableInfo<$CustomGradeTiersTable, CustomGradeTierRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomGradeTiersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _scaleIdMeta = const VerificationMeta(
    'scaleId',
  );
  @override
  late final GeneratedColumn<String> scaleId = GeneratedColumn<String>(
    'scale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES custom_grade_scales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _letterMeta = const VerificationMeta('letter');
  @override
  late final GeneratedColumn<String> letter = GeneratedColumn<String>(
    'letter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minScore10Meta = const VerificationMeta(
    'minScore10',
  );
  @override
  late final GeneratedColumn<double> minScore10 = GeneratedColumn<double>(
    'min_score10',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxScore10Meta = const VerificationMeta(
    'maxScore10',
  );
  @override
  late final GeneratedColumn<double> maxScore10 = GeneratedColumn<double>(
    'max_score10',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gpa4Meta = const VerificationMeta('gpa4');
  @override
  late final GeneratedColumn<double> gpa4 = GeneratedColumn<double>(
    'gpa4',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classificationLabelMeta =
      const VerificationMeta('classificationLabel');
  @override
  late final GeneratedColumn<String> classificationLabel =
      GeneratedColumn<String>(
        'classification_label',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scaleId,
    letter,
    minScore10,
    maxScore10,
    gpa4,
    status,
    classificationLabel,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_grade_tiers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomGradeTierRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scale_id')) {
      context.handle(
        _scaleIdMeta,
        scaleId.isAcceptableOrUnknown(data['scale_id']!, _scaleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scaleIdMeta);
    }
    if (data.containsKey('letter')) {
      context.handle(
        _letterMeta,
        letter.isAcceptableOrUnknown(data['letter']!, _letterMeta),
      );
    } else if (isInserting) {
      context.missing(_letterMeta);
    }
    if (data.containsKey('min_score10')) {
      context.handle(
        _minScore10Meta,
        minScore10.isAcceptableOrUnknown(data['min_score10']!, _minScore10Meta),
      );
    } else if (isInserting) {
      context.missing(_minScore10Meta);
    }
    if (data.containsKey('max_score10')) {
      context.handle(
        _maxScore10Meta,
        maxScore10.isAcceptableOrUnknown(data['max_score10']!, _maxScore10Meta),
      );
    } else if (isInserting) {
      context.missing(_maxScore10Meta);
    }
    if (data.containsKey('gpa4')) {
      context.handle(
        _gpa4Meta,
        gpa4.isAcceptableOrUnknown(data['gpa4']!, _gpa4Meta),
      );
    } else if (isInserting) {
      context.missing(_gpa4Meta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('classification_label')) {
      context.handle(
        _classificationLabelMeta,
        classificationLabel.isAcceptableOrUnknown(
          data['classification_label']!,
          _classificationLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_classificationLabelMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomGradeTierRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomGradeTierRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scaleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scale_id'],
      )!,
      letter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}letter'],
      )!,
      minScore10: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_score10'],
      )!,
      maxScore10: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_score10'],
      )!,
      gpa4: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gpa4'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      classificationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification_label'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CustomGradeTiersTable createAlias(String alias) {
    return $CustomGradeTiersTable(attachedDatabase, alias);
  }
}

class CustomGradeTierRow extends DataClass
    implements Insertable<CustomGradeTierRow> {
  final int id;
  final String scaleId;
  final String letter;
  final double minScore10;
  final double maxScore10;
  final double gpa4;
  final String status;
  final String classificationLabel;
  final int sortOrder;
  const CustomGradeTierRow({
    required this.id,
    required this.scaleId,
    required this.letter,
    required this.minScore10,
    required this.maxScore10,
    required this.gpa4,
    required this.status,
    required this.classificationLabel,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scale_id'] = Variable<String>(scaleId);
    map['letter'] = Variable<String>(letter);
    map['min_score10'] = Variable<double>(minScore10);
    map['max_score10'] = Variable<double>(maxScore10);
    map['gpa4'] = Variable<double>(gpa4);
    map['status'] = Variable<String>(status);
    map['classification_label'] = Variable<String>(classificationLabel);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CustomGradeTiersCompanion toCompanion(bool nullToAbsent) {
    return CustomGradeTiersCompanion(
      id: Value(id),
      scaleId: Value(scaleId),
      letter: Value(letter),
      minScore10: Value(minScore10),
      maxScore10: Value(maxScore10),
      gpa4: Value(gpa4),
      status: Value(status),
      classificationLabel: Value(classificationLabel),
      sortOrder: Value(sortOrder),
    );
  }

  factory CustomGradeTierRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomGradeTierRow(
      id: serializer.fromJson<int>(json['id']),
      scaleId: serializer.fromJson<String>(json['scaleId']),
      letter: serializer.fromJson<String>(json['letter']),
      minScore10: serializer.fromJson<double>(json['minScore10']),
      maxScore10: serializer.fromJson<double>(json['maxScore10']),
      gpa4: serializer.fromJson<double>(json['gpa4']),
      status: serializer.fromJson<String>(json['status']),
      classificationLabel: serializer.fromJson<String>(
        json['classificationLabel'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scaleId': serializer.toJson<String>(scaleId),
      'letter': serializer.toJson<String>(letter),
      'minScore10': serializer.toJson<double>(minScore10),
      'maxScore10': serializer.toJson<double>(maxScore10),
      'gpa4': serializer.toJson<double>(gpa4),
      'status': serializer.toJson<String>(status),
      'classificationLabel': serializer.toJson<String>(classificationLabel),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CustomGradeTierRow copyWith({
    int? id,
    String? scaleId,
    String? letter,
    double? minScore10,
    double? maxScore10,
    double? gpa4,
    String? status,
    String? classificationLabel,
    int? sortOrder,
  }) => CustomGradeTierRow(
    id: id ?? this.id,
    scaleId: scaleId ?? this.scaleId,
    letter: letter ?? this.letter,
    minScore10: minScore10 ?? this.minScore10,
    maxScore10: maxScore10 ?? this.maxScore10,
    gpa4: gpa4 ?? this.gpa4,
    status: status ?? this.status,
    classificationLabel: classificationLabel ?? this.classificationLabel,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  CustomGradeTierRow copyWithCompanion(CustomGradeTiersCompanion data) {
    return CustomGradeTierRow(
      id: data.id.present ? data.id.value : this.id,
      scaleId: data.scaleId.present ? data.scaleId.value : this.scaleId,
      letter: data.letter.present ? data.letter.value : this.letter,
      minScore10: data.minScore10.present
          ? data.minScore10.value
          : this.minScore10,
      maxScore10: data.maxScore10.present
          ? data.maxScore10.value
          : this.maxScore10,
      gpa4: data.gpa4.present ? data.gpa4.value : this.gpa4,
      status: data.status.present ? data.status.value : this.status,
      classificationLabel: data.classificationLabel.present
          ? data.classificationLabel.value
          : this.classificationLabel,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomGradeTierRow(')
          ..write('id: $id, ')
          ..write('scaleId: $scaleId, ')
          ..write('letter: $letter, ')
          ..write('minScore10: $minScore10, ')
          ..write('maxScore10: $maxScore10, ')
          ..write('gpa4: $gpa4, ')
          ..write('status: $status, ')
          ..write('classificationLabel: $classificationLabel, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scaleId,
    letter,
    minScore10,
    maxScore10,
    gpa4,
    status,
    classificationLabel,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomGradeTierRow &&
          other.id == this.id &&
          other.scaleId == this.scaleId &&
          other.letter == this.letter &&
          other.minScore10 == this.minScore10 &&
          other.maxScore10 == this.maxScore10 &&
          other.gpa4 == this.gpa4 &&
          other.status == this.status &&
          other.classificationLabel == this.classificationLabel &&
          other.sortOrder == this.sortOrder);
}

class CustomGradeTiersCompanion extends UpdateCompanion<CustomGradeTierRow> {
  final Value<int> id;
  final Value<String> scaleId;
  final Value<String> letter;
  final Value<double> minScore10;
  final Value<double> maxScore10;
  final Value<double> gpa4;
  final Value<String> status;
  final Value<String> classificationLabel;
  final Value<int> sortOrder;
  const CustomGradeTiersCompanion({
    this.id = const Value.absent(),
    this.scaleId = const Value.absent(),
    this.letter = const Value.absent(),
    this.minScore10 = const Value.absent(),
    this.maxScore10 = const Value.absent(),
    this.gpa4 = const Value.absent(),
    this.status = const Value.absent(),
    this.classificationLabel = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  CustomGradeTiersCompanion.insert({
    this.id = const Value.absent(),
    required String scaleId,
    required String letter,
    required double minScore10,
    required double maxScore10,
    required double gpa4,
    required String status,
    required String classificationLabel,
    required int sortOrder,
  }) : scaleId = Value(scaleId),
       letter = Value(letter),
       minScore10 = Value(minScore10),
       maxScore10 = Value(maxScore10),
       gpa4 = Value(gpa4),
       status = Value(status),
       classificationLabel = Value(classificationLabel),
       sortOrder = Value(sortOrder);
  static Insertable<CustomGradeTierRow> custom({
    Expression<int>? id,
    Expression<String>? scaleId,
    Expression<String>? letter,
    Expression<double>? minScore10,
    Expression<double>? maxScore10,
    Expression<double>? gpa4,
    Expression<String>? status,
    Expression<String>? classificationLabel,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scaleId != null) 'scale_id': scaleId,
      if (letter != null) 'letter': letter,
      if (minScore10 != null) 'min_score10': minScore10,
      if (maxScore10 != null) 'max_score10': maxScore10,
      if (gpa4 != null) 'gpa4': gpa4,
      if (status != null) 'status': status,
      if (classificationLabel != null)
        'classification_label': classificationLabel,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  CustomGradeTiersCompanion copyWith({
    Value<int>? id,
    Value<String>? scaleId,
    Value<String>? letter,
    Value<double>? minScore10,
    Value<double>? maxScore10,
    Value<double>? gpa4,
    Value<String>? status,
    Value<String>? classificationLabel,
    Value<int>? sortOrder,
  }) {
    return CustomGradeTiersCompanion(
      id: id ?? this.id,
      scaleId: scaleId ?? this.scaleId,
      letter: letter ?? this.letter,
      minScore10: minScore10 ?? this.minScore10,
      maxScore10: maxScore10 ?? this.maxScore10,
      gpa4: gpa4 ?? this.gpa4,
      status: status ?? this.status,
      classificationLabel: classificationLabel ?? this.classificationLabel,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scaleId.present) {
      map['scale_id'] = Variable<String>(scaleId.value);
    }
    if (letter.present) {
      map['letter'] = Variable<String>(letter.value);
    }
    if (minScore10.present) {
      map['min_score10'] = Variable<double>(minScore10.value);
    }
    if (maxScore10.present) {
      map['max_score10'] = Variable<double>(maxScore10.value);
    }
    if (gpa4.present) {
      map['gpa4'] = Variable<double>(gpa4.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (classificationLabel.present) {
      map['classification_label'] = Variable<String>(classificationLabel.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomGradeTiersCompanion(')
          ..write('id: $id, ')
          ..write('scaleId: $scaleId, ')
          ..write('letter: $letter, ')
          ..write('minScore10: $minScore10, ')
          ..write('maxScore10: $maxScore10, ')
          ..write('gpa4: $gpa4, ')
          ..write('status: $status, ')
          ..write('classificationLabel: $classificationLabel, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $CurrentTermCoursesTable extends CurrentTermCourses
    with TableInfo<$CurrentTermCoursesTable, CurrentTermCourseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CurrentTermCoursesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditsMeta = const VerificationMeta(
    'credits',
  );
  @override
  late final GeneratedColumn<int> credits = GeneratedColumn<int>(
    'credits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputModeMeta = const VerificationMeta(
    'inputMode',
  );
  @override
  late final GeneratedColumn<String> inputMode = GeneratedColumn<String>(
    'input_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _processScoreMeta = const VerificationMeta(
    'processScore',
  );
  @override
  late final GeneratedColumn<double> processScore = GeneratedColumn<double>(
    'process_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalScoreMeta = const VerificationMeta(
    'finalScore',
  );
  @override
  late final GeneratedColumn<double> finalScore = GeneratedColumn<double>(
    'final_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _processWeightMeta = const VerificationMeta(
    'processWeight',
  );
  @override
  late final GeneratedColumn<double> processWeight = GeneratedColumn<double>(
    'process_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
  );
  static const VerificationMeta _finalWeightMeta = const VerificationMeta(
    'finalWeight',
  );
  @override
  late final GeneratedColumn<double> finalWeight = GeneratedColumn<double>(
    'final_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
  );
  static const VerificationMeta _directScore10Meta = const VerificationMeta(
    'directScore10',
  );
  @override
  late final GeneratedColumn<double> directScore10 = GeneratedColumn<double>(
    'direct_score10',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _applyHalfRoundingMeta = const VerificationMeta(
    'applyHalfRounding',
  );
  @override
  late final GeneratedColumn<bool> applyHalfRounding = GeneratedColumn<bool>(
    'apply_half_rounding',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("apply_half_rounding" IN (0, 1))',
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    courseCode,
    credits,
    inputMode,
    processScore,
    finalScore,
    processWeight,
    finalWeight,
    directScore10,
    applyHalfRounding,
    sortOrder,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'current_term_courses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CurrentTermCourseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    }
    if (data.containsKey('credits')) {
      context.handle(
        _creditsMeta,
        credits.isAcceptableOrUnknown(data['credits']!, _creditsMeta),
      );
    } else if (isInserting) {
      context.missing(_creditsMeta);
    }
    if (data.containsKey('input_mode')) {
      context.handle(
        _inputModeMeta,
        inputMode.isAcceptableOrUnknown(data['input_mode']!, _inputModeMeta),
      );
    } else if (isInserting) {
      context.missing(_inputModeMeta);
    }
    if (data.containsKey('process_score')) {
      context.handle(
        _processScoreMeta,
        processScore.isAcceptableOrUnknown(
          data['process_score']!,
          _processScoreMeta,
        ),
      );
    }
    if (data.containsKey('final_score')) {
      context.handle(
        _finalScoreMeta,
        finalScore.isAcceptableOrUnknown(data['final_score']!, _finalScoreMeta),
      );
    }
    if (data.containsKey('process_weight')) {
      context.handle(
        _processWeightMeta,
        processWeight.isAcceptableOrUnknown(
          data['process_weight']!,
          _processWeightMeta,
        ),
      );
    }
    if (data.containsKey('final_weight')) {
      context.handle(
        _finalWeightMeta,
        finalWeight.isAcceptableOrUnknown(
          data['final_weight']!,
          _finalWeightMeta,
        ),
      );
    }
    if (data.containsKey('direct_score10')) {
      context.handle(
        _directScore10Meta,
        directScore10.isAcceptableOrUnknown(
          data['direct_score10']!,
          _directScore10Meta,
        ),
      );
    }
    if (data.containsKey('apply_half_rounding')) {
      context.handle(
        _applyHalfRoundingMeta,
        applyHalfRounding.isAcceptableOrUnknown(
          data['apply_half_rounding']!,
          _applyHalfRoundingMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CurrentTermCourseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CurrentTermCourseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      ),
      credits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credits'],
      )!,
      inputMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_mode'],
      )!,
      processScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}process_score'],
      ),
      finalScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}final_score'],
      ),
      processWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}process_weight'],
      )!,
      finalWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}final_weight'],
      )!,
      directScore10: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}direct_score10'],
      ),
      applyHalfRounding: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}apply_half_rounding'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CurrentTermCoursesTable createAlias(String alias) {
    return $CurrentTermCoursesTable(attachedDatabase, alias);
  }
}

class CurrentTermCourseRow extends DataClass
    implements Insertable<CurrentTermCourseRow> {
  final String id;
  final String name;
  final String? courseCode;
  final int credits;
  final String inputMode;
  final double? processScore;
  final double? finalScore;
  final double processWeight;
  final double finalWeight;
  final double? directScore10;
  final bool applyHalfRounding;
  final int sortOrder;
  final DateTime updatedAt;
  const CurrentTermCourseRow({
    required this.id,
    required this.name,
    this.courseCode,
    required this.credits,
    required this.inputMode,
    this.processScore,
    this.finalScore,
    required this.processWeight,
    required this.finalWeight,
    this.directScore10,
    required this.applyHalfRounding,
    required this.sortOrder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || courseCode != null) {
      map['course_code'] = Variable<String>(courseCode);
    }
    map['credits'] = Variable<int>(credits);
    map['input_mode'] = Variable<String>(inputMode);
    if (!nullToAbsent || processScore != null) {
      map['process_score'] = Variable<double>(processScore);
    }
    if (!nullToAbsent || finalScore != null) {
      map['final_score'] = Variable<double>(finalScore);
    }
    map['process_weight'] = Variable<double>(processWeight);
    map['final_weight'] = Variable<double>(finalWeight);
    if (!nullToAbsent || directScore10 != null) {
      map['direct_score10'] = Variable<double>(directScore10);
    }
    map['apply_half_rounding'] = Variable<bool>(applyHalfRounding);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CurrentTermCoursesCompanion toCompanion(bool nullToAbsent) {
    return CurrentTermCoursesCompanion(
      id: Value(id),
      name: Value(name),
      courseCode: courseCode == null && nullToAbsent
          ? const Value.absent()
          : Value(courseCode),
      credits: Value(credits),
      inputMode: Value(inputMode),
      processScore: processScore == null && nullToAbsent
          ? const Value.absent()
          : Value(processScore),
      finalScore: finalScore == null && nullToAbsent
          ? const Value.absent()
          : Value(finalScore),
      processWeight: Value(processWeight),
      finalWeight: Value(finalWeight),
      directScore10: directScore10 == null && nullToAbsent
          ? const Value.absent()
          : Value(directScore10),
      applyHalfRounding: Value(applyHalfRounding),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
    );
  }

  factory CurrentTermCourseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CurrentTermCourseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      courseCode: serializer.fromJson<String?>(json['courseCode']),
      credits: serializer.fromJson<int>(json['credits']),
      inputMode: serializer.fromJson<String>(json['inputMode']),
      processScore: serializer.fromJson<double?>(json['processScore']),
      finalScore: serializer.fromJson<double?>(json['finalScore']),
      processWeight: serializer.fromJson<double>(json['processWeight']),
      finalWeight: serializer.fromJson<double>(json['finalWeight']),
      directScore10: serializer.fromJson<double?>(json['directScore10']),
      applyHalfRounding: serializer.fromJson<bool>(json['applyHalfRounding']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'courseCode': serializer.toJson<String?>(courseCode),
      'credits': serializer.toJson<int>(credits),
      'inputMode': serializer.toJson<String>(inputMode),
      'processScore': serializer.toJson<double?>(processScore),
      'finalScore': serializer.toJson<double?>(finalScore),
      'processWeight': serializer.toJson<double>(processWeight),
      'finalWeight': serializer.toJson<double>(finalWeight),
      'directScore10': serializer.toJson<double?>(directScore10),
      'applyHalfRounding': serializer.toJson<bool>(applyHalfRounding),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CurrentTermCourseRow copyWith({
    String? id,
    String? name,
    Value<String?> courseCode = const Value.absent(),
    int? credits,
    String? inputMode,
    Value<double?> processScore = const Value.absent(),
    Value<double?> finalScore = const Value.absent(),
    double? processWeight,
    double? finalWeight,
    Value<double?> directScore10 = const Value.absent(),
    bool? applyHalfRounding,
    int? sortOrder,
    DateTime? updatedAt,
  }) => CurrentTermCourseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    courseCode: courseCode.present ? courseCode.value : this.courseCode,
    credits: credits ?? this.credits,
    inputMode: inputMode ?? this.inputMode,
    processScore: processScore.present ? processScore.value : this.processScore,
    finalScore: finalScore.present ? finalScore.value : this.finalScore,
    processWeight: processWeight ?? this.processWeight,
    finalWeight: finalWeight ?? this.finalWeight,
    directScore10: directScore10.present
        ? directScore10.value
        : this.directScore10,
    applyHalfRounding: applyHalfRounding ?? this.applyHalfRounding,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CurrentTermCourseRow copyWithCompanion(CurrentTermCoursesCompanion data) {
    return CurrentTermCourseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      credits: data.credits.present ? data.credits.value : this.credits,
      inputMode: data.inputMode.present ? data.inputMode.value : this.inputMode,
      processScore: data.processScore.present
          ? data.processScore.value
          : this.processScore,
      finalScore: data.finalScore.present
          ? data.finalScore.value
          : this.finalScore,
      processWeight: data.processWeight.present
          ? data.processWeight.value
          : this.processWeight,
      finalWeight: data.finalWeight.present
          ? data.finalWeight.value
          : this.finalWeight,
      directScore10: data.directScore10.present
          ? data.directScore10.value
          : this.directScore10,
      applyHalfRounding: data.applyHalfRounding.present
          ? data.applyHalfRounding.value
          : this.applyHalfRounding,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CurrentTermCourseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('courseCode: $courseCode, ')
          ..write('credits: $credits, ')
          ..write('inputMode: $inputMode, ')
          ..write('processScore: $processScore, ')
          ..write('finalScore: $finalScore, ')
          ..write('processWeight: $processWeight, ')
          ..write('finalWeight: $finalWeight, ')
          ..write('directScore10: $directScore10, ')
          ..write('applyHalfRounding: $applyHalfRounding, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    courseCode,
    credits,
    inputMode,
    processScore,
    finalScore,
    processWeight,
    finalWeight,
    directScore10,
    applyHalfRounding,
    sortOrder,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CurrentTermCourseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.courseCode == this.courseCode &&
          other.credits == this.credits &&
          other.inputMode == this.inputMode &&
          other.processScore == this.processScore &&
          other.finalScore == this.finalScore &&
          other.processWeight == this.processWeight &&
          other.finalWeight == this.finalWeight &&
          other.directScore10 == this.directScore10 &&
          other.applyHalfRounding == this.applyHalfRounding &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt);
}

class CurrentTermCoursesCompanion
    extends UpdateCompanion<CurrentTermCourseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> courseCode;
  final Value<int> credits;
  final Value<String> inputMode;
  final Value<double?> processScore;
  final Value<double?> finalScore;
  final Value<double> processWeight;
  final Value<double> finalWeight;
  final Value<double?> directScore10;
  final Value<bool> applyHalfRounding;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CurrentTermCoursesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.credits = const Value.absent(),
    this.inputMode = const Value.absent(),
    this.processScore = const Value.absent(),
    this.finalScore = const Value.absent(),
    this.processWeight = const Value.absent(),
    this.finalWeight = const Value.absent(),
    this.directScore10 = const Value.absent(),
    this.applyHalfRounding = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CurrentTermCoursesCompanion.insert({
    required String id,
    required String name,
    this.courseCode = const Value.absent(),
    required int credits,
    required String inputMode,
    this.processScore = const Value.absent(),
    this.finalScore = const Value.absent(),
    this.processWeight = const Value.absent(),
    this.finalWeight = const Value.absent(),
    this.directScore10 = const Value.absent(),
    this.applyHalfRounding = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       credits = Value(credits),
       inputMode = Value(inputMode),
       updatedAt = Value(updatedAt);
  static Insertable<CurrentTermCourseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? courseCode,
    Expression<int>? credits,
    Expression<String>? inputMode,
    Expression<double>? processScore,
    Expression<double>? finalScore,
    Expression<double>? processWeight,
    Expression<double>? finalWeight,
    Expression<double>? directScore10,
    Expression<bool>? applyHalfRounding,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (courseCode != null) 'course_code': courseCode,
      if (credits != null) 'credits': credits,
      if (inputMode != null) 'input_mode': inputMode,
      if (processScore != null) 'process_score': processScore,
      if (finalScore != null) 'final_score': finalScore,
      if (processWeight != null) 'process_weight': processWeight,
      if (finalWeight != null) 'final_weight': finalWeight,
      if (directScore10 != null) 'direct_score10': directScore10,
      if (applyHalfRounding != null) 'apply_half_rounding': applyHalfRounding,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CurrentTermCoursesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? courseCode,
    Value<int>? credits,
    Value<String>? inputMode,
    Value<double?>? processScore,
    Value<double?>? finalScore,
    Value<double>? processWeight,
    Value<double>? finalWeight,
    Value<double?>? directScore10,
    Value<bool>? applyHalfRounding,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CurrentTermCoursesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      courseCode: courseCode ?? this.courseCode,
      credits: credits ?? this.credits,
      inputMode: inputMode ?? this.inputMode,
      processScore: processScore ?? this.processScore,
      finalScore: finalScore ?? this.finalScore,
      processWeight: processWeight ?? this.processWeight,
      finalWeight: finalWeight ?? this.finalWeight,
      directScore10: directScore10 ?? this.directScore10,
      applyHalfRounding: applyHalfRounding ?? this.applyHalfRounding,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (credits.present) {
      map['credits'] = Variable<int>(credits.value);
    }
    if (inputMode.present) {
      map['input_mode'] = Variable<String>(inputMode.value);
    }
    if (processScore.present) {
      map['process_score'] = Variable<double>(processScore.value);
    }
    if (finalScore.present) {
      map['final_score'] = Variable<double>(finalScore.value);
    }
    if (processWeight.present) {
      map['process_weight'] = Variable<double>(processWeight.value);
    }
    if (finalWeight.present) {
      map['final_weight'] = Variable<double>(finalWeight.value);
    }
    if (directScore10.present) {
      map['direct_score10'] = Variable<double>(directScore10.value);
    }
    if (applyHalfRounding.present) {
      map['apply_half_rounding'] = Variable<bool>(applyHalfRounding.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CurrentTermCoursesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('courseCode: $courseCode, ')
          ..write('credits: $credits, ')
          ..write('inputMode: $inputMode, ')
          ..write('processScore: $processScore, ')
          ..write('finalScore: $finalScore, ')
          ..write('processWeight: $processWeight, ')
          ..write('finalWeight: $finalWeight, ')
          ..write('directScore10: $directScore10, ')
          ..write('applyHalfRounding: $applyHalfRounding, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RetakeCoursesTable extends RetakeCourses
    with TableInfo<$RetakeCoursesTable, RetakeCourseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RetakeCoursesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditsMeta = const VerificationMeta(
    'credits',
  );
  @override
  late final GeneratedColumn<int> credits = GeneratedColumn<int>(
    'credits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentScore10Meta = const VerificationMeta(
    'currentScore10',
  );
  @override
  late final GeneratedColumn<double> currentScore10 = GeneratedColumn<double>(
    'current_score10',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentLetterMeta = const VerificationMeta(
    'currentLetter',
  );
  @override
  late final GeneratedColumn<String> currentLetter = GeneratedColumn<String>(
    'current_letter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentGpa4Meta = const VerificationMeta(
    'currentGpa4',
  );
  @override
  late final GeneratedColumn<double> currentGpa4 = GeneratedColumn<double>(
    'current_gpa4',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetLetterMeta = const VerificationMeta(
    'targetLetter',
  );
  @override
  late final GeneratedColumn<String> targetLetter = GeneratedColumn<String>(
    'target_letter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetGpa4Meta = const VerificationMeta(
    'targetGpa4',
  );
  @override
  late final GeneratedColumn<double> targetGpa4 = GeneratedColumn<double>(
    'target_gpa4',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPlannedMeta = const VerificationMeta(
    'isPlanned',
  );
  @override
  late final GeneratedColumn<bool> isPlanned = GeneratedColumn<bool>(
    'is_planned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_planned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    courseCode,
    credits,
    currentScore10,
    currentLetter,
    currentGpa4,
    targetLetter,
    targetGpa4,
    isPlanned,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'retake_courses';
  @override
  VerificationContext validateIntegrity(
    Insertable<RetakeCourseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    }
    if (data.containsKey('credits')) {
      context.handle(
        _creditsMeta,
        credits.isAcceptableOrUnknown(data['credits']!, _creditsMeta),
      );
    } else if (isInserting) {
      context.missing(_creditsMeta);
    }
    if (data.containsKey('current_score10')) {
      context.handle(
        _currentScore10Meta,
        currentScore10.isAcceptableOrUnknown(
          data['current_score10']!,
          _currentScore10Meta,
        ),
      );
    }
    if (data.containsKey('current_letter')) {
      context.handle(
        _currentLetterMeta,
        currentLetter.isAcceptableOrUnknown(
          data['current_letter']!,
          _currentLetterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentLetterMeta);
    }
    if (data.containsKey('current_gpa4')) {
      context.handle(
        _currentGpa4Meta,
        currentGpa4.isAcceptableOrUnknown(
          data['current_gpa4']!,
          _currentGpa4Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentGpa4Meta);
    }
    if (data.containsKey('target_letter')) {
      context.handle(
        _targetLetterMeta,
        targetLetter.isAcceptableOrUnknown(
          data['target_letter']!,
          _targetLetterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetLetterMeta);
    }
    if (data.containsKey('target_gpa4')) {
      context.handle(
        _targetGpa4Meta,
        targetGpa4.isAcceptableOrUnknown(data['target_gpa4']!, _targetGpa4Meta),
      );
    } else if (isInserting) {
      context.missing(_targetGpa4Meta);
    }
    if (data.containsKey('is_planned')) {
      context.handle(
        _isPlannedMeta,
        isPlanned.isAcceptableOrUnknown(data['is_planned']!, _isPlannedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RetakeCourseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RetakeCourseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      ),
      credits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credits'],
      )!,
      currentScore10: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_score10'],
      ),
      currentLetter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_letter'],
      )!,
      currentGpa4: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_gpa4'],
      )!,
      targetLetter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_letter'],
      )!,
      targetGpa4: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_gpa4'],
      )!,
      isPlanned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_planned'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RetakeCoursesTable createAlias(String alias) {
    return $RetakeCoursesTable(attachedDatabase, alias);
  }
}

class RetakeCourseRow extends DataClass implements Insertable<RetakeCourseRow> {
  final String id;
  final String name;
  final String? courseCode;
  final int credits;
  final double? currentScore10;
  final String currentLetter;
  final double currentGpa4;
  final String targetLetter;
  final double targetGpa4;
  final bool isPlanned;
  final DateTime updatedAt;
  const RetakeCourseRow({
    required this.id,
    required this.name,
    this.courseCode,
    required this.credits,
    this.currentScore10,
    required this.currentLetter,
    required this.currentGpa4,
    required this.targetLetter,
    required this.targetGpa4,
    required this.isPlanned,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || courseCode != null) {
      map['course_code'] = Variable<String>(courseCode);
    }
    map['credits'] = Variable<int>(credits);
    if (!nullToAbsent || currentScore10 != null) {
      map['current_score10'] = Variable<double>(currentScore10);
    }
    map['current_letter'] = Variable<String>(currentLetter);
    map['current_gpa4'] = Variable<double>(currentGpa4);
    map['target_letter'] = Variable<String>(targetLetter);
    map['target_gpa4'] = Variable<double>(targetGpa4);
    map['is_planned'] = Variable<bool>(isPlanned);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RetakeCoursesCompanion toCompanion(bool nullToAbsent) {
    return RetakeCoursesCompanion(
      id: Value(id),
      name: Value(name),
      courseCode: courseCode == null && nullToAbsent
          ? const Value.absent()
          : Value(courseCode),
      credits: Value(credits),
      currentScore10: currentScore10 == null && nullToAbsent
          ? const Value.absent()
          : Value(currentScore10),
      currentLetter: Value(currentLetter),
      currentGpa4: Value(currentGpa4),
      targetLetter: Value(targetLetter),
      targetGpa4: Value(targetGpa4),
      isPlanned: Value(isPlanned),
      updatedAt: Value(updatedAt),
    );
  }

  factory RetakeCourseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RetakeCourseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      courseCode: serializer.fromJson<String?>(json['courseCode']),
      credits: serializer.fromJson<int>(json['credits']),
      currentScore10: serializer.fromJson<double?>(json['currentScore10']),
      currentLetter: serializer.fromJson<String>(json['currentLetter']),
      currentGpa4: serializer.fromJson<double>(json['currentGpa4']),
      targetLetter: serializer.fromJson<String>(json['targetLetter']),
      targetGpa4: serializer.fromJson<double>(json['targetGpa4']),
      isPlanned: serializer.fromJson<bool>(json['isPlanned']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'courseCode': serializer.toJson<String?>(courseCode),
      'credits': serializer.toJson<int>(credits),
      'currentScore10': serializer.toJson<double?>(currentScore10),
      'currentLetter': serializer.toJson<String>(currentLetter),
      'currentGpa4': serializer.toJson<double>(currentGpa4),
      'targetLetter': serializer.toJson<String>(targetLetter),
      'targetGpa4': serializer.toJson<double>(targetGpa4),
      'isPlanned': serializer.toJson<bool>(isPlanned),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RetakeCourseRow copyWith({
    String? id,
    String? name,
    Value<String?> courseCode = const Value.absent(),
    int? credits,
    Value<double?> currentScore10 = const Value.absent(),
    String? currentLetter,
    double? currentGpa4,
    String? targetLetter,
    double? targetGpa4,
    bool? isPlanned,
    DateTime? updatedAt,
  }) => RetakeCourseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    courseCode: courseCode.present ? courseCode.value : this.courseCode,
    credits: credits ?? this.credits,
    currentScore10: currentScore10.present
        ? currentScore10.value
        : this.currentScore10,
    currentLetter: currentLetter ?? this.currentLetter,
    currentGpa4: currentGpa4 ?? this.currentGpa4,
    targetLetter: targetLetter ?? this.targetLetter,
    targetGpa4: targetGpa4 ?? this.targetGpa4,
    isPlanned: isPlanned ?? this.isPlanned,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RetakeCourseRow copyWithCompanion(RetakeCoursesCompanion data) {
    return RetakeCourseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      credits: data.credits.present ? data.credits.value : this.credits,
      currentScore10: data.currentScore10.present
          ? data.currentScore10.value
          : this.currentScore10,
      currentLetter: data.currentLetter.present
          ? data.currentLetter.value
          : this.currentLetter,
      currentGpa4: data.currentGpa4.present
          ? data.currentGpa4.value
          : this.currentGpa4,
      targetLetter: data.targetLetter.present
          ? data.targetLetter.value
          : this.targetLetter,
      targetGpa4: data.targetGpa4.present
          ? data.targetGpa4.value
          : this.targetGpa4,
      isPlanned: data.isPlanned.present ? data.isPlanned.value : this.isPlanned,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RetakeCourseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('courseCode: $courseCode, ')
          ..write('credits: $credits, ')
          ..write('currentScore10: $currentScore10, ')
          ..write('currentLetter: $currentLetter, ')
          ..write('currentGpa4: $currentGpa4, ')
          ..write('targetLetter: $targetLetter, ')
          ..write('targetGpa4: $targetGpa4, ')
          ..write('isPlanned: $isPlanned, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    courseCode,
    credits,
    currentScore10,
    currentLetter,
    currentGpa4,
    targetLetter,
    targetGpa4,
    isPlanned,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RetakeCourseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.courseCode == this.courseCode &&
          other.credits == this.credits &&
          other.currentScore10 == this.currentScore10 &&
          other.currentLetter == this.currentLetter &&
          other.currentGpa4 == this.currentGpa4 &&
          other.targetLetter == this.targetLetter &&
          other.targetGpa4 == this.targetGpa4 &&
          other.isPlanned == this.isPlanned &&
          other.updatedAt == this.updatedAt);
}

class RetakeCoursesCompanion extends UpdateCompanion<RetakeCourseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> courseCode;
  final Value<int> credits;
  final Value<double?> currentScore10;
  final Value<String> currentLetter;
  final Value<double> currentGpa4;
  final Value<String> targetLetter;
  final Value<double> targetGpa4;
  final Value<bool> isPlanned;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RetakeCoursesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.credits = const Value.absent(),
    this.currentScore10 = const Value.absent(),
    this.currentLetter = const Value.absent(),
    this.currentGpa4 = const Value.absent(),
    this.targetLetter = const Value.absent(),
    this.targetGpa4 = const Value.absent(),
    this.isPlanned = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RetakeCoursesCompanion.insert({
    required String id,
    required String name,
    this.courseCode = const Value.absent(),
    required int credits,
    this.currentScore10 = const Value.absent(),
    required String currentLetter,
    required double currentGpa4,
    required String targetLetter,
    required double targetGpa4,
    this.isPlanned = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       credits = Value(credits),
       currentLetter = Value(currentLetter),
       currentGpa4 = Value(currentGpa4),
       targetLetter = Value(targetLetter),
       targetGpa4 = Value(targetGpa4),
       updatedAt = Value(updatedAt);
  static Insertable<RetakeCourseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? courseCode,
    Expression<int>? credits,
    Expression<double>? currentScore10,
    Expression<String>? currentLetter,
    Expression<double>? currentGpa4,
    Expression<String>? targetLetter,
    Expression<double>? targetGpa4,
    Expression<bool>? isPlanned,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (courseCode != null) 'course_code': courseCode,
      if (credits != null) 'credits': credits,
      if (currentScore10 != null) 'current_score10': currentScore10,
      if (currentLetter != null) 'current_letter': currentLetter,
      if (currentGpa4 != null) 'current_gpa4': currentGpa4,
      if (targetLetter != null) 'target_letter': targetLetter,
      if (targetGpa4 != null) 'target_gpa4': targetGpa4,
      if (isPlanned != null) 'is_planned': isPlanned,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RetakeCoursesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? courseCode,
    Value<int>? credits,
    Value<double?>? currentScore10,
    Value<String>? currentLetter,
    Value<double>? currentGpa4,
    Value<String>? targetLetter,
    Value<double>? targetGpa4,
    Value<bool>? isPlanned,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RetakeCoursesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      courseCode: courseCode ?? this.courseCode,
      credits: credits ?? this.credits,
      currentScore10: currentScore10 ?? this.currentScore10,
      currentLetter: currentLetter ?? this.currentLetter,
      currentGpa4: currentGpa4 ?? this.currentGpa4,
      targetLetter: targetLetter ?? this.targetLetter,
      targetGpa4: targetGpa4 ?? this.targetGpa4,
      isPlanned: isPlanned ?? this.isPlanned,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (credits.present) {
      map['credits'] = Variable<int>(credits.value);
    }
    if (currentScore10.present) {
      map['current_score10'] = Variable<double>(currentScore10.value);
    }
    if (currentLetter.present) {
      map['current_letter'] = Variable<String>(currentLetter.value);
    }
    if (currentGpa4.present) {
      map['current_gpa4'] = Variable<double>(currentGpa4.value);
    }
    if (targetLetter.present) {
      map['target_letter'] = Variable<String>(targetLetter.value);
    }
    if (targetGpa4.present) {
      map['target_gpa4'] = Variable<double>(targetGpa4.value);
    }
    if (isPlanned.present) {
      map['is_planned'] = Variable<bool>(isPlanned.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RetakeCoursesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('courseCode: $courseCode, ')
          ..write('credits: $credits, ')
          ..write('currentScore10: $currentScore10, ')
          ..write('currentLetter: $currentLetter, ')
          ..write('currentGpa4: $currentGpa4, ')
          ..write('targetLetter: $targetLetter, ')
          ..write('targetGpa4: $targetGpa4, ')
          ..write('isPlanned: $isPlanned, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamSchedulesTable extends ExamSchedules
    with TableInfo<$ExamSchedulesTable, ExamScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectNameMeta = const VerificationMeta(
    'subjectName',
  );
  @override
  late final GeneratedColumn<String> subjectName = GeneratedColumn<String>(
    'subject_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditsMeta = const VerificationMeta(
    'credits',
  );
  @override
  late final GeneratedColumn<int> credits = GeneratedColumn<int>(
    'credits',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examDateTimeMeta = const VerificationMeta(
    'examDateTime',
  );
  @override
  late final GeneratedColumn<DateTime> examDateTime = GeneratedColumn<DateTime>(
    'exam_date_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roomMeta = const VerificationMeta('room');
  @override
  late final GeneratedColumn<String> room = GeneratedColumn<String>(
    'room',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examTypeMeta = const VerificationMeta(
    'examType',
  );
  @override
  late final GeneratedColumn<String> examType = GeneratedColumn<String>(
    'exam_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightLabelMeta = const VerificationMeta(
    'weightLabel',
  );
  @override
  late final GeneratedColumn<String> weightLabel = GeneratedColumn<String>(
    'weight_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationIdsJsonMeta =
      const VerificationMeta('notificationIdsJson');
  @override
  late final GeneratedColumn<String> notificationIdsJson =
      GeneratedColumn<String>(
        'notification_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _linkedCourseIdMeta = const VerificationMeta(
    'linkedCourseId',
  );
  @override
  late final GeneratedColumn<String> linkedCourseId = GeneratedColumn<String>(
    'linked_course_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetTierLetterMeta = const VerificationMeta(
    'targetTierLetter',
  );
  @override
  late final GeneratedColumn<String> targetTierLetter = GeneratedColumn<String>(
    'target_tier_letter',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _studyChecklistJsonMeta =
      const VerificationMeta('studyChecklistJson');
  @override
  late final GeneratedColumn<String> studyChecklistJson =
      GeneratedColumn<String>(
        'study_checklist_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectName,
    courseCode,
    credits,
    examDateTime,
    room,
    examType,
    weightLabel,
    reminderEnabled,
    isCompleted,
    notificationIdsJson,
    linkedCourseId,
    targetTierLetter,
    studyChecklistJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_name')) {
      context.handle(
        _subjectNameMeta,
        subjectName.isAcceptableOrUnknown(
          data['subject_name']!,
          _subjectNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectNameMeta);
    }
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    }
    if (data.containsKey('credits')) {
      context.handle(
        _creditsMeta,
        credits.isAcceptableOrUnknown(data['credits']!, _creditsMeta),
      );
    }
    if (data.containsKey('exam_date_time')) {
      context.handle(
        _examDateTimeMeta,
        examDateTime.isAcceptableOrUnknown(
          data['exam_date_time']!,
          _examDateTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examDateTimeMeta);
    }
    if (data.containsKey('room')) {
      context.handle(
        _roomMeta,
        room.isAcceptableOrUnknown(data['room']!, _roomMeta),
      );
    } else if (isInserting) {
      context.missing(_roomMeta);
    }
    if (data.containsKey('exam_type')) {
      context.handle(
        _examTypeMeta,
        examType.isAcceptableOrUnknown(data['exam_type']!, _examTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_examTypeMeta);
    }
    if (data.containsKey('weight_label')) {
      context.handle(
        _weightLabelMeta,
        weightLabel.isAcceptableOrUnknown(
          data['weight_label']!,
          _weightLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightLabelMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('notification_ids_json')) {
      context.handle(
        _notificationIdsJsonMeta,
        notificationIdsJson.isAcceptableOrUnknown(
          data['notification_ids_json']!,
          _notificationIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('linked_course_id')) {
      context.handle(
        _linkedCourseIdMeta,
        linkedCourseId.isAcceptableOrUnknown(
          data['linked_course_id']!,
          _linkedCourseIdMeta,
        ),
      );
    }
    if (data.containsKey('target_tier_letter')) {
      context.handle(
        _targetTierLetterMeta,
        targetTierLetter.isAcceptableOrUnknown(
          data['target_tier_letter']!,
          _targetTierLetterMeta,
        ),
      );
    }
    if (data.containsKey('study_checklist_json')) {
      context.handle(
        _studyChecklistJsonMeta,
        studyChecklistJson.isAcceptableOrUnknown(
          data['study_checklist_json']!,
          _studyChecklistJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_name'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      ),
      credits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credits'],
      ),
      examDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exam_date_time'],
      )!,
      room: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room'],
      )!,
      examType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_type'],
      )!,
      weightLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_label'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      notificationIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_ids_json'],
      )!,
      linkedCourseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_course_id'],
      ),
      targetTierLetter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_tier_letter'],
      ),
      studyChecklistJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_checklist_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExamSchedulesTable createAlias(String alias) {
    return $ExamSchedulesTable(attachedDatabase, alias);
  }
}

class ExamScheduleRow extends DataClass implements Insertable<ExamScheduleRow> {
  final String id;
  final String subjectName;
  final String? courseCode;
  final int? credits;
  final DateTime examDateTime;
  final String room;
  final String examType;
  final String weightLabel;
  final bool reminderEnabled;
  final bool isCompleted;
  final String notificationIdsJson;
  final String? linkedCourseId;
  final String? targetTierLetter;
  final String studyChecklistJson;
  final DateTime createdAt;
  const ExamScheduleRow({
    required this.id,
    required this.subjectName,
    this.courseCode,
    this.credits,
    required this.examDateTime,
    required this.room,
    required this.examType,
    required this.weightLabel,
    required this.reminderEnabled,
    required this.isCompleted,
    required this.notificationIdsJson,
    this.linkedCourseId,
    this.targetTierLetter,
    required this.studyChecklistJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_name'] = Variable<String>(subjectName);
    if (!nullToAbsent || courseCode != null) {
      map['course_code'] = Variable<String>(courseCode);
    }
    if (!nullToAbsent || credits != null) {
      map['credits'] = Variable<int>(credits);
    }
    map['exam_date_time'] = Variable<DateTime>(examDateTime);
    map['room'] = Variable<String>(room);
    map['exam_type'] = Variable<String>(examType);
    map['weight_label'] = Variable<String>(weightLabel);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['notification_ids_json'] = Variable<String>(notificationIdsJson);
    if (!nullToAbsent || linkedCourseId != null) {
      map['linked_course_id'] = Variable<String>(linkedCourseId);
    }
    if (!nullToAbsent || targetTierLetter != null) {
      map['target_tier_letter'] = Variable<String>(targetTierLetter);
    }
    map['study_checklist_json'] = Variable<String>(studyChecklistJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExamSchedulesCompanion toCompanion(bool nullToAbsent) {
    return ExamSchedulesCompanion(
      id: Value(id),
      subjectName: Value(subjectName),
      courseCode: courseCode == null && nullToAbsent
          ? const Value.absent()
          : Value(courseCode),
      credits: credits == null && nullToAbsent
          ? const Value.absent()
          : Value(credits),
      examDateTime: Value(examDateTime),
      room: Value(room),
      examType: Value(examType),
      weightLabel: Value(weightLabel),
      reminderEnabled: Value(reminderEnabled),
      isCompleted: Value(isCompleted),
      notificationIdsJson: Value(notificationIdsJson),
      linkedCourseId: linkedCourseId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedCourseId),
      targetTierLetter: targetTierLetter == null && nullToAbsent
          ? const Value.absent()
          : Value(targetTierLetter),
      studyChecklistJson: Value(studyChecklistJson),
      createdAt: Value(createdAt),
    );
  }

  factory ExamScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamScheduleRow(
      id: serializer.fromJson<String>(json['id']),
      subjectName: serializer.fromJson<String>(json['subjectName']),
      courseCode: serializer.fromJson<String?>(json['courseCode']),
      credits: serializer.fromJson<int?>(json['credits']),
      examDateTime: serializer.fromJson<DateTime>(json['examDateTime']),
      room: serializer.fromJson<String>(json['room']),
      examType: serializer.fromJson<String>(json['examType']),
      weightLabel: serializer.fromJson<String>(json['weightLabel']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      notificationIdsJson: serializer.fromJson<String>(
        json['notificationIdsJson'],
      ),
      linkedCourseId: serializer.fromJson<String?>(json['linkedCourseId']),
      targetTierLetter: serializer.fromJson<String?>(json['targetTierLetter']),
      studyChecklistJson: serializer.fromJson<String>(
        json['studyChecklistJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectName': serializer.toJson<String>(subjectName),
      'courseCode': serializer.toJson<String?>(courseCode),
      'credits': serializer.toJson<int?>(credits),
      'examDateTime': serializer.toJson<DateTime>(examDateTime),
      'room': serializer.toJson<String>(room),
      'examType': serializer.toJson<String>(examType),
      'weightLabel': serializer.toJson<String>(weightLabel),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'notificationIdsJson': serializer.toJson<String>(notificationIdsJson),
      'linkedCourseId': serializer.toJson<String?>(linkedCourseId),
      'targetTierLetter': serializer.toJson<String?>(targetTierLetter),
      'studyChecklistJson': serializer.toJson<String>(studyChecklistJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExamScheduleRow copyWith({
    String? id,
    String? subjectName,
    Value<String?> courseCode = const Value.absent(),
    Value<int?> credits = const Value.absent(),
    DateTime? examDateTime,
    String? room,
    String? examType,
    String? weightLabel,
    bool? reminderEnabled,
    bool? isCompleted,
    String? notificationIdsJson,
    Value<String?> linkedCourseId = const Value.absent(),
    Value<String?> targetTierLetter = const Value.absent(),
    String? studyChecklistJson,
    DateTime? createdAt,
  }) => ExamScheduleRow(
    id: id ?? this.id,
    subjectName: subjectName ?? this.subjectName,
    courseCode: courseCode.present ? courseCode.value : this.courseCode,
    credits: credits.present ? credits.value : this.credits,
    examDateTime: examDateTime ?? this.examDateTime,
    room: room ?? this.room,
    examType: examType ?? this.examType,
    weightLabel: weightLabel ?? this.weightLabel,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    isCompleted: isCompleted ?? this.isCompleted,
    notificationIdsJson: notificationIdsJson ?? this.notificationIdsJson,
    linkedCourseId: linkedCourseId.present
        ? linkedCourseId.value
        : this.linkedCourseId,
    targetTierLetter: targetTierLetter.present
        ? targetTierLetter.value
        : this.targetTierLetter,
    studyChecklistJson: studyChecklistJson ?? this.studyChecklistJson,
    createdAt: createdAt ?? this.createdAt,
  );
  ExamScheduleRow copyWithCompanion(ExamSchedulesCompanion data) {
    return ExamScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      subjectName: data.subjectName.present
          ? data.subjectName.value
          : this.subjectName,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      credits: data.credits.present ? data.credits.value : this.credits,
      examDateTime: data.examDateTime.present
          ? data.examDateTime.value
          : this.examDateTime,
      room: data.room.present ? data.room.value : this.room,
      examType: data.examType.present ? data.examType.value : this.examType,
      weightLabel: data.weightLabel.present
          ? data.weightLabel.value
          : this.weightLabel,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      notificationIdsJson: data.notificationIdsJson.present
          ? data.notificationIdsJson.value
          : this.notificationIdsJson,
      linkedCourseId: data.linkedCourseId.present
          ? data.linkedCourseId.value
          : this.linkedCourseId,
      targetTierLetter: data.targetTierLetter.present
          ? data.targetTierLetter.value
          : this.targetTierLetter,
      studyChecklistJson: data.studyChecklistJson.present
          ? data.studyChecklistJson.value
          : this.studyChecklistJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamScheduleRow(')
          ..write('id: $id, ')
          ..write('subjectName: $subjectName, ')
          ..write('courseCode: $courseCode, ')
          ..write('credits: $credits, ')
          ..write('examDateTime: $examDateTime, ')
          ..write('room: $room, ')
          ..write('examType: $examType, ')
          ..write('weightLabel: $weightLabel, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('notificationIdsJson: $notificationIdsJson, ')
          ..write('linkedCourseId: $linkedCourseId, ')
          ..write('targetTierLetter: $targetTierLetter, ')
          ..write('studyChecklistJson: $studyChecklistJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectName,
    courseCode,
    credits,
    examDateTime,
    room,
    examType,
    weightLabel,
    reminderEnabled,
    isCompleted,
    notificationIdsJson,
    linkedCourseId,
    targetTierLetter,
    studyChecklistJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamScheduleRow &&
          other.id == this.id &&
          other.subjectName == this.subjectName &&
          other.courseCode == this.courseCode &&
          other.credits == this.credits &&
          other.examDateTime == this.examDateTime &&
          other.room == this.room &&
          other.examType == this.examType &&
          other.weightLabel == this.weightLabel &&
          other.reminderEnabled == this.reminderEnabled &&
          other.isCompleted == this.isCompleted &&
          other.notificationIdsJson == this.notificationIdsJson &&
          other.linkedCourseId == this.linkedCourseId &&
          other.targetTierLetter == this.targetTierLetter &&
          other.studyChecklistJson == this.studyChecklistJson &&
          other.createdAt == this.createdAt);
}

class ExamSchedulesCompanion extends UpdateCompanion<ExamScheduleRow> {
  final Value<String> id;
  final Value<String> subjectName;
  final Value<String?> courseCode;
  final Value<int?> credits;
  final Value<DateTime> examDateTime;
  final Value<String> room;
  final Value<String> examType;
  final Value<String> weightLabel;
  final Value<bool> reminderEnabled;
  final Value<bool> isCompleted;
  final Value<String> notificationIdsJson;
  final Value<String?> linkedCourseId;
  final Value<String?> targetTierLetter;
  final Value<String> studyChecklistJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ExamSchedulesCompanion({
    this.id = const Value.absent(),
    this.subjectName = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.credits = const Value.absent(),
    this.examDateTime = const Value.absent(),
    this.room = const Value.absent(),
    this.examType = const Value.absent(),
    this.weightLabel = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.notificationIdsJson = const Value.absent(),
    this.linkedCourseId = const Value.absent(),
    this.targetTierLetter = const Value.absent(),
    this.studyChecklistJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamSchedulesCompanion.insert({
    required String id,
    required String subjectName,
    this.courseCode = const Value.absent(),
    this.credits = const Value.absent(),
    required DateTime examDateTime,
    required String room,
    required String examType,
    required String weightLabel,
    this.reminderEnabled = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.notificationIdsJson = const Value.absent(),
    this.linkedCourseId = const Value.absent(),
    this.targetTierLetter = const Value.absent(),
    this.studyChecklistJson = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectName = Value(subjectName),
       examDateTime = Value(examDateTime),
       room = Value(room),
       examType = Value(examType),
       weightLabel = Value(weightLabel),
       createdAt = Value(createdAt);
  static Insertable<ExamScheduleRow> custom({
    Expression<String>? id,
    Expression<String>? subjectName,
    Expression<String>? courseCode,
    Expression<int>? credits,
    Expression<DateTime>? examDateTime,
    Expression<String>? room,
    Expression<String>? examType,
    Expression<String>? weightLabel,
    Expression<bool>? reminderEnabled,
    Expression<bool>? isCompleted,
    Expression<String>? notificationIdsJson,
    Expression<String>? linkedCourseId,
    Expression<String>? targetTierLetter,
    Expression<String>? studyChecklistJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectName != null) 'subject_name': subjectName,
      if (courseCode != null) 'course_code': courseCode,
      if (credits != null) 'credits': credits,
      if (examDateTime != null) 'exam_date_time': examDateTime,
      if (room != null) 'room': room,
      if (examType != null) 'exam_type': examType,
      if (weightLabel != null) 'weight_label': weightLabel,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (notificationIdsJson != null)
        'notification_ids_json': notificationIdsJson,
      if (linkedCourseId != null) 'linked_course_id': linkedCourseId,
      if (targetTierLetter != null) 'target_tier_letter': targetTierLetter,
      if (studyChecklistJson != null)
        'study_checklist_json': studyChecklistJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamSchedulesCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectName,
    Value<String?>? courseCode,
    Value<int?>? credits,
    Value<DateTime>? examDateTime,
    Value<String>? room,
    Value<String>? examType,
    Value<String>? weightLabel,
    Value<bool>? reminderEnabled,
    Value<bool>? isCompleted,
    Value<String>? notificationIdsJson,
    Value<String?>? linkedCourseId,
    Value<String?>? targetTierLetter,
    Value<String>? studyChecklistJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ExamSchedulesCompanion(
      id: id ?? this.id,
      subjectName: subjectName ?? this.subjectName,
      courseCode: courseCode ?? this.courseCode,
      credits: credits ?? this.credits,
      examDateTime: examDateTime ?? this.examDateTime,
      room: room ?? this.room,
      examType: examType ?? this.examType,
      weightLabel: weightLabel ?? this.weightLabel,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isCompleted: isCompleted ?? this.isCompleted,
      notificationIdsJson: notificationIdsJson ?? this.notificationIdsJson,
      linkedCourseId: linkedCourseId ?? this.linkedCourseId,
      targetTierLetter: targetTierLetter ?? this.targetTierLetter,
      studyChecklistJson: studyChecklistJson ?? this.studyChecklistJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectName.present) {
      map['subject_name'] = Variable<String>(subjectName.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (credits.present) {
      map['credits'] = Variable<int>(credits.value);
    }
    if (examDateTime.present) {
      map['exam_date_time'] = Variable<DateTime>(examDateTime.value);
    }
    if (room.present) {
      map['room'] = Variable<String>(room.value);
    }
    if (examType.present) {
      map['exam_type'] = Variable<String>(examType.value);
    }
    if (weightLabel.present) {
      map['weight_label'] = Variable<String>(weightLabel.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (notificationIdsJson.present) {
      map['notification_ids_json'] = Variable<String>(
        notificationIdsJson.value,
      );
    }
    if (linkedCourseId.present) {
      map['linked_course_id'] = Variable<String>(linkedCourseId.value);
    }
    if (targetTierLetter.present) {
      map['target_tier_letter'] = Variable<String>(targetTierLetter.value);
    }
    if (studyChecklistJson.present) {
      map['study_checklist_json'] = Variable<String>(studyChecklistJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('subjectName: $subjectName, ')
          ..write('courseCode: $courseCode, ')
          ..write('credits: $credits, ')
          ..write('examDateTime: $examDateTime, ')
          ..write('room: $room, ')
          ..write('examType: $examType, ')
          ..write('weightLabel: $weightLabel, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('notificationIdsJson: $notificationIdsJson, ')
          ..write('linkedCourseId: $linkedCourseId, ')
          ..write('targetTierLetter: $targetTierLetter, ')
          ..write('studyChecklistJson: $studyChecklistJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CustomGradeScalesTable customGradeScales =
      $CustomGradeScalesTable(this);
  late final $CustomGradeTiersTable customGradeTiers = $CustomGradeTiersTable(
    this,
  );
  late final $CurrentTermCoursesTable currentTermCourses =
      $CurrentTermCoursesTable(this);
  late final $RetakeCoursesTable retakeCourses = $RetakeCoursesTable(this);
  late final $ExamSchedulesTable examSchedules = $ExamSchedulesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    customGradeScales,
    customGradeTiers,
    currentTermCourses,
    retakeCourses,
    examSchedules,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'custom_grade_scales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('custom_grade_tiers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CustomGradeScalesTableCreateCompanionBuilder =
    CustomGradeScalesCompanion Function({
      required String id,
      required String name,
      Value<double> defaultProcessWeight,
      Value<bool> roundToHalf,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CustomGradeScalesTableUpdateCompanionBuilder =
    CustomGradeScalesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> defaultProcessWeight,
      Value<bool> roundToHalf,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CustomGradeScalesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CustomGradeScalesTable,
          CustomGradeScaleRow
        > {
  $$CustomGradeScalesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CustomGradeTiersTable, List<CustomGradeTierRow>>
  _customGradeTiersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.customGradeTiers,
    aliasName: 'custom_grade_scales__id__custom_grade_tiers__scale_id',
  );

  $$CustomGradeTiersTableProcessedTableManager get customGradeTiersRefs {
    final manager = $$CustomGradeTiersTableTableManager(
      $_db,
      $_db.customGradeTiers,
    ).filter((f) => f.scaleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _customGradeTiersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomGradeScalesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomGradeScalesTable> {
  $$CustomGradeScalesTableFilterComposer({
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

  ColumnFilters<double> get defaultProcessWeight => $composableBuilder(
    column: $table.defaultProcessWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get roundToHalf => $composableBuilder(
    column: $table.roundToHalf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> customGradeTiersRefs(
    Expression<bool> Function($$CustomGradeTiersTableFilterComposer f) f,
  ) {
    final $$CustomGradeTiersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customGradeTiers,
      getReferencedColumn: (t) => t.scaleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomGradeTiersTableFilterComposer(
            $db: $db,
            $table: $db.customGradeTiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomGradeScalesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomGradeScalesTable> {
  $$CustomGradeScalesTableOrderingComposer({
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

  ColumnOrderings<double> get defaultProcessWeight => $composableBuilder(
    column: $table.defaultProcessWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get roundToHalf => $composableBuilder(
    column: $table.roundToHalf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomGradeScalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomGradeScalesTable> {
  $$CustomGradeScalesTableAnnotationComposer({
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

  GeneratedColumn<double> get defaultProcessWeight => $composableBuilder(
    column: $table.defaultProcessWeight,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get roundToHalf => $composableBuilder(
    column: $table.roundToHalf,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> customGradeTiersRefs<T extends Object>(
    Expression<T> Function($$CustomGradeTiersTableAnnotationComposer a) f,
  ) {
    final $$CustomGradeTiersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customGradeTiers,
      getReferencedColumn: (t) => t.scaleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomGradeTiersTableAnnotationComposer(
            $db: $db,
            $table: $db.customGradeTiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomGradeScalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomGradeScalesTable,
          CustomGradeScaleRow,
          $$CustomGradeScalesTableFilterComposer,
          $$CustomGradeScalesTableOrderingComposer,
          $$CustomGradeScalesTableAnnotationComposer,
          $$CustomGradeScalesTableCreateCompanionBuilder,
          $$CustomGradeScalesTableUpdateCompanionBuilder,
          (CustomGradeScaleRow, $$CustomGradeScalesTableReferences),
          CustomGradeScaleRow,
          PrefetchHooks Function({bool customGradeTiersRefs})
        > {
  $$CustomGradeScalesTableTableManager(
    _$AppDatabase db,
    $CustomGradeScalesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomGradeScalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomGradeScalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomGradeScalesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> defaultProcessWeight = const Value.absent(),
                Value<bool> roundToHalf = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomGradeScalesCompanion(
                id: id,
                name: name,
                defaultProcessWeight: defaultProcessWeight,
                roundToHalf: roundToHalf,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<double> defaultProcessWeight = const Value.absent(),
                Value<bool> roundToHalf = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomGradeScalesCompanion.insert(
                id: id,
                name: name,
                defaultProcessWeight: defaultProcessWeight,
                roundToHalf: roundToHalf,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomGradeScalesTable, CustomGradeScaleRow>(
                    table,
                  ),
                  $$CustomGradeScalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customGradeTiersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (customGradeTiersRefs) db.customGradeTiers,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (customGradeTiersRefs)
                    await $_getPrefetchedDataByColumns<
                      CustomGradeScaleRow,
                      $CustomGradeScalesTable,
                      CustomGradeTierRow,
                      $CustomGradeTiersTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomGradeScalesTableReferences
                          ._customGradeTiersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomGradeScalesTableReferences(
                            db,
                            table,
                            p0,
                          ).customGradeTiersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'scale_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomGradeScalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomGradeScalesTable,
      CustomGradeScaleRow,
      $$CustomGradeScalesTableFilterComposer,
      $$CustomGradeScalesTableOrderingComposer,
      $$CustomGradeScalesTableAnnotationComposer,
      $$CustomGradeScalesTableCreateCompanionBuilder,
      $$CustomGradeScalesTableUpdateCompanionBuilder,
      (CustomGradeScaleRow, $$CustomGradeScalesTableReferences),
      CustomGradeScaleRow,
      PrefetchHooks Function({bool customGradeTiersRefs})
    >;
typedef $$CustomGradeTiersTableCreateCompanionBuilder =
    CustomGradeTiersCompanion Function({
      Value<int> id,
      required String scaleId,
      required String letter,
      required double minScore10,
      required double maxScore10,
      required double gpa4,
      required String status,
      required String classificationLabel,
      required int sortOrder,
    });
typedef $$CustomGradeTiersTableUpdateCompanionBuilder =
    CustomGradeTiersCompanion Function({
      Value<int> id,
      Value<String> scaleId,
      Value<String> letter,
      Value<double> minScore10,
      Value<double> maxScore10,
      Value<double> gpa4,
      Value<String> status,
      Value<String> classificationLabel,
      Value<int> sortOrder,
    });

final class $$CustomGradeTiersTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CustomGradeTiersTable,
          CustomGradeTierRow
        > {
  $$CustomGradeTiersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CustomGradeScalesTable _scaleIdTable(_$AppDatabase db) => db
      .customGradeScales
      .createAlias('custom_grade_tiers__scale_id__custom_grade_scales__id');

  $$CustomGradeScalesTableProcessedTableManager get scaleId {
    final $_column = $_itemColumn<String>('scale_id')!;

    final manager = $$CustomGradeScalesTableTableManager(
      $_db,
      $_db.customGradeScales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scaleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CustomGradeTiersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomGradeTiersTable> {
  $$CustomGradeTiersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get letter => $composableBuilder(
    column: $table.letter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minScore10 => $composableBuilder(
    column: $table.minScore10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxScore10 => $composableBuilder(
    column: $table.maxScore10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpa4 => $composableBuilder(
    column: $table.gpa4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classificationLabel => $composableBuilder(
    column: $table.classificationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomGradeScalesTableFilterComposer get scaleId {
    final $$CustomGradeScalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scaleId,
      referencedTable: $db.customGradeScales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomGradeScalesTableFilterComposer(
            $db: $db,
            $table: $db.customGradeScales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomGradeTiersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomGradeTiersTable> {
  $$CustomGradeTiersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get letter => $composableBuilder(
    column: $table.letter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minScore10 => $composableBuilder(
    column: $table.minScore10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxScore10 => $composableBuilder(
    column: $table.maxScore10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpa4 => $composableBuilder(
    column: $table.gpa4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classificationLabel => $composableBuilder(
    column: $table.classificationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomGradeScalesTableOrderingComposer get scaleId {
    final $$CustomGradeScalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scaleId,
      referencedTable: $db.customGradeScales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomGradeScalesTableOrderingComposer(
            $db: $db,
            $table: $db.customGradeScales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomGradeTiersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomGradeTiersTable> {
  $$CustomGradeTiersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get letter =>
      $composableBuilder(column: $table.letter, builder: (column) => column);

  GeneratedColumn<double> get minScore10 => $composableBuilder(
    column: $table.minScore10,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxScore10 => $composableBuilder(
    column: $table.maxScore10,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gpa4 =>
      $composableBuilder(column: $table.gpa4, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get classificationLabel => $composableBuilder(
    column: $table.classificationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$CustomGradeScalesTableAnnotationComposer get scaleId {
    final $$CustomGradeScalesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scaleId,
          referencedTable: $db.customGradeScales,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CustomGradeScalesTableAnnotationComposer(
                $db: $db,
                $table: $db.customGradeScales,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CustomGradeTiersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomGradeTiersTable,
          CustomGradeTierRow,
          $$CustomGradeTiersTableFilterComposer,
          $$CustomGradeTiersTableOrderingComposer,
          $$CustomGradeTiersTableAnnotationComposer,
          $$CustomGradeTiersTableCreateCompanionBuilder,
          $$CustomGradeTiersTableUpdateCompanionBuilder,
          (CustomGradeTierRow, $$CustomGradeTiersTableReferences),
          CustomGradeTierRow,
          PrefetchHooks Function({bool scaleId})
        > {
  $$CustomGradeTiersTableTableManager(
    _$AppDatabase db,
    $CustomGradeTiersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomGradeTiersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomGradeTiersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomGradeTiersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> scaleId = const Value.absent(),
                Value<String> letter = const Value.absent(),
                Value<double> minScore10 = const Value.absent(),
                Value<double> maxScore10 = const Value.absent(),
                Value<double> gpa4 = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> classificationLabel = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => CustomGradeTiersCompanion(
                id: id,
                scaleId: scaleId,
                letter: letter,
                minScore10: minScore10,
                maxScore10: maxScore10,
                gpa4: gpa4,
                status: status,
                classificationLabel: classificationLabel,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scaleId,
                required String letter,
                required double minScore10,
                required double maxScore10,
                required double gpa4,
                required String status,
                required String classificationLabel,
                required int sortOrder,
              }) => CustomGradeTiersCompanion.insert(
                id: id,
                scaleId: scaleId,
                letter: letter,
                minScore10: minScore10,
                maxScore10: maxScore10,
                gpa4: gpa4,
                status: status,
                classificationLabel: classificationLabel,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomGradeTiersTable, CustomGradeTierRow>(
                    table,
                  ),
                  $$CustomGradeTiersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scaleId = false}) {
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
                    if (scaleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.scaleId,
                        referencedTable: $$CustomGradeTiersTableReferences
                            ._scaleIdTable(db),
                        referencedColumn: $$CustomGradeTiersTableReferences
                            ._scaleIdTable(db)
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

typedef $$CustomGradeTiersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomGradeTiersTable,
      CustomGradeTierRow,
      $$CustomGradeTiersTableFilterComposer,
      $$CustomGradeTiersTableOrderingComposer,
      $$CustomGradeTiersTableAnnotationComposer,
      $$CustomGradeTiersTableCreateCompanionBuilder,
      $$CustomGradeTiersTableUpdateCompanionBuilder,
      (CustomGradeTierRow, $$CustomGradeTiersTableReferences),
      CustomGradeTierRow,
      PrefetchHooks Function({bool scaleId})
    >;
typedef $$CurrentTermCoursesTableCreateCompanionBuilder =
    CurrentTermCoursesCompanion Function({
      required String id,
      required String name,
      Value<String?> courseCode,
      required int credits,
      required String inputMode,
      Value<double?> processScore,
      Value<double?> finalScore,
      Value<double> processWeight,
      Value<double> finalWeight,
      Value<double?> directScore10,
      Value<bool> applyHalfRounding,
      Value<int> sortOrder,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CurrentTermCoursesTableUpdateCompanionBuilder =
    CurrentTermCoursesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> courseCode,
      Value<int> credits,
      Value<String> inputMode,
      Value<double?> processScore,
      Value<double?> finalScore,
      Value<double> processWeight,
      Value<double> finalWeight,
      Value<double?> directScore10,
      Value<bool> applyHalfRounding,
      Value<int> sortOrder,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CurrentTermCoursesTableFilterComposer
    extends Composer<_$AppDatabase, $CurrentTermCoursesTable> {
  $$CurrentTermCoursesTableFilterComposer({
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

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get processScore => $composableBuilder(
    column: $table.processScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get finalScore => $composableBuilder(
    column: $table.finalScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get processWeight => $composableBuilder(
    column: $table.processWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get finalWeight => $composableBuilder(
    column: $table.finalWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get directScore10 => $composableBuilder(
    column: $table.directScore10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get applyHalfRounding => $composableBuilder(
    column: $table.applyHalfRounding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CurrentTermCoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $CurrentTermCoursesTable> {
  $$CurrentTermCoursesTableOrderingComposer({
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

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get processScore => $composableBuilder(
    column: $table.processScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get finalScore => $composableBuilder(
    column: $table.finalScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get processWeight => $composableBuilder(
    column: $table.processWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get finalWeight => $composableBuilder(
    column: $table.finalWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get directScore10 => $composableBuilder(
    column: $table.directScore10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get applyHalfRounding => $composableBuilder(
    column: $table.applyHalfRounding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CurrentTermCoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CurrentTermCoursesTable> {
  $$CurrentTermCoursesTableAnnotationComposer({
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

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get credits =>
      $composableBuilder(column: $table.credits, builder: (column) => column);

  GeneratedColumn<String> get inputMode =>
      $composableBuilder(column: $table.inputMode, builder: (column) => column);

  GeneratedColumn<double> get processScore => $composableBuilder(
    column: $table.processScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get finalScore => $composableBuilder(
    column: $table.finalScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get processWeight => $composableBuilder(
    column: $table.processWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get finalWeight => $composableBuilder(
    column: $table.finalWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get directScore10 => $composableBuilder(
    column: $table.directScore10,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get applyHalfRounding => $composableBuilder(
    column: $table.applyHalfRounding,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CurrentTermCoursesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CurrentTermCoursesTable,
          CurrentTermCourseRow,
          $$CurrentTermCoursesTableFilterComposer,
          $$CurrentTermCoursesTableOrderingComposer,
          $$CurrentTermCoursesTableAnnotationComposer,
          $$CurrentTermCoursesTableCreateCompanionBuilder,
          $$CurrentTermCoursesTableUpdateCompanionBuilder,
          (
            CurrentTermCourseRow,
            BaseReferences<
              _$AppDatabase,
              $CurrentTermCoursesTable,
              CurrentTermCourseRow
            >,
          ),
          CurrentTermCourseRow,
          PrefetchHooks Function()
        > {
  $$CurrentTermCoursesTableTableManager(
    _$AppDatabase db,
    $CurrentTermCoursesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CurrentTermCoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CurrentTermCoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CurrentTermCoursesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> courseCode = const Value.absent(),
                Value<int> credits = const Value.absent(),
                Value<String> inputMode = const Value.absent(),
                Value<double?> processScore = const Value.absent(),
                Value<double?> finalScore = const Value.absent(),
                Value<double> processWeight = const Value.absent(),
                Value<double> finalWeight = const Value.absent(),
                Value<double?> directScore10 = const Value.absent(),
                Value<bool> applyHalfRounding = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CurrentTermCoursesCompanion(
                id: id,
                name: name,
                courseCode: courseCode,
                credits: credits,
                inputMode: inputMode,
                processScore: processScore,
                finalScore: finalScore,
                processWeight: processWeight,
                finalWeight: finalWeight,
                directScore10: directScore10,
                applyHalfRounding: applyHalfRounding,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> courseCode = const Value.absent(),
                required int credits,
                required String inputMode,
                Value<double?> processScore = const Value.absent(),
                Value<double?> finalScore = const Value.absent(),
                Value<double> processWeight = const Value.absent(),
                Value<double> finalWeight = const Value.absent(),
                Value<double?> directScore10 = const Value.absent(),
                Value<bool> applyHalfRounding = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CurrentTermCoursesCompanion.insert(
                id: id,
                name: name,
                courseCode: courseCode,
                credits: credits,
                inputMode: inputMode,
                processScore: processScore,
                finalScore: finalScore,
                processWeight: processWeight,
                finalWeight: finalWeight,
                directScore10: directScore10,
                applyHalfRounding: applyHalfRounding,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CurrentTermCoursesTable, CurrentTermCourseRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CurrentTermCoursesTable,
                    CurrentTermCourseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CurrentTermCoursesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CurrentTermCoursesTable,
      CurrentTermCourseRow,
      $$CurrentTermCoursesTableFilterComposer,
      $$CurrentTermCoursesTableOrderingComposer,
      $$CurrentTermCoursesTableAnnotationComposer,
      $$CurrentTermCoursesTableCreateCompanionBuilder,
      $$CurrentTermCoursesTableUpdateCompanionBuilder,
      (
        CurrentTermCourseRow,
        BaseReferences<
          _$AppDatabase,
          $CurrentTermCoursesTable,
          CurrentTermCourseRow
        >,
      ),
      CurrentTermCourseRow,
      PrefetchHooks Function()
    >;
typedef $$RetakeCoursesTableCreateCompanionBuilder =
    RetakeCoursesCompanion Function({
      required String id,
      required String name,
      Value<String?> courseCode,
      required int credits,
      Value<double?> currentScore10,
      required String currentLetter,
      required double currentGpa4,
      required String targetLetter,
      required double targetGpa4,
      Value<bool> isPlanned,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$RetakeCoursesTableUpdateCompanionBuilder =
    RetakeCoursesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> courseCode,
      Value<int> credits,
      Value<double?> currentScore10,
      Value<String> currentLetter,
      Value<double> currentGpa4,
      Value<String> targetLetter,
      Value<double> targetGpa4,
      Value<bool> isPlanned,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$RetakeCoursesTableFilterComposer
    extends Composer<_$AppDatabase, $RetakeCoursesTable> {
  $$RetakeCoursesTableFilterComposer({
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

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentScore10 => $composableBuilder(
    column: $table.currentScore10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentLetter => $composableBuilder(
    column: $table.currentLetter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentGpa4 => $composableBuilder(
    column: $table.currentGpa4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLetter => $composableBuilder(
    column: $table.targetLetter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetGpa4 => $composableBuilder(
    column: $table.targetGpa4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPlanned => $composableBuilder(
    column: $table.isPlanned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RetakeCoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $RetakeCoursesTable> {
  $$RetakeCoursesTableOrderingComposer({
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

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentScore10 => $composableBuilder(
    column: $table.currentScore10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentLetter => $composableBuilder(
    column: $table.currentLetter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentGpa4 => $composableBuilder(
    column: $table.currentGpa4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLetter => $composableBuilder(
    column: $table.targetLetter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetGpa4 => $composableBuilder(
    column: $table.targetGpa4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPlanned => $composableBuilder(
    column: $table.isPlanned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RetakeCoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RetakeCoursesTable> {
  $$RetakeCoursesTableAnnotationComposer({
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

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get credits =>
      $composableBuilder(column: $table.credits, builder: (column) => column);

  GeneratedColumn<double> get currentScore10 => $composableBuilder(
    column: $table.currentScore10,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentLetter => $composableBuilder(
    column: $table.currentLetter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentGpa4 => $composableBuilder(
    column: $table.currentGpa4,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetLetter => $composableBuilder(
    column: $table.targetLetter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetGpa4 => $composableBuilder(
    column: $table.targetGpa4,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPlanned =>
      $composableBuilder(column: $table.isPlanned, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RetakeCoursesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RetakeCoursesTable,
          RetakeCourseRow,
          $$RetakeCoursesTableFilterComposer,
          $$RetakeCoursesTableOrderingComposer,
          $$RetakeCoursesTableAnnotationComposer,
          $$RetakeCoursesTableCreateCompanionBuilder,
          $$RetakeCoursesTableUpdateCompanionBuilder,
          (
            RetakeCourseRow,
            BaseReferences<_$AppDatabase, $RetakeCoursesTable, RetakeCourseRow>,
          ),
          RetakeCourseRow,
          PrefetchHooks Function()
        > {
  $$RetakeCoursesTableTableManager(_$AppDatabase db, $RetakeCoursesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RetakeCoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RetakeCoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RetakeCoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> courseCode = const Value.absent(),
                Value<int> credits = const Value.absent(),
                Value<double?> currentScore10 = const Value.absent(),
                Value<String> currentLetter = const Value.absent(),
                Value<double> currentGpa4 = const Value.absent(),
                Value<String> targetLetter = const Value.absent(),
                Value<double> targetGpa4 = const Value.absent(),
                Value<bool> isPlanned = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RetakeCoursesCompanion(
                id: id,
                name: name,
                courseCode: courseCode,
                credits: credits,
                currentScore10: currentScore10,
                currentLetter: currentLetter,
                currentGpa4: currentGpa4,
                targetLetter: targetLetter,
                targetGpa4: targetGpa4,
                isPlanned: isPlanned,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> courseCode = const Value.absent(),
                required int credits,
                Value<double?> currentScore10 = const Value.absent(),
                required String currentLetter,
                required double currentGpa4,
                required String targetLetter,
                required double targetGpa4,
                Value<bool> isPlanned = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RetakeCoursesCompanion.insert(
                id: id,
                name: name,
                courseCode: courseCode,
                credits: credits,
                currentScore10: currentScore10,
                currentLetter: currentLetter,
                currentGpa4: currentGpa4,
                targetLetter: targetLetter,
                targetGpa4: targetGpa4,
                isPlanned: isPlanned,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RetakeCoursesTable, RetakeCourseRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RetakeCoursesTable,
                    RetakeCourseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RetakeCoursesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RetakeCoursesTable,
      RetakeCourseRow,
      $$RetakeCoursesTableFilterComposer,
      $$RetakeCoursesTableOrderingComposer,
      $$RetakeCoursesTableAnnotationComposer,
      $$RetakeCoursesTableCreateCompanionBuilder,
      $$RetakeCoursesTableUpdateCompanionBuilder,
      (
        RetakeCourseRow,
        BaseReferences<_$AppDatabase, $RetakeCoursesTable, RetakeCourseRow>,
      ),
      RetakeCourseRow,
      PrefetchHooks Function()
    >;
typedef $$ExamSchedulesTableCreateCompanionBuilder =
    ExamSchedulesCompanion Function({
      required String id,
      required String subjectName,
      Value<String?> courseCode,
      Value<int?> credits,
      required DateTime examDateTime,
      required String room,
      required String examType,
      required String weightLabel,
      Value<bool> reminderEnabled,
      Value<bool> isCompleted,
      Value<String> notificationIdsJson,
      Value<String?> linkedCourseId,
      Value<String?> targetTierLetter,
      Value<String> studyChecklistJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ExamSchedulesTableUpdateCompanionBuilder =
    ExamSchedulesCompanion Function({
      Value<String> id,
      Value<String> subjectName,
      Value<String?> courseCode,
      Value<int?> credits,
      Value<DateTime> examDateTime,
      Value<String> room,
      Value<String> examType,
      Value<String> weightLabel,
      Value<bool> reminderEnabled,
      Value<bool> isCompleted,
      Value<String> notificationIdsJson,
      Value<String?> linkedCourseId,
      Value<String?> targetTierLetter,
      Value<String> studyChecklistJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ExamSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $ExamSchedulesTable> {
  $$ExamSchedulesTableFilterComposer({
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

  ColumnFilters<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get examDateTime => $composableBuilder(
    column: $table.examDateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get room => $composableBuilder(
    column: $table.room,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examType => $composableBuilder(
    column: $table.examType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightLabel => $composableBuilder(
    column: $table.weightLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notificationIdsJson => $composableBuilder(
    column: $table.notificationIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedCourseId => $composableBuilder(
    column: $table.linkedCourseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetTierLetter => $composableBuilder(
    column: $table.targetTierLetter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studyChecklistJson => $composableBuilder(
    column: $table.studyChecklistJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamSchedulesTable> {
  $$ExamSchedulesTableOrderingComposer({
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

  ColumnOrderings<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get examDateTime => $composableBuilder(
    column: $table.examDateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get room => $composableBuilder(
    column: $table.room,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examType => $composableBuilder(
    column: $table.examType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightLabel => $composableBuilder(
    column: $table.weightLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationIdsJson => $composableBuilder(
    column: $table.notificationIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedCourseId => $composableBuilder(
    column: $table.linkedCourseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetTierLetter => $composableBuilder(
    column: $table.targetTierLetter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studyChecklistJson => $composableBuilder(
    column: $table.studyChecklistJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamSchedulesTable> {
  $$ExamSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get credits =>
      $composableBuilder(column: $table.credits, builder: (column) => column);

  GeneratedColumn<DateTime> get examDateTime => $composableBuilder(
    column: $table.examDateTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get room =>
      $composableBuilder(column: $table.room, builder: (column) => column);

  GeneratedColumn<String> get examType =>
      $composableBuilder(column: $table.examType, builder: (column) => column);

  GeneratedColumn<String> get weightLabel => $composableBuilder(
    column: $table.weightLabel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notificationIdsJson => $composableBuilder(
    column: $table.notificationIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedCourseId => $composableBuilder(
    column: $table.linkedCourseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetTierLetter => $composableBuilder(
    column: $table.targetTierLetter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studyChecklistJson => $composableBuilder(
    column: $table.studyChecklistJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExamSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamSchedulesTable,
          ExamScheduleRow,
          $$ExamSchedulesTableFilterComposer,
          $$ExamSchedulesTableOrderingComposer,
          $$ExamSchedulesTableAnnotationComposer,
          $$ExamSchedulesTableCreateCompanionBuilder,
          $$ExamSchedulesTableUpdateCompanionBuilder,
          (
            ExamScheduleRow,
            BaseReferences<_$AppDatabase, $ExamSchedulesTable, ExamScheduleRow>,
          ),
          ExamScheduleRow,
          PrefetchHooks Function()
        > {
  $$ExamSchedulesTableTableManager(_$AppDatabase db, $ExamSchedulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectName = const Value.absent(),
                Value<String?> courseCode = const Value.absent(),
                Value<int?> credits = const Value.absent(),
                Value<DateTime> examDateTime = const Value.absent(),
                Value<String> room = const Value.absent(),
                Value<String> examType = const Value.absent(),
                Value<String> weightLabel = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<String> notificationIdsJson = const Value.absent(),
                Value<String?> linkedCourseId = const Value.absent(),
                Value<String?> targetTierLetter = const Value.absent(),
                Value<String> studyChecklistJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSchedulesCompanion(
                id: id,
                subjectName: subjectName,
                courseCode: courseCode,
                credits: credits,
                examDateTime: examDateTime,
                room: room,
                examType: examType,
                weightLabel: weightLabel,
                reminderEnabled: reminderEnabled,
                isCompleted: isCompleted,
                notificationIdsJson: notificationIdsJson,
                linkedCourseId: linkedCourseId,
                targetTierLetter: targetTierLetter,
                studyChecklistJson: studyChecklistJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectName,
                Value<String?> courseCode = const Value.absent(),
                Value<int?> credits = const Value.absent(),
                required DateTime examDateTime,
                required String room,
                required String examType,
                required String weightLabel,
                Value<bool> reminderEnabled = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<String> notificationIdsJson = const Value.absent(),
                Value<String?> linkedCourseId = const Value.absent(),
                Value<String?> targetTierLetter = const Value.absent(),
                Value<String> studyChecklistJson = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExamSchedulesCompanion.insert(
                id: id,
                subjectName: subjectName,
                courseCode: courseCode,
                credits: credits,
                examDateTime: examDateTime,
                room: room,
                examType: examType,
                weightLabel: weightLabel,
                reminderEnabled: reminderEnabled,
                isCompleted: isCompleted,
                notificationIdsJson: notificationIdsJson,
                linkedCourseId: linkedCourseId,
                targetTierLetter: targetTierLetter,
                studyChecklistJson: studyChecklistJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSchedulesTable, ExamScheduleRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExamSchedulesTable,
                    ExamScheduleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamSchedulesTable,
      ExamScheduleRow,
      $$ExamSchedulesTableFilterComposer,
      $$ExamSchedulesTableOrderingComposer,
      $$ExamSchedulesTableAnnotationComposer,
      $$ExamSchedulesTableCreateCompanionBuilder,
      $$ExamSchedulesTableUpdateCompanionBuilder,
      (
        ExamScheduleRow,
        BaseReferences<_$AppDatabase, $ExamSchedulesTable, ExamScheduleRow>,
      ),
      ExamScheduleRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CustomGradeScalesTableTableManager get customGradeScales =>
      $$CustomGradeScalesTableTableManager(_db, _db.customGradeScales);
  $$CustomGradeTiersTableTableManager get customGradeTiers =>
      $$CustomGradeTiersTableTableManager(_db, _db.customGradeTiers);
  $$CurrentTermCoursesTableTableManager get currentTermCourses =>
      $$CurrentTermCoursesTableTableManager(_db, _db.currentTermCourses);
  $$RetakeCoursesTableTableManager get retakeCourses =>
      $$RetakeCoursesTableTableManager(_db, _db.retakeCourses);
  $$ExamSchedulesTableTableManager get examSchedules =>
      $$ExamSchedulesTableTableManager(_db, _db.examSchedules);
}
