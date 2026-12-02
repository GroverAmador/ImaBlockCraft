// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BlocksTable extends Blocks with TableInfo<$BlocksTable, Block> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _minecraftIdMeta = const VerificationMeta(
    'minecraftId',
  );
  @override
  late final GeneratedColumn<String> minecraftId = GeneratedColumn<String>(
    'minecraft_id',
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
  static const VerificationMeta _rMeta = const VerificationMeta('r');
  @override
  late final GeneratedColumn<int> r = GeneratedColumn<int>(
    'r',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gMeta = const VerificationMeta('g');
  @override
  late final GeneratedColumn<int> g = GeneratedColumn<int>(
    'g',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bMeta = const VerificationMeta('b');
  @override
  late final GeneratedColumn<int> b = GeneratedColumn<int>(
    'b',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hexMeta = const VerificationMeta('hex');
  @override
  late final GeneratedColumn<String> hex = GeneratedColumn<String>(
    'hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labLMeta = const VerificationMeta('labL');
  @override
  late final GeneratedColumn<double> labL = GeneratedColumn<double>(
    'lab_l',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labAMeta = const VerificationMeta('labA');
  @override
  late final GeneratedColumn<double> labA = GeneratedColumn<double>(
    'lab_a',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labBMeta = const VerificationMeta('labB');
  @override
  late final GeneratedColumn<double> labB = GeneratedColumn<double>(
    'lab_b',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    minecraftId,
    name,
    r,
    g,
    b,
    hex,
    labL,
    labA,
    labB,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Block> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('minecraft_id')) {
      context.handle(
        _minecraftIdMeta,
        minecraftId.isAcceptableOrUnknown(
          data['minecraft_id']!,
          _minecraftIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minecraftIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('r')) {
      context.handle(_rMeta, r.isAcceptableOrUnknown(data['r']!, _rMeta));
    } else if (isInserting) {
      context.missing(_rMeta);
    }
    if (data.containsKey('g')) {
      context.handle(_gMeta, g.isAcceptableOrUnknown(data['g']!, _gMeta));
    } else if (isInserting) {
      context.missing(_gMeta);
    }
    if (data.containsKey('b')) {
      context.handle(_bMeta, b.isAcceptableOrUnknown(data['b']!, _bMeta));
    } else if (isInserting) {
      context.missing(_bMeta);
    }
    if (data.containsKey('hex')) {
      context.handle(
        _hexMeta,
        hex.isAcceptableOrUnknown(data['hex']!, _hexMeta),
      );
    } else if (isInserting) {
      context.missing(_hexMeta);
    }
    if (data.containsKey('lab_l')) {
      context.handle(
        _labLMeta,
        labL.isAcceptableOrUnknown(data['lab_l']!, _labLMeta),
      );
    } else if (isInserting) {
      context.missing(_labLMeta);
    }
    if (data.containsKey('lab_a')) {
      context.handle(
        _labAMeta,
        labA.isAcceptableOrUnknown(data['lab_a']!, _labAMeta),
      );
    } else if (isInserting) {
      context.missing(_labAMeta);
    }
    if (data.containsKey('lab_b')) {
      context.handle(
        _labBMeta,
        labB.isAcceptableOrUnknown(data['lab_b']!, _labBMeta),
      );
    } else if (isInserting) {
      context.missing(_labBMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {minecraftId};
  @override
  Block map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Block(
      minecraftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}minecraft_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      r: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}r'],
      )!,
      g: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}g'],
      )!,
      b: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}b'],
      )!,
      hex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hex'],
      )!,
      labL: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lab_l'],
      )!,
      labA: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lab_a'],
      )!,
      labB: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lab_b'],
      )!,
    );
  }

  @override
  $BlocksTable createAlias(String alias) {
    return $BlocksTable(attachedDatabase, alias);
  }
}

class Block extends DataClass implements Insertable<Block> {
  final String minecraftId;
  final String name;
  final int r;
  final int g;
  final int b;
  final String hex;
  final double labL;
  final double labA;
  final double labB;
  const Block({
    required this.minecraftId,
    required this.name,
    required this.r,
    required this.g,
    required this.b,
    required this.hex,
    required this.labL,
    required this.labA,
    required this.labB,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['minecraft_id'] = Variable<String>(minecraftId);
    map['name'] = Variable<String>(name);
    map['r'] = Variable<int>(r);
    map['g'] = Variable<int>(g);
    map['b'] = Variable<int>(b);
    map['hex'] = Variable<String>(hex);
    map['lab_l'] = Variable<double>(labL);
    map['lab_a'] = Variable<double>(labA);
    map['lab_b'] = Variable<double>(labB);
    return map;
  }

  BlocksCompanion toCompanion(bool nullToAbsent) {
    return BlocksCompanion(
      minecraftId: Value(minecraftId),
      name: Value(name),
      r: Value(r),
      g: Value(g),
      b: Value(b),
      hex: Value(hex),
      labL: Value(labL),
      labA: Value(labA),
      labB: Value(labB),
    );
  }

  factory Block.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Block(
      minecraftId: serializer.fromJson<String>(json['minecraftId']),
      name: serializer.fromJson<String>(json['name']),
      r: serializer.fromJson<int>(json['r']),
      g: serializer.fromJson<int>(json['g']),
      b: serializer.fromJson<int>(json['b']),
      hex: serializer.fromJson<String>(json['hex']),
      labL: serializer.fromJson<double>(json['labL']),
      labA: serializer.fromJson<double>(json['labA']),
      labB: serializer.fromJson<double>(json['labB']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'minecraftId': serializer.toJson<String>(minecraftId),
      'name': serializer.toJson<String>(name),
      'r': serializer.toJson<int>(r),
      'g': serializer.toJson<int>(g),
      'b': serializer.toJson<int>(b),
      'hex': serializer.toJson<String>(hex),
      'labL': serializer.toJson<double>(labL),
      'labA': serializer.toJson<double>(labA),
      'labB': serializer.toJson<double>(labB),
    };
  }

  Block copyWith({
    String? minecraftId,
    String? name,
    int? r,
    int? g,
    int? b,
    String? hex,
    double? labL,
    double? labA,
    double? labB,
  }) => Block(
    minecraftId: minecraftId ?? this.minecraftId,
    name: name ?? this.name,
    r: r ?? this.r,
    g: g ?? this.g,
    b: b ?? this.b,
    hex: hex ?? this.hex,
    labL: labL ?? this.labL,
    labA: labA ?? this.labA,
    labB: labB ?? this.labB,
  );
  Block copyWithCompanion(BlocksCompanion data) {
    return Block(
      minecraftId: data.minecraftId.present
          ? data.minecraftId.value
          : this.minecraftId,
      name: data.name.present ? data.name.value : this.name,
      r: data.r.present ? data.r.value : this.r,
      g: data.g.present ? data.g.value : this.g,
      b: data.b.present ? data.b.value : this.b,
      hex: data.hex.present ? data.hex.value : this.hex,
      labL: data.labL.present ? data.labL.value : this.labL,
      labA: data.labA.present ? data.labA.value : this.labA,
      labB: data.labB.present ? data.labB.value : this.labB,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Block(')
          ..write('minecraftId: $minecraftId, ')
          ..write('name: $name, ')
          ..write('r: $r, ')
          ..write('g: $g, ')
          ..write('b: $b, ')
          ..write('hex: $hex, ')
          ..write('labL: $labL, ')
          ..write('labA: $labA, ')
          ..write('labB: $labB')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(minecraftId, name, r, g, b, hex, labL, labA, labB);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Block &&
          other.minecraftId == this.minecraftId &&
          other.name == this.name &&
          other.r == this.r &&
          other.g == this.g &&
          other.b == this.b &&
          other.hex == this.hex &&
          other.labL == this.labL &&
          other.labA == this.labA &&
          other.labB == this.labB);
}

class BlocksCompanion extends UpdateCompanion<Block> {
  final Value<String> minecraftId;
  final Value<String> name;
  final Value<int> r;
  final Value<int> g;
  final Value<int> b;
  final Value<String> hex;
  final Value<double> labL;
  final Value<double> labA;
  final Value<double> labB;
  final Value<int> rowid;
  const BlocksCompanion({
    this.minecraftId = const Value.absent(),
    this.name = const Value.absent(),
    this.r = const Value.absent(),
    this.g = const Value.absent(),
    this.b = const Value.absent(),
    this.hex = const Value.absent(),
    this.labL = const Value.absent(),
    this.labA = const Value.absent(),
    this.labB = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BlocksCompanion.insert({
    required String minecraftId,
    required String name,
    required int r,
    required int g,
    required int b,
    required String hex,
    required double labL,
    required double labA,
    required double labB,
    this.rowid = const Value.absent(),
  }) : minecraftId = Value(minecraftId),
       name = Value(name),
       r = Value(r),
       g = Value(g),
       b = Value(b),
       hex = Value(hex),
       labL = Value(labL),
       labA = Value(labA),
       labB = Value(labB);
  static Insertable<Block> custom({
    Expression<String>? minecraftId,
    Expression<String>? name,
    Expression<int>? r,
    Expression<int>? g,
    Expression<int>? b,
    Expression<String>? hex,
    Expression<double>? labL,
    Expression<double>? labA,
    Expression<double>? labB,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (minecraftId != null) 'minecraft_id': minecraftId,
      if (name != null) 'name': name,
      if (r != null) 'r': r,
      if (g != null) 'g': g,
      if (b != null) 'b': b,
      if (hex != null) 'hex': hex,
      if (labL != null) 'lab_l': labL,
      if (labA != null) 'lab_a': labA,
      if (labB != null) 'lab_b': labB,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BlocksCompanion copyWith({
    Value<String>? minecraftId,
    Value<String>? name,
    Value<int>? r,
    Value<int>? g,
    Value<int>? b,
    Value<String>? hex,
    Value<double>? labL,
    Value<double>? labA,
    Value<double>? labB,
    Value<int>? rowid,
  }) {
    return BlocksCompanion(
      minecraftId: minecraftId ?? this.minecraftId,
      name: name ?? this.name,
      r: r ?? this.r,
      g: g ?? this.g,
      b: b ?? this.b,
      hex: hex ?? this.hex,
      labL: labL ?? this.labL,
      labA: labA ?? this.labA,
      labB: labB ?? this.labB,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (minecraftId.present) {
      map['minecraft_id'] = Variable<String>(minecraftId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (r.present) {
      map['r'] = Variable<int>(r.value);
    }
    if (g.present) {
      map['g'] = Variable<int>(g.value);
    }
    if (b.present) {
      map['b'] = Variable<int>(b.value);
    }
    if (hex.present) {
      map['hex'] = Variable<String>(hex.value);
    }
    if (labL.present) {
      map['lab_l'] = Variable<double>(labL.value);
    }
    if (labA.present) {
      map['lab_a'] = Variable<double>(labA.value);
    }
    if (labB.present) {
      map['lab_b'] = Variable<double>(labB.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BlocksCompanion(')
          ..write('minecraftId: $minecraftId, ')
          ..write('name: $name, ')
          ..write('r: $r, ')
          ..write('g: $g, ')
          ..write('b: $b, ')
          ..write('hex: $hex, ')
          ..write('labL: $labL, ')
          ..write('labA: $labA, ')
          ..write('labB: $labB, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aspectRatioMeta = const VerificationMeta(
    'aspectRatio',
  );
  @override
  late final GeneratedColumn<double> aspectRatio = GeneratedColumn<double>(
    'aspect_ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cellsJsonMeta = const VerificationMeta(
    'cellsJson',
  );
  @override
  late final GeneratedColumn<String> cellsJson = GeneratedColumn<String>(
    'cells_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialsJsonMeta = const VerificationMeta(
    'materialsJson',
  );
  @override
  late final GeneratedColumn<String> materialsJson = GeneratedColumn<String>(
    'materials_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    width,
    height,
    aspectRatio,
    cellsJson,
    materialsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('aspect_ratio')) {
      context.handle(
        _aspectRatioMeta,
        aspectRatio.isAcceptableOrUnknown(
          data['aspect_ratio']!,
          _aspectRatioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aspectRatioMeta);
    }
    if (data.containsKey('cells_json')) {
      context.handle(
        _cellsJsonMeta,
        cellsJson.isAcceptableOrUnknown(data['cells_json']!, _cellsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_cellsJsonMeta);
    }
    if (data.containsKey('materials_json')) {
      context.handle(
        _materialsJsonMeta,
        materialsJson.isAcceptableOrUnknown(
          data['materials_json']!,
          _materialsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      aspectRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}aspect_ratio'],
      )!,
      cellsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cells_json'],
      )!,
      materialsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}materials_json'],
      )!,
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final int id;
  final String name;
  final DateTime createdAt;
  final int width;
  final int height;
  final double aspectRatio;
  final String cellsJson;
  final String materialsJson;
  const Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.width,
    required this.height,
    required this.aspectRatio,
    required this.cellsJson,
    required this.materialsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['aspect_ratio'] = Variable<double>(aspectRatio);
    map['cells_json'] = Variable<String>(cellsJson);
    map['materials_json'] = Variable<String>(materialsJson);
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      width: Value(width),
      height: Value(height),
      aspectRatio: Value(aspectRatio),
      cellsJson: Value(cellsJson),
      materialsJson: Value(materialsJson),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      aspectRatio: serializer.fromJson<double>(json['aspectRatio']),
      cellsJson: serializer.fromJson<String>(json['cellsJson']),
      materialsJson: serializer.fromJson<String>(json['materialsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'aspectRatio': serializer.toJson<double>(aspectRatio),
      'cellsJson': serializer.toJson<String>(cellsJson),
      'materialsJson': serializer.toJson<String>(materialsJson),
    };
  }

  Project copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    int? width,
    int? height,
    double? aspectRatio,
    String? cellsJson,
    String? materialsJson,
  }) => Project(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    width: width ?? this.width,
    height: height ?? this.height,
    aspectRatio: aspectRatio ?? this.aspectRatio,
    cellsJson: cellsJson ?? this.cellsJson,
    materialsJson: materialsJson ?? this.materialsJson,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      aspectRatio: data.aspectRatio.present
          ? data.aspectRatio.value
          : this.aspectRatio,
      cellsJson: data.cellsJson.present ? data.cellsJson.value : this.cellsJson,
      materialsJson: data.materialsJson.present
          ? data.materialsJson.value
          : this.materialsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('aspectRatio: $aspectRatio, ')
          ..write('cellsJson: $cellsJson, ')
          ..write('materialsJson: $materialsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    createdAt,
    width,
    height,
    aspectRatio,
    cellsJson,
    materialsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.width == this.width &&
          other.height == this.height &&
          other.aspectRatio == this.aspectRatio &&
          other.cellsJson == this.cellsJson &&
          other.materialsJson == this.materialsJson);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> width;
  final Value<int> height;
  final Value<double> aspectRatio;
  final Value<String> cellsJson;
  final Value<String> materialsJson;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.aspectRatio = const Value.absent(),
    this.cellsJson = const Value.absent(),
    this.materialsJson = const Value.absent(),
  });
  ProjectsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime createdAt,
    required int width,
    required int height,
    required double aspectRatio,
    required String cellsJson,
    required String materialsJson,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       width = Value(width),
       height = Value(height),
       aspectRatio = Value(aspectRatio),
       cellsJson = Value(cellsJson),
       materialsJson = Value(materialsJson);
  static Insertable<Project> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? width,
    Expression<int>? height,
    Expression<double>? aspectRatio,
    Expression<String>? cellsJson,
    Expression<String>? materialsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (aspectRatio != null) 'aspect_ratio': aspectRatio,
      if (cellsJson != null) 'cells_json': cellsJson,
      if (materialsJson != null) 'materials_json': materialsJson,
    });
  }

  ProjectsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? width,
    Value<int>? height,
    Value<double>? aspectRatio,
    Value<String>? cellsJson,
    Value<String>? materialsJson,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      width: width ?? this.width,
      height: height ?? this.height,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      cellsJson: cellsJson ?? this.cellsJson,
      materialsJson: materialsJson ?? this.materialsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (aspectRatio.present) {
      map['aspect_ratio'] = Variable<double>(aspectRatio.value);
    }
    if (cellsJson.present) {
      map['cells_json'] = Variable<String>(cellsJson.value);
    }
    if (materialsJson.present) {
      map['materials_json'] = Variable<String>(materialsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('aspectRatio: $aspectRatio, ')
          ..write('cellsJson: $cellsJson, ')
          ..write('materialsJson: $materialsJson')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BlocksTable blocks = $BlocksTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [blocks, projects];
}

typedef $$BlocksTableCreateCompanionBuilder =
    BlocksCompanion Function({
      required String minecraftId,
      required String name,
      required int r,
      required int g,
      required int b,
      required String hex,
      required double labL,
      required double labA,
      required double labB,
      Value<int> rowid,
    });
typedef $$BlocksTableUpdateCompanionBuilder =
    BlocksCompanion Function({
      Value<String> minecraftId,
      Value<String> name,
      Value<int> r,
      Value<int> g,
      Value<int> b,
      Value<String> hex,
      Value<double> labL,
      Value<double> labA,
      Value<double> labB,
      Value<int> rowid,
    });

class $$BlocksTableFilterComposer
    extends Composer<_$AppDatabase, $BlocksTable> {
  $$BlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get minecraftId => $composableBuilder(
    column: $table.minecraftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get r => $composableBuilder(
    column: $table.r,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get g => $composableBuilder(
    column: $table.g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get labL => $composableBuilder(
    column: $table.labL,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get labA => $composableBuilder(
    column: $table.labA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get labB => $composableBuilder(
    column: $table.labB,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $BlocksTable> {
  $$BlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get minecraftId => $composableBuilder(
    column: $table.minecraftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get r => $composableBuilder(
    column: $table.r,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get g => $composableBuilder(
    column: $table.g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get labL => $composableBuilder(
    column: $table.labL,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get labA => $composableBuilder(
    column: $table.labA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get labB => $composableBuilder(
    column: $table.labB,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BlocksTable> {
  $$BlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get minecraftId => $composableBuilder(
    column: $table.minecraftId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get r =>
      $composableBuilder(column: $table.r, builder: (column) => column);

  GeneratedColumn<int> get g =>
      $composableBuilder(column: $table.g, builder: (column) => column);

  GeneratedColumn<int> get b =>
      $composableBuilder(column: $table.b, builder: (column) => column);

  GeneratedColumn<String> get hex =>
      $composableBuilder(column: $table.hex, builder: (column) => column);

  GeneratedColumn<double> get labL =>
      $composableBuilder(column: $table.labL, builder: (column) => column);

  GeneratedColumn<double> get labA =>
      $composableBuilder(column: $table.labA, builder: (column) => column);

  GeneratedColumn<double> get labB =>
      $composableBuilder(column: $table.labB, builder: (column) => column);
}

class $$BlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BlocksTable,
          Block,
          $$BlocksTableFilterComposer,
          $$BlocksTableOrderingComposer,
          $$BlocksTableAnnotationComposer,
          $$BlocksTableCreateCompanionBuilder,
          $$BlocksTableUpdateCompanionBuilder,
          (Block, BaseReferences<_$AppDatabase, $BlocksTable, Block>),
          Block,
          PrefetchHooks Function()
        > {
  $$BlocksTableTableManager(_$AppDatabase db, $BlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> minecraftId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> r = const Value.absent(),
                Value<int> g = const Value.absent(),
                Value<int> b = const Value.absent(),
                Value<String> hex = const Value.absent(),
                Value<double> labL = const Value.absent(),
                Value<double> labA = const Value.absent(),
                Value<double> labB = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BlocksCompanion(
                minecraftId: minecraftId,
                name: name,
                r: r,
                g: g,
                b: b,
                hex: hex,
                labL: labL,
                labA: labA,
                labB: labB,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String minecraftId,
                required String name,
                required int r,
                required int g,
                required int b,
                required String hex,
                required double labL,
                required double labA,
                required double labB,
                Value<int> rowid = const Value.absent(),
              }) => BlocksCompanion.insert(
                minecraftId: minecraftId,
                name: name,
                r: r,
                g: g,
                b: b,
                hex: hex,
                labL: labL,
                labA: labA,
                labB: labB,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BlocksTable, Block>(table),
                  BaseReferences<_$AppDatabase, $BlocksTable, Block>(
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

typedef $$BlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BlocksTable,
      Block,
      $$BlocksTableFilterComposer,
      $$BlocksTableOrderingComposer,
      $$BlocksTableAnnotationComposer,
      $$BlocksTableCreateCompanionBuilder,
      $$BlocksTableUpdateCompanionBuilder,
      (Block, BaseReferences<_$AppDatabase, $BlocksTable, Block>),
      Block,
      PrefetchHooks Function()
    >;
typedef $$ProjectsTableCreateCompanionBuilder =
    ProjectsCompanion Function({
      Value<int> id,
      required String name,
      required DateTime createdAt,
      required int width,
      required int height,
      required double aspectRatio,
      required String cellsJson,
      required String materialsJson,
    });
typedef $$ProjectsTableUpdateCompanionBuilder =
    ProjectsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<int> width,
      Value<int> height,
      Value<double> aspectRatio,
      Value<String> cellsJson,
      Value<String> materialsJson,
    });

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get aspectRatio => $composableBuilder(
    column: $table.aspectRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cellsJson => $composableBuilder(
    column: $table.cellsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialsJson => $composableBuilder(
    column: $table.materialsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get aspectRatio => $composableBuilder(
    column: $table.aspectRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cellsJson => $composableBuilder(
    column: $table.cellsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialsJson => $composableBuilder(
    column: $table.materialsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get aspectRatio => $composableBuilder(
    column: $table.aspectRatio,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cellsJson =>
      $composableBuilder(column: $table.cellsJson, builder: (column) => column);

  GeneratedColumn<String> get materialsJson => $composableBuilder(
    column: $table.materialsJson,
    builder: (column) => column,
  );
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          Project,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
          Project,
          PrefetchHooks Function()
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<double> aspectRatio = const Value.absent(),
                Value<String> cellsJson = const Value.absent(),
                Value<String> materialsJson = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                width: width,
                height: height,
                aspectRatio: aspectRatio,
                cellsJson: cellsJson,
                materialsJson: materialsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime createdAt,
                required int width,
                required int height,
                required double aspectRatio,
                required String cellsJson,
                required String materialsJson,
              }) => ProjectsCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                width: width,
                height: height,
                aspectRatio: aspectRatio,
                cellsJson: cellsJson,
                materialsJson: materialsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectsTable, Project>(table),
                  BaseReferences<_$AppDatabase, $ProjectsTable, Project>(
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

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      Project,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
      Project,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BlocksTableTableManager get blocks =>
      $$BlocksTableTableManager(_db, _db.blocks);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
}
