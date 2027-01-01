// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_database.dart';

// ignore_for_file: type=lint
class $BookmarkSetsTable extends BookmarkSets
    with TableInfo<$BookmarkSetsTable, BookmarkSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarkSetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newUuid,
  );
  static const VerificationMeta _lookMeta = const VerificationMeta('look');
  @override
  late final GeneratedColumn<String> look = GeneratedColumn<String>(
    'look',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialMeta = const VerificationMeta(
    'material',
  );
  @override
  late final GeneratedColumn<String> material = GeneratedColumn<String>(
    'material',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    color,
    surah,
    ayah,
    page,
    sortOrder,
    updatedAt,
    kind,
    uuid,
    look,
    material,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmark_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkSetRow> instance, {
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
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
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
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('look')) {
      context.handle(
        _lookMeta,
        look.isAcceptableOrUnknown(data['look']!, _lookMeta),
      );
    }
    if (data.containsKey('material')) {
      context.handle(
        _materialMeta,
        material.isAcceptableOrUnknown(data['material']!, _materialMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkSetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      look: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}look'],
      ),
      material: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material'],
      ),
    );
  }

  @override
  $BookmarkSetsTable createAlias(String alias) {
    return $BookmarkSetsTable(attachedDatabase, alias);
  }
}

class BookmarkSetRow extends DataClass implements Insertable<BookmarkSetRow> {
  final int id;
  final String name;

  /// ARGB colour.
  final int color;
  final int surah;
  final int ayah;
  final int page;
  final int sortOrder;
  final DateTime updatedAt;

  /// One of [MarkKind] for the four fixed marks; null for the reader's
  /// own named fawasil.
  final String? kind;

  /// The same on every device, so a named fasil syncs as one record even
  /// when it moves or is renamed. Added in version 8; older rows got one
  /// in the upgrade. The four fixed marks sync by [kind] instead.
  final String? uuid;

  /// This fasil's own look (a FasilStyle name: tint, ribbon, tab); null
  /// follows the reader's default. Added in version 10.
  final String? look;

  /// This fasil's own cloth (a FasilMaterial name: silk, linen, velvet);
  /// null follows the reader's default. Added in version 10.
  final String? material;
  const BookmarkSetRow({
    required this.id,
    required this.name,
    required this.color,
    required this.surah,
    required this.ayah,
    required this.page,
    required this.sortOrder,
    required this.updatedAt,
    this.kind,
    this.uuid,
    this.look,
    this.material,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['page'] = Variable<int>(page);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    if (!nullToAbsent || look != null) {
      map['look'] = Variable<String>(look);
    }
    if (!nullToAbsent || material != null) {
      map['material'] = Variable<String>(material);
    }
    return map;
  }

  BookmarkSetsCompanion toCompanion(bool nullToAbsent) {
    return BookmarkSetsCompanion(
      id: Value(id),
      name: Value(name),
      color: Value(color),
      surah: Value(surah),
      ayah: Value(ayah),
      page: Value(page),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      look: look == null && nullToAbsent ? const Value.absent() : Value(look),
      material: material == null && nullToAbsent
          ? const Value.absent()
          : Value(material),
    );
  }

  factory BookmarkSetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkSetRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      page: serializer.fromJson<int>(json['page']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      kind: serializer.fromJson<String?>(json['kind']),
      uuid: serializer.fromJson<String?>(json['uuid']),
      look: serializer.fromJson<String?>(json['look']),
      material: serializer.fromJson<String?>(json['material']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'page': serializer.toJson<int>(page),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'kind': serializer.toJson<String?>(kind),
      'uuid': serializer.toJson<String?>(uuid),
      'look': serializer.toJson<String?>(look),
      'material': serializer.toJson<String?>(material),
    };
  }

  BookmarkSetRow copyWith({
    int? id,
    String? name,
    int? color,
    int? surah,
    int? ayah,
    int? page,
    int? sortOrder,
    DateTime? updatedAt,
    Value<String?> kind = const Value.absent(),
    Value<String?> uuid = const Value.absent(),
    Value<String?> look = const Value.absent(),
    Value<String?> material = const Value.absent(),
  }) => BookmarkSetRow(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    page: page ?? this.page,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
    kind: kind.present ? kind.value : this.kind,
    uuid: uuid.present ? uuid.value : this.uuid,
    look: look.present ? look.value : this.look,
    material: material.present ? material.value : this.material,
  );
  BookmarkSetRow copyWithCompanion(BookmarkSetsCompanion data) {
    return BookmarkSetRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      page: data.page.present ? data.page.value : this.page,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      look: data.look.present ? data.look.value : this.look,
      material: data.material.present ? data.material.value : this.material,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkSetRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('page: $page, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kind: $kind, ')
          ..write('uuid: $uuid, ')
          ..write('look: $look, ')
          ..write('material: $material')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    color,
    surah,
    ayah,
    page,
    sortOrder,
    updatedAt,
    kind,
    uuid,
    look,
    material,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkSetRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.page == this.page &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt &&
          other.kind == this.kind &&
          other.uuid == this.uuid &&
          other.look == this.look &&
          other.material == this.material);
}

class BookmarkSetsCompanion extends UpdateCompanion<BookmarkSetRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> color;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<int> page;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<String?> kind;
  final Value<String?> uuid;
  final Value<String?> look;
  final Value<String?> material;
  const BookmarkSetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.page = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.uuid = const Value.absent(),
    this.look = const Value.absent(),
    this.material = const Value.absent(),
  });
  BookmarkSetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int color,
    required int surah,
    required int ayah,
    required int page,
    this.sortOrder = const Value.absent(),
    required DateTime updatedAt,
    this.kind = const Value.absent(),
    this.uuid = const Value.absent(),
    this.look = const Value.absent(),
    this.material = const Value.absent(),
  }) : name = Value(name),
       color = Value(color),
       surah = Value(surah),
       ayah = Value(ayah),
       page = Value(page),
       updatedAt = Value(updatedAt);
  static Insertable<BookmarkSetRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<int>? page,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<String>? kind,
    Expression<String>? uuid,
    Expression<String>? look,
    Expression<String>? material,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (page != null) 'page': page,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (kind != null) 'kind': kind,
      if (uuid != null) 'uuid': uuid,
      if (look != null) 'look': look,
      if (material != null) 'material': material,
    });
  }

  BookmarkSetsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? color,
    Value<int>? surah,
    Value<int>? ayah,
    Value<int>? page,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<String?>? kind,
    Value<String?>? uuid,
    Value<String?>? look,
    Value<String?>? material,
  }) {
    return BookmarkSetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      page: page ?? this.page,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      kind: kind ?? this.kind,
      uuid: uuid ?? this.uuid,
      look: look ?? this.look,
      material: material ?? this.material,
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
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (look.present) {
      map['look'] = Variable<String>(look.value);
    }
    if (material.present) {
      map['material'] = Variable<String>(material.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkSetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('page: $page, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kind: $kind, ')
          ..write('uuid: $uuid, ')
          ..write('look: $look, ')
          ..write('material: $material')
          ..write(')'))
        .toString();
  }
}

class $ReadingPositionsTable extends ReadingPositions
    with TableInfo<$ReadingPositionsTable, ReadingPositionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingPositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  @override
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewMeta = const VerificationMeta('view');
  @override
  late final GeneratedColumn<String> view = GeneratedColumn<String>(
    'view',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    edition,
    view,
    surah,
    ayah,
    page,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingPositionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    } else if (isInserting) {
      context.missing(_editionMeta);
    }
    if (data.containsKey('view')) {
      context.handle(
        _viewMeta,
        view.isAcceptableOrUnknown(data['view']!, _viewMeta),
      );
    } else if (isInserting) {
      context.missing(_viewMeta);
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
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
  ReadingPositionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingPositionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      )!,
      view: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}view'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingPositionsTable createAlias(String alias) {
    return $ReadingPositionsTable(attachedDatabase, alias);
  }
}

class ReadingPositionRow extends DataClass
    implements Insertable<ReadingPositionRow> {
  final int id;
  final String edition;
  final String view;
  final int surah;
  final int ayah;
  final int page;
  final DateTime updatedAt;
  const ReadingPositionRow({
    required this.id,
    required this.edition,
    required this.view,
    required this.surah,
    required this.ayah,
    required this.page,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['edition'] = Variable<String>(edition);
    map['view'] = Variable<String>(view);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['page'] = Variable<int>(page);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingPositionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingPositionsCompanion(
      id: Value(id),
      edition: Value(edition),
      view: Value(view),
      surah: Value(surah),
      ayah: Value(ayah),
      page: Value(page),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingPositionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingPositionRow(
      id: serializer.fromJson<int>(json['id']),
      edition: serializer.fromJson<String>(json['edition']),
      view: serializer.fromJson<String>(json['view']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      page: serializer.fromJson<int>(json['page']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'edition': serializer.toJson<String>(edition),
      'view': serializer.toJson<String>(view),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'page': serializer.toJson<int>(page),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingPositionRow copyWith({
    int? id,
    String? edition,
    String? view,
    int? surah,
    int? ayah,
    int? page,
    DateTime? updatedAt,
  }) => ReadingPositionRow(
    id: id ?? this.id,
    edition: edition ?? this.edition,
    view: view ?? this.view,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    page: page ?? this.page,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingPositionRow copyWithCompanion(ReadingPositionsCompanion data) {
    return ReadingPositionRow(
      id: data.id.present ? data.id.value : this.id,
      edition: data.edition.present ? data.edition.value : this.edition,
      view: data.view.present ? data.view.value : this.view,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      page: data.page.present ? data.page.value : this.page,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPositionRow(')
          ..write('id: $id, ')
          ..write('edition: $edition, ')
          ..write('view: $view, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('page: $page, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, edition, view, surah, ayah, page, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingPositionRow &&
          other.id == this.id &&
          other.edition == this.edition &&
          other.view == this.view &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.page == this.page &&
          other.updatedAt == this.updatedAt);
}

class ReadingPositionsCompanion extends UpdateCompanion<ReadingPositionRow> {
  final Value<int> id;
  final Value<String> edition;
  final Value<String> view;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<int> page;
  final Value<DateTime> updatedAt;
  const ReadingPositionsCompanion({
    this.id = const Value.absent(),
    this.edition = const Value.absent(),
    this.view = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.page = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingPositionsCompanion.insert({
    this.id = const Value.absent(),
    required String edition,
    required String view,
    required int surah,
    required int ayah,
    required int page,
    required DateTime updatedAt,
  }) : edition = Value(edition),
       view = Value(view),
       surah = Value(surah),
       ayah = Value(ayah),
       page = Value(page),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingPositionRow> custom({
    Expression<int>? id,
    Expression<String>? edition,
    Expression<String>? view,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<int>? page,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (edition != null) 'edition': edition,
      if (view != null) 'view': view,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (page != null) 'page': page,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingPositionsCompanion copyWith({
    Value<int>? id,
    Value<String>? edition,
    Value<String>? view,
    Value<int>? surah,
    Value<int>? ayah,
    Value<int>? page,
    Value<DateTime>? updatedAt,
  }) {
    return ReadingPositionsCompanion(
      id: id ?? this.id,
      edition: edition ?? this.edition,
      view: view ?? this.view,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      page: page ?? this.page,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (view.present) {
      map['view'] = Variable<String>(view.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPositionsCompanion(')
          ..write('id: $id, ')
          ..write('edition: $edition, ')
          ..write('view: $view, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('page: $page, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $KhatmasTable extends Khatmas with TableInfo<$KhatmasTable, KhatmaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  @override
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('page'),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyPortionMeta = const VerificationMeta(
    'dailyPortion',
  );
  @override
  late final GeneratedColumn<double> dailyPortion = GeneratedColumn<double>(
    'daily_portion',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<int> reminderTime = GeneratedColumn<int>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rebasedOnMeta = const VerificationMeta(
    'rebasedOn',
  );
  @override
  late final GeneratedColumn<String> rebasedOn = GeneratedColumn<String>(
    'rebased_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fullQuran'),
  );
  static const VerificationMeta _rangeStartMeta = const VerificationMeta(
    'rangeStart',
  );
  @override
  late final GeneratedColumn<int> rangeStart = GeneratedColumn<int>(
    'range_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rangeEndMeta = const VerificationMeta(
    'rangeEnd',
  );
  @override
  late final GeneratedColumn<int> rangeEnd = GeneratedColumn<int>(
    'range_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<int> startAt = GeneratedColumn<int>(
    'start_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pacingModeMeta = const VerificationMeta(
    'pacingMode',
  );
  @override
  late final GeneratedColumn<String> pacingMode = GeneratedColumn<String>(
    'pacing_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('endDate'),
  );
  static const VerificationMeta _scheduleModeMeta = const VerificationMeta(
    'scheduleMode',
  );
  @override
  late final GeneratedColumn<String> scheduleMode = GeneratedColumn<String>(
    'schedule_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('adaptive'),
  );
  static const VerificationMeta _dailyWeightMeta = const VerificationMeta(
    'dailyWeight',
  );
  @override
  late final GeneratedColumn<double> dailyWeight = GeneratedColumn<double>(
    'daily_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restWeekdaysMeta = const VerificationMeta(
    'restWeekdays',
  );
  @override
  late final GeneratedColumn<String> restWeekdays = GeneratedColumn<String>(
    'rest_weekdays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _countingModeMeta = const VerificationMeta(
    'countingMode',
  );
  @override
  late final GeneratedColumn<String> countingMode = GeneratedColumn<String>(
    'counting_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _autoRestartMeta = const VerificationMeta(
    'autoRestart',
  );
  @override
  late final GeneratedColumn<bool> autoRestart = GeneratedColumn<bool>(
    'auto_restart',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_restart" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _presetIdMeta = const VerificationMeta(
    'presetId',
  );
  @override
  late final GeneratedColumn<String> presetId = GeneratedColumn<String>(
    'preset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aheadChoiceMeta = const VerificationMeta(
    'aheadChoice',
  );
  @override
  late final GeneratedColumn<String> aheadChoice = GeneratedColumn<String>(
    'ahead_choice',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderKindsMeta = const VerificationMeta(
    'reminderKinds',
  );
  @override
  late final GeneratedColumn<String> reminderKinds = GeneratedColumn<String>(
    'reminder_kinds',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _recoveryMeta = const VerificationMeta(
    'recovery',
  );
  @override
  late final GeneratedColumn<String> recovery = GeneratedColumn<String>(
    'recovery',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    title,
    edition,
    unit,
    startDate,
    targetDate,
    dailyPortion,
    reminderTime,
    rebasedOn,
    completedAt,
    createdAt,
    kind,
    rangeStart,
    rangeEnd,
    startAt,
    pacingMode,
    scheduleMode,
    dailyWeight,
    restWeekdays,
    countingMode,
    isPrimary,
    status,
    autoRestart,
    presetId,
    aheadChoice,
    reminderKinds,
    recovery,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatma';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    } else if (isInserting) {
      context.missing(_editionMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    } else if (isInserting) {
      context.missing(_targetDateMeta);
    }
    if (data.containsKey('daily_portion')) {
      context.handle(
        _dailyPortionMeta,
        dailyPortion.isAcceptableOrUnknown(
          data['daily_portion']!,
          _dailyPortionMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('rebased_on')) {
      context.handle(
        _rebasedOnMeta,
        rebasedOn.isAcceptableOrUnknown(data['rebased_on']!, _rebasedOnMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('range_start')) {
      context.handle(
        _rangeStartMeta,
        rangeStart.isAcceptableOrUnknown(data['range_start']!, _rangeStartMeta),
      );
    }
    if (data.containsKey('range_end')) {
      context.handle(
        _rangeEndMeta,
        rangeEnd.isAcceptableOrUnknown(data['range_end']!, _rangeEndMeta),
      );
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    }
    if (data.containsKey('pacing_mode')) {
      context.handle(
        _pacingModeMeta,
        pacingMode.isAcceptableOrUnknown(data['pacing_mode']!, _pacingModeMeta),
      );
    }
    if (data.containsKey('schedule_mode')) {
      context.handle(
        _scheduleModeMeta,
        scheduleMode.isAcceptableOrUnknown(
          data['schedule_mode']!,
          _scheduleModeMeta,
        ),
      );
    }
    if (data.containsKey('daily_weight')) {
      context.handle(
        _dailyWeightMeta,
        dailyWeight.isAcceptableOrUnknown(
          data['daily_weight']!,
          _dailyWeightMeta,
        ),
      );
    }
    if (data.containsKey('rest_weekdays')) {
      context.handle(
        _restWeekdaysMeta,
        restWeekdays.isAcceptableOrUnknown(
          data['rest_weekdays']!,
          _restWeekdaysMeta,
        ),
      );
    }
    if (data.containsKey('counting_mode')) {
      context.handle(
        _countingModeMeta,
        countingMode.isAcceptableOrUnknown(
          data['counting_mode']!,
          _countingModeMeta,
        ),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('auto_restart')) {
      context.handle(
        _autoRestartMeta,
        autoRestart.isAcceptableOrUnknown(
          data['auto_restart']!,
          _autoRestartMeta,
        ),
      );
    }
    if (data.containsKey('preset_id')) {
      context.handle(
        _presetIdMeta,
        presetId.isAcceptableOrUnknown(data['preset_id']!, _presetIdMeta),
      );
    }
    if (data.containsKey('ahead_choice')) {
      context.handle(
        _aheadChoiceMeta,
        aheadChoice.isAcceptableOrUnknown(
          data['ahead_choice']!,
          _aheadChoiceMeta,
        ),
      );
    }
    if (data.containsKey('reminder_kinds')) {
      context.handle(
        _reminderKindsMeta,
        reminderKinds.isAcceptableOrUnknown(
          data['reminder_kinds']!,
          _reminderKindsMeta,
        ),
      );
    }
    if (data.containsKey('recovery')) {
      context.handle(
        _recoveryMeta,
        recovery.isAcceptableOrUnknown(data['recovery']!, _recoveryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmaRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      )!,
      dailyPortion: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_portion'],
      ),
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_time'],
      ),
      rebasedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rebased_on'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      rangeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_start'],
      ),
      rangeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_end'],
      ),
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at'],
      ),
      pacingMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pacing_mode'],
      )!,
      scheduleMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_mode'],
      )!,
      dailyWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_weight'],
      ),
      restWeekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rest_weekdays'],
      )!,
      countingMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counting_mode'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      autoRestart: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_restart'],
      )!,
      presetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset_id'],
      ),
      aheadChoice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ahead_choice'],
      ),
      reminderKinds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_kinds'],
      )!,
      recovery: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery'],
      ),
    );
  }

  @override
  $KhatmasTable createAlias(String alias) {
    return $KhatmasTable(attachedDatabase, alias);
  }
}

class KhatmaRow extends DataClass implements Insertable<KhatmaRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String title;

  /// The edition whose pages the plan counts (`MushafEdition.name`).
  final String edition;

  /// `page`, `juz` or `hizb`: what a day's portion is made of.
  final String unit;
  final String startDate;
  final String targetDate;

  /// Units a day, when the plan was made from a daily amount; null when it
  /// was made from an end date.
  final double? dailyPortion;

  /// Daily reminder, minutes after midnight; null for none.
  final int? reminderTime;

  /// The day the rest was spread again over the remaining days (catch-up).
  /// Since v5 the day the plan's pace is counted from.
  final String? rebasedOn;
  final DateTime? completedAt;
  final DateTime createdAt;

  /// `fullQuran`, `partial`, `dailyWird` or `custom`.
  final String kind;

  /// The verses of the khatma (`ayah.id`), and where reading starts.
  final int? rangeStart;
  final int? rangeEnd;
  final int? startAt;

  /// `duration`, `endDate`, `dailyAmount` or `openEnded`.
  final String pacingMode;

  /// `adaptive` or `fixed`.
  final String scheduleMode;

  /// The planned amount a day, in Madina pages (verse weights).
  final double? dailyWeight;

  /// Rest weekdays (`DateTime.weekday`, 1 = Monday), comma separated:
  /// `5` for Friday.
  final String restWeekdays;

  /// `auto`, `ask` or `manual`.
  final String countingMode;
  final bool isPrimary;

  /// `active`, `paused`, `completed` or `cancelled`. Replaces reading it
  /// from [completedAt] and `deletedAt`, which are still written.
  final String status;
  final bool autoRestart;

  /// The preset it was made from (`ramadan_30`…).
  final String? presetId;

  /// The answer to «finish early, or a lighter portion?»: null (not asked
  /// yet), `finishEarly` or `lighter`.
  final String? aheadChoice;

  /// Notification kinds on for this khatma, comma separated.
  final String reminderKinds;

  /// A catch-up the reader chose (JSON), or null.
  final String? recovery;
  const KhatmaRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.title,
    required this.edition,
    required this.unit,
    required this.startDate,
    required this.targetDate,
    this.dailyPortion,
    this.reminderTime,
    this.rebasedOn,
    this.completedAt,
    required this.createdAt,
    required this.kind,
    this.rangeStart,
    this.rangeEnd,
    this.startAt,
    required this.pacingMode,
    required this.scheduleMode,
    this.dailyWeight,
    required this.restWeekdays,
    required this.countingMode,
    required this.isPrimary,
    required this.status,
    required this.autoRestart,
    this.presetId,
    this.aheadChoice,
    required this.reminderKinds,
    this.recovery,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['edition'] = Variable<String>(edition);
    map['unit'] = Variable<String>(unit);
    map['start_date'] = Variable<String>(startDate);
    map['target_date'] = Variable<String>(targetDate);
    if (!nullToAbsent || dailyPortion != null) {
      map['daily_portion'] = Variable<double>(dailyPortion);
    }
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<int>(reminderTime);
    }
    if (!nullToAbsent || rebasedOn != null) {
      map['rebased_on'] = Variable<String>(rebasedOn);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || rangeStart != null) {
      map['range_start'] = Variable<int>(rangeStart);
    }
    if (!nullToAbsent || rangeEnd != null) {
      map['range_end'] = Variable<int>(rangeEnd);
    }
    if (!nullToAbsent || startAt != null) {
      map['start_at'] = Variable<int>(startAt);
    }
    map['pacing_mode'] = Variable<String>(pacingMode);
    map['schedule_mode'] = Variable<String>(scheduleMode);
    if (!nullToAbsent || dailyWeight != null) {
      map['daily_weight'] = Variable<double>(dailyWeight);
    }
    map['rest_weekdays'] = Variable<String>(restWeekdays);
    map['counting_mode'] = Variable<String>(countingMode);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['status'] = Variable<String>(status);
    map['auto_restart'] = Variable<bool>(autoRestart);
    if (!nullToAbsent || presetId != null) {
      map['preset_id'] = Variable<String>(presetId);
    }
    if (!nullToAbsent || aheadChoice != null) {
      map['ahead_choice'] = Variable<String>(aheadChoice);
    }
    map['reminder_kinds'] = Variable<String>(reminderKinds);
    if (!nullToAbsent || recovery != null) {
      map['recovery'] = Variable<String>(recovery);
    }
    return map;
  }

  KhatmasCompanion toCompanion(bool nullToAbsent) {
    return KhatmasCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      title: Value(title),
      edition: Value(edition),
      unit: Value(unit),
      startDate: Value(startDate),
      targetDate: Value(targetDate),
      dailyPortion: dailyPortion == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyPortion),
      reminderTime: reminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTime),
      rebasedOn: rebasedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(rebasedOn),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
      kind: Value(kind),
      rangeStart: rangeStart == null && nullToAbsent
          ? const Value.absent()
          : Value(rangeStart),
      rangeEnd: rangeEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(rangeEnd),
      startAt: startAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startAt),
      pacingMode: Value(pacingMode),
      scheduleMode: Value(scheduleMode),
      dailyWeight: dailyWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyWeight),
      restWeekdays: Value(restWeekdays),
      countingMode: Value(countingMode),
      isPrimary: Value(isPrimary),
      status: Value(status),
      autoRestart: Value(autoRestart),
      presetId: presetId == null && nullToAbsent
          ? const Value.absent()
          : Value(presetId),
      aheadChoice: aheadChoice == null && nullToAbsent
          ? const Value.absent()
          : Value(aheadChoice),
      reminderKinds: Value(reminderKinds),
      recovery: recovery == null && nullToAbsent
          ? const Value.absent()
          : Value(recovery),
    );
  }

  factory KhatmaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmaRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      edition: serializer.fromJson<String>(json['edition']),
      unit: serializer.fromJson<String>(json['unit']),
      startDate: serializer.fromJson<String>(json['startDate']),
      targetDate: serializer.fromJson<String>(json['targetDate']),
      dailyPortion: serializer.fromJson<double?>(json['dailyPortion']),
      reminderTime: serializer.fromJson<int?>(json['reminderTime']),
      rebasedOn: serializer.fromJson<String?>(json['rebasedOn']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      kind: serializer.fromJson<String>(json['kind']),
      rangeStart: serializer.fromJson<int?>(json['rangeStart']),
      rangeEnd: serializer.fromJson<int?>(json['rangeEnd']),
      startAt: serializer.fromJson<int?>(json['startAt']),
      pacingMode: serializer.fromJson<String>(json['pacingMode']),
      scheduleMode: serializer.fromJson<String>(json['scheduleMode']),
      dailyWeight: serializer.fromJson<double?>(json['dailyWeight']),
      restWeekdays: serializer.fromJson<String>(json['restWeekdays']),
      countingMode: serializer.fromJson<String>(json['countingMode']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      status: serializer.fromJson<String>(json['status']),
      autoRestart: serializer.fromJson<bool>(json['autoRestart']),
      presetId: serializer.fromJson<String?>(json['presetId']),
      aheadChoice: serializer.fromJson<String?>(json['aheadChoice']),
      reminderKinds: serializer.fromJson<String>(json['reminderKinds']),
      recovery: serializer.fromJson<String?>(json['recovery']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'edition': serializer.toJson<String>(edition),
      'unit': serializer.toJson<String>(unit),
      'startDate': serializer.toJson<String>(startDate),
      'targetDate': serializer.toJson<String>(targetDate),
      'dailyPortion': serializer.toJson<double?>(dailyPortion),
      'reminderTime': serializer.toJson<int?>(reminderTime),
      'rebasedOn': serializer.toJson<String?>(rebasedOn),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'kind': serializer.toJson<String>(kind),
      'rangeStart': serializer.toJson<int?>(rangeStart),
      'rangeEnd': serializer.toJson<int?>(rangeEnd),
      'startAt': serializer.toJson<int?>(startAt),
      'pacingMode': serializer.toJson<String>(pacingMode),
      'scheduleMode': serializer.toJson<String>(scheduleMode),
      'dailyWeight': serializer.toJson<double?>(dailyWeight),
      'restWeekdays': serializer.toJson<String>(restWeekdays),
      'countingMode': serializer.toJson<String>(countingMode),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'status': serializer.toJson<String>(status),
      'autoRestart': serializer.toJson<bool>(autoRestart),
      'presetId': serializer.toJson<String?>(presetId),
      'aheadChoice': serializer.toJson<String?>(aheadChoice),
      'reminderKinds': serializer.toJson<String>(reminderKinds),
      'recovery': serializer.toJson<String?>(recovery),
    };
  }

  KhatmaRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? title,
    String? edition,
    String? unit,
    String? startDate,
    String? targetDate,
    Value<double?> dailyPortion = const Value.absent(),
    Value<int?> reminderTime = const Value.absent(),
    Value<String?> rebasedOn = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? createdAt,
    String? kind,
    Value<int?> rangeStart = const Value.absent(),
    Value<int?> rangeEnd = const Value.absent(),
    Value<int?> startAt = const Value.absent(),
    String? pacingMode,
    String? scheduleMode,
    Value<double?> dailyWeight = const Value.absent(),
    String? restWeekdays,
    String? countingMode,
    bool? isPrimary,
    String? status,
    bool? autoRestart,
    Value<String?> presetId = const Value.absent(),
    Value<String?> aheadChoice = const Value.absent(),
    String? reminderKinds,
    Value<String?> recovery = const Value.absent(),
  }) => KhatmaRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    title: title ?? this.title,
    edition: edition ?? this.edition,
    unit: unit ?? this.unit,
    startDate: startDate ?? this.startDate,
    targetDate: targetDate ?? this.targetDate,
    dailyPortion: dailyPortion.present ? dailyPortion.value : this.dailyPortion,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    rebasedOn: rebasedOn.present ? rebasedOn.value : this.rebasedOn,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
    kind: kind ?? this.kind,
    rangeStart: rangeStart.present ? rangeStart.value : this.rangeStart,
    rangeEnd: rangeEnd.present ? rangeEnd.value : this.rangeEnd,
    startAt: startAt.present ? startAt.value : this.startAt,
    pacingMode: pacingMode ?? this.pacingMode,
    scheduleMode: scheduleMode ?? this.scheduleMode,
    dailyWeight: dailyWeight.present ? dailyWeight.value : this.dailyWeight,
    restWeekdays: restWeekdays ?? this.restWeekdays,
    countingMode: countingMode ?? this.countingMode,
    isPrimary: isPrimary ?? this.isPrimary,
    status: status ?? this.status,
    autoRestart: autoRestart ?? this.autoRestart,
    presetId: presetId.present ? presetId.value : this.presetId,
    aheadChoice: aheadChoice.present ? aheadChoice.value : this.aheadChoice,
    reminderKinds: reminderKinds ?? this.reminderKinds,
    recovery: recovery.present ? recovery.value : this.recovery,
  );
  KhatmaRow copyWithCompanion(KhatmasCompanion data) {
    return KhatmaRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      edition: data.edition.present ? data.edition.value : this.edition,
      unit: data.unit.present ? data.unit.value : this.unit,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      dailyPortion: data.dailyPortion.present
          ? data.dailyPortion.value
          : this.dailyPortion,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      rebasedOn: data.rebasedOn.present ? data.rebasedOn.value : this.rebasedOn,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      rangeStart: data.rangeStart.present
          ? data.rangeStart.value
          : this.rangeStart,
      rangeEnd: data.rangeEnd.present ? data.rangeEnd.value : this.rangeEnd,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      pacingMode: data.pacingMode.present
          ? data.pacingMode.value
          : this.pacingMode,
      scheduleMode: data.scheduleMode.present
          ? data.scheduleMode.value
          : this.scheduleMode,
      dailyWeight: data.dailyWeight.present
          ? data.dailyWeight.value
          : this.dailyWeight,
      restWeekdays: data.restWeekdays.present
          ? data.restWeekdays.value
          : this.restWeekdays,
      countingMode: data.countingMode.present
          ? data.countingMode.value
          : this.countingMode,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      status: data.status.present ? data.status.value : this.status,
      autoRestart: data.autoRestart.present
          ? data.autoRestart.value
          : this.autoRestart,
      presetId: data.presetId.present ? data.presetId.value : this.presetId,
      aheadChoice: data.aheadChoice.present
          ? data.aheadChoice.value
          : this.aheadChoice,
      reminderKinds: data.reminderKinds.present
          ? data.reminderKinds.value
          : this.reminderKinds,
      recovery: data.recovery.present ? data.recovery.value : this.recovery,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('edition: $edition, ')
          ..write('unit: $unit, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('dailyPortion: $dailyPortion, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('rebasedOn: $rebasedOn, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('kind: $kind, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('startAt: $startAt, ')
          ..write('pacingMode: $pacingMode, ')
          ..write('scheduleMode: $scheduleMode, ')
          ..write('dailyWeight: $dailyWeight, ')
          ..write('restWeekdays: $restWeekdays, ')
          ..write('countingMode: $countingMode, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('status: $status, ')
          ..write('autoRestart: $autoRestart, ')
          ..write('presetId: $presetId, ')
          ..write('aheadChoice: $aheadChoice, ')
          ..write('reminderKinds: $reminderKinds, ')
          ..write('recovery: $recovery')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    uuid,
    updatedAt,
    deletedAt,
    id,
    title,
    edition,
    unit,
    startDate,
    targetDate,
    dailyPortion,
    reminderTime,
    rebasedOn,
    completedAt,
    createdAt,
    kind,
    rangeStart,
    rangeEnd,
    startAt,
    pacingMode,
    scheduleMode,
    dailyWeight,
    restWeekdays,
    countingMode,
    isPrimary,
    status,
    autoRestart,
    presetId,
    aheadChoice,
    reminderKinds,
    recovery,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmaRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.title == this.title &&
          other.edition == this.edition &&
          other.unit == this.unit &&
          other.startDate == this.startDate &&
          other.targetDate == this.targetDate &&
          other.dailyPortion == this.dailyPortion &&
          other.reminderTime == this.reminderTime &&
          other.rebasedOn == this.rebasedOn &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt &&
          other.kind == this.kind &&
          other.rangeStart == this.rangeStart &&
          other.rangeEnd == this.rangeEnd &&
          other.startAt == this.startAt &&
          other.pacingMode == this.pacingMode &&
          other.scheduleMode == this.scheduleMode &&
          other.dailyWeight == this.dailyWeight &&
          other.restWeekdays == this.restWeekdays &&
          other.countingMode == this.countingMode &&
          other.isPrimary == this.isPrimary &&
          other.status == this.status &&
          other.autoRestart == this.autoRestart &&
          other.presetId == this.presetId &&
          other.aheadChoice == this.aheadChoice &&
          other.reminderKinds == this.reminderKinds &&
          other.recovery == this.recovery);
}

class KhatmasCompanion extends UpdateCompanion<KhatmaRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> title;
  final Value<String> edition;
  final Value<String> unit;
  final Value<String> startDate;
  final Value<String> targetDate;
  final Value<double?> dailyPortion;
  final Value<int?> reminderTime;
  final Value<String?> rebasedOn;
  final Value<DateTime?> completedAt;
  final Value<DateTime> createdAt;
  final Value<String> kind;
  final Value<int?> rangeStart;
  final Value<int?> rangeEnd;
  final Value<int?> startAt;
  final Value<String> pacingMode;
  final Value<String> scheduleMode;
  final Value<double?> dailyWeight;
  final Value<String> restWeekdays;
  final Value<String> countingMode;
  final Value<bool> isPrimary;
  final Value<String> status;
  final Value<bool> autoRestart;
  final Value<String?> presetId;
  final Value<String?> aheadChoice;
  final Value<String> reminderKinds;
  final Value<String?> recovery;
  const KhatmasCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.edition = const Value.absent(),
    this.unit = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.dailyPortion = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.rebasedOn = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.startAt = const Value.absent(),
    this.pacingMode = const Value.absent(),
    this.scheduleMode = const Value.absent(),
    this.dailyWeight = const Value.absent(),
    this.restWeekdays = const Value.absent(),
    this.countingMode = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.status = const Value.absent(),
    this.autoRestart = const Value.absent(),
    this.presetId = const Value.absent(),
    this.aheadChoice = const Value.absent(),
    this.reminderKinds = const Value.absent(),
    this.recovery = const Value.absent(),
  });
  KhatmasCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String title,
    required String edition,
    this.unit = const Value.absent(),
    required String startDate,
    required String targetDate,
    this.dailyPortion = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.rebasedOn = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.startAt = const Value.absent(),
    this.pacingMode = const Value.absent(),
    this.scheduleMode = const Value.absent(),
    this.dailyWeight = const Value.absent(),
    this.restWeekdays = const Value.absent(),
    this.countingMode = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.status = const Value.absent(),
    this.autoRestart = const Value.absent(),
    this.presetId = const Value.absent(),
    this.aheadChoice = const Value.absent(),
    this.reminderKinds = const Value.absent(),
    this.recovery = const Value.absent(),
  }) : title = Value(title),
       edition = Value(edition),
       startDate = Value(startDate),
       targetDate = Value(targetDate);
  static Insertable<KhatmaRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? edition,
    Expression<String>? unit,
    Expression<String>? startDate,
    Expression<String>? targetDate,
    Expression<double>? dailyPortion,
    Expression<int>? reminderTime,
    Expression<String>? rebasedOn,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? kind,
    Expression<int>? rangeStart,
    Expression<int>? rangeEnd,
    Expression<int>? startAt,
    Expression<String>? pacingMode,
    Expression<String>? scheduleMode,
    Expression<double>? dailyWeight,
    Expression<String>? restWeekdays,
    Expression<String>? countingMode,
    Expression<bool>? isPrimary,
    Expression<String>? status,
    Expression<bool>? autoRestart,
    Expression<String>? presetId,
    Expression<String>? aheadChoice,
    Expression<String>? reminderKinds,
    Expression<String>? recovery,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (edition != null) 'edition': edition,
      if (unit != null) 'unit': unit,
      if (startDate != null) 'start_date': startDate,
      if (targetDate != null) 'target_date': targetDate,
      if (dailyPortion != null) 'daily_portion': dailyPortion,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (rebasedOn != null) 'rebased_on': rebasedOn,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (kind != null) 'kind': kind,
      if (rangeStart != null) 'range_start': rangeStart,
      if (rangeEnd != null) 'range_end': rangeEnd,
      if (startAt != null) 'start_at': startAt,
      if (pacingMode != null) 'pacing_mode': pacingMode,
      if (scheduleMode != null) 'schedule_mode': scheduleMode,
      if (dailyWeight != null) 'daily_weight': dailyWeight,
      if (restWeekdays != null) 'rest_weekdays': restWeekdays,
      if (countingMode != null) 'counting_mode': countingMode,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (status != null) 'status': status,
      if (autoRestart != null) 'auto_restart': autoRestart,
      if (presetId != null) 'preset_id': presetId,
      if (aheadChoice != null) 'ahead_choice': aheadChoice,
      if (reminderKinds != null) 'reminder_kinds': reminderKinds,
      if (recovery != null) 'recovery': recovery,
    });
  }

  KhatmasCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? title,
    Value<String>? edition,
    Value<String>? unit,
    Value<String>? startDate,
    Value<String>? targetDate,
    Value<double?>? dailyPortion,
    Value<int?>? reminderTime,
    Value<String?>? rebasedOn,
    Value<DateTime?>? completedAt,
    Value<DateTime>? createdAt,
    Value<String>? kind,
    Value<int?>? rangeStart,
    Value<int?>? rangeEnd,
    Value<int?>? startAt,
    Value<String>? pacingMode,
    Value<String>? scheduleMode,
    Value<double?>? dailyWeight,
    Value<String>? restWeekdays,
    Value<String>? countingMode,
    Value<bool>? isPrimary,
    Value<String>? status,
    Value<bool>? autoRestart,
    Value<String?>? presetId,
    Value<String?>? aheadChoice,
    Value<String>? reminderKinds,
    Value<String?>? recovery,
  }) {
    return KhatmasCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      title: title ?? this.title,
      edition: edition ?? this.edition,
      unit: unit ?? this.unit,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      dailyPortion: dailyPortion ?? this.dailyPortion,
      reminderTime: reminderTime ?? this.reminderTime,
      rebasedOn: rebasedOn ?? this.rebasedOn,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      kind: kind ?? this.kind,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      startAt: startAt ?? this.startAt,
      pacingMode: pacingMode ?? this.pacingMode,
      scheduleMode: scheduleMode ?? this.scheduleMode,
      dailyWeight: dailyWeight ?? this.dailyWeight,
      restWeekdays: restWeekdays ?? this.restWeekdays,
      countingMode: countingMode ?? this.countingMode,
      isPrimary: isPrimary ?? this.isPrimary,
      status: status ?? this.status,
      autoRestart: autoRestart ?? this.autoRestart,
      presetId: presetId ?? this.presetId,
      aheadChoice: aheadChoice ?? this.aheadChoice,
      reminderKinds: reminderKinds ?? this.reminderKinds,
      recovery: recovery ?? this.recovery,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (dailyPortion.present) {
      map['daily_portion'] = Variable<double>(dailyPortion.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<int>(reminderTime.value);
    }
    if (rebasedOn.present) {
      map['rebased_on'] = Variable<String>(rebasedOn.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rangeStart.present) {
      map['range_start'] = Variable<int>(rangeStart.value);
    }
    if (rangeEnd.present) {
      map['range_end'] = Variable<int>(rangeEnd.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<int>(startAt.value);
    }
    if (pacingMode.present) {
      map['pacing_mode'] = Variable<String>(pacingMode.value);
    }
    if (scheduleMode.present) {
      map['schedule_mode'] = Variable<String>(scheduleMode.value);
    }
    if (dailyWeight.present) {
      map['daily_weight'] = Variable<double>(dailyWeight.value);
    }
    if (restWeekdays.present) {
      map['rest_weekdays'] = Variable<String>(restWeekdays.value);
    }
    if (countingMode.present) {
      map['counting_mode'] = Variable<String>(countingMode.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (autoRestart.present) {
      map['auto_restart'] = Variable<bool>(autoRestart.value);
    }
    if (presetId.present) {
      map['preset_id'] = Variable<String>(presetId.value);
    }
    if (aheadChoice.present) {
      map['ahead_choice'] = Variable<String>(aheadChoice.value);
    }
    if (reminderKinds.present) {
      map['reminder_kinds'] = Variable<String>(reminderKinds.value);
    }
    if (recovery.present) {
      map['recovery'] = Variable<String>(recovery.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmasCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('edition: $edition, ')
          ..write('unit: $unit, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('dailyPortion: $dailyPortion, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('rebasedOn: $rebasedOn, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('kind: $kind, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('startAt: $startAt, ')
          ..write('pacingMode: $pacingMode, ')
          ..write('scheduleMode: $scheduleMode, ')
          ..write('dailyWeight: $dailyWeight, ')
          ..write('restWeekdays: $restWeekdays, ')
          ..write('countingMode: $countingMode, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('status: $status, ')
          ..write('autoRestart: $autoRestart, ')
          ..write('presetId: $presetId, ')
          ..write('aheadChoice: $aheadChoice, ')
          ..write('reminderKinds: $reminderKinds, ')
          ..write('recovery: $recovery')
          ..write(')'))
        .toString();
  }
}

class $KhatmaLogsTable extends KhatmaLogs
    with TableInfo<$KhatmaLogsTable, KhatmaLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmaLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _khatmaUuidMeta = const VerificationMeta(
    'khatmaUuid',
  );
  @override
  late final GeneratedColumn<String> khatmaUuid = GeneratedColumn<String>(
    'khatma_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromPageMeta = const VerificationMeta(
    'fromPage',
  );
  @override
  late final GeneratedColumn<int> fromPage = GeneratedColumn<int>(
    'from_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toPageMeta = const VerificationMeta('toPage');
  @override
  late final GeneratedColumn<int> toPage = GeneratedColumn<int>(
    'to_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    khatmaUuid,
    date,
    fromPage,
    toPage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatma_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmaLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('khatma_uuid')) {
      context.handle(
        _khatmaUuidMeta,
        khatmaUuid.isAcceptableOrUnknown(data['khatma_uuid']!, _khatmaUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmaUuidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('from_page')) {
      context.handle(
        _fromPageMeta,
        fromPage.isAcceptableOrUnknown(data['from_page']!, _fromPageMeta),
      );
    } else if (isInserting) {
      context.missing(_fromPageMeta);
    }
    if (data.containsKey('to_page')) {
      context.handle(
        _toPageMeta,
        toPage.isAcceptableOrUnknown(data['to_page']!, _toPageMeta),
      );
    } else if (isInserting) {
      context.missing(_toPageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmaLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmaLogRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      khatmaUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}khatma_uuid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      fromPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_page'],
      )!,
      toPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_page'],
      )!,
    );
  }

  @override
  $KhatmaLogsTable createAlias(String alias) {
    return $KhatmaLogsTable(attachedDatabase, alias);
  }
}

class KhatmaLogRow extends DataClass implements Insertable<KhatmaLogRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;

  /// The khatma's uuid (row ids differ between devices).
  final String khatmaUuid;
  final String date;
  final int fromPage;
  final int toPage;
  const KhatmaLogRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.khatmaUuid,
    required this.date,
    required this.fromPage,
    required this.toPage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['khatma_uuid'] = Variable<String>(khatmaUuid);
    map['date'] = Variable<String>(date);
    map['from_page'] = Variable<int>(fromPage);
    map['to_page'] = Variable<int>(toPage);
    return map;
  }

  KhatmaLogsCompanion toCompanion(bool nullToAbsent) {
    return KhatmaLogsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      khatmaUuid: Value(khatmaUuid),
      date: Value(date),
      fromPage: Value(fromPage),
      toPage: Value(toPage),
    );
  }

  factory KhatmaLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmaLogRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      khatmaUuid: serializer.fromJson<String>(json['khatmaUuid']),
      date: serializer.fromJson<String>(json['date']),
      fromPage: serializer.fromJson<int>(json['fromPage']),
      toPage: serializer.fromJson<int>(json['toPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'khatmaUuid': serializer.toJson<String>(khatmaUuid),
      'date': serializer.toJson<String>(date),
      'fromPage': serializer.toJson<int>(fromPage),
      'toPage': serializer.toJson<int>(toPage),
    };
  }

  KhatmaLogRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? khatmaUuid,
    String? date,
    int? fromPage,
    int? toPage,
  }) => KhatmaLogRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    khatmaUuid: khatmaUuid ?? this.khatmaUuid,
    date: date ?? this.date,
    fromPage: fromPage ?? this.fromPage,
    toPage: toPage ?? this.toPage,
  );
  KhatmaLogRow copyWithCompanion(KhatmaLogsCompanion data) {
    return KhatmaLogRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      khatmaUuid: data.khatmaUuid.present
          ? data.khatmaUuid.value
          : this.khatmaUuid,
      date: data.date.present ? data.date.value : this.date,
      fromPage: data.fromPage.present ? data.fromPage.value : this.fromPage,
      toPage: data.toPage.present ? data.toPage.value : this.toPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaLogRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('date: $date, ')
          ..write('fromPage: $fromPage, ')
          ..write('toPage: $toPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    khatmaUuid,
    date,
    fromPage,
    toPage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmaLogRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.khatmaUuid == this.khatmaUuid &&
          other.date == this.date &&
          other.fromPage == this.fromPage &&
          other.toPage == this.toPage);
}

class KhatmaLogsCompanion extends UpdateCompanion<KhatmaLogRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> khatmaUuid;
  final Value<String> date;
  final Value<int> fromPage;
  final Value<int> toPage;
  const KhatmaLogsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.khatmaUuid = const Value.absent(),
    this.date = const Value.absent(),
    this.fromPage = const Value.absent(),
    this.toPage = const Value.absent(),
  });
  KhatmaLogsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String khatmaUuid,
    required String date,
    required int fromPage,
    required int toPage,
  }) : khatmaUuid = Value(khatmaUuid),
       date = Value(date),
       fromPage = Value(fromPage),
       toPage = Value(toPage);
  static Insertable<KhatmaLogRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? khatmaUuid,
    Expression<String>? date,
    Expression<int>? fromPage,
    Expression<int>? toPage,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (khatmaUuid != null) 'khatma_uuid': khatmaUuid,
      if (date != null) 'date': date,
      if (fromPage != null) 'from_page': fromPage,
      if (toPage != null) 'to_page': toPage,
    });
  }

  KhatmaLogsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? khatmaUuid,
    Value<String>? date,
    Value<int>? fromPage,
    Value<int>? toPage,
  }) {
    return KhatmaLogsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      khatmaUuid: khatmaUuid ?? this.khatmaUuid,
      date: date ?? this.date,
      fromPage: fromPage ?? this.fromPage,
      toPage: toPage ?? this.toPage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (khatmaUuid.present) {
      map['khatma_uuid'] = Variable<String>(khatmaUuid.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (fromPage.present) {
      map['from_page'] = Variable<int>(fromPage.value);
    }
    if (toPage.present) {
      map['to_page'] = Variable<int>(toPage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaLogsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('date: $date, ')
          ..write('fromPage: $fromPage, ')
          ..write('toPage: $toPage')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionsTable extends ReadingSessions
    with TableInfo<$ReadingSessionsTable, ReadingSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesMeta = const VerificationMeta('pages');
  @override
  late final GeneratedColumn<int> pages = GeneratedColumn<int>(
    'pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('page'),
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  @override
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reader'),
  );
  static const VerificationMeta _entryPointMeta = const VerificationMeta(
    'entryPoint',
  );
  @override
  late final GeneratedColumn<String> entryPoint = GeneratedColumn<String>(
    'entry_point',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _activeSecondsMeta = const VerificationMeta(
    'activeSeconds',
  );
  @override
  late final GeneratedColumn<int> activeSeconds = GeneratedColumn<int>(
    'active_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rangesMeta = const VerificationMeta('ranges');
  @override
  late final GeneratedColumn<String> ranges = GeneratedColumn<String>(
    'ranges',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    startedAt,
    endedAt,
    pages,
    mode,
    edition,
    source,
    entryPoint,
    activeSeconds,
    ranges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('pages')) {
      context.handle(
        _pagesMeta,
        pages.isAcceptableOrUnknown(data['pages']!, _pagesMeta),
      );
    } else if (isInserting) {
      context.missing(_pagesMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('entry_point')) {
      context.handle(
        _entryPointMeta,
        entryPoint.isAcceptableOrUnknown(data['entry_point']!, _entryPointMeta),
      );
    }
    if (data.containsKey('active_seconds')) {
      context.handle(
        _activeSecondsMeta,
        activeSeconds.isAcceptableOrUnknown(
          data['active_seconds']!,
          _activeSecondsMeta,
        ),
      );
    }
    if (data.containsKey('ranges')) {
      context.handle(
        _rangesMeta,
        ranges.isAcceptableOrUnknown(data['ranges']!, _rangesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSessionRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      )!,
      pages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      entryPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_point'],
      )!,
      activeSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_seconds'],
      ),
      ranges: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ranges'],
      )!,
    );
  }

  @override
  $ReadingSessionsTable createAlias(String alias) {
    return $ReadingSessionsTable(attachedDatabase, alias);
  }
}

class ReadingSessionRow extends DataClass
    implements Insertable<ReadingSessionRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Pages that stayed on screen long enough to count as read.
  final int pages;

  /// How it was read: `page` (the page view), `scroll` (auto-scroll),
  /// `verse` («آية آية») or `continuous`.
  final String mode;
  final String? edition;

  /// `reader`, `audio` or `manual`.
  final String source;

  /// Where the reading was opened from (`EntryPoint.name`).
  final String entryPoint;

  /// Time spent reading, idle stretches left out.
  final int? activeSeconds;

  /// The verses read (JSON runs of `ayah.id`).
  final String ranges;
  const ReadingSessionRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.pages,
    required this.mode,
    this.edition,
    required this.source,
    required this.entryPoint,
    this.activeSeconds,
    required this.ranges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['ended_at'] = Variable<DateTime>(endedAt);
    map['pages'] = Variable<int>(pages);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || edition != null) {
      map['edition'] = Variable<String>(edition);
    }
    map['source'] = Variable<String>(source);
    map['entry_point'] = Variable<String>(entryPoint);
    if (!nullToAbsent || activeSeconds != null) {
      map['active_seconds'] = Variable<int>(activeSeconds);
    }
    map['ranges'] = Variable<String>(ranges);
    return map;
  }

  ReadingSessionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingSessionsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      pages: Value(pages),
      mode: Value(mode),
      edition: edition == null && nullToAbsent
          ? const Value.absent()
          : Value(edition),
      source: Value(source),
      entryPoint: Value(entryPoint),
      activeSeconds: activeSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(activeSeconds),
      ranges: Value(ranges),
    );
  }

  factory ReadingSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSessionRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
      pages: serializer.fromJson<int>(json['pages']),
      mode: serializer.fromJson<String>(json['mode']),
      edition: serializer.fromJson<String?>(json['edition']),
      source: serializer.fromJson<String>(json['source']),
      entryPoint: serializer.fromJson<String>(json['entryPoint']),
      activeSeconds: serializer.fromJson<int?>(json['activeSeconds']),
      ranges: serializer.fromJson<String>(json['ranges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime>(endedAt),
      'pages': serializer.toJson<int>(pages),
      'mode': serializer.toJson<String>(mode),
      'edition': serializer.toJson<String?>(edition),
      'source': serializer.toJson<String>(source),
      'entryPoint': serializer.toJson<String>(entryPoint),
      'activeSeconds': serializer.toJson<int?>(activeSeconds),
      'ranges': serializer.toJson<String>(ranges),
    };
  }

  ReadingSessionRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    DateTime? startedAt,
    DateTime? endedAt,
    int? pages,
    String? mode,
    Value<String?> edition = const Value.absent(),
    String? source,
    String? entryPoint,
    Value<int?> activeSeconds = const Value.absent(),
    String? ranges,
  }) => ReadingSessionRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    pages: pages ?? this.pages,
    mode: mode ?? this.mode,
    edition: edition.present ? edition.value : this.edition,
    source: source ?? this.source,
    entryPoint: entryPoint ?? this.entryPoint,
    activeSeconds: activeSeconds.present
        ? activeSeconds.value
        : this.activeSeconds,
    ranges: ranges ?? this.ranges,
  );
  ReadingSessionRow copyWithCompanion(ReadingSessionsCompanion data) {
    return ReadingSessionRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      pages: data.pages.present ? data.pages.value : this.pages,
      mode: data.mode.present ? data.mode.value : this.mode,
      edition: data.edition.present ? data.edition.value : this.edition,
      source: data.source.present ? data.source.value : this.source,
      entryPoint: data.entryPoint.present
          ? data.entryPoint.value
          : this.entryPoint,
      activeSeconds: data.activeSeconds.present
          ? data.activeSeconds.value
          : this.activeSeconds,
      ranges: data.ranges.present ? data.ranges.value : this.ranges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('pages: $pages, ')
          ..write('mode: $mode, ')
          ..write('edition: $edition, ')
          ..write('source: $source, ')
          ..write('entryPoint: $entryPoint, ')
          ..write('activeSeconds: $activeSeconds, ')
          ..write('ranges: $ranges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    startedAt,
    endedAt,
    pages,
    mode,
    edition,
    source,
    entryPoint,
    activeSeconds,
    ranges,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSessionRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.pages == this.pages &&
          other.mode == this.mode &&
          other.edition == this.edition &&
          other.source == this.source &&
          other.entryPoint == this.entryPoint &&
          other.activeSeconds == this.activeSeconds &&
          other.ranges == this.ranges);
}

class ReadingSessionsCompanion extends UpdateCompanion<ReadingSessionRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<DateTime> endedAt;
  final Value<int> pages;
  final Value<String> mode;
  final Value<String?> edition;
  final Value<String> source;
  final Value<String> entryPoint;
  final Value<int?> activeSeconds;
  final Value<String> ranges;
  const ReadingSessionsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.pages = const Value.absent(),
    this.mode = const Value.absent(),
    this.edition = const Value.absent(),
    this.source = const Value.absent(),
    this.entryPoint = const Value.absent(),
    this.activeSeconds = const Value.absent(),
    this.ranges = const Value.absent(),
  });
  ReadingSessionsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required DateTime startedAt,
    required DateTime endedAt,
    required int pages,
    this.mode = const Value.absent(),
    this.edition = const Value.absent(),
    this.source = const Value.absent(),
    this.entryPoint = const Value.absent(),
    this.activeSeconds = const Value.absent(),
    this.ranges = const Value.absent(),
  }) : startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       pages = Value(pages);
  static Insertable<ReadingSessionRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? pages,
    Expression<String>? mode,
    Expression<String>? edition,
    Expression<String>? source,
    Expression<String>? entryPoint,
    Expression<int>? activeSeconds,
    Expression<String>? ranges,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (pages != null) 'pages': pages,
      if (mode != null) 'mode': mode,
      if (edition != null) 'edition': edition,
      if (source != null) 'source': source,
      if (entryPoint != null) 'entry_point': entryPoint,
      if (activeSeconds != null) 'active_seconds': activeSeconds,
      if (ranges != null) 'ranges': ranges,
    });
  }

  ReadingSessionsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<DateTime>? endedAt,
    Value<int>? pages,
    Value<String>? mode,
    Value<String?>? edition,
    Value<String>? source,
    Value<String>? entryPoint,
    Value<int?>? activeSeconds,
    Value<String>? ranges,
  }) {
    return ReadingSessionsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      pages: pages ?? this.pages,
      mode: mode ?? this.mode,
      edition: edition ?? this.edition,
      source: source ?? this.source,
      entryPoint: entryPoint ?? this.entryPoint,
      activeSeconds: activeSeconds ?? this.activeSeconds,
      ranges: ranges ?? this.ranges,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (pages.present) {
      map['pages'] = Variable<int>(pages.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (entryPoint.present) {
      map['entry_point'] = Variable<String>(entryPoint.value);
    }
    if (activeSeconds.present) {
      map['active_seconds'] = Variable<int>(activeSeconds.value);
    }
    if (ranges.present) {
      map['ranges'] = Variable<String>(ranges.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('pages: $pages, ')
          ..write('mode: $mode, ')
          ..write('edition: $edition, ')
          ..write('source: $source, ')
          ..write('entryPoint: $entryPoint, ')
          ..write('activeSeconds: $activeSeconds, ')
          ..write('ranges: $ranges')
          ..write(')'))
        .toString();
  }
}

class $ListeningSessionsTable extends ListeningSessions
    with TableInfo<$ListeningSessionsTable, ListeningSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListeningSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reciterIdMeta = const VerificationMeta(
    'reciterId',
  );
  @override
  late final GeneratedColumn<int> reciterId = GeneratedColumn<int>(
    'reciter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    startedAt,
    seconds,
    reciterId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'listening_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListeningSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('reciter_id')) {
      context.handle(
        _reciterIdMeta,
        reciterId.isAcceptableOrUnknown(data['reciter_id']!, _reciterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reciterIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListeningSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListeningSessionRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      reciterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reciter_id'],
      )!,
    );
  }

  @override
  $ListeningSessionsTable createAlias(String alias) {
    return $ListeningSessionsTable(attachedDatabase, alias);
  }
}

class ListeningSessionRow extends DataClass
    implements Insertable<ListeningSessionRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final DateTime startedAt;
  final int seconds;
  final int reciterId;
  const ListeningSessionRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.startedAt,
    required this.seconds,
    required this.reciterId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['seconds'] = Variable<int>(seconds);
    map['reciter_id'] = Variable<int>(reciterId);
    return map;
  }

  ListeningSessionsCompanion toCompanion(bool nullToAbsent) {
    return ListeningSessionsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      startedAt: Value(startedAt),
      seconds: Value(seconds),
      reciterId: Value(reciterId),
    );
  }

  factory ListeningSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListeningSessionRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      seconds: serializer.fromJson<int>(json['seconds']),
      reciterId: serializer.fromJson<int>(json['reciterId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'seconds': serializer.toJson<int>(seconds),
      'reciterId': serializer.toJson<int>(reciterId),
    };
  }

  ListeningSessionRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    DateTime? startedAt,
    int? seconds,
    int? reciterId,
  }) => ListeningSessionRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    seconds: seconds ?? this.seconds,
    reciterId: reciterId ?? this.reciterId,
  );
  ListeningSessionRow copyWithCompanion(ListeningSessionsCompanion data) {
    return ListeningSessionRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      reciterId: data.reciterId.present ? data.reciterId.value : this.reciterId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListeningSessionRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('seconds: $seconds, ')
          ..write('reciterId: $reciterId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    startedAt,
    seconds,
    reciterId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListeningSessionRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.seconds == this.seconds &&
          other.reciterId == this.reciterId);
}

class ListeningSessionsCompanion extends UpdateCompanion<ListeningSessionRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<int> seconds;
  final Value<int> reciterId;
  const ListeningSessionsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.reciterId = const Value.absent(),
  });
  ListeningSessionsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required DateTime startedAt,
    required int seconds,
    required int reciterId,
  }) : startedAt = Value(startedAt),
       seconds = Value(seconds),
       reciterId = Value(reciterId);
  static Insertable<ListeningSessionRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<int>? seconds,
    Expression<int>? reciterId,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (seconds != null) 'seconds': seconds,
      if (reciterId != null) 'reciter_id': reciterId,
    });
  }

  ListeningSessionsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<int>? seconds,
    Value<int>? reciterId,
  }) {
    return ListeningSessionsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      seconds: seconds ?? this.seconds,
      reciterId: reciterId ?? this.reciterId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (reciterId.present) {
      map['reciter_id'] = Variable<int>(reciterId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListeningSessionsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('seconds: $seconds, ')
          ..write('reciterId: $reciterId')
          ..write(')'))
        .toString();
  }
}

class $ReflectionsTable extends Reflections
    with TableInfo<$ReflectionsTable, ReflectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReflectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _additionalVersesMeta = const VerificationMeta(
    'additionalVerses',
  );
  @override
  late final GeneratedColumn<String> additionalVerses = GeneratedColumn<String>(
    'additional_verses',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    surah,
    ayah,
    additionalVerses,
    body,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reflection';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReflectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('additional_verses')) {
      context.handle(
        _additionalVersesMeta,
        additionalVerses.isAcceptableOrUnknown(
          data['additional_verses']!,
          _additionalVersesMeta,
        ),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReflectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReflectionRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      additionalVerses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}additional_verses'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReflectionsTable createAlias(String alias) {
    return $ReflectionsTable(attachedDatabase, alias);
  }
}

class ReflectionRow extends DataClass implements Insertable<ReflectionRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final int surah;
  final int ayah;
  final String? additionalVerses;
  final String body;
  final DateTime createdAt;
  const ReflectionRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.surah,
    required this.ayah,
    this.additionalVerses,
    required this.body,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    if (!nullToAbsent || additionalVerses != null) {
      map['additional_verses'] = Variable<String>(additionalVerses);
    }
    map['text'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReflectionsCompanion toCompanion(bool nullToAbsent) {
    return ReflectionsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      surah: Value(surah),
      ayah: Value(ayah),
      additionalVerses: additionalVerses == null && nullToAbsent
          ? const Value.absent()
          : Value(additionalVerses),
      body: Value(body),
      createdAt: Value(createdAt),
    );
  }

  factory ReflectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReflectionRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      additionalVerses: serializer.fromJson<String?>(json['additionalVerses']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'additionalVerses': serializer.toJson<String?>(additionalVerses),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReflectionRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    int? surah,
    int? ayah,
    Value<String?> additionalVerses = const Value.absent(),
    String? body,
    DateTime? createdAt,
  }) => ReflectionRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    additionalVerses: additionalVerses.present
        ? additionalVerses.value
        : this.additionalVerses,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
  );
  ReflectionRow copyWithCompanion(ReflectionsCompanion data) {
    return ReflectionRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      additionalVerses: data.additionalVerses.present
          ? data.additionalVerses.value
          : this.additionalVerses,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('additionalVerses: $additionalVerses, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    surah,
    ayah,
    additionalVerses,
    body,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReflectionRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.additionalVerses == this.additionalVerses &&
          other.body == this.body &&
          other.createdAt == this.createdAt);
}

class ReflectionsCompanion extends UpdateCompanion<ReflectionRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String?> additionalVerses;
  final Value<String> body;
  final Value<DateTime> createdAt;
  const ReflectionsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.additionalVerses = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ReflectionsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required int surah,
    required int ayah,
    this.additionalVerses = const Value.absent(),
    required String body,
    this.createdAt = const Value.absent(),
  }) : surah = Value(surah),
       ayah = Value(ayah),
       body = Value(body);
  static Insertable<ReflectionRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? additionalVerses,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (additionalVerses != null) 'additional_verses': additionalVerses,
      if (body != null) 'text': body,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ReflectionsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<int>? surah,
    Value<int>? ayah,
    Value<String?>? additionalVerses,
    Value<String>? body,
    Value<DateTime>? createdAt,
  }) {
    return ReflectionsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      additionalVerses: additionalVerses ?? this.additionalVerses,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (additionalVerses.present) {
      map['additional_verses'] = Variable<String>(additionalVerses.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('additionalVerses: $additionalVerses, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowUuidMeta = const VerificationMeta(
    'rowUuid',
  );
  @override
  late final GeneratedColumn<String> rowUuid = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entity,
    rowUuid,
    op,
    payload,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['table_name']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowUuidMeta,
        rowUuid.isAcceptableOrUnknown(data['row_id']!, _rowUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_rowUuidMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entity, rowUuid},
  ];
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int id;
  final String entity;
  final String rowUuid;

  /// `upsert` or `delete`.
  final String op;

  /// The row as JSON.
  final String payload;
  final DateTime createdAt;
  const OutboxRow({
    required this.id,
    required this.entity,
    required this.rowUuid,
    required this.op,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['table_name'] = Variable<String>(entity);
    map['row_id'] = Variable<String>(rowUuid);
    map['op'] = Variable<String>(op);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      entity: Value(entity),
      rowUuid: Value(rowUuid),
      op: Value(op),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<int>(json['id']),
      entity: serializer.fromJson<String>(json['entity']),
      rowUuid: serializer.fromJson<String>(json['rowUuid']),
      op: serializer.fromJson<String>(json['op']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entity': serializer.toJson<String>(entity),
      'rowUuid': serializer.toJson<String>(rowUuid),
      'op': serializer.toJson<String>(op),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxRow copyWith({
    int? id,
    String? entity,
    String? rowUuid,
    String? op,
    String? payload,
    DateTime? createdAt,
  }) => OutboxRow(
    id: id ?? this.id,
    entity: entity ?? this.entity,
    rowUuid: rowUuid ?? this.rowUuid,
    op: op ?? this.op,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      entity: data.entity.present ? data.entity.value : this.entity,
      rowUuid: data.rowUuid.present ? data.rowUuid.value : this.rowUuid,
      op: data.op.present ? data.op.value : this.op,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('rowUuid: $rowUuid, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entity, rowUuid, op, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.entity == this.entity &&
          other.rowUuid == this.rowUuid &&
          other.op == this.op &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> id;
  final Value<String> entity;
  final Value<String> rowUuid;
  final Value<String> op;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.entity = const Value.absent(),
    this.rowUuid = const Value.absent(),
    this.op = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String entity,
    required String rowUuid,
    required String op,
    required String payload,
    this.createdAt = const Value.absent(),
  }) : entity = Value(entity),
       rowUuid = Value(rowUuid),
       op = Value(op),
       payload = Value(payload);
  static Insertable<OutboxRow> custom({
    Expression<int>? id,
    Expression<String>? entity,
    Expression<String>? rowUuid,
    Expression<String>? op,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entity != null) 'table_name': entity,
      if (rowUuid != null) 'row_id': rowUuid,
      if (op != null) 'op': op,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? entity,
    Value<String>? rowUuid,
    Value<String>? op,
    Value<String>? payload,
    Value<DateTime>? createdAt,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      entity: entity ?? this.entity,
      rowUuid: rowUuid ?? this.rowUuid,
      op: op ?? this.op,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entity.present) {
      map['table_name'] = Variable<String>(entity.value);
    }
    if (rowUuid.present) {
      map['row_id'] = Variable<String>(rowUuid.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('rowUuid: $rowUuid, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SrsItemsTable extends SrsItems
    with TableInfo<$SrsItemsTable, SrsItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SrsItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromRefMeta = const VerificationMeta(
    'fromRef',
  );
  @override
  late final GeneratedColumn<String> fromRef = GeneratedColumn<String>(
    'from_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toRefMeta = const VerificationMeta('toRef');
  @override
  late final GeneratedColumn<String> toRef = GeneratedColumn<String>(
    'to_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewAtMeta = const VerificationMeta(
    'lastReviewAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewAt = GeneratedColumn<DateTime>(
    'last_review_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    unit,
    fromRef,
    toRef,
    stability,
    difficulty,
    dueAt,
    reps,
    lapses,
    lastReviewAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'srs_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<SrsItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('from_ref')) {
      context.handle(
        _fromRefMeta,
        fromRef.isAcceptableOrUnknown(data['from_ref']!, _fromRefMeta),
      );
    } else if (isInserting) {
      context.missing(_fromRefMeta);
    }
    if (data.containsKey('to_ref')) {
      context.handle(
        _toRefMeta,
        toRef.isAcceptableOrUnknown(data['to_ref']!, _toRefMeta),
      );
    } else if (isInserting) {
      context.missing(_toRefMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    } else if (isInserting) {
      context.missing(_stabilityMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('last_review_at')) {
      context.handle(
        _lastReviewAtMeta,
        lastReviewAt.isAcceptableOrUnknown(
          data['last_review_at']!,
          _lastReviewAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SrsItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SrsItemRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      fromRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_ref'],
      )!,
      toRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_ref'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review_at'],
      ),
    );
  }

  @override
  $SrsItemsTable createAlias(String alias) {
    return $SrsItemsTable(attachedDatabase, alias);
  }
}

class SrsItemRow extends DataClass implements Insertable<SrsItemRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;

  /// `page`, `quarter` or `surah`.
  final String unit;

  /// First and last verse, `surah:ayah`.
  final String fromRef;
  final String toRef;

  /// FSRS memory state: days to 90% recall, and difficulty 1..10.
  final double stability;
  final double difficulty;
  final DateTime dueAt;
  final int reps;
  final int lapses;
  final DateTime? lastReviewAt;
  const SrsItemRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.unit,
    required this.fromRef,
    required this.toRef,
    required this.stability,
    required this.difficulty,
    required this.dueAt,
    required this.reps,
    required this.lapses,
    this.lastReviewAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['unit'] = Variable<String>(unit);
    map['from_ref'] = Variable<String>(fromRef);
    map['to_ref'] = Variable<String>(toRef);
    map['stability'] = Variable<double>(stability);
    map['difficulty'] = Variable<double>(difficulty);
    map['due_at'] = Variable<DateTime>(dueAt);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReviewAt != null) {
      map['last_review_at'] = Variable<DateTime>(lastReviewAt);
    }
    return map;
  }

  SrsItemsCompanion toCompanion(bool nullToAbsent) {
    return SrsItemsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      unit: Value(unit),
      fromRef: Value(fromRef),
      toRef: Value(toRef),
      stability: Value(stability),
      difficulty: Value(difficulty),
      dueAt: Value(dueAt),
      reps: Value(reps),
      lapses: Value(lapses),
      lastReviewAt: lastReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewAt),
    );
  }

  factory SrsItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SrsItemRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      unit: serializer.fromJson<String>(json['unit']),
      fromRef: serializer.fromJson<String>(json['fromRef']),
      toRef: serializer.fromJson<String>(json['toRef']),
      stability: serializer.fromJson<double>(json['stability']),
      difficulty: serializer.fromJson<double>(json['difficulty']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReviewAt: serializer.fromJson<DateTime?>(json['lastReviewAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'unit': serializer.toJson<String>(unit),
      'fromRef': serializer.toJson<String>(fromRef),
      'toRef': serializer.toJson<String>(toRef),
      'stability': serializer.toJson<double>(stability),
      'difficulty': serializer.toJson<double>(difficulty),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'lastReviewAt': serializer.toJson<DateTime?>(lastReviewAt),
    };
  }

  SrsItemRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? unit,
    String? fromRef,
    String? toRef,
    double? stability,
    double? difficulty,
    DateTime? dueAt,
    int? reps,
    int? lapses,
    Value<DateTime?> lastReviewAt = const Value.absent(),
  }) => SrsItemRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    unit: unit ?? this.unit,
    fromRef: fromRef ?? this.fromRef,
    toRef: toRef ?? this.toRef,
    stability: stability ?? this.stability,
    difficulty: difficulty ?? this.difficulty,
    dueAt: dueAt ?? this.dueAt,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    lastReviewAt: lastReviewAt.present ? lastReviewAt.value : this.lastReviewAt,
  );
  SrsItemRow copyWithCompanion(SrsItemsCompanion data) {
    return SrsItemRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      unit: data.unit.present ? data.unit.value : this.unit,
      fromRef: data.fromRef.present ? data.fromRef.value : this.fromRef,
      toRef: data.toRef.present ? data.toRef.value : this.toRef,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReviewAt: data.lastReviewAt.present
          ? data.lastReviewAt.value
          : this.lastReviewAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SrsItemRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('unit: $unit, ')
          ..write('fromRef: $fromRef, ')
          ..write('toRef: $toRef, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueAt: $dueAt, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewAt: $lastReviewAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    unit,
    fromRef,
    toRef,
    stability,
    difficulty,
    dueAt,
    reps,
    lapses,
    lastReviewAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SrsItemRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.unit == this.unit &&
          other.fromRef == this.fromRef &&
          other.toRef == this.toRef &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.dueAt == this.dueAt &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.lastReviewAt == this.lastReviewAt);
}

class SrsItemsCompanion extends UpdateCompanion<SrsItemRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> unit;
  final Value<String> fromRef;
  final Value<String> toRef;
  final Value<double> stability;
  final Value<double> difficulty;
  final Value<DateTime> dueAt;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<DateTime?> lastReviewAt;
  const SrsItemsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.unit = const Value.absent(),
    this.fromRef = const Value.absent(),
    this.toRef = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
  });
  SrsItemsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String unit,
    required String fromRef,
    required String toRef,
    required double stability,
    required double difficulty,
    required DateTime dueAt,
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
  }) : unit = Value(unit),
       fromRef = Value(fromRef),
       toRef = Value(toRef),
       stability = Value(stability),
       difficulty = Value(difficulty),
       dueAt = Value(dueAt);
  static Insertable<SrsItemRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? unit,
    Expression<String>? fromRef,
    Expression<String>? toRef,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<DateTime>? dueAt,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<DateTime>? lastReviewAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (unit != null) 'unit': unit,
      if (fromRef != null) 'from_ref': fromRef,
      if (toRef != null) 'to_ref': toRef,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (dueAt != null) 'due_at': dueAt,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (lastReviewAt != null) 'last_review_at': lastReviewAt,
    });
  }

  SrsItemsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? unit,
    Value<String>? fromRef,
    Value<String>? toRef,
    Value<double>? stability,
    Value<double>? difficulty,
    Value<DateTime>? dueAt,
    Value<int>? reps,
    Value<int>? lapses,
    Value<DateTime?>? lastReviewAt,
  }) {
    return SrsItemsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      unit: unit ?? this.unit,
      fromRef: fromRef ?? this.fromRef,
      toRef: toRef ?? this.toRef,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      dueAt: dueAt ?? this.dueAt,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      lastReviewAt: lastReviewAt ?? this.lastReviewAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (fromRef.present) {
      map['from_ref'] = Variable<String>(fromRef.value);
    }
    if (toRef.present) {
      map['to_ref'] = Variable<String>(toRef.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReviewAt.present) {
      map['last_review_at'] = Variable<DateTime>(lastReviewAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SrsItemsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('unit: $unit, ')
          ..write('fromRef: $fromRef, ')
          ..write('toRef: $toRef, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueAt: $dueAt, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewAt: $lastReviewAt')
          ..write(')'))
        .toString();
  }
}

class $MemorizationsTable extends Memorizations
    with TableInfo<$MemorizationsTable, MemorizationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemorizationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strengthMeta = const VerificationMeta(
    'strength',
  );
  @override
  late final GeneratedColumn<int> strength = GeneratedColumn<int>(
    'strength',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    unit,
    ref,
    strength,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memorization';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemorizationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
    }
    if (data.containsKey('strength')) {
      context.handle(
        _strengthMeta,
        strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta),
      );
    } else if (isInserting) {
      context.missing(_strengthMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemorizationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemorizationRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      strength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}strength'],
      )!,
    );
  }

  @override
  $MemorizationsTable createAlias(String alias) {
    return $MemorizationsTable(attachedDatabase, alias);
  }
}

class MemorizationRow extends DataClass implements Insertable<MemorizationRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String unit;
  final String ref;
  final int strength;
  const MemorizationRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.unit,
    required this.ref,
    required this.strength,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['unit'] = Variable<String>(unit);
    map['ref'] = Variable<String>(ref);
    map['strength'] = Variable<int>(strength);
    return map;
  }

  MemorizationsCompanion toCompanion(bool nullToAbsent) {
    return MemorizationsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      unit: Value(unit),
      ref: Value(ref),
      strength: Value(strength),
    );
  }

  factory MemorizationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemorizationRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      unit: serializer.fromJson<String>(json['unit']),
      ref: serializer.fromJson<String>(json['ref']),
      strength: serializer.fromJson<int>(json['strength']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'unit': serializer.toJson<String>(unit),
      'ref': serializer.toJson<String>(ref),
      'strength': serializer.toJson<int>(strength),
    };
  }

  MemorizationRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? unit,
    String? ref,
    int? strength,
  }) => MemorizationRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    unit: unit ?? this.unit,
    ref: ref ?? this.ref,
    strength: strength ?? this.strength,
  );
  MemorizationRow copyWithCompanion(MemorizationsCompanion data) {
    return MemorizationRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      unit: data.unit.present ? data.unit.value : this.unit,
      ref: data.ref.present ? data.ref.value : this.ref,
      strength: data.strength.present ? data.strength.value : this.strength,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('unit: $unit, ')
          ..write('ref: $ref, ')
          ..write('strength: $strength')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, updatedAt, deletedAt, id, unit, ref, strength);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemorizationRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.unit == this.unit &&
          other.ref == this.ref &&
          other.strength == this.strength);
}

class MemorizationsCompanion extends UpdateCompanion<MemorizationRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> unit;
  final Value<String> ref;
  final Value<int> strength;
  const MemorizationsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.unit = const Value.absent(),
    this.ref = const Value.absent(),
    this.strength = const Value.absent(),
  });
  MemorizationsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String unit,
    required String ref,
    required int strength,
  }) : unit = Value(unit),
       ref = Value(ref),
       strength = Value(strength);
  static Insertable<MemorizationRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? unit,
    Expression<String>? ref,
    Expression<int>? strength,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (unit != null) 'unit': unit,
      if (ref != null) 'ref': ref,
      if (strength != null) 'strength': strength,
    });
  }

  MemorizationsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? unit,
    Value<String>? ref,
    Value<int>? strength,
  }) {
    return MemorizationsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      unit: unit ?? this.unit,
      ref: ref ?? this.ref,
      strength: strength ?? this.strength,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (strength.present) {
      map['strength'] = Variable<int>(strength.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('unit: $unit, ')
          ..write('ref: $ref, ')
          ..write('strength: $strength')
          ..write(')'))
        .toString();
  }
}

class $KhatmaPausesTable extends KhatmaPauses
    with TableInfo<$KhatmaPausesTable, KhatmaPauseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmaPausesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _khatmaUuidMeta = const VerificationMeta(
    'khatmaUuid',
  );
  @override
  late final GeneratedColumn<String> khatmaUuid = GeneratedColumn<String>(
    'khatma_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<String> fromDay = GeneratedColumn<String>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toDayMeta = const VerificationMeta('toDay');
  @override
  late final GeneratedColumn<String> toDay = GeneratedColumn<String>(
    'to_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    khatmaUuid,
    fromDay,
    toDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatma_pause';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmaPauseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('khatma_uuid')) {
      context.handle(
        _khatmaUuidMeta,
        khatmaUuid.isAcceptableOrUnknown(data['khatma_uuid']!, _khatmaUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmaUuidMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('to_day')) {
      context.handle(
        _toDayMeta,
        toDay.isAcceptableOrUnknown(data['to_day']!, _toDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmaPauseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmaPauseRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      khatmaUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}khatma_uuid'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_day'],
      )!,
      toDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_day'],
      ),
    );
  }

  @override
  $KhatmaPausesTable createAlias(String alias) {
    return $KhatmaPausesTable(attachedDatabase, alias);
  }
}

class KhatmaPauseRow extends DataClass implements Insertable<KhatmaPauseRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String khatmaUuid;

  /// First paused day, and the last (null while still paused).
  final String fromDay;
  final String? toDay;
  const KhatmaPauseRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.khatmaUuid,
    required this.fromDay,
    this.toDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['khatma_uuid'] = Variable<String>(khatmaUuid);
    map['from_day'] = Variable<String>(fromDay);
    if (!nullToAbsent || toDay != null) {
      map['to_day'] = Variable<String>(toDay);
    }
    return map;
  }

  KhatmaPausesCompanion toCompanion(bool nullToAbsent) {
    return KhatmaPausesCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      khatmaUuid: Value(khatmaUuid),
      fromDay: Value(fromDay),
      toDay: toDay == null && nullToAbsent
          ? const Value.absent()
          : Value(toDay),
    );
  }

  factory KhatmaPauseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmaPauseRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      khatmaUuid: serializer.fromJson<String>(json['khatmaUuid']),
      fromDay: serializer.fromJson<String>(json['fromDay']),
      toDay: serializer.fromJson<String?>(json['toDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'khatmaUuid': serializer.toJson<String>(khatmaUuid),
      'fromDay': serializer.toJson<String>(fromDay),
      'toDay': serializer.toJson<String?>(toDay),
    };
  }

  KhatmaPauseRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? khatmaUuid,
    String? fromDay,
    Value<String?> toDay = const Value.absent(),
  }) => KhatmaPauseRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    khatmaUuid: khatmaUuid ?? this.khatmaUuid,
    fromDay: fromDay ?? this.fromDay,
    toDay: toDay.present ? toDay.value : this.toDay,
  );
  KhatmaPauseRow copyWithCompanion(KhatmaPausesCompanion data) {
    return KhatmaPauseRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      khatmaUuid: data.khatmaUuid.present
          ? data.khatmaUuid.value
          : this.khatmaUuid,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      toDay: data.toDay.present ? data.toDay.value : this.toDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaPauseRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, updatedAt, deletedAt, id, khatmaUuid, fromDay, toDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmaPauseRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.khatmaUuid == this.khatmaUuid &&
          other.fromDay == this.fromDay &&
          other.toDay == this.toDay);
}

class KhatmaPausesCompanion extends UpdateCompanion<KhatmaPauseRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> khatmaUuid;
  final Value<String> fromDay;
  final Value<String?> toDay;
  const KhatmaPausesCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.khatmaUuid = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.toDay = const Value.absent(),
  });
  KhatmaPausesCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String khatmaUuid,
    required String fromDay,
    this.toDay = const Value.absent(),
  }) : khatmaUuid = Value(khatmaUuid),
       fromDay = Value(fromDay);
  static Insertable<KhatmaPauseRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? khatmaUuid,
    Expression<String>? fromDay,
    Expression<String>? toDay,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (khatmaUuid != null) 'khatma_uuid': khatmaUuid,
      if (fromDay != null) 'from_day': fromDay,
      if (toDay != null) 'to_day': toDay,
    });
  }

  KhatmaPausesCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? khatmaUuid,
    Value<String>? fromDay,
    Value<String?>? toDay,
  }) {
    return KhatmaPausesCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      khatmaUuid: khatmaUuid ?? this.khatmaUuid,
      fromDay: fromDay ?? this.fromDay,
      toDay: toDay ?? this.toDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (khatmaUuid.present) {
      map['khatma_uuid'] = Variable<String>(khatmaUuid.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<String>(fromDay.value);
    }
    if (toDay.present) {
      map['to_day'] = Variable<String>(toDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaPausesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay')
          ..write(')'))
        .toString();
  }
}

class $SessionAttributionsTable extends SessionAttributions
    with TableInfo<$SessionAttributionsTable, SessionAttributionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionAttributionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _sessionUuidMeta = const VerificationMeta(
    'sessionUuid',
  );
  @override
  late final GeneratedColumn<String> sessionUuid = GeneratedColumn<String>(
    'session_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _khatmaUuidMeta = const VerificationMeta(
    'khatmaUuid',
  );
  @override
  late final GeneratedColumn<String> khatmaUuid = GeneratedColumn<String>(
    'khatma_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangesMeta = const VerificationMeta('ranges');
  @override
  late final GeneratedColumn<String> ranges = GeneratedColumn<String>(
    'ranges',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newWeightMeta = const VerificationMeta(
    'newWeight',
  );
  @override
  late final GeneratedColumn<double> newWeight = GeneratedColumn<double>(
    'new_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decidedByMeta = const VerificationMeta(
    'decidedBy',
  );
  @override
  late final GeneratedColumn<String> decidedBy = GeneratedColumn<String>(
    'decided_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _undoneMeta = const VerificationMeta('undone');
  @override
  late final GeneratedColumn<bool> undone = GeneratedColumn<bool>(
    'undone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("undone" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    sessionUuid,
    khatmaUuid,
    ranges,
    newWeight,
    decidedBy,
    undone,
    day,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_attribution';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionAttributionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_uuid')) {
      context.handle(
        _sessionUuidMeta,
        sessionUuid.isAcceptableOrUnknown(
          data['session_uuid']!,
          _sessionUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionUuidMeta);
    }
    if (data.containsKey('khatma_uuid')) {
      context.handle(
        _khatmaUuidMeta,
        khatmaUuid.isAcceptableOrUnknown(data['khatma_uuid']!, _khatmaUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmaUuidMeta);
    }
    if (data.containsKey('ranges')) {
      context.handle(
        _rangesMeta,
        ranges.isAcceptableOrUnknown(data['ranges']!, _rangesMeta),
      );
    } else if (isInserting) {
      context.missing(_rangesMeta);
    }
    if (data.containsKey('new_weight')) {
      context.handle(
        _newWeightMeta,
        newWeight.isAcceptableOrUnknown(data['new_weight']!, _newWeightMeta),
      );
    } else if (isInserting) {
      context.missing(_newWeightMeta);
    }
    if (data.containsKey('decided_by')) {
      context.handle(
        _decidedByMeta,
        decidedBy.isAcceptableOrUnknown(data['decided_by']!, _decidedByMeta),
      );
    } else if (isInserting) {
      context.missing(_decidedByMeta);
    }
    if (data.containsKey('undone')) {
      context.handle(
        _undoneMeta,
        undone.isAcceptableOrUnknown(data['undone']!, _undoneMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionAttributionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionAttributionRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_uuid'],
      )!,
      khatmaUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}khatma_uuid'],
      )!,
      ranges: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ranges'],
      )!,
      newWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}new_weight'],
      )!,
      decidedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decided_by'],
      )!,
      undone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}undone'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $SessionAttributionsTable createAlias(String alias) {
    return $SessionAttributionsTable(attachedDatabase, alias);
  }
}

class SessionAttributionRow extends DataClass
    implements Insertable<SessionAttributionRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String sessionUuid;
  final String khatmaUuid;

  /// The verses counted, new to the khatma when counted (JSON runs).
  final String ranges;

  /// Their weight then.
  final double newWeight;

  /// `auto`, `userAccepted`, `manual`, or `declined` (an «ask» answered
  /// no; kept so it is not asked again).
  final String decidedBy;
  final bool undone;

  /// The logical day of the session, and when it started (for order).
  final String day;
  final DateTime at;
  const SessionAttributionRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.sessionUuid,
    required this.khatmaUuid,
    required this.ranges,
    required this.newWeight,
    required this.decidedBy,
    required this.undone,
    required this.day,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['session_uuid'] = Variable<String>(sessionUuid);
    map['khatma_uuid'] = Variable<String>(khatmaUuid);
    map['ranges'] = Variable<String>(ranges);
    map['new_weight'] = Variable<double>(newWeight);
    map['decided_by'] = Variable<String>(decidedBy);
    map['undone'] = Variable<bool>(undone);
    map['day'] = Variable<String>(day);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  SessionAttributionsCompanion toCompanion(bool nullToAbsent) {
    return SessionAttributionsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      sessionUuid: Value(sessionUuid),
      khatmaUuid: Value(khatmaUuid),
      ranges: Value(ranges),
      newWeight: Value(newWeight),
      decidedBy: Value(decidedBy),
      undone: Value(undone),
      day: Value(day),
      at: Value(at),
    );
  }

  factory SessionAttributionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionAttributionRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      sessionUuid: serializer.fromJson<String>(json['sessionUuid']),
      khatmaUuid: serializer.fromJson<String>(json['khatmaUuid']),
      ranges: serializer.fromJson<String>(json['ranges']),
      newWeight: serializer.fromJson<double>(json['newWeight']),
      decidedBy: serializer.fromJson<String>(json['decidedBy']),
      undone: serializer.fromJson<bool>(json['undone']),
      day: serializer.fromJson<String>(json['day']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'sessionUuid': serializer.toJson<String>(sessionUuid),
      'khatmaUuid': serializer.toJson<String>(khatmaUuid),
      'ranges': serializer.toJson<String>(ranges),
      'newWeight': serializer.toJson<double>(newWeight),
      'decidedBy': serializer.toJson<String>(decidedBy),
      'undone': serializer.toJson<bool>(undone),
      'day': serializer.toJson<String>(day),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  SessionAttributionRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? sessionUuid,
    String? khatmaUuid,
    String? ranges,
    double? newWeight,
    String? decidedBy,
    bool? undone,
    String? day,
    DateTime? at,
  }) => SessionAttributionRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    sessionUuid: sessionUuid ?? this.sessionUuid,
    khatmaUuid: khatmaUuid ?? this.khatmaUuid,
    ranges: ranges ?? this.ranges,
    newWeight: newWeight ?? this.newWeight,
    decidedBy: decidedBy ?? this.decidedBy,
    undone: undone ?? this.undone,
    day: day ?? this.day,
    at: at ?? this.at,
  );
  SessionAttributionRow copyWithCompanion(SessionAttributionsCompanion data) {
    return SessionAttributionRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      sessionUuid: data.sessionUuid.present
          ? data.sessionUuid.value
          : this.sessionUuid,
      khatmaUuid: data.khatmaUuid.present
          ? data.khatmaUuid.value
          : this.khatmaUuid,
      ranges: data.ranges.present ? data.ranges.value : this.ranges,
      newWeight: data.newWeight.present ? data.newWeight.value : this.newWeight,
      decidedBy: data.decidedBy.present ? data.decidedBy.value : this.decidedBy,
      undone: data.undone.present ? data.undone.value : this.undone,
      day: data.day.present ? data.day.value : this.day,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionAttributionRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('sessionUuid: $sessionUuid, ')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('ranges: $ranges, ')
          ..write('newWeight: $newWeight, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('undone: $undone, ')
          ..write('day: $day, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    sessionUuid,
    khatmaUuid,
    ranges,
    newWeight,
    decidedBy,
    undone,
    day,
    at,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionAttributionRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.sessionUuid == this.sessionUuid &&
          other.khatmaUuid == this.khatmaUuid &&
          other.ranges == this.ranges &&
          other.newWeight == this.newWeight &&
          other.decidedBy == this.decidedBy &&
          other.undone == this.undone &&
          other.day == this.day &&
          other.at == this.at);
}

class SessionAttributionsCompanion
    extends UpdateCompanion<SessionAttributionRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> sessionUuid;
  final Value<String> khatmaUuid;
  final Value<String> ranges;
  final Value<double> newWeight;
  final Value<String> decidedBy;
  final Value<bool> undone;
  final Value<String> day;
  final Value<DateTime> at;
  const SessionAttributionsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.sessionUuid = const Value.absent(),
    this.khatmaUuid = const Value.absent(),
    this.ranges = const Value.absent(),
    this.newWeight = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.undone = const Value.absent(),
    this.day = const Value.absent(),
    this.at = const Value.absent(),
  });
  SessionAttributionsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String sessionUuid,
    required String khatmaUuid,
    required String ranges,
    required double newWeight,
    required String decidedBy,
    this.undone = const Value.absent(),
    required String day,
    required DateTime at,
  }) : sessionUuid = Value(sessionUuid),
       khatmaUuid = Value(khatmaUuid),
       ranges = Value(ranges),
       newWeight = Value(newWeight),
       decidedBy = Value(decidedBy),
       day = Value(day),
       at = Value(at);
  static Insertable<SessionAttributionRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? sessionUuid,
    Expression<String>? khatmaUuid,
    Expression<String>? ranges,
    Expression<double>? newWeight,
    Expression<String>? decidedBy,
    Expression<bool>? undone,
    Expression<String>? day,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (sessionUuid != null) 'session_uuid': sessionUuid,
      if (khatmaUuid != null) 'khatma_uuid': khatmaUuid,
      if (ranges != null) 'ranges': ranges,
      if (newWeight != null) 'new_weight': newWeight,
      if (decidedBy != null) 'decided_by': decidedBy,
      if (undone != null) 'undone': undone,
      if (day != null) 'day': day,
      if (at != null) 'at': at,
    });
  }

  SessionAttributionsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? sessionUuid,
    Value<String>? khatmaUuid,
    Value<String>? ranges,
    Value<double>? newWeight,
    Value<String>? decidedBy,
    Value<bool>? undone,
    Value<String>? day,
    Value<DateTime>? at,
  }) {
    return SessionAttributionsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      sessionUuid: sessionUuid ?? this.sessionUuid,
      khatmaUuid: khatmaUuid ?? this.khatmaUuid,
      ranges: ranges ?? this.ranges,
      newWeight: newWeight ?? this.newWeight,
      decidedBy: decidedBy ?? this.decidedBy,
      undone: undone ?? this.undone,
      day: day ?? this.day,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionUuid.present) {
      map['session_uuid'] = Variable<String>(sessionUuid.value);
    }
    if (khatmaUuid.present) {
      map['khatma_uuid'] = Variable<String>(khatmaUuid.value);
    }
    if (ranges.present) {
      map['ranges'] = Variable<String>(ranges.value);
    }
    if (newWeight.present) {
      map['new_weight'] = Variable<double>(newWeight.value);
    }
    if (decidedBy.present) {
      map['decided_by'] = Variable<String>(decidedBy.value);
    }
    if (undone.present) {
      map['undone'] = Variable<bool>(undone.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionAttributionsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('sessionUuid: $sessionUuid, ')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('ranges: $ranges, ')
          ..write('newWeight: $newWeight, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('undone: $undone, ')
          ..write('day: $day, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $KhatmaCoveragesTable extends KhatmaCoverages
    with TableInfo<$KhatmaCoveragesTable, KhatmaCoverageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmaCoveragesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _khatmaUuidMeta = const VerificationMeta(
    'khatmaUuid',
  );
  @override
  late final GeneratedColumn<String> khatmaUuid = GeneratedColumn<String>(
    'khatma_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangesMeta = const VerificationMeta('ranges');
  @override
  late final GeneratedColumn<String> ranges = GeneratedColumn<String>(
    'ranges',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coveredWeightMeta = const VerificationMeta(
    'coveredWeight',
  );
  @override
  late final GeneratedColumn<double> coveredWeight = GeneratedColumn<double>(
    'covered_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frontierMeta = const VerificationMeta(
    'frontier',
  );
  @override
  late final GeneratedColumn<int> frontier = GeneratedColumn<int>(
    'frontier',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    khatmaUuid,
    ranges,
    coveredWeight,
    frontier,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatma_coverage';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmaCoverageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('khatma_uuid')) {
      context.handle(
        _khatmaUuidMeta,
        khatmaUuid.isAcceptableOrUnknown(data['khatma_uuid']!, _khatmaUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmaUuidMeta);
    }
    if (data.containsKey('ranges')) {
      context.handle(
        _rangesMeta,
        ranges.isAcceptableOrUnknown(data['ranges']!, _rangesMeta),
      );
    } else if (isInserting) {
      context.missing(_rangesMeta);
    }
    if (data.containsKey('covered_weight')) {
      context.handle(
        _coveredWeightMeta,
        coveredWeight.isAcceptableOrUnknown(
          data['covered_weight']!,
          _coveredWeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_coveredWeightMeta);
    }
    if (data.containsKey('frontier')) {
      context.handle(
        _frontierMeta,
        frontier.isAcceptableOrUnknown(data['frontier']!, _frontierMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {khatmaUuid};
  @override
  KhatmaCoverageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmaCoverageRow(
      khatmaUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}khatma_uuid'],
      )!,
      ranges: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ranges'],
      )!,
      coveredWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}covered_weight'],
      )!,
      frontier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frontier'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KhatmaCoveragesTable createAlias(String alias) {
    return $KhatmaCoveragesTable(attachedDatabase, alias);
  }
}

class KhatmaCoverageRow extends DataClass
    implements Insertable<KhatmaCoverageRow> {
  final String khatmaUuid;
  final String ranges;
  final double coveredWeight;
  final int? frontier;
  final DateTime updatedAt;
  const KhatmaCoverageRow({
    required this.khatmaUuid,
    required this.ranges,
    required this.coveredWeight,
    this.frontier,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['khatma_uuid'] = Variable<String>(khatmaUuid);
    map['ranges'] = Variable<String>(ranges);
    map['covered_weight'] = Variable<double>(coveredWeight);
    if (!nullToAbsent || frontier != null) {
      map['frontier'] = Variable<int>(frontier);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  KhatmaCoveragesCompanion toCompanion(bool nullToAbsent) {
    return KhatmaCoveragesCompanion(
      khatmaUuid: Value(khatmaUuid),
      ranges: Value(ranges),
      coveredWeight: Value(coveredWeight),
      frontier: frontier == null && nullToAbsent
          ? const Value.absent()
          : Value(frontier),
      updatedAt: Value(updatedAt),
    );
  }

  factory KhatmaCoverageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmaCoverageRow(
      khatmaUuid: serializer.fromJson<String>(json['khatmaUuid']),
      ranges: serializer.fromJson<String>(json['ranges']),
      coveredWeight: serializer.fromJson<double>(json['coveredWeight']),
      frontier: serializer.fromJson<int?>(json['frontier']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'khatmaUuid': serializer.toJson<String>(khatmaUuid),
      'ranges': serializer.toJson<String>(ranges),
      'coveredWeight': serializer.toJson<double>(coveredWeight),
      'frontier': serializer.toJson<int?>(frontier),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  KhatmaCoverageRow copyWith({
    String? khatmaUuid,
    String? ranges,
    double? coveredWeight,
    Value<int?> frontier = const Value.absent(),
    DateTime? updatedAt,
  }) => KhatmaCoverageRow(
    khatmaUuid: khatmaUuid ?? this.khatmaUuid,
    ranges: ranges ?? this.ranges,
    coveredWeight: coveredWeight ?? this.coveredWeight,
    frontier: frontier.present ? frontier.value : this.frontier,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  KhatmaCoverageRow copyWithCompanion(KhatmaCoveragesCompanion data) {
    return KhatmaCoverageRow(
      khatmaUuid: data.khatmaUuid.present
          ? data.khatmaUuid.value
          : this.khatmaUuid,
      ranges: data.ranges.present ? data.ranges.value : this.ranges,
      coveredWeight: data.coveredWeight.present
          ? data.coveredWeight.value
          : this.coveredWeight,
      frontier: data.frontier.present ? data.frontier.value : this.frontier,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaCoverageRow(')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('ranges: $ranges, ')
          ..write('coveredWeight: $coveredWeight, ')
          ..write('frontier: $frontier, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(khatmaUuid, ranges, coveredWeight, frontier, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmaCoverageRow &&
          other.khatmaUuid == this.khatmaUuid &&
          other.ranges == this.ranges &&
          other.coveredWeight == this.coveredWeight &&
          other.frontier == this.frontier &&
          other.updatedAt == this.updatedAt);
}

class KhatmaCoveragesCompanion extends UpdateCompanion<KhatmaCoverageRow> {
  final Value<String> khatmaUuid;
  final Value<String> ranges;
  final Value<double> coveredWeight;
  final Value<int?> frontier;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const KhatmaCoveragesCompanion({
    this.khatmaUuid = const Value.absent(),
    this.ranges = const Value.absent(),
    this.coveredWeight = const Value.absent(),
    this.frontier = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KhatmaCoveragesCompanion.insert({
    required String khatmaUuid,
    required String ranges,
    required double coveredWeight,
    this.frontier = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : khatmaUuid = Value(khatmaUuid),
       ranges = Value(ranges),
       coveredWeight = Value(coveredWeight);
  static Insertable<KhatmaCoverageRow> custom({
    Expression<String>? khatmaUuid,
    Expression<String>? ranges,
    Expression<double>? coveredWeight,
    Expression<int>? frontier,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (khatmaUuid != null) 'khatma_uuid': khatmaUuid,
      if (ranges != null) 'ranges': ranges,
      if (coveredWeight != null) 'covered_weight': coveredWeight,
      if (frontier != null) 'frontier': frontier,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KhatmaCoveragesCompanion copyWith({
    Value<String>? khatmaUuid,
    Value<String>? ranges,
    Value<double>? coveredWeight,
    Value<int?>? frontier,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return KhatmaCoveragesCompanion(
      khatmaUuid: khatmaUuid ?? this.khatmaUuid,
      ranges: ranges ?? this.ranges,
      coveredWeight: coveredWeight ?? this.coveredWeight,
      frontier: frontier ?? this.frontier,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (khatmaUuid.present) {
      map['khatma_uuid'] = Variable<String>(khatmaUuid.value);
    }
    if (ranges.present) {
      map['ranges'] = Variable<String>(ranges.value);
    }
    if (coveredWeight.present) {
      map['covered_weight'] = Variable<double>(coveredWeight.value);
    }
    if (frontier.present) {
      map['frontier'] = Variable<int>(frontier.value);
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
    return (StringBuffer('KhatmaCoveragesCompanion(')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('ranges: $ranges, ')
          ..write('coveredWeight: $coveredWeight, ')
          ..write('frontier: $frontier, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyStatsTable extends DailyStats
    with TableInfo<$DailyStatsTable, DailyStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _khatmaUuidMeta = const VerificationMeta(
    'khatmaUuid',
  );
  @override
  late final GeneratedColumn<String> khatmaUuid = GeneratedColumn<String>(
    'khatma_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightReadMeta = const VerificationMeta(
    'weightRead',
  );
  @override
  late final GeneratedColumn<double> weightRead = GeneratedColumn<double>(
    'weight_read',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionsMeta = const VerificationMeta(
    'sessions',
  );
  @override
  late final GeneratedColumn<int> sessions = GeneratedColumn<int>(
    'sessions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    khatmaUuid,
    day,
    weightRead,
    sessions,
    seconds,
    target,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_stat';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('khatma_uuid')) {
      context.handle(
        _khatmaUuidMeta,
        khatmaUuid.isAcceptableOrUnknown(data['khatma_uuid']!, _khatmaUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmaUuidMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('weight_read')) {
      context.handle(
        _weightReadMeta,
        weightRead.isAcceptableOrUnknown(data['weight_read']!, _weightReadMeta),
      );
    } else if (isInserting) {
      context.missing(_weightReadMeta);
    }
    if (data.containsKey('sessions')) {
      context.handle(
        _sessionsMeta,
        sessions.isAcceptableOrUnknown(data['sessions']!, _sessionsMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionsMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {khatmaUuid, day};
  @override
  DailyStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStatRow(
      khatmaUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}khatma_uuid'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      weightRead: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_read'],
      )!,
      sessions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sessions'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      ),
    );
  }

  @override
  $DailyStatsTable createAlias(String alias) {
    return $DailyStatsTable(attachedDatabase, alias);
  }
}

class DailyStatRow extends DataClass implements Insertable<DailyStatRow> {
  final String khatmaUuid;
  final String day;
  final double weightRead;
  final int sessions;
  final int seconds;
  final double? target;
  const DailyStatRow({
    required this.khatmaUuid,
    required this.day,
    required this.weightRead,
    required this.sessions,
    required this.seconds,
    this.target,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['khatma_uuid'] = Variable<String>(khatmaUuid);
    map['day'] = Variable<String>(day);
    map['weight_read'] = Variable<double>(weightRead);
    map['sessions'] = Variable<int>(sessions);
    map['seconds'] = Variable<int>(seconds);
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<double>(target);
    }
    return map;
  }

  DailyStatsCompanion toCompanion(bool nullToAbsent) {
    return DailyStatsCompanion(
      khatmaUuid: Value(khatmaUuid),
      day: Value(day),
      weightRead: Value(weightRead),
      sessions: Value(sessions),
      seconds: Value(seconds),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
    );
  }

  factory DailyStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStatRow(
      khatmaUuid: serializer.fromJson<String>(json['khatmaUuid']),
      day: serializer.fromJson<String>(json['day']),
      weightRead: serializer.fromJson<double>(json['weightRead']),
      sessions: serializer.fromJson<int>(json['sessions']),
      seconds: serializer.fromJson<int>(json['seconds']),
      target: serializer.fromJson<double?>(json['target']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'khatmaUuid': serializer.toJson<String>(khatmaUuid),
      'day': serializer.toJson<String>(day),
      'weightRead': serializer.toJson<double>(weightRead),
      'sessions': serializer.toJson<int>(sessions),
      'seconds': serializer.toJson<int>(seconds),
      'target': serializer.toJson<double?>(target),
    };
  }

  DailyStatRow copyWith({
    String? khatmaUuid,
    String? day,
    double? weightRead,
    int? sessions,
    int? seconds,
    Value<double?> target = const Value.absent(),
  }) => DailyStatRow(
    khatmaUuid: khatmaUuid ?? this.khatmaUuid,
    day: day ?? this.day,
    weightRead: weightRead ?? this.weightRead,
    sessions: sessions ?? this.sessions,
    seconds: seconds ?? this.seconds,
    target: target.present ? target.value : this.target,
  );
  DailyStatRow copyWithCompanion(DailyStatsCompanion data) {
    return DailyStatRow(
      khatmaUuid: data.khatmaUuid.present
          ? data.khatmaUuid.value
          : this.khatmaUuid,
      day: data.day.present ? data.day.value : this.day,
      weightRead: data.weightRead.present
          ? data.weightRead.value
          : this.weightRead,
      sessions: data.sessions.present ? data.sessions.value : this.sessions,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      target: data.target.present ? data.target.value : this.target,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatRow(')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('day: $day, ')
          ..write('weightRead: $weightRead, ')
          ..write('sessions: $sessions, ')
          ..write('seconds: $seconds, ')
          ..write('target: $target')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(khatmaUuid, day, weightRead, sessions, seconds, target);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStatRow &&
          other.khatmaUuid == this.khatmaUuid &&
          other.day == this.day &&
          other.weightRead == this.weightRead &&
          other.sessions == this.sessions &&
          other.seconds == this.seconds &&
          other.target == this.target);
}

class DailyStatsCompanion extends UpdateCompanion<DailyStatRow> {
  final Value<String> khatmaUuid;
  final Value<String> day;
  final Value<double> weightRead;
  final Value<int> sessions;
  final Value<int> seconds;
  final Value<double?> target;
  final Value<int> rowid;
  const DailyStatsCompanion({
    this.khatmaUuid = const Value.absent(),
    this.day = const Value.absent(),
    this.weightRead = const Value.absent(),
    this.sessions = const Value.absent(),
    this.seconds = const Value.absent(),
    this.target = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStatsCompanion.insert({
    required String khatmaUuid,
    required String day,
    required double weightRead,
    required int sessions,
    required int seconds,
    this.target = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : khatmaUuid = Value(khatmaUuid),
       day = Value(day),
       weightRead = Value(weightRead),
       sessions = Value(sessions),
       seconds = Value(seconds);
  static Insertable<DailyStatRow> custom({
    Expression<String>? khatmaUuid,
    Expression<String>? day,
    Expression<double>? weightRead,
    Expression<int>? sessions,
    Expression<int>? seconds,
    Expression<double>? target,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (khatmaUuid != null) 'khatma_uuid': khatmaUuid,
      if (day != null) 'day': day,
      if (weightRead != null) 'weight_read': weightRead,
      if (sessions != null) 'sessions': sessions,
      if (seconds != null) 'seconds': seconds,
      if (target != null) 'target': target,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStatsCompanion copyWith({
    Value<String>? khatmaUuid,
    Value<String>? day,
    Value<double>? weightRead,
    Value<int>? sessions,
    Value<int>? seconds,
    Value<double?>? target,
    Value<int>? rowid,
  }) {
    return DailyStatsCompanion(
      khatmaUuid: khatmaUuid ?? this.khatmaUuid,
      day: day ?? this.day,
      weightRead: weightRead ?? this.weightRead,
      sessions: sessions ?? this.sessions,
      seconds: seconds ?? this.seconds,
      target: target ?? this.target,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (khatmaUuid.present) {
      map['khatma_uuid'] = Variable<String>(khatmaUuid.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (weightRead.present) {
      map['weight_read'] = Variable<double>(weightRead.value);
    }
    if (sessions.present) {
      map['sessions'] = Variable<int>(sessions.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatsCompanion(')
          ..write('khatmaUuid: $khatmaUuid, ')
          ..write('day: $day, ')
          ..write('weightRead: $weightRead, ')
          ..write('sessions: $sessions, ')
          ..write('seconds: $seconds, ')
          ..write('target: $target, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecitationSessionsTable extends RecitationSessions
    with TableInfo<$RecitationSessionsTable, RecitationSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitationSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromVerseMeta = const VerificationMeta(
    'fromVerse',
  );
  @override
  late final GeneratedColumn<int> fromVerse = GeneratedColumn<int>(
    'from_verse',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toVerseMeta = const VerificationMeta(
    'toVerse',
  );
  @override
  late final GeneratedColumn<int> toVerse = GeneratedColumn<int>(
    'to_verse',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sensitivityMeta = const VerificationMeta(
    'sensitivity',
  );
  @override
  late final GeneratedColumn<String> sensitivity = GeneratedColumn<String>(
    'sensitivity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    kind,
    fromVerse,
    toVerse,
    startedAt,
    endedAt,
    accuracy,
    sensitivity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitation_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecitationSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('from_verse')) {
      context.handle(
        _fromVerseMeta,
        fromVerse.isAcceptableOrUnknown(data['from_verse']!, _fromVerseMeta),
      );
    } else if (isInserting) {
      context.missing(_fromVerseMeta);
    }
    if (data.containsKey('to_verse')) {
      context.handle(
        _toVerseMeta,
        toVerse.isAcceptableOrUnknown(data['to_verse']!, _toVerseMeta),
      );
    } else if (isInserting) {
      context.missing(_toVerseMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('sensitivity')) {
      context.handle(
        _sensitivityMeta,
        sensitivity.isAcceptableOrUnknown(
          data['sensitivity']!,
          _sensitivityMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecitationSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecitationSessionRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      fromVerse: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_verse'],
      )!,
      toVerse: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_verse'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      )!,
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      sensitivity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sensitivity'],
      ),
    );
  }

  @override
  $RecitationSessionsTable createAlias(String alias) {
    return $RecitationSessionsTable(attachedDatabase, alias);
  }
}

class RecitationSessionRow extends DataClass
    implements Insertable<RecitationSessionRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;

  /// `voice`, `touch` or `test` ([RecitationKind]).
  final String kind;

  /// First and last verse of the range recited, `ayah.id`.
  final int fromVerse;
  final int toVerse;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Correct words over the words judged, 0..1; null when none was judged.
  final double? accuracy;

  /// The matching strictness of a voice session (`MatchStrictness.name`).
  final String? sensitivity;
  const RecitationSessionRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.kind,
    required this.fromVerse,
    required this.toVerse,
    required this.startedAt,
    required this.endedAt,
    this.accuracy,
    this.sensitivity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['from_verse'] = Variable<int>(fromVerse);
    map['to_verse'] = Variable<int>(toVerse);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['ended_at'] = Variable<DateTime>(endedAt);
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    if (!nullToAbsent || sensitivity != null) {
      map['sensitivity'] = Variable<String>(sensitivity);
    }
    return map;
  }

  RecitationSessionsCompanion toCompanion(bool nullToAbsent) {
    return RecitationSessionsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      kind: Value(kind),
      fromVerse: Value(fromVerse),
      toVerse: Value(toVerse),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      sensitivity: sensitivity == null && nullToAbsent
          ? const Value.absent()
          : Value(sensitivity),
    );
  }

  factory RecitationSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecitationSessionRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      fromVerse: serializer.fromJson<int>(json['fromVerse']),
      toVerse: serializer.fromJson<int>(json['toVerse']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      sensitivity: serializer.fromJson<String?>(json['sensitivity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'fromVerse': serializer.toJson<int>(fromVerse),
      'toVerse': serializer.toJson<int>(toVerse),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime>(endedAt),
      'accuracy': serializer.toJson<double?>(accuracy),
      'sensitivity': serializer.toJson<String?>(sensitivity),
    };
  }

  RecitationSessionRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? kind,
    int? fromVerse,
    int? toVerse,
    DateTime? startedAt,
    DateTime? endedAt,
    Value<double?> accuracy = const Value.absent(),
    Value<String?> sensitivity = const Value.absent(),
  }) => RecitationSessionRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    fromVerse: fromVerse ?? this.fromVerse,
    toVerse: toVerse ?? this.toVerse,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    sensitivity: sensitivity.present ? sensitivity.value : this.sensitivity,
  );
  RecitationSessionRow copyWithCompanion(RecitationSessionsCompanion data) {
    return RecitationSessionRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      fromVerse: data.fromVerse.present ? data.fromVerse.value : this.fromVerse,
      toVerse: data.toVerse.present ? data.toVerse.value : this.toVerse,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      sensitivity: data.sensitivity.present
          ? data.sensitivity.value
          : this.sensitivity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecitationSessionRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('fromVerse: $fromVerse, ')
          ..write('toVerse: $toVerse, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('accuracy: $accuracy, ')
          ..write('sensitivity: $sensitivity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    kind,
    fromVerse,
    toVerse,
    startedAt,
    endedAt,
    accuracy,
    sensitivity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecitationSessionRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.fromVerse == this.fromVerse &&
          other.toVerse == this.toVerse &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.accuracy == this.accuracy &&
          other.sensitivity == this.sensitivity);
}

class RecitationSessionsCompanion
    extends UpdateCompanion<RecitationSessionRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> kind;
  final Value<int> fromVerse;
  final Value<int> toVerse;
  final Value<DateTime> startedAt;
  final Value<DateTime> endedAt;
  final Value<double?> accuracy;
  final Value<String?> sensitivity;
  const RecitationSessionsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.fromVerse = const Value.absent(),
    this.toVerse = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.sensitivity = const Value.absent(),
  });
  RecitationSessionsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String kind,
    required int fromVerse,
    required int toVerse,
    required DateTime startedAt,
    required DateTime endedAt,
    this.accuracy = const Value.absent(),
    this.sensitivity = const Value.absent(),
  }) : kind = Value(kind),
       fromVerse = Value(fromVerse),
       toVerse = Value(toVerse),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt);
  static Insertable<RecitationSessionRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? fromVerse,
    Expression<int>? toVerse,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? accuracy,
    Expression<String>? sensitivity,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (fromVerse != null) 'from_verse': fromVerse,
      if (toVerse != null) 'to_verse': toVerse,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (accuracy != null) 'accuracy': accuracy,
      if (sensitivity != null) 'sensitivity': sensitivity,
    });
  }

  RecitationSessionsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? kind,
    Value<int>? fromVerse,
    Value<int>? toVerse,
    Value<DateTime>? startedAt,
    Value<DateTime>? endedAt,
    Value<double?>? accuracy,
    Value<String?>? sensitivity,
  }) {
    return RecitationSessionsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      fromVerse: fromVerse ?? this.fromVerse,
      toVerse: toVerse ?? this.toVerse,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      accuracy: accuracy ?? this.accuracy,
      sensitivity: sensitivity ?? this.sensitivity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (fromVerse.present) {
      map['from_verse'] = Variable<int>(fromVerse.value);
    }
    if (toVerse.present) {
      map['to_verse'] = Variable<int>(toVerse.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (sensitivity.present) {
      map['sensitivity'] = Variable<String>(sensitivity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationSessionsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('fromVerse: $fromVerse, ')
          ..write('toVerse: $toVerse, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('accuracy: $accuracy, ')
          ..write('sensitivity: $sensitivity')
          ..write(')'))
        .toString();
  }
}

class $RecitationVersesTable extends RecitationVerses
    with TableInfo<$RecitationVersesTable, RecitationVerseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitationVersesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionMeta = const VerificationMeta(
    'session',
  );
  @override
  late final GeneratedColumn<String> session = GeneratedColumn<String>(
    'session',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseMeta = const VerificationMeta('verse');
  @override
  late final GeneratedColumn<int> verse = GeneratedColumn<int>(
    'verse',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<int> words = GeneratedColumn<int>(
    'words',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<int> wrong = GeneratedColumn<int>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<int> skipped = GeneratedColumn<int>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctedMeta = const VerificationMeta(
    'corrected',
  );
  @override
  late final GeneratedColumn<int> corrected = GeneratedColumn<int>(
    'corrected',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _doubtfulMeta = const VerificationMeta(
    'doubtful',
  );
  @override
  late final GeneratedColumn<int> doubtful = GeneratedColumn<int>(
    'doubtful',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    session,
    verse,
    accuracy,
    words,
    wrong,
    skipped,
    corrected,
    doubtful,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitation_verse';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecitationVerseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session')) {
      context.handle(
        _sessionMeta,
        session.isAcceptableOrUnknown(data['session']!, _sessionMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionMeta);
    }
    if (data.containsKey('verse')) {
      context.handle(
        _verseMeta,
        verse.isAcceptableOrUnknown(data['verse']!, _verseMeta),
      );
    } else if (isInserting) {
      context.missing(_verseMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('words')) {
      context.handle(
        _wordsMeta,
        words.isAcceptableOrUnknown(data['words']!, _wordsMeta),
      );
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    if (data.containsKey('corrected')) {
      context.handle(
        _correctedMeta,
        corrected.isAcceptableOrUnknown(data['corrected']!, _correctedMeta),
      );
    }
    if (data.containsKey('doubtful')) {
      context.handle(
        _doubtfulMeta,
        doubtful.isAcceptableOrUnknown(data['doubtful']!, _doubtfulMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {session, verse},
  ];
  @override
  RecitationVerseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecitationVerseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      session: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session'],
      )!,
      verse: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verse'],
      )!,
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      words: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong'],
      )!,
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skipped'],
      )!,
      corrected: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}corrected'],
      )!,
      doubtful: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}doubtful'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $RecitationVersesTable createAlias(String alias) {
    return $RecitationVersesTable(attachedDatabase, alias);
  }
}

class RecitationVerseRow extends DataClass
    implements Insertable<RecitationVerseRow> {
  final int id;

  /// The session's uuid.
  final String session;

  /// `ayah.id`.
  final int verse;
  final double? accuracy;
  final int words;
  final int wrong;
  final int skipped;
  final int corrected;
  final int doubtful;

  /// When it was recited (the session's end), for the latest result.
  final DateTime at;
  const RecitationVerseRow({
    required this.id,
    required this.session,
    required this.verse,
    this.accuracy,
    required this.words,
    required this.wrong,
    required this.skipped,
    required this.corrected,
    required this.doubtful,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session'] = Variable<String>(session);
    map['verse'] = Variable<int>(verse);
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    map['words'] = Variable<int>(words);
    map['wrong'] = Variable<int>(wrong);
    map['skipped'] = Variable<int>(skipped);
    map['corrected'] = Variable<int>(corrected);
    map['doubtful'] = Variable<int>(doubtful);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  RecitationVersesCompanion toCompanion(bool nullToAbsent) {
    return RecitationVersesCompanion(
      id: Value(id),
      session: Value(session),
      verse: Value(verse),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      words: Value(words),
      wrong: Value(wrong),
      skipped: Value(skipped),
      corrected: Value(corrected),
      doubtful: Value(doubtful),
      at: Value(at),
    );
  }

  factory RecitationVerseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecitationVerseRow(
      id: serializer.fromJson<int>(json['id']),
      session: serializer.fromJson<String>(json['session']),
      verse: serializer.fromJson<int>(json['verse']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      words: serializer.fromJson<int>(json['words']),
      wrong: serializer.fromJson<int>(json['wrong']),
      skipped: serializer.fromJson<int>(json['skipped']),
      corrected: serializer.fromJson<int>(json['corrected']),
      doubtful: serializer.fromJson<int>(json['doubtful']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'session': serializer.toJson<String>(session),
      'verse': serializer.toJson<int>(verse),
      'accuracy': serializer.toJson<double?>(accuracy),
      'words': serializer.toJson<int>(words),
      'wrong': serializer.toJson<int>(wrong),
      'skipped': serializer.toJson<int>(skipped),
      'corrected': serializer.toJson<int>(corrected),
      'doubtful': serializer.toJson<int>(doubtful),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  RecitationVerseRow copyWith({
    int? id,
    String? session,
    int? verse,
    Value<double?> accuracy = const Value.absent(),
    int? words,
    int? wrong,
    int? skipped,
    int? corrected,
    int? doubtful,
    DateTime? at,
  }) => RecitationVerseRow(
    id: id ?? this.id,
    session: session ?? this.session,
    verse: verse ?? this.verse,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    words: words ?? this.words,
    wrong: wrong ?? this.wrong,
    skipped: skipped ?? this.skipped,
    corrected: corrected ?? this.corrected,
    doubtful: doubtful ?? this.doubtful,
    at: at ?? this.at,
  );
  RecitationVerseRow copyWithCompanion(RecitationVersesCompanion data) {
    return RecitationVerseRow(
      id: data.id.present ? data.id.value : this.id,
      session: data.session.present ? data.session.value : this.session,
      verse: data.verse.present ? data.verse.value : this.verse,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      words: data.words.present ? data.words.value : this.words,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
      corrected: data.corrected.present ? data.corrected.value : this.corrected,
      doubtful: data.doubtful.present ? data.doubtful.value : this.doubtful,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecitationVerseRow(')
          ..write('id: $id, ')
          ..write('session: $session, ')
          ..write('verse: $verse, ')
          ..write('accuracy: $accuracy, ')
          ..write('words: $words, ')
          ..write('wrong: $wrong, ')
          ..write('skipped: $skipped, ')
          ..write('corrected: $corrected, ')
          ..write('doubtful: $doubtful, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    session,
    verse,
    accuracy,
    words,
    wrong,
    skipped,
    corrected,
    doubtful,
    at,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecitationVerseRow &&
          other.id == this.id &&
          other.session == this.session &&
          other.verse == this.verse &&
          other.accuracy == this.accuracy &&
          other.words == this.words &&
          other.wrong == this.wrong &&
          other.skipped == this.skipped &&
          other.corrected == this.corrected &&
          other.doubtful == this.doubtful &&
          other.at == this.at);
}

class RecitationVersesCompanion extends UpdateCompanion<RecitationVerseRow> {
  final Value<int> id;
  final Value<String> session;
  final Value<int> verse;
  final Value<double?> accuracy;
  final Value<int> words;
  final Value<int> wrong;
  final Value<int> skipped;
  final Value<int> corrected;
  final Value<int> doubtful;
  final Value<DateTime> at;
  const RecitationVersesCompanion({
    this.id = const Value.absent(),
    this.session = const Value.absent(),
    this.verse = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.words = const Value.absent(),
    this.wrong = const Value.absent(),
    this.skipped = const Value.absent(),
    this.corrected = const Value.absent(),
    this.doubtful = const Value.absent(),
    this.at = const Value.absent(),
  });
  RecitationVersesCompanion.insert({
    this.id = const Value.absent(),
    required String session,
    required int verse,
    this.accuracy = const Value.absent(),
    this.words = const Value.absent(),
    this.wrong = const Value.absent(),
    this.skipped = const Value.absent(),
    this.corrected = const Value.absent(),
    this.doubtful = const Value.absent(),
    required DateTime at,
  }) : session = Value(session),
       verse = Value(verse),
       at = Value(at);
  static Insertable<RecitationVerseRow> custom({
    Expression<int>? id,
    Expression<String>? session,
    Expression<int>? verse,
    Expression<double>? accuracy,
    Expression<int>? words,
    Expression<int>? wrong,
    Expression<int>? skipped,
    Expression<int>? corrected,
    Expression<int>? doubtful,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (session != null) 'session': session,
      if (verse != null) 'verse': verse,
      if (accuracy != null) 'accuracy': accuracy,
      if (words != null) 'words': words,
      if (wrong != null) 'wrong': wrong,
      if (skipped != null) 'skipped': skipped,
      if (corrected != null) 'corrected': corrected,
      if (doubtful != null) 'doubtful': doubtful,
      if (at != null) 'at': at,
    });
  }

  RecitationVersesCompanion copyWith({
    Value<int>? id,
    Value<String>? session,
    Value<int>? verse,
    Value<double?>? accuracy,
    Value<int>? words,
    Value<int>? wrong,
    Value<int>? skipped,
    Value<int>? corrected,
    Value<int>? doubtful,
    Value<DateTime>? at,
  }) {
    return RecitationVersesCompanion(
      id: id ?? this.id,
      session: session ?? this.session,
      verse: verse ?? this.verse,
      accuracy: accuracy ?? this.accuracy,
      words: words ?? this.words,
      wrong: wrong ?? this.wrong,
      skipped: skipped ?? this.skipped,
      corrected: corrected ?? this.corrected,
      doubtful: doubtful ?? this.doubtful,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (session.present) {
      map['session'] = Variable<String>(session.value);
    }
    if (verse.present) {
      map['verse'] = Variable<int>(verse.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (words.present) {
      map['words'] = Variable<int>(words.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<int>(wrong.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<int>(skipped.value);
    }
    if (corrected.present) {
      map['corrected'] = Variable<int>(corrected.value);
    }
    if (doubtful.present) {
      map['doubtful'] = Variable<int>(doubtful.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationVersesCompanion(')
          ..write('id: $id, ')
          ..write('session: $session, ')
          ..write('verse: $verse, ')
          ..write('accuracy: $accuracy, ')
          ..write('words: $words, ')
          ..write('wrong: $wrong, ')
          ..write('skipped: $skipped, ')
          ..write('corrected: $corrected, ')
          ..write('doubtful: $doubtful, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $RecitationWordsTable extends RecitationWords
    with TableInfo<$RecitationWordsTable, RecitationWordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitationWordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionMeta = const VerificationMeta(
    'session',
  );
  @override
  late final GeneratedColumn<String> session = GeneratedColumn<String>(
    'session',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseMeta = const VerificationMeta('verse');
  @override
  late final GeneratedColumn<int> verse = GeneratedColumn<int>(
    'verse',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<int> word = GeneratedColumn<int>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, session, verse, word, kind, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitation_word';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecitationWordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session')) {
      context.handle(
        _sessionMeta,
        session.isAcceptableOrUnknown(data['session']!, _sessionMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionMeta);
    }
    if (data.containsKey('verse')) {
      context.handle(
        _verseMeta,
        verse.isAcceptableOrUnknown(data['verse']!, _verseMeta),
      );
    } else if (isInserting) {
      context.missing(_verseMeta);
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {session, verse, word},
  ];
  @override
  RecitationWordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecitationWordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      session: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session'],
      )!,
      verse: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verse'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $RecitationWordsTable createAlias(String alias) {
    return $RecitationWordsTable(attachedDatabase, alias);
  }
}

class RecitationWordRow extends DataClass
    implements Insertable<RecitationWordRow> {
  final int id;
  final String session;
  final int verse;
  final int word;

  /// `wrong` or `skipped`.
  final String kind;
  final DateTime at;
  const RecitationWordRow({
    required this.id,
    required this.session,
    required this.verse,
    required this.word,
    required this.kind,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session'] = Variable<String>(session);
    map['verse'] = Variable<int>(verse);
    map['word'] = Variable<int>(word);
    map['kind'] = Variable<String>(kind);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  RecitationWordsCompanion toCompanion(bool nullToAbsent) {
    return RecitationWordsCompanion(
      id: Value(id),
      session: Value(session),
      verse: Value(verse),
      word: Value(word),
      kind: Value(kind),
      at: Value(at),
    );
  }

  factory RecitationWordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecitationWordRow(
      id: serializer.fromJson<int>(json['id']),
      session: serializer.fromJson<String>(json['session']),
      verse: serializer.fromJson<int>(json['verse']),
      word: serializer.fromJson<int>(json['word']),
      kind: serializer.fromJson<String>(json['kind']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'session': serializer.toJson<String>(session),
      'verse': serializer.toJson<int>(verse),
      'word': serializer.toJson<int>(word),
      'kind': serializer.toJson<String>(kind),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  RecitationWordRow copyWith({
    int? id,
    String? session,
    int? verse,
    int? word,
    String? kind,
    DateTime? at,
  }) => RecitationWordRow(
    id: id ?? this.id,
    session: session ?? this.session,
    verse: verse ?? this.verse,
    word: word ?? this.word,
    kind: kind ?? this.kind,
    at: at ?? this.at,
  );
  RecitationWordRow copyWithCompanion(RecitationWordsCompanion data) {
    return RecitationWordRow(
      id: data.id.present ? data.id.value : this.id,
      session: data.session.present ? data.session.value : this.session,
      verse: data.verse.present ? data.verse.value : this.verse,
      word: data.word.present ? data.word.value : this.word,
      kind: data.kind.present ? data.kind.value : this.kind,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecitationWordRow(')
          ..write('id: $id, ')
          ..write('session: $session, ')
          ..write('verse: $verse, ')
          ..write('word: $word, ')
          ..write('kind: $kind, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, session, verse, word, kind, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecitationWordRow &&
          other.id == this.id &&
          other.session == this.session &&
          other.verse == this.verse &&
          other.word == this.word &&
          other.kind == this.kind &&
          other.at == this.at);
}

class RecitationWordsCompanion extends UpdateCompanion<RecitationWordRow> {
  final Value<int> id;
  final Value<String> session;
  final Value<int> verse;
  final Value<int> word;
  final Value<String> kind;
  final Value<DateTime> at;
  const RecitationWordsCompanion({
    this.id = const Value.absent(),
    this.session = const Value.absent(),
    this.verse = const Value.absent(),
    this.word = const Value.absent(),
    this.kind = const Value.absent(),
    this.at = const Value.absent(),
  });
  RecitationWordsCompanion.insert({
    this.id = const Value.absent(),
    required String session,
    required int verse,
    required int word,
    required String kind,
    required DateTime at,
  }) : session = Value(session),
       verse = Value(verse),
       word = Value(word),
       kind = Value(kind),
       at = Value(at);
  static Insertable<RecitationWordRow> custom({
    Expression<int>? id,
    Expression<String>? session,
    Expression<int>? verse,
    Expression<int>? word,
    Expression<String>? kind,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (session != null) 'session': session,
      if (verse != null) 'verse': verse,
      if (word != null) 'word': word,
      if (kind != null) 'kind': kind,
      if (at != null) 'at': at,
    });
  }

  RecitationWordsCompanion copyWith({
    Value<int>? id,
    Value<String>? session,
    Value<int>? verse,
    Value<int>? word,
    Value<String>? kind,
    Value<DateTime>? at,
  }) {
    return RecitationWordsCompanion(
      id: id ?? this.id,
      session: session ?? this.session,
      verse: verse ?? this.verse,
      word: word ?? this.word,
      kind: kind ?? this.kind,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (session.present) {
      map['session'] = Variable<String>(session.value);
    }
    if (verse.present) {
      map['verse'] = Variable<int>(verse.value);
    }
    if (word.present) {
      map['word'] = Variable<int>(word.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationWordsCompanion(')
          ..write('id: $id, ')
          ..write('session: $session, ')
          ..write('verse: $verse, ')
          ..write('word: $word, ')
          ..write('kind: $kind, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $HifzGoalsTable extends HifzGoals
    with TableInfo<$HifzGoalsTable, HifzGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HifzGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _templateMeta = const VerificationMeta(
    'template',
  );
  @override
  late final GeneratedColumn<String> template = GeneratedColumn<String>(
    'template',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rangeStartMeta = const VerificationMeta(
    'rangeStart',
  );
  @override
  late final GeneratedColumn<int> rangeStart = GeneratedColumn<int>(
    'range_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeEndMeta = const VerificationMeta(
    'rangeEnd',
  );
  @override
  late final GeneratedColumn<int> rangeEnd = GeneratedColumn<int>(
    'range_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planFromMeta = const VerificationMeta(
    'planFrom',
  );
  @override
  late final GeneratedColumn<String> planFrom = GeneratedColumn<String>(
    'plan_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyWeightMeta = const VerificationMeta(
    'dailyWeight',
  );
  @override
  late final GeneratedColumn<double> dailyWeight = GeneratedColumn<double>(
    'daily_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('page'),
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
  static const VerificationMeta _pausesMeta = const VerificationMeta('pauses');
  @override
  late final GeneratedColumn<String> pauses = GeneratedColumn<String>(
    'pauses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _recoveryMeta = const VerificationMeta(
    'recovery',
  );
  @override
  late final GeneratedColumn<String> recovery = GeneratedColumn<String>(
    'recovery',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<int> reminderTime = GeneratedColumn<int>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewMeta = const VerificationMeta('review');
  @override
  late final GeneratedColumn<bool> review = GeneratedColumn<bool>(
    'review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    template,
    rangeStart,
    rangeEnd,
    startDate,
    targetDate,
    planFrom,
    dailyWeight,
    unit,
    status,
    pauses,
    recovery,
    reminderTime,
    review,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hifz_goal';
  @override
  VerificationContext validateIntegrity(
    Insertable<HifzGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template')) {
      context.handle(
        _templateMeta,
        template.isAcceptableOrUnknown(data['template']!, _templateMeta),
      );
    }
    if (data.containsKey('range_start')) {
      context.handle(
        _rangeStartMeta,
        rangeStart.isAcceptableOrUnknown(data['range_start']!, _rangeStartMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeStartMeta);
    }
    if (data.containsKey('range_end')) {
      context.handle(
        _rangeEndMeta,
        rangeEnd.isAcceptableOrUnknown(data['range_end']!, _rangeEndMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeEndMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('plan_from')) {
      context.handle(
        _planFromMeta,
        planFrom.isAcceptableOrUnknown(data['plan_from']!, _planFromMeta),
      );
    }
    if (data.containsKey('daily_weight')) {
      context.handle(
        _dailyWeightMeta,
        dailyWeight.isAcceptableOrUnknown(
          data['daily_weight']!,
          _dailyWeightMeta,
        ),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('pauses')) {
      context.handle(
        _pausesMeta,
        pauses.isAcceptableOrUnknown(data['pauses']!, _pausesMeta),
      );
    }
    if (data.containsKey('recovery')) {
      context.handle(
        _recoveryMeta,
        recovery.isAcceptableOrUnknown(data['recovery']!, _recoveryMeta),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('review')) {
      context.handle(
        _reviewMeta,
        review.isAcceptableOrUnknown(data['review']!, _reviewMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HifzGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HifzGoalRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      template: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template'],
      ),
      rangeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_start'],
      )!,
      rangeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_end'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      planFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_from'],
      ),
      dailyWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_weight'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      pauses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pauses'],
      )!,
      recovery: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery'],
      ),
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_time'],
      ),
      review: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review'],
      )!,
    );
  }

  @override
  $HifzGoalsTable createAlias(String alias) {
    return $HifzGoalsTable(attachedDatabase, alias);
  }
}

class HifzGoalRow extends DataClass implements Insertable<HifzGoalRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;

  /// A template's id ([GoalTemplate.name]), or null for an open goal.
  final String? template;

  /// Verses, `ayah.id`, both ends included.
  final int rangeStart;
  final int rangeEnd;

  /// `yyyy-MM-dd`; [targetDate] null for an open-ended goal.
  final String startDate;
  final String? targetDate;

  /// The day the pace is counted from after a catch-up; null: [startDate].
  final String? planFrom;

  /// Madina pages a day, when set by amount.
  final double? dailyWeight;

  /// `WirdUnit.name`: where a day's portion ends.
  final String unit;

  /// `active`, `paused`, `completed` or `cancelled`.
  final String status;

  /// Pauses as JSON `[["2026-10-01","2026-10-04"], ["2026-10-09", null]]`.
  final String pauses;

  /// A chosen catch-up ([RecoveryChoice.toJson]).
  final String? recovery;

  /// Daily reminder, minutes after midnight; null for none.
  final int? reminderTime;

  /// A review goal (a hizb a week, fixing a surah): only recitations made
  /// since it began count. A memorizing goal counts every mastered verse.
  final bool review;
  const HifzGoalRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    this.template,
    required this.rangeStart,
    required this.rangeEnd,
    required this.startDate,
    this.targetDate,
    this.planFrom,
    this.dailyWeight,
    required this.unit,
    required this.status,
    required this.pauses,
    this.recovery,
    this.reminderTime,
    required this.review,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || template != null) {
      map['template'] = Variable<String>(template);
    }
    map['range_start'] = Variable<int>(rangeStart);
    map['range_end'] = Variable<int>(rangeEnd);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || planFrom != null) {
      map['plan_from'] = Variable<String>(planFrom);
    }
    if (!nullToAbsent || dailyWeight != null) {
      map['daily_weight'] = Variable<double>(dailyWeight);
    }
    map['unit'] = Variable<String>(unit);
    map['status'] = Variable<String>(status);
    map['pauses'] = Variable<String>(pauses);
    if (!nullToAbsent || recovery != null) {
      map['recovery'] = Variable<String>(recovery);
    }
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<int>(reminderTime);
    }
    map['review'] = Variable<bool>(review);
    return map;
  }

  HifzGoalsCompanion toCompanion(bool nullToAbsent) {
    return HifzGoalsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      template: template == null && nullToAbsent
          ? const Value.absent()
          : Value(template),
      rangeStart: Value(rangeStart),
      rangeEnd: Value(rangeEnd),
      startDate: Value(startDate),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      planFrom: planFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(planFrom),
      dailyWeight: dailyWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyWeight),
      unit: Value(unit),
      status: Value(status),
      pauses: Value(pauses),
      recovery: recovery == null && nullToAbsent
          ? const Value.absent()
          : Value(recovery),
      reminderTime: reminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTime),
      review: Value(review),
    );
  }

  factory HifzGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HifzGoalRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      template: serializer.fromJson<String?>(json['template']),
      rangeStart: serializer.fromJson<int>(json['rangeStart']),
      rangeEnd: serializer.fromJson<int>(json['rangeEnd']),
      startDate: serializer.fromJson<String>(json['startDate']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      planFrom: serializer.fromJson<String?>(json['planFrom']),
      dailyWeight: serializer.fromJson<double?>(json['dailyWeight']),
      unit: serializer.fromJson<String>(json['unit']),
      status: serializer.fromJson<String>(json['status']),
      pauses: serializer.fromJson<String>(json['pauses']),
      recovery: serializer.fromJson<String?>(json['recovery']),
      reminderTime: serializer.fromJson<int?>(json['reminderTime']),
      review: serializer.fromJson<bool>(json['review']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'template': serializer.toJson<String?>(template),
      'rangeStart': serializer.toJson<int>(rangeStart),
      'rangeEnd': serializer.toJson<int>(rangeEnd),
      'startDate': serializer.toJson<String>(startDate),
      'targetDate': serializer.toJson<String?>(targetDate),
      'planFrom': serializer.toJson<String?>(planFrom),
      'dailyWeight': serializer.toJson<double?>(dailyWeight),
      'unit': serializer.toJson<String>(unit),
      'status': serializer.toJson<String>(status),
      'pauses': serializer.toJson<String>(pauses),
      'recovery': serializer.toJson<String?>(recovery),
      'reminderTime': serializer.toJson<int?>(reminderTime),
      'review': serializer.toJson<bool>(review),
    };
  }

  HifzGoalRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    Value<String?> template = const Value.absent(),
    int? rangeStart,
    int? rangeEnd,
    String? startDate,
    Value<String?> targetDate = const Value.absent(),
    Value<String?> planFrom = const Value.absent(),
    Value<double?> dailyWeight = const Value.absent(),
    String? unit,
    String? status,
    String? pauses,
    Value<String?> recovery = const Value.absent(),
    Value<int?> reminderTime = const Value.absent(),
    bool? review,
  }) => HifzGoalRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    template: template.present ? template.value : this.template,
    rangeStart: rangeStart ?? this.rangeStart,
    rangeEnd: rangeEnd ?? this.rangeEnd,
    startDate: startDate ?? this.startDate,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    planFrom: planFrom.present ? planFrom.value : this.planFrom,
    dailyWeight: dailyWeight.present ? dailyWeight.value : this.dailyWeight,
    unit: unit ?? this.unit,
    status: status ?? this.status,
    pauses: pauses ?? this.pauses,
    recovery: recovery.present ? recovery.value : this.recovery,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    review: review ?? this.review,
  );
  HifzGoalRow copyWithCompanion(HifzGoalsCompanion data) {
    return HifzGoalRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      template: data.template.present ? data.template.value : this.template,
      rangeStart: data.rangeStart.present
          ? data.rangeStart.value
          : this.rangeStart,
      rangeEnd: data.rangeEnd.present ? data.rangeEnd.value : this.rangeEnd,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      planFrom: data.planFrom.present ? data.planFrom.value : this.planFrom,
      dailyWeight: data.dailyWeight.present
          ? data.dailyWeight.value
          : this.dailyWeight,
      unit: data.unit.present ? data.unit.value : this.unit,
      status: data.status.present ? data.status.value : this.status,
      pauses: data.pauses.present ? data.pauses.value : this.pauses,
      recovery: data.recovery.present ? data.recovery.value : this.recovery,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      review: data.review.present ? data.review.value : this.review,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HifzGoalRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('template: $template, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('planFrom: $planFrom, ')
          ..write('dailyWeight: $dailyWeight, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('pauses: $pauses, ')
          ..write('recovery: $recovery, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('review: $review')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    template,
    rangeStart,
    rangeEnd,
    startDate,
    targetDate,
    planFrom,
    dailyWeight,
    unit,
    status,
    pauses,
    recovery,
    reminderTime,
    review,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HifzGoalRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.template == this.template &&
          other.rangeStart == this.rangeStart &&
          other.rangeEnd == this.rangeEnd &&
          other.startDate == this.startDate &&
          other.targetDate == this.targetDate &&
          other.planFrom == this.planFrom &&
          other.dailyWeight == this.dailyWeight &&
          other.unit == this.unit &&
          other.status == this.status &&
          other.pauses == this.pauses &&
          other.recovery == this.recovery &&
          other.reminderTime == this.reminderTime &&
          other.review == this.review);
}

class HifzGoalsCompanion extends UpdateCompanion<HifzGoalRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String?> template;
  final Value<int> rangeStart;
  final Value<int> rangeEnd;
  final Value<String> startDate;
  final Value<String?> targetDate;
  final Value<String?> planFrom;
  final Value<double?> dailyWeight;
  final Value<String> unit;
  final Value<String> status;
  final Value<String> pauses;
  final Value<String?> recovery;
  final Value<int?> reminderTime;
  final Value<bool> review;
  const HifzGoalsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.template = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.planFrom = const Value.absent(),
    this.dailyWeight = const Value.absent(),
    this.unit = const Value.absent(),
    this.status = const Value.absent(),
    this.pauses = const Value.absent(),
    this.recovery = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.review = const Value.absent(),
  });
  HifzGoalsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.template = const Value.absent(),
    required int rangeStart,
    required int rangeEnd,
    required String startDate,
    this.targetDate = const Value.absent(),
    this.planFrom = const Value.absent(),
    this.dailyWeight = const Value.absent(),
    this.unit = const Value.absent(),
    this.status = const Value.absent(),
    this.pauses = const Value.absent(),
    this.recovery = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.review = const Value.absent(),
  }) : rangeStart = Value(rangeStart),
       rangeEnd = Value(rangeEnd),
       startDate = Value(startDate);
  static Insertable<HifzGoalRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? template,
    Expression<int>? rangeStart,
    Expression<int>? rangeEnd,
    Expression<String>? startDate,
    Expression<String>? targetDate,
    Expression<String>? planFrom,
    Expression<double>? dailyWeight,
    Expression<String>? unit,
    Expression<String>? status,
    Expression<String>? pauses,
    Expression<String>? recovery,
    Expression<int>? reminderTime,
    Expression<bool>? review,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (template != null) 'template': template,
      if (rangeStart != null) 'range_start': rangeStart,
      if (rangeEnd != null) 'range_end': rangeEnd,
      if (startDate != null) 'start_date': startDate,
      if (targetDate != null) 'target_date': targetDate,
      if (planFrom != null) 'plan_from': planFrom,
      if (dailyWeight != null) 'daily_weight': dailyWeight,
      if (unit != null) 'unit': unit,
      if (status != null) 'status': status,
      if (pauses != null) 'pauses': pauses,
      if (recovery != null) 'recovery': recovery,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (review != null) 'review': review,
    });
  }

  HifzGoalsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String?>? template,
    Value<int>? rangeStart,
    Value<int>? rangeEnd,
    Value<String>? startDate,
    Value<String?>? targetDate,
    Value<String?>? planFrom,
    Value<double?>? dailyWeight,
    Value<String>? unit,
    Value<String>? status,
    Value<String>? pauses,
    Value<String?>? recovery,
    Value<int?>? reminderTime,
    Value<bool>? review,
  }) {
    return HifzGoalsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      template: template ?? this.template,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      planFrom: planFrom ?? this.planFrom,
      dailyWeight: dailyWeight ?? this.dailyWeight,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      pauses: pauses ?? this.pauses,
      recovery: recovery ?? this.recovery,
      reminderTime: reminderTime ?? this.reminderTime,
      review: review ?? this.review,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (template.present) {
      map['template'] = Variable<String>(template.value);
    }
    if (rangeStart.present) {
      map['range_start'] = Variable<int>(rangeStart.value);
    }
    if (rangeEnd.present) {
      map['range_end'] = Variable<int>(rangeEnd.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (planFrom.present) {
      map['plan_from'] = Variable<String>(planFrom.value);
    }
    if (dailyWeight.present) {
      map['daily_weight'] = Variable<double>(dailyWeight.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pauses.present) {
      map['pauses'] = Variable<String>(pauses.value);
    }
    if (recovery.present) {
      map['recovery'] = Variable<String>(recovery.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<int>(reminderTime.value);
    }
    if (review.present) {
      map['review'] = Variable<bool>(review.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HifzGoalsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('template: $template, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('planFrom: $planFrom, ')
          ..write('dailyWeight: $dailyWeight, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('pauses: $pauses, ')
          ..write('recovery: $recovery, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('review: $review')
          ..write(')'))
        .toString();
  }
}

class $TasbihDhikrsTable extends TasbihDhikrs
    with TableInfo<$TasbihDhikrsTable, TasbihDhikrRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbihDhikrsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    uuid,
    updatedAt,
    deletedAt,
    id,
    body,
    reference,
    target,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbih_dhikr';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasbihDhikrRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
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
  TasbihDhikrRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbihDhikrRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $TasbihDhikrsTable createAlias(String alias) {
    return $TasbihDhikrsTable(attachedDatabase, alias);
  }
}

class TasbihDhikrRow extends DataClass implements Insertable<TasbihDhikrRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String body;

  /// The reader's own note of where it is from; optional.
  final String? reference;

  /// The count to a round; null for none.
  final int? target;
  final int sortOrder;
  const TasbihDhikrRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.body,
    this.reference,
    this.target,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<int>(target);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  TasbihDhikrsCompanion toCompanion(bool nullToAbsent) {
    return TasbihDhikrsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      body: Value(body),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      sortOrder: Value(sortOrder),
    );
  }

  factory TasbihDhikrRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbihDhikrRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      body: serializer.fromJson<String>(json['body']),
      reference: serializer.fromJson<String?>(json['reference']),
      target: serializer.fromJson<int?>(json['target']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'body': serializer.toJson<String>(body),
      'reference': serializer.toJson<String?>(reference),
      'target': serializer.toJson<int?>(target),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  TasbihDhikrRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? body,
    Value<String?> reference = const Value.absent(),
    Value<int?> target = const Value.absent(),
    int? sortOrder,
  }) => TasbihDhikrRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    body: body ?? this.body,
    reference: reference.present ? reference.value : this.reference,
    target: target.present ? target.value : this.target,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  TasbihDhikrRow copyWithCompanion(TasbihDhikrsCompanion data) {
    return TasbihDhikrRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      body: data.body.present ? data.body.value : this.body,
      reference: data.reference.present ? data.reference.value : this.reference,
      target: data.target.present ? data.target.value : this.target,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbihDhikrRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('reference: $reference, ')
          ..write('target: $target, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    body,
    reference,
    target,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbihDhikrRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.body == this.body &&
          other.reference == this.reference &&
          other.target == this.target &&
          other.sortOrder == this.sortOrder);
}

class TasbihDhikrsCompanion extends UpdateCompanion<TasbihDhikrRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> body;
  final Value<String?> reference;
  final Value<int?> target;
  final Value<int> sortOrder;
  const TasbihDhikrsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.body = const Value.absent(),
    this.reference = const Value.absent(),
    this.target = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  TasbihDhikrsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String body,
    this.reference = const Value.absent(),
    this.target = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : body = Value(body);
  static Insertable<TasbihDhikrRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? body,
    Expression<String>? reference,
    Expression<int>? target,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (body != null) 'body': body,
      if (reference != null) 'reference': reference,
      if (target != null) 'target': target,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  TasbihDhikrsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? body,
    Value<String?>? reference,
    Value<int?>? target,
    Value<int>? sortOrder,
  }) {
    return TasbihDhikrsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      body: body ?? this.body,
      reference: reference ?? this.reference,
      target: target ?? this.target,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasbihDhikrsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('reference: $reference, ')
          ..write('target: $target, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $TasbihDaysTable extends TasbihDays
    with TableInfo<$TasbihDaysTable, TasbihDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbihDaysTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dhikrMeta = const VerificationMeta('dhikr');
  @override
  late final GeneratedColumn<String> dhikr = GeneratedColumn<String>(
    'dhikr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _roundsMeta = const VerificationMeta('rounds');
  @override
  late final GeneratedColumn<int> rounds = GeneratedColumn<int>(
    'rounds',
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    dhikr,
    count,
    rounds,
    updatedAt,
    device,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbih_day';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasbihDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('dhikr')) {
      context.handle(
        _dhikrMeta,
        dhikr.isAcceptableOrUnknown(data['dhikr']!, _dhikrMeta),
      );
    } else if (isInserting) {
      context.missing(_dhikrMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    if (data.containsKey('rounds')) {
      context.handle(
        _roundsMeta,
        rounds.isAcceptableOrUnknown(data['rounds']!, _roundsMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {day, dhikr, device},
  ];
  @override
  TasbihDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbihDayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      dhikr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dhikr'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      rounds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounds'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
    );
  }

  @override
  $TasbihDaysTable createAlias(String alias) {
    return $TasbihDaysTable(attachedDatabase, alias);
  }
}

class TasbihDayRow extends DataClass implements Insertable<TasbihDayRow> {
  final int id;
  final String day;

  /// `app:<id>` for the app's adhkar, `user:<uuid>` for the reader's.
  final String dhikr;
  final int count;
  final int rounds;
  final DateTime updatedAt;

  /// The device that counted: empty for this device, another device's
  /// sync id for counts that came through «المزامنة». A day's total is the
  /// sum over devices.
  final String device;
  const TasbihDayRow({
    required this.id,
    required this.day,
    required this.dhikr,
    required this.count,
    required this.rounds,
    required this.updatedAt,
    required this.device,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day'] = Variable<String>(day);
    map['dhikr'] = Variable<String>(dhikr);
    map['count'] = Variable<int>(count);
    map['rounds'] = Variable<int>(rounds);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['device'] = Variable<String>(device);
    return map;
  }

  TasbihDaysCompanion toCompanion(bool nullToAbsent) {
    return TasbihDaysCompanion(
      id: Value(id),
      day: Value(day),
      dhikr: Value(dhikr),
      count: Value(count),
      rounds: Value(rounds),
      updatedAt: Value(updatedAt),
      device: Value(device),
    );
  }

  factory TasbihDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbihDayRow(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      dhikr: serializer.fromJson<String>(json['dhikr']),
      count: serializer.fromJson<int>(json['count']),
      rounds: serializer.fromJson<int>(json['rounds']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      device: serializer.fromJson<String>(json['device']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<String>(day),
      'dhikr': serializer.toJson<String>(dhikr),
      'count': serializer.toJson<int>(count),
      'rounds': serializer.toJson<int>(rounds),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'device': serializer.toJson<String>(device),
    };
  }

  TasbihDayRow copyWith({
    int? id,
    String? day,
    String? dhikr,
    int? count,
    int? rounds,
    DateTime? updatedAt,
    String? device,
  }) => TasbihDayRow(
    id: id ?? this.id,
    day: day ?? this.day,
    dhikr: dhikr ?? this.dhikr,
    count: count ?? this.count,
    rounds: rounds ?? this.rounds,
    updatedAt: updatedAt ?? this.updatedAt,
    device: device ?? this.device,
  );
  TasbihDayRow copyWithCompanion(TasbihDaysCompanion data) {
    return TasbihDayRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      dhikr: data.dhikr.present ? data.dhikr.value : this.dhikr,
      count: data.count.present ? data.count.value : this.count,
      rounds: data.rounds.present ? data.rounds.value : this.rounds,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      device: data.device.present ? data.device.value : this.device,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbihDayRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('dhikr: $dhikr, ')
          ..write('count: $count, ')
          ..write('rounds: $rounds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, day, dhikr, count, rounds, updatedAt, device);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbihDayRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.dhikr == this.dhikr &&
          other.count == this.count &&
          other.rounds == this.rounds &&
          other.updatedAt == this.updatedAt &&
          other.device == this.device);
}

class TasbihDaysCompanion extends UpdateCompanion<TasbihDayRow> {
  final Value<int> id;
  final Value<String> day;
  final Value<String> dhikr;
  final Value<int> count;
  final Value<int> rounds;
  final Value<DateTime> updatedAt;
  final Value<String> device;
  const TasbihDaysCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.dhikr = const Value.absent(),
    this.count = const Value.absent(),
    this.rounds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.device = const Value.absent(),
  });
  TasbihDaysCompanion.insert({
    this.id = const Value.absent(),
    required String day,
    required String dhikr,
    this.count = const Value.absent(),
    this.rounds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.device = const Value.absent(),
  }) : day = Value(day),
       dhikr = Value(dhikr);
  static Insertable<TasbihDayRow> custom({
    Expression<int>? id,
    Expression<String>? day,
    Expression<String>? dhikr,
    Expression<int>? count,
    Expression<int>? rounds,
    Expression<DateTime>? updatedAt,
    Expression<String>? device,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (dhikr != null) 'dhikr': dhikr,
      if (count != null) 'count': count,
      if (rounds != null) 'rounds': rounds,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (device != null) 'device': device,
    });
  }

  TasbihDaysCompanion copyWith({
    Value<int>? id,
    Value<String>? day,
    Value<String>? dhikr,
    Value<int>? count,
    Value<int>? rounds,
    Value<DateTime>? updatedAt,
    Value<String>? device,
  }) {
    return TasbihDaysCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      dhikr: dhikr ?? this.dhikr,
      count: count ?? this.count,
      rounds: rounds ?? this.rounds,
      updatedAt: updatedAt ?? this.updatedAt,
      device: device ?? this.device,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (dhikr.present) {
      map['dhikr'] = Variable<String>(dhikr.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rounds.present) {
      map['rounds'] = Variable<int>(rounds.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasbihDaysCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('dhikr: $dhikr, ')
          ..write('count: $count, ')
          ..write('rounds: $rounds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }
}

class $SyncJournalTable extends SyncJournal
    with TableInfo<$SyncJournalTable, SyncJournalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncJournalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordKeyMeta = const VerificationMeta(
    'recordKey',
  );
  @override
  late final GeneratedColumn<String> recordKey = GeneratedColumn<String>(
    'record_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    entity,
    recordKey,
    hash,
    updatedAt,
    deviceId,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_journal';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncJournalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('record_key')) {
      context.handle(
        _recordKeyMeta,
        recordKey.isAcceptableOrUnknown(data['record_key']!, _recordKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_recordKeyMeta);
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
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
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, recordKey};
  @override
  SyncJournalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncJournalRow(
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      recordKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_key'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $SyncJournalTable createAlias(String alias) {
    return $SyncJournalTable(attachedDatabase, alias);
  }
}

class SyncJournalRow extends DataClass implements Insertable<SyncJournalRow> {
  final String entity;
  final String recordKey;
  final String? hash;

  /// Milliseconds since the epoch of the record's last change.
  final int updatedAt;

  /// The device that made that change.
  final String deviceId;
  final bool deleted;
  const SyncJournalRow({
    required this.entity,
    required this.recordKey,
    this.hash,
    required this.updatedAt,
    required this.deviceId,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity'] = Variable<String>(entity);
    map['record_key'] = Variable<String>(recordKey);
    if (!nullToAbsent || hash != null) {
      map['hash'] = Variable<String>(hash);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    map['device_id'] = Variable<String>(deviceId);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  SyncJournalCompanion toCompanion(bool nullToAbsent) {
    return SyncJournalCompanion(
      entity: Value(entity),
      recordKey: Value(recordKey),
      hash: hash == null && nullToAbsent ? const Value.absent() : Value(hash),
      updatedAt: Value(updatedAt),
      deviceId: Value(deviceId),
      deleted: Value(deleted),
    );
  }

  factory SyncJournalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncJournalRow(
      entity: serializer.fromJson<String>(json['entity']),
      recordKey: serializer.fromJson<String>(json['recordKey']),
      hash: serializer.fromJson<String?>(json['hash']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'recordKey': serializer.toJson<String>(recordKey),
      'hash': serializer.toJson<String?>(hash),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deviceId': serializer.toJson<String>(deviceId),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  SyncJournalRow copyWith({
    String? entity,
    String? recordKey,
    Value<String?> hash = const Value.absent(),
    int? updatedAt,
    String? deviceId,
    bool? deleted,
  }) => SyncJournalRow(
    entity: entity ?? this.entity,
    recordKey: recordKey ?? this.recordKey,
    hash: hash.present ? hash.value : this.hash,
    updatedAt: updatedAt ?? this.updatedAt,
    deviceId: deviceId ?? this.deviceId,
    deleted: deleted ?? this.deleted,
  );
  SyncJournalRow copyWithCompanion(SyncJournalCompanion data) {
    return SyncJournalRow(
      entity: data.entity.present ? data.entity.value : this.entity,
      recordKey: data.recordKey.present ? data.recordKey.value : this.recordKey,
      hash: data.hash.present ? data.hash.value : this.hash,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncJournalRow(')
          ..write('entity: $entity, ')
          ..write('recordKey: $recordKey, ')
          ..write('hash: $hash, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(entity, recordKey, hash, updatedAt, deviceId, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncJournalRow &&
          other.entity == this.entity &&
          other.recordKey == this.recordKey &&
          other.hash == this.hash &&
          other.updatedAt == this.updatedAt &&
          other.deviceId == this.deviceId &&
          other.deleted == this.deleted);
}

class SyncJournalCompanion extends UpdateCompanion<SyncJournalRow> {
  final Value<String> entity;
  final Value<String> recordKey;
  final Value<String?> hash;
  final Value<int> updatedAt;
  final Value<String> deviceId;
  final Value<bool> deleted;
  final Value<int> rowid;
  const SyncJournalCompanion({
    this.entity = const Value.absent(),
    this.recordKey = const Value.absent(),
    this.hash = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncJournalCompanion.insert({
    required String entity,
    required String recordKey,
    this.hash = const Value.absent(),
    required int updatedAt,
    required String deviceId,
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       recordKey = Value(recordKey),
       updatedAt = Value(updatedAt),
       deviceId = Value(deviceId);
  static Insertable<SyncJournalRow> custom({
    Expression<String>? entity,
    Expression<String>? recordKey,
    Expression<String>? hash,
    Expression<int>? updatedAt,
    Expression<String>? deviceId,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'entity': entity,
      if (recordKey != null) 'record_key': recordKey,
      if (hash != null) 'hash': hash,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncJournalCompanion copyWith({
    Value<String>? entity,
    Value<String>? recordKey,
    Value<String?>? hash,
    Value<int>? updatedAt,
    Value<String>? deviceId,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return SyncJournalCompanion(
      entity: entity ?? this.entity,
      recordKey: recordKey ?? this.recordKey,
      hash: hash ?? this.hash,
      updatedAt: updatedAt ?? this.updatedAt,
      deviceId: deviceId ?? this.deviceId,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (recordKey.present) {
      map['record_key'] = Variable<String>(recordKey.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncJournalCompanion(')
          ..write('entity: $entity, ')
          ..write('recordKey: $recordKey, ')
          ..write('hash: $hash, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerLogsTable extends PrayerLogs
    with TableInfo<$PrayerLogsTable, PrayerLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _howMeta = const VerificationMeta('how');
  @override
  late final GeneratedColumn<String> how = GeneratedColumn<String>(
    'how',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    day,
    prayer,
    how,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    } else if (isInserting) {
      context.missing(_prayerMeta);
    }
    if (data.containsKey('how')) {
      context.handle(
        _howMeta,
        how.isAcceptableOrUnknown(data['how']!, _howMeta),
      );
    } else if (isInserting) {
      context.missing(_howMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {day, prayer},
  ];
  @override
  PrayerLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerLogRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      )!,
      how: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}how'],
      )!,
    );
  }

  @override
  $PrayerLogsTable createAlias(String alias) {
    return $PrayerLogsTable(attachedDatabase, alias);
  }
}

class PrayerLogRow extends DataClass implements Insertable<PrayerLogRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String day;

  /// `PrayerKind.name` of one of the five.
  final String prayer;

  /// `PrayedHow.name`: onTime, late, jamaah or missed.
  final String how;
  const PrayerLogRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.day,
    required this.prayer,
    required this.how,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['day'] = Variable<String>(day);
    map['prayer'] = Variable<String>(prayer);
    map['how'] = Variable<String>(how);
    return map;
  }

  PrayerLogsCompanion toCompanion(bool nullToAbsent) {
    return PrayerLogsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      day: Value(day),
      prayer: Value(prayer),
      how: Value(how),
    );
  }

  factory PrayerLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerLogRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      prayer: serializer.fromJson<String>(json['prayer']),
      how: serializer.fromJson<String>(json['how']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<String>(day),
      'prayer': serializer.toJson<String>(prayer),
      'how': serializer.toJson<String>(how),
    };
  }

  PrayerLogRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? day,
    String? prayer,
    String? how,
  }) => PrayerLogRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    day: day ?? this.day,
    prayer: prayer ?? this.prayer,
    how: how ?? this.how,
  );
  PrayerLogRow copyWithCompanion(PrayerLogsCompanion data) {
    return PrayerLogRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      how: data.how.present ? data.how.value : this.how,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerLogRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('prayer: $prayer, ')
          ..write('how: $how')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, updatedAt, deletedAt, id, day, prayer, how);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerLogRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.day == this.day &&
          other.prayer == this.prayer &&
          other.how == this.how);
}

class PrayerLogsCompanion extends UpdateCompanion<PrayerLogRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> day;
  final Value<String> prayer;
  final Value<String> how;
  const PrayerLogsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.prayer = const Value.absent(),
    this.how = const Value.absent(),
  });
  PrayerLogsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String day,
    required String prayer,
    required String how,
  }) : day = Value(day),
       prayer = Value(prayer),
       how = Value(how);
  static Insertable<PrayerLogRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? day,
    Expression<String>? prayer,
    Expression<String>? how,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (prayer != null) 'prayer': prayer,
      if (how != null) 'how': how,
    });
  }

  PrayerLogsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? day,
    Value<String>? prayer,
    Value<String>? how,
  }) {
    return PrayerLogsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      day: day ?? this.day,
      prayer: prayer ?? this.prayer,
      how: how ?? this.how,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (how.present) {
      map['how'] = Variable<String>(how.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerLogsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('prayer: $prayer, ')
          ..write('how: $how')
          ..write(')'))
        .toString();
  }
}

class $QadaCountsTable extends QadaCounts
    with TableInfo<$QadaCountsTable, QadaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QadaCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    prayer,
    count,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qada_count';
  @override
  VerificationContext validateIntegrity(
    Insertable<QadaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    } else if (isInserting) {
      context.missing(_prayerMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QadaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QadaRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $QadaCountsTable createAlias(String alias) {
    return $QadaCountsTable(attachedDatabase, alias);
  }
}

class QadaRow extends DataClass implements Insertable<QadaRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;
  final String prayer;
  final int count;
  const QadaRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.prayer,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['prayer'] = Variable<String>(prayer);
    map['count'] = Variable<int>(count);
    return map;
  }

  QadaCountsCompanion toCompanion(bool nullToAbsent) {
    return QadaCountsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      prayer: Value(prayer),
      count: Value(count),
    );
  }

  factory QadaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QadaRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      prayer: serializer.fromJson<String>(json['prayer']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'prayer': serializer.toJson<String>(prayer),
      'count': serializer.toJson<int>(count),
    };
  }

  QadaRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? prayer,
    int? count,
  }) => QadaRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    prayer: prayer ?? this.prayer,
    count: count ?? this.count,
  );
  QadaRow copyWithCompanion(QadaCountsCompanion data) {
    return QadaRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QadaRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('prayer: $prayer, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, updatedAt, deletedAt, id, prayer, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QadaRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.prayer == this.prayer &&
          other.count == this.count);
}

class QadaCountsCompanion extends UpdateCompanion<QadaRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> prayer;
  final Value<int> count;
  const QadaCountsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.prayer = const Value.absent(),
    this.count = const Value.absent(),
  });
  QadaCountsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String prayer,
    this.count = const Value.absent(),
  }) : prayer = Value(prayer);
  static Insertable<QadaRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? prayer,
    Expression<int>? count,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (prayer != null) 'prayer': prayer,
      if (count != null) 'count': count,
    });
  }

  QadaCountsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? prayer,
    Value<int>? count,
  }) {
    return QadaCountsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      prayer: prayer ?? this.prayer,
      count: count ?? this.count,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QadaCountsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('prayer: $prayer, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }
}

class $QiblaPlacesTable extends QiblaPlaces
    with TableInfo<$QiblaPlacesTable, QiblaPlaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QiblaPlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    kind,
    name,
    lat,
    lon,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qibla_place';
  @override
  VerificationContext validateIntegrity(
    Insertable<QiblaPlaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QiblaPlaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QiblaPlaceRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QiblaPlacesTable createAlias(String alias) {
    return $QiblaPlacesTable(attachedDatabase, alias);
  }
}

class QiblaPlaceRow extends DataClass implements Insertable<QiblaPlaceRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;

  /// `QiblaPlaceKind.name`.
  final String kind;
  final String name;
  final double? lat;
  final double? lon;
  final DateTime createdAt;
  const QiblaPlaceRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.kind,
    required this.name,
    this.lat,
    this.lon,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QiblaPlacesCompanion toCompanion(bool nullToAbsent) {
    return QiblaPlacesCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      createdAt: Value(createdAt),
    );
  }

  factory QiblaPlaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QiblaPlaceRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QiblaPlaceRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? kind,
    String? name,
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    DateTime? createdAt,
  }) => QiblaPlaceRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    createdAt: createdAt ?? this.createdAt,
  );
  QiblaPlaceRow copyWithCompanion(QiblaPlacesCompanion data) {
    return QiblaPlaceRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QiblaPlaceRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    kind,
    name,
    lat,
    lon,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QiblaPlaceRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.createdAt == this.createdAt);
}

class QiblaPlacesCompanion extends UpdateCompanion<QiblaPlaceRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<DateTime> createdAt;
  const QiblaPlacesCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  QiblaPlacesCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String kind,
    required String name,
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : kind = Value(kind),
       name = Value(name);
  static Insertable<QiblaPlaceRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  QiblaPlacesCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<DateTime>? createdAt,
  }) {
    return QiblaPlacesCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QiblaPlacesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $QiblaSpotsTable extends QiblaSpots
    with TableInfo<$QiblaSpotsTable, QiblaSpotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QiblaSpotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: newUuid,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
  static const VerificationMeta _markMeta = const VerificationMeta('mark');
  @override
  late final GeneratedColumn<String> mark = GeneratedColumn<String>(
    'mark',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bearingMeta = const VerificationMeta(
    'bearing',
  );
  @override
  late final GeneratedColumn<double> bearing = GeneratedColumn<double>(
    'bearing',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    updatedAt,
    deletedAt,
    id,
    place,
    kind,
    name,
    mark,
    photo,
    bearing,
    accuracy,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qibla_spot';
  @override
  VerificationContext validateIntegrity(
    Insertable<QiblaSpotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    } else if (isInserting) {
      context.missing(_placeMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mark')) {
      context.handle(
        _markMeta,
        mark.isAcceptableOrUnknown(data['mark']!, _markMeta),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('bearing')) {
      context.handle(
        _bearingMeta,
        bearing.isAcceptableOrUnknown(data['bearing']!, _bearingMeta),
      );
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QiblaSpotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QiblaSpotRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mark'],
      )!,
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      )!,
      bearing: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bearing'],
      ),
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QiblaSpotsTable createAlias(String alias) {
    return $QiblaSpotsTable(attachedDatabase, alias);
  }
}

class QiblaSpotRow extends DataClass implements Insertable<QiblaSpotRow> {
  final String uuid;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int id;

  /// The place's uuid.
  final String place;

  /// `QiblaRoomKind.name`.
  final String kind;
  final String name;
  final String mark;

  /// The photo's id (`qibla/<id>.jpg`), or empty.
  final String photo;
  final double? bearing;
  final double? accuracy;
  final DateTime createdAt;
  const QiblaSpotRow({
    required this.uuid,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.place,
    required this.kind,
    required this.name,
    required this.mark,
    required this.photo,
    this.bearing,
    this.accuracy,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<int>(id);
    map['place'] = Variable<String>(place);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['mark'] = Variable<String>(mark);
    map['photo'] = Variable<String>(photo);
    if (!nullToAbsent || bearing != null) {
      map['bearing'] = Variable<double>(bearing);
    }
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QiblaSpotsCompanion toCompanion(bool nullToAbsent) {
    return QiblaSpotsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      place: Value(place),
      kind: Value(kind),
      name: Value(name),
      mark: Value(mark),
      photo: Value(photo),
      bearing: bearing == null && nullToAbsent
          ? const Value.absent()
          : Value(bearing),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      createdAt: Value(createdAt),
    );
  }

  factory QiblaSpotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QiblaSpotRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<int>(json['id']),
      place: serializer.fromJson<String>(json['place']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      mark: serializer.fromJson<String>(json['mark']),
      photo: serializer.fromJson<String>(json['photo']),
      bearing: serializer.fromJson<double?>(json['bearing']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<int>(id),
      'place': serializer.toJson<String>(place),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'mark': serializer.toJson<String>(mark),
      'photo': serializer.toJson<String>(photo),
      'bearing': serializer.toJson<double?>(bearing),
      'accuracy': serializer.toJson<double?>(accuracy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QiblaSpotRow copyWith({
    String? uuid,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? id,
    String? place,
    String? kind,
    String? name,
    String? mark,
    String? photo,
    Value<double?> bearing = const Value.absent(),
    Value<double?> accuracy = const Value.absent(),
    DateTime? createdAt,
  }) => QiblaSpotRow(
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    place: place ?? this.place,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    mark: mark ?? this.mark,
    photo: photo ?? this.photo,
    bearing: bearing.present ? bearing.value : this.bearing,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    createdAt: createdAt ?? this.createdAt,
  );
  QiblaSpotRow copyWithCompanion(QiblaSpotsCompanion data) {
    return QiblaSpotRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      place: data.place.present ? data.place.value : this.place,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      mark: data.mark.present ? data.mark.value : this.mark,
      photo: data.photo.present ? data.photo.value : this.photo,
      bearing: data.bearing.present ? data.bearing.value : this.bearing,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QiblaSpotRow(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('place: $place, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('mark: $mark, ')
          ..write('photo: $photo, ')
          ..write('bearing: $bearing, ')
          ..write('accuracy: $accuracy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    updatedAt,
    deletedAt,
    id,
    place,
    kind,
    name,
    mark,
    photo,
    bearing,
    accuracy,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QiblaSpotRow &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.place == this.place &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.mark == this.mark &&
          other.photo == this.photo &&
          other.bearing == this.bearing &&
          other.accuracy == this.accuracy &&
          other.createdAt == this.createdAt);
}

class QiblaSpotsCompanion extends UpdateCompanion<QiblaSpotRow> {
  final Value<String> uuid;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> id;
  final Value<String> place;
  final Value<String> kind;
  final Value<String> name;
  final Value<String> mark;
  final Value<String> photo;
  final Value<double?> bearing;
  final Value<double?> accuracy;
  final Value<DateTime> createdAt;
  const QiblaSpotsCompanion({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.place = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.mark = const Value.absent(),
    this.photo = const Value.absent(),
    this.bearing = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  QiblaSpotsCompanion.insert({
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String place,
    required String kind,
    required String name,
    this.mark = const Value.absent(),
    this.photo = const Value.absent(),
    this.bearing = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : place = Value(place),
       kind = Value(kind),
       name = Value(name);
  static Insertable<QiblaSpotRow> custom({
    Expression<String>? uuid,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? id,
    Expression<String>? place,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? mark,
    Expression<String>? photo,
    Expression<double>? bearing,
    Expression<double>? accuracy,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (place != null) 'place': place,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (mark != null) 'mark': mark,
      if (photo != null) 'photo': photo,
      if (bearing != null) 'bearing': bearing,
      if (accuracy != null) 'accuracy': accuracy,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  QiblaSpotsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? id,
    Value<String>? place,
    Value<String>? kind,
    Value<String>? name,
    Value<String>? mark,
    Value<String>? photo,
    Value<double?>? bearing,
    Value<double?>? accuracy,
    Value<DateTime>? createdAt,
  }) {
    return QiblaSpotsCompanion(
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      place: place ?? this.place,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      mark: mark ?? this.mark,
      photo: photo ?? this.photo,
      bearing: bearing ?? this.bearing,
      accuracy: accuracy ?? this.accuracy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mark.present) {
      map['mark'] = Variable<String>(mark.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (bearing.present) {
      map['bearing'] = Variable<double>(bearing.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QiblaSpotsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('place: $place, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('mark: $mark, ')
          ..write('photo: $photo, ')
          ..write('bearing: $bearing, ')
          ..write('accuracy: $accuracy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SuggestionStatesTable extends SuggestionStates
    with TableInfo<$SuggestionStatesTable, SuggestionStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuggestionStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _suggestionKeyMeta = const VerificationMeta(
    'suggestionKey',
  );
  @override
  late final GeneratedColumn<String> suggestionKey = GeneratedColumn<String>(
    'suggestion_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shownAtMeta = const VerificationMeta(
    'shownAt',
  );
  @override
  late final GeneratedColumn<DateTime> shownAt = GeneratedColumn<DateTime>(
    'shown_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dismissedAtMeta = const VerificationMeta(
    'dismissedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dismissedAt = GeneratedColumn<DateTime>(
    'dismissed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actedAtMeta = const VerificationMeta(
    'actedAt',
  );
  @override
  late final GeneratedColumn<DateTime> actedAt = GeneratedColumn<DateTime>(
    'acted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snoozeUntilMeta = const VerificationMeta(
    'snoozeUntil',
  );
  @override
  late final GeneratedColumn<DateTime> snoozeUntil = GeneratedColumn<DateTime>(
    'snooze_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snoozesMeta = const VerificationMeta(
    'snoozes',
  );
  @override
  late final GeneratedColumn<int> snoozes = GeneratedColumn<int>(
    'snoozes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _seenFeatureMeta = const VerificationMeta(
    'seenFeature',
  );
  @override
  late final GeneratedColumn<bool> seenFeature = GeneratedColumn<bool>(
    'seen_feature',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen_feature" IN (0, 1))',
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    suggestionKey,
    kind,
    shownAt,
    dismissedAt,
    actedAt,
    snoozeUntil,
    snoozes,
    enabled,
    seenFeature,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suggestion_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuggestionStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('suggestion_key')) {
      context.handle(
        _suggestionKeyMeta,
        suggestionKey.isAcceptableOrUnknown(
          data['suggestion_key']!,
          _suggestionKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestionKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('shown_at')) {
      context.handle(
        _shownAtMeta,
        shownAt.isAcceptableOrUnknown(data['shown_at']!, _shownAtMeta),
      );
    }
    if (data.containsKey('dismissed_at')) {
      context.handle(
        _dismissedAtMeta,
        dismissedAt.isAcceptableOrUnknown(
          data['dismissed_at']!,
          _dismissedAtMeta,
        ),
      );
    }
    if (data.containsKey('acted_at')) {
      context.handle(
        _actedAtMeta,
        actedAt.isAcceptableOrUnknown(data['acted_at']!, _actedAtMeta),
      );
    }
    if (data.containsKey('snooze_until')) {
      context.handle(
        _snoozeUntilMeta,
        snoozeUntil.isAcceptableOrUnknown(
          data['snooze_until']!,
          _snoozeUntilMeta,
        ),
      );
    }
    if (data.containsKey('snoozes')) {
      context.handle(
        _snoozesMeta,
        snoozes.isAcceptableOrUnknown(data['snoozes']!, _snoozesMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('seen_feature')) {
      context.handle(
        _seenFeatureMeta,
        seenFeature.isAcceptableOrUnknown(
          data['seen_feature']!,
          _seenFeatureMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {suggestionKey};
  @override
  SuggestionStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuggestionStateRow(
      suggestionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggestion_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      shownAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shown_at'],
      ),
      dismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dismissed_at'],
      ),
      actedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acted_at'],
      ),
      snoozeUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snooze_until'],
      ),
      snoozes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snoozes'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      ),
      seenFeature: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen_feature'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SuggestionStatesTable createAlias(String alias) {
    return $SuggestionStatesTable(attachedDatabase, alias);
  }
}

class SuggestionStateRow extends DataClass
    implements Insertable<SuggestionStateRow> {
  /// `<kind>:<subject>`, or `kind:<kind>` for a kind's switch.
  final String suggestionKey;

  /// The kind's name (`SuggestionKind.name`).
  final String kind;
  final DateTime? shownAt;
  final DateTime? dismissedAt;
  final DateTime? actedAt;
  final DateTime? snoozeUntil;

  /// «لاحقًا» presses in a row: each doubles the next snooze (24 h, 48 h …).
  final int snoozes;

  /// A kind's row: whether the kind is on. Null on a suggestion's row.
  final bool? enabled;

  /// «اكتشف تبيان»: the feature was suggested once; it never returns.
  final bool seenFeature;
  final DateTime updatedAt;
  const SuggestionStateRow({
    required this.suggestionKey,
    required this.kind,
    this.shownAt,
    this.dismissedAt,
    this.actedAt,
    this.snoozeUntil,
    required this.snoozes,
    this.enabled,
    required this.seenFeature,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['suggestion_key'] = Variable<String>(suggestionKey);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || shownAt != null) {
      map['shown_at'] = Variable<DateTime>(shownAt);
    }
    if (!nullToAbsent || dismissedAt != null) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt);
    }
    if (!nullToAbsent || actedAt != null) {
      map['acted_at'] = Variable<DateTime>(actedAt);
    }
    if (!nullToAbsent || snoozeUntil != null) {
      map['snooze_until'] = Variable<DateTime>(snoozeUntil);
    }
    map['snoozes'] = Variable<int>(snoozes);
    if (!nullToAbsent || enabled != null) {
      map['enabled'] = Variable<bool>(enabled);
    }
    map['seen_feature'] = Variable<bool>(seenFeature);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SuggestionStatesCompanion toCompanion(bool nullToAbsent) {
    return SuggestionStatesCompanion(
      suggestionKey: Value(suggestionKey),
      kind: Value(kind),
      shownAt: shownAt == null && nullToAbsent
          ? const Value.absent()
          : Value(shownAt),
      dismissedAt: dismissedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dismissedAt),
      actedAt: actedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actedAt),
      snoozeUntil: snoozeUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeUntil),
      snoozes: Value(snoozes),
      enabled: enabled == null && nullToAbsent
          ? const Value.absent()
          : Value(enabled),
      seenFeature: Value(seenFeature),
      updatedAt: Value(updatedAt),
    );
  }

  factory SuggestionStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuggestionStateRow(
      suggestionKey: serializer.fromJson<String>(json['suggestionKey']),
      kind: serializer.fromJson<String>(json['kind']),
      shownAt: serializer.fromJson<DateTime?>(json['shownAt']),
      dismissedAt: serializer.fromJson<DateTime?>(json['dismissedAt']),
      actedAt: serializer.fromJson<DateTime?>(json['actedAt']),
      snoozeUntil: serializer.fromJson<DateTime?>(json['snoozeUntil']),
      snoozes: serializer.fromJson<int>(json['snoozes']),
      enabled: serializer.fromJson<bool?>(json['enabled']),
      seenFeature: serializer.fromJson<bool>(json['seenFeature']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'suggestionKey': serializer.toJson<String>(suggestionKey),
      'kind': serializer.toJson<String>(kind),
      'shownAt': serializer.toJson<DateTime?>(shownAt),
      'dismissedAt': serializer.toJson<DateTime?>(dismissedAt),
      'actedAt': serializer.toJson<DateTime?>(actedAt),
      'snoozeUntil': serializer.toJson<DateTime?>(snoozeUntil),
      'snoozes': serializer.toJson<int>(snoozes),
      'enabled': serializer.toJson<bool?>(enabled),
      'seenFeature': serializer.toJson<bool>(seenFeature),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SuggestionStateRow copyWith({
    String? suggestionKey,
    String? kind,
    Value<DateTime?> shownAt = const Value.absent(),
    Value<DateTime?> dismissedAt = const Value.absent(),
    Value<DateTime?> actedAt = const Value.absent(),
    Value<DateTime?> snoozeUntil = const Value.absent(),
    int? snoozes,
    Value<bool?> enabled = const Value.absent(),
    bool? seenFeature,
    DateTime? updatedAt,
  }) => SuggestionStateRow(
    suggestionKey: suggestionKey ?? this.suggestionKey,
    kind: kind ?? this.kind,
    shownAt: shownAt.present ? shownAt.value : this.shownAt,
    dismissedAt: dismissedAt.present ? dismissedAt.value : this.dismissedAt,
    actedAt: actedAt.present ? actedAt.value : this.actedAt,
    snoozeUntil: snoozeUntil.present ? snoozeUntil.value : this.snoozeUntil,
    snoozes: snoozes ?? this.snoozes,
    enabled: enabled.present ? enabled.value : this.enabled,
    seenFeature: seenFeature ?? this.seenFeature,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SuggestionStateRow copyWithCompanion(SuggestionStatesCompanion data) {
    return SuggestionStateRow(
      suggestionKey: data.suggestionKey.present
          ? data.suggestionKey.value
          : this.suggestionKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      shownAt: data.shownAt.present ? data.shownAt.value : this.shownAt,
      dismissedAt: data.dismissedAt.present
          ? data.dismissedAt.value
          : this.dismissedAt,
      actedAt: data.actedAt.present ? data.actedAt.value : this.actedAt,
      snoozeUntil: data.snoozeUntil.present
          ? data.snoozeUntil.value
          : this.snoozeUntil,
      snoozes: data.snoozes.present ? data.snoozes.value : this.snoozes,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      seenFeature: data.seenFeature.present
          ? data.seenFeature.value
          : this.seenFeature,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionStateRow(')
          ..write('suggestionKey: $suggestionKey, ')
          ..write('kind: $kind, ')
          ..write('shownAt: $shownAt, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('actedAt: $actedAt, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('snoozes: $snoozes, ')
          ..write('enabled: $enabled, ')
          ..write('seenFeature: $seenFeature, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    suggestionKey,
    kind,
    shownAt,
    dismissedAt,
    actedAt,
    snoozeUntil,
    snoozes,
    enabled,
    seenFeature,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuggestionStateRow &&
          other.suggestionKey == this.suggestionKey &&
          other.kind == this.kind &&
          other.shownAt == this.shownAt &&
          other.dismissedAt == this.dismissedAt &&
          other.actedAt == this.actedAt &&
          other.snoozeUntil == this.snoozeUntil &&
          other.snoozes == this.snoozes &&
          other.enabled == this.enabled &&
          other.seenFeature == this.seenFeature &&
          other.updatedAt == this.updatedAt);
}

class SuggestionStatesCompanion extends UpdateCompanion<SuggestionStateRow> {
  final Value<String> suggestionKey;
  final Value<String> kind;
  final Value<DateTime?> shownAt;
  final Value<DateTime?> dismissedAt;
  final Value<DateTime?> actedAt;
  final Value<DateTime?> snoozeUntil;
  final Value<int> snoozes;
  final Value<bool?> enabled;
  final Value<bool> seenFeature;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SuggestionStatesCompanion({
    this.suggestionKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.shownAt = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.actedAt = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    this.snoozes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.seenFeature = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuggestionStatesCompanion.insert({
    required String suggestionKey,
    required String kind,
    this.shownAt = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.actedAt = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    this.snoozes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.seenFeature = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : suggestionKey = Value(suggestionKey),
       kind = Value(kind);
  static Insertable<SuggestionStateRow> custom({
    Expression<String>? suggestionKey,
    Expression<String>? kind,
    Expression<DateTime>? shownAt,
    Expression<DateTime>? dismissedAt,
    Expression<DateTime>? actedAt,
    Expression<DateTime>? snoozeUntil,
    Expression<int>? snoozes,
    Expression<bool>? enabled,
    Expression<bool>? seenFeature,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (suggestionKey != null) 'suggestion_key': suggestionKey,
      if (kind != null) 'kind': kind,
      if (shownAt != null) 'shown_at': shownAt,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (actedAt != null) 'acted_at': actedAt,
      if (snoozeUntil != null) 'snooze_until': snoozeUntil,
      if (snoozes != null) 'snoozes': snoozes,
      if (enabled != null) 'enabled': enabled,
      if (seenFeature != null) 'seen_feature': seenFeature,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuggestionStatesCompanion copyWith({
    Value<String>? suggestionKey,
    Value<String>? kind,
    Value<DateTime?>? shownAt,
    Value<DateTime?>? dismissedAt,
    Value<DateTime?>? actedAt,
    Value<DateTime?>? snoozeUntil,
    Value<int>? snoozes,
    Value<bool?>? enabled,
    Value<bool>? seenFeature,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SuggestionStatesCompanion(
      suggestionKey: suggestionKey ?? this.suggestionKey,
      kind: kind ?? this.kind,
      shownAt: shownAt ?? this.shownAt,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      actedAt: actedAt ?? this.actedAt,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      snoozes: snoozes ?? this.snoozes,
      enabled: enabled ?? this.enabled,
      seenFeature: seenFeature ?? this.seenFeature,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (suggestionKey.present) {
      map['suggestion_key'] = Variable<String>(suggestionKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (shownAt.present) {
      map['shown_at'] = Variable<DateTime>(shownAt.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt.value);
    }
    if (actedAt.present) {
      map['acted_at'] = Variable<DateTime>(actedAt.value);
    }
    if (snoozeUntil.present) {
      map['snooze_until'] = Variable<DateTime>(snoozeUntil.value);
    }
    if (snoozes.present) {
      map['snoozes'] = Variable<int>(snoozes.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (seenFeature.present) {
      map['seen_feature'] = Variable<bool>(seenFeature.value);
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
    return (StringBuffer('SuggestionStatesCompanion(')
          ..write('suggestionKey: $suggestionKey, ')
          ..write('kind: $kind, ')
          ..write('shownAt: $shownAt, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('actedAt: $actedAt, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('snoozes: $snoozes, ')
          ..write('enabled: $enabled, ')
          ..write('seenFeature: $seenFeature, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeatureUsagesTable extends FeatureUsages
    with TableInfo<$FeatureUsagesTable, FeatureUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeatureUsagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstUsedAtMeta = const VerificationMeta(
    'firstUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstUsedAt = GeneratedColumn<DateTime>(
    'first_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    feature,
    firstUsedAt,
    lastUsedAt,
    uses,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feature_usage';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeatureUsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('first_used_at')) {
      context.handle(
        _firstUsedAtMeta,
        firstUsedAt.isAcceptableOrUnknown(
          data['first_used_at']!,
          _firstUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstUsedAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    if (data.containsKey('uses')) {
      context.handle(
        _usesMeta,
        uses.isAcceptableOrUnknown(data['uses']!, _usesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {feature};
  @override
  FeatureUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeatureUsageRow(
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      )!,
      firstUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_used_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
      uses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uses'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FeatureUsagesTable createAlias(String alias) {
    return $FeatureUsagesTable(attachedDatabase, alias);
  }
}

class FeatureUsageRow extends DataClass implements Insertable<FeatureUsageRow> {
  final String feature;
  final DateTime firstUsedAt;
  final DateTime lastUsedAt;
  final int uses;
  final DateTime updatedAt;
  const FeatureUsageRow({
    required this.feature,
    required this.firstUsedAt,
    required this.lastUsedAt,
    required this.uses,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['feature'] = Variable<String>(feature);
    map['first_used_at'] = Variable<DateTime>(firstUsedAt);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    map['uses'] = Variable<int>(uses);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FeatureUsagesCompanion toCompanion(bool nullToAbsent) {
    return FeatureUsagesCompanion(
      feature: Value(feature),
      firstUsedAt: Value(firstUsedAt),
      lastUsedAt: Value(lastUsedAt),
      uses: Value(uses),
      updatedAt: Value(updatedAt),
    );
  }

  factory FeatureUsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeatureUsageRow(
      feature: serializer.fromJson<String>(json['feature']),
      firstUsedAt: serializer.fromJson<DateTime>(json['firstUsedAt']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
      uses: serializer.fromJson<int>(json['uses']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'feature': serializer.toJson<String>(feature),
      'firstUsedAt': serializer.toJson<DateTime>(firstUsedAt),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
      'uses': serializer.toJson<int>(uses),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FeatureUsageRow copyWith({
    String? feature,
    DateTime? firstUsedAt,
    DateTime? lastUsedAt,
    int? uses,
    DateTime? updatedAt,
  }) => FeatureUsageRow(
    feature: feature ?? this.feature,
    firstUsedAt: firstUsedAt ?? this.firstUsedAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    uses: uses ?? this.uses,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FeatureUsageRow copyWithCompanion(FeatureUsagesCompanion data) {
    return FeatureUsageRow(
      feature: data.feature.present ? data.feature.value : this.feature,
      firstUsedAt: data.firstUsedAt.present
          ? data.firstUsedAt.value
          : this.firstUsedAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      uses: data.uses.present ? data.uses.value : this.uses,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeatureUsageRow(')
          ..write('feature: $feature, ')
          ..write('firstUsedAt: $firstUsedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('uses: $uses, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(feature, firstUsedAt, lastUsedAt, uses, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeatureUsageRow &&
          other.feature == this.feature &&
          other.firstUsedAt == this.firstUsedAt &&
          other.lastUsedAt == this.lastUsedAt &&
          other.uses == this.uses &&
          other.updatedAt == this.updatedAt);
}

class FeatureUsagesCompanion extends UpdateCompanion<FeatureUsageRow> {
  final Value<String> feature;
  final Value<DateTime> firstUsedAt;
  final Value<DateTime> lastUsedAt;
  final Value<int> uses;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FeatureUsagesCompanion({
    this.feature = const Value.absent(),
    this.firstUsedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.uses = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeatureUsagesCompanion.insert({
    required String feature,
    required DateTime firstUsedAt,
    required DateTime lastUsedAt,
    this.uses = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : feature = Value(feature),
       firstUsedAt = Value(firstUsedAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<FeatureUsageRow> custom({
    Expression<String>? feature,
    Expression<DateTime>? firstUsedAt,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? uses,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (feature != null) 'feature': feature,
      if (firstUsedAt != null) 'first_used_at': firstUsedAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (uses != null) 'uses': uses,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeatureUsagesCompanion copyWith({
    Value<String>? feature,
    Value<DateTime>? firstUsedAt,
    Value<DateTime>? lastUsedAt,
    Value<int>? uses,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FeatureUsagesCompanion(
      feature: feature ?? this.feature,
      firstUsedAt: firstUsedAt ?? this.firstUsedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      uses: uses ?? this.uses,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (firstUsedAt.present) {
      map['first_used_at'] = Variable<DateTime>(firstUsedAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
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
    return (StringBuffer('FeatureUsagesCompanion(')
          ..write('feature: $feature, ')
          ..write('firstUsedAt: $firstUsedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('uses: $uses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TilawaSessionsTable extends TilawaSessions
    with TableInfo<$TilawaSessionsTable, TilawaSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TilawaSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahStartMeta = const VerificationMeta(
    'surahStart',
  );
  @override
  late final GeneratedColumn<int> surahStart = GeneratedColumn<int>(
    'surah_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahStartMeta = const VerificationMeta(
    'ayahStart',
  );
  @override
  late final GeneratedColumn<int> ayahStart = GeneratedColumn<int>(
    'ayah_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahEndMeta = const VerificationMeta(
    'surahEnd',
  );
  @override
  late final GeneratedColumn<int> surahEnd = GeneratedColumn<int>(
    'surah_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahEndMeta = const VerificationMeta(
    'ayahEnd',
  );
  @override
  late final GeneratedColumn<int> ayahEnd = GeneratedColumn<int>(
    'ayah_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versesRecitedMeta = const VerificationMeta(
    'versesRecited',
  );
  @override
  late final GeneratedColumn<int> versesRecited = GeneratedColumn<int>(
    'verses_recited',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordsRecitedMeta = const VerificationMeta(
    'wordsRecited',
  );
  @override
  late final GeneratedColumn<int> wordsRecited = GeneratedColumn<int>(
    'words_recited',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _memorizationMistakesCountMeta =
      const VerificationMeta('memorizationMistakesCount');
  @override
  late final GeneratedColumn<int> memorizationMistakesCount =
      GeneratedColumn<int>(
        'memorization_mistakes_count',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _tajweedMistakesCountMeta =
      const VerificationMeta('tajweedMistakesCount');
  @override
  late final GeneratedColumn<int> tajweedMistakesCount = GeneratedColumn<int>(
    'tajweed_mistakes_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _audioFilePathMeta = const VerificationMeta(
    'audioFilePath',
  );
  @override
  late final GeneratedColumn<String> audioFilePath = GeneratedColumn<String>(
    'audio_file_path',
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
    id,
    startedAt,
    endedAt,
    durationSec,
    mode,
    surahStart,
    ayahStart,
    surahEnd,
    ayahEnd,
    versesRecited,
    wordsRecited,
    memorizationMistakesCount,
    tajweedMistakesCount,
    audioFilePath,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tilawa_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TilawaSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('surah_start')) {
      context.handle(
        _surahStartMeta,
        surahStart.isAcceptableOrUnknown(data['surah_start']!, _surahStartMeta),
      );
    } else if (isInserting) {
      context.missing(_surahStartMeta);
    }
    if (data.containsKey('ayah_start')) {
      context.handle(
        _ayahStartMeta,
        ayahStart.isAcceptableOrUnknown(data['ayah_start']!, _ayahStartMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahStartMeta);
    }
    if (data.containsKey('surah_end')) {
      context.handle(
        _surahEndMeta,
        surahEnd.isAcceptableOrUnknown(data['surah_end']!, _surahEndMeta),
      );
    } else if (isInserting) {
      context.missing(_surahEndMeta);
    }
    if (data.containsKey('ayah_end')) {
      context.handle(
        _ayahEndMeta,
        ayahEnd.isAcceptableOrUnknown(data['ayah_end']!, _ayahEndMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahEndMeta);
    }
    if (data.containsKey('verses_recited')) {
      context.handle(
        _versesRecitedMeta,
        versesRecited.isAcceptableOrUnknown(
          data['verses_recited']!,
          _versesRecitedMeta,
        ),
      );
    }
    if (data.containsKey('words_recited')) {
      context.handle(
        _wordsRecitedMeta,
        wordsRecited.isAcceptableOrUnknown(
          data['words_recited']!,
          _wordsRecitedMeta,
        ),
      );
    }
    if (data.containsKey('memorization_mistakes_count')) {
      context.handle(
        _memorizationMistakesCountMeta,
        memorizationMistakesCount.isAcceptableOrUnknown(
          data['memorization_mistakes_count']!,
          _memorizationMistakesCountMeta,
        ),
      );
    }
    if (data.containsKey('tajweed_mistakes_count')) {
      context.handle(
        _tajweedMistakesCountMeta,
        tajweedMistakesCount.isAcceptableOrUnknown(
          data['tajweed_mistakes_count']!,
          _tajweedMistakesCountMeta,
        ),
      );
    }
    if (data.containsKey('audio_file_path')) {
      context.handle(
        _audioFilePathMeta,
        audioFilePath.isAcceptableOrUnknown(
          data['audio_file_path']!,
          _audioFilePathMeta,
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
  TilawaSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TilawaSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      surahStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_start'],
      )!,
      ayahStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_start'],
      )!,
      surahEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_end'],
      )!,
      ayahEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_end'],
      )!,
      versesRecited: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verses_recited'],
      )!,
      wordsRecited: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words_recited'],
      )!,
      memorizationMistakesCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}memorization_mistakes_count'],
      )!,
      tajweedMistakesCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tajweed_mistakes_count'],
      )!,
      audioFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_path'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $TilawaSessionsTable createAlias(String alias) {
    return $TilawaSessionsTable(attachedDatabase, alias);
  }
}

class TilawaSessionRow extends DataClass
    implements Insertable<TilawaSessionRow> {
  final int id;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSec;

  /// `memorization`, `follow_along`, or `external`.
  final String mode;
  final int surahStart;
  final int ayahStart;
  final int surahEnd;
  final int ayahEnd;
  final int versesRecited;
  final int wordsRecited;
  final int memorizationMistakesCount;
  final int tajweedMistakesCount;
  final String? audioFilePath;
  final String? notes;
  const TilawaSessionRow({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.durationSec,
    required this.mode,
    required this.surahStart,
    required this.ayahStart,
    required this.surahEnd,
    required this.ayahEnd,
    required this.versesRecited,
    required this.wordsRecited,
    required this.memorizationMistakesCount,
    required this.tajweedMistakesCount,
    this.audioFilePath,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['ended_at'] = Variable<DateTime>(endedAt);
    map['duration_sec'] = Variable<int>(durationSec);
    map['mode'] = Variable<String>(mode);
    map['surah_start'] = Variable<int>(surahStart);
    map['ayah_start'] = Variable<int>(ayahStart);
    map['surah_end'] = Variable<int>(surahEnd);
    map['ayah_end'] = Variable<int>(ayahEnd);
    map['verses_recited'] = Variable<int>(versesRecited);
    map['words_recited'] = Variable<int>(wordsRecited);
    map['memorization_mistakes_count'] = Variable<int>(
      memorizationMistakesCount,
    );
    map['tajweed_mistakes_count'] = Variable<int>(tajweedMistakesCount);
    if (!nullToAbsent || audioFilePath != null) {
      map['audio_file_path'] = Variable<String>(audioFilePath);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  TilawaSessionsCompanion toCompanion(bool nullToAbsent) {
    return TilawaSessionsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      durationSec: Value(durationSec),
      mode: Value(mode),
      surahStart: Value(surahStart),
      ayahStart: Value(ayahStart),
      surahEnd: Value(surahEnd),
      ayahEnd: Value(ayahEnd),
      versesRecited: Value(versesRecited),
      wordsRecited: Value(wordsRecited),
      memorizationMistakesCount: Value(memorizationMistakesCount),
      tajweedMistakesCount: Value(tajweedMistakesCount),
      audioFilePath: audioFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioFilePath),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory TilawaSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TilawaSessionRow(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      mode: serializer.fromJson<String>(json['mode']),
      surahStart: serializer.fromJson<int>(json['surahStart']),
      ayahStart: serializer.fromJson<int>(json['ayahStart']),
      surahEnd: serializer.fromJson<int>(json['surahEnd']),
      ayahEnd: serializer.fromJson<int>(json['ayahEnd']),
      versesRecited: serializer.fromJson<int>(json['versesRecited']),
      wordsRecited: serializer.fromJson<int>(json['wordsRecited']),
      memorizationMistakesCount: serializer.fromJson<int>(
        json['memorizationMistakesCount'],
      ),
      tajweedMistakesCount: serializer.fromJson<int>(
        json['tajweedMistakesCount'],
      ),
      audioFilePath: serializer.fromJson<String?>(json['audioFilePath']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime>(endedAt),
      'durationSec': serializer.toJson<int>(durationSec),
      'mode': serializer.toJson<String>(mode),
      'surahStart': serializer.toJson<int>(surahStart),
      'ayahStart': serializer.toJson<int>(ayahStart),
      'surahEnd': serializer.toJson<int>(surahEnd),
      'ayahEnd': serializer.toJson<int>(ayahEnd),
      'versesRecited': serializer.toJson<int>(versesRecited),
      'wordsRecited': serializer.toJson<int>(wordsRecited),
      'memorizationMistakesCount': serializer.toJson<int>(
        memorizationMistakesCount,
      ),
      'tajweedMistakesCount': serializer.toJson<int>(tajweedMistakesCount),
      'audioFilePath': serializer.toJson<String?>(audioFilePath),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  TilawaSessionRow copyWith({
    int? id,
    DateTime? startedAt,
    DateTime? endedAt,
    int? durationSec,
    String? mode,
    int? surahStart,
    int? ayahStart,
    int? surahEnd,
    int? ayahEnd,
    int? versesRecited,
    int? wordsRecited,
    int? memorizationMistakesCount,
    int? tajweedMistakesCount,
    Value<String?> audioFilePath = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => TilawaSessionRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    durationSec: durationSec ?? this.durationSec,
    mode: mode ?? this.mode,
    surahStart: surahStart ?? this.surahStart,
    ayahStart: ayahStart ?? this.ayahStart,
    surahEnd: surahEnd ?? this.surahEnd,
    ayahEnd: ayahEnd ?? this.ayahEnd,
    versesRecited: versesRecited ?? this.versesRecited,
    wordsRecited: wordsRecited ?? this.wordsRecited,
    memorizationMistakesCount:
        memorizationMistakesCount ?? this.memorizationMistakesCount,
    tajweedMistakesCount: tajweedMistakesCount ?? this.tajweedMistakesCount,
    audioFilePath: audioFilePath.present
        ? audioFilePath.value
        : this.audioFilePath,
    notes: notes.present ? notes.value : this.notes,
  );
  TilawaSessionRow copyWithCompanion(TilawaSessionsCompanion data) {
    return TilawaSessionRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      mode: data.mode.present ? data.mode.value : this.mode,
      surahStart: data.surahStart.present
          ? data.surahStart.value
          : this.surahStart,
      ayahStart: data.ayahStart.present ? data.ayahStart.value : this.ayahStart,
      surahEnd: data.surahEnd.present ? data.surahEnd.value : this.surahEnd,
      ayahEnd: data.ayahEnd.present ? data.ayahEnd.value : this.ayahEnd,
      versesRecited: data.versesRecited.present
          ? data.versesRecited.value
          : this.versesRecited,
      wordsRecited: data.wordsRecited.present
          ? data.wordsRecited.value
          : this.wordsRecited,
      memorizationMistakesCount: data.memorizationMistakesCount.present
          ? data.memorizationMistakesCount.value
          : this.memorizationMistakesCount,
      tajweedMistakesCount: data.tajweedMistakesCount.present
          ? data.tajweedMistakesCount.value
          : this.tajweedMistakesCount,
      audioFilePath: data.audioFilePath.present
          ? data.audioFilePath.value
          : this.audioFilePath,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TilawaSessionRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('mode: $mode, ')
          ..write('surahStart: $surahStart, ')
          ..write('ayahStart: $ayahStart, ')
          ..write('surahEnd: $surahEnd, ')
          ..write('ayahEnd: $ayahEnd, ')
          ..write('versesRecited: $versesRecited, ')
          ..write('wordsRecited: $wordsRecited, ')
          ..write('memorizationMistakesCount: $memorizationMistakesCount, ')
          ..write('tajweedMistakesCount: $tajweedMistakesCount, ')
          ..write('audioFilePath: $audioFilePath, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    endedAt,
    durationSec,
    mode,
    surahStart,
    ayahStart,
    surahEnd,
    ayahEnd,
    versesRecited,
    wordsRecited,
    memorizationMistakesCount,
    tajweedMistakesCount,
    audioFilePath,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TilawaSessionRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.durationSec == this.durationSec &&
          other.mode == this.mode &&
          other.surahStart == this.surahStart &&
          other.ayahStart == this.ayahStart &&
          other.surahEnd == this.surahEnd &&
          other.ayahEnd == this.ayahEnd &&
          other.versesRecited == this.versesRecited &&
          other.wordsRecited == this.wordsRecited &&
          other.memorizationMistakesCount == this.memorizationMistakesCount &&
          other.tajweedMistakesCount == this.tajweedMistakesCount &&
          other.audioFilePath == this.audioFilePath &&
          other.notes == this.notes);
}

class TilawaSessionsCompanion extends UpdateCompanion<TilawaSessionRow> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<DateTime> endedAt;
  final Value<int> durationSec;
  final Value<String> mode;
  final Value<int> surahStart;
  final Value<int> ayahStart;
  final Value<int> surahEnd;
  final Value<int> ayahEnd;
  final Value<int> versesRecited;
  final Value<int> wordsRecited;
  final Value<int> memorizationMistakesCount;
  final Value<int> tajweedMistakesCount;
  final Value<String?> audioFilePath;
  final Value<String?> notes;
  const TilawaSessionsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.mode = const Value.absent(),
    this.surahStart = const Value.absent(),
    this.ayahStart = const Value.absent(),
    this.surahEnd = const Value.absent(),
    this.ayahEnd = const Value.absent(),
    this.versesRecited = const Value.absent(),
    this.wordsRecited = const Value.absent(),
    this.memorizationMistakesCount = const Value.absent(),
    this.tajweedMistakesCount = const Value.absent(),
    this.audioFilePath = const Value.absent(),
    this.notes = const Value.absent(),
  });
  TilawaSessionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    required DateTime endedAt,
    this.durationSec = const Value.absent(),
    required String mode,
    required int surahStart,
    required int ayahStart,
    required int surahEnd,
    required int ayahEnd,
    this.versesRecited = const Value.absent(),
    this.wordsRecited = const Value.absent(),
    this.memorizationMistakesCount = const Value.absent(),
    this.tajweedMistakesCount = const Value.absent(),
    this.audioFilePath = const Value.absent(),
    this.notes = const Value.absent(),
  }) : startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       mode = Value(mode),
       surahStart = Value(surahStart),
       ayahStart = Value(ayahStart),
       surahEnd = Value(surahEnd),
       ayahEnd = Value(ayahEnd);
  static Insertable<TilawaSessionRow> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? durationSec,
    Expression<String>? mode,
    Expression<int>? surahStart,
    Expression<int>? ayahStart,
    Expression<int>? surahEnd,
    Expression<int>? ayahEnd,
    Expression<int>? versesRecited,
    Expression<int>? wordsRecited,
    Expression<int>? memorizationMistakesCount,
    Expression<int>? tajweedMistakesCount,
    Expression<String>? audioFilePath,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (durationSec != null) 'duration_sec': durationSec,
      if (mode != null) 'mode': mode,
      if (surahStart != null) 'surah_start': surahStart,
      if (ayahStart != null) 'ayah_start': ayahStart,
      if (surahEnd != null) 'surah_end': surahEnd,
      if (ayahEnd != null) 'ayah_end': ayahEnd,
      if (versesRecited != null) 'verses_recited': versesRecited,
      if (wordsRecited != null) 'words_recited': wordsRecited,
      if (memorizationMistakesCount != null)
        'memorization_mistakes_count': memorizationMistakesCount,
      if (tajweedMistakesCount != null)
        'tajweed_mistakes_count': tajweedMistakesCount,
      if (audioFilePath != null) 'audio_file_path': audioFilePath,
      if (notes != null) 'notes': notes,
    });
  }

  TilawaSessionsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<DateTime>? endedAt,
    Value<int>? durationSec,
    Value<String>? mode,
    Value<int>? surahStart,
    Value<int>? ayahStart,
    Value<int>? surahEnd,
    Value<int>? ayahEnd,
    Value<int>? versesRecited,
    Value<int>? wordsRecited,
    Value<int>? memorizationMistakesCount,
    Value<int>? tajweedMistakesCount,
    Value<String?>? audioFilePath,
    Value<String?>? notes,
  }) {
    return TilawaSessionsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSec: durationSec ?? this.durationSec,
      mode: mode ?? this.mode,
      surahStart: surahStart ?? this.surahStart,
      ayahStart: ayahStart ?? this.ayahStart,
      surahEnd: surahEnd ?? this.surahEnd,
      ayahEnd: ayahEnd ?? this.ayahEnd,
      versesRecited: versesRecited ?? this.versesRecited,
      wordsRecited: wordsRecited ?? this.wordsRecited,
      memorizationMistakesCount:
          memorizationMistakesCount ?? this.memorizationMistakesCount,
      tajweedMistakesCount: tajweedMistakesCount ?? this.tajweedMistakesCount,
      audioFilePath: audioFilePath ?? this.audioFilePath,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (surahStart.present) {
      map['surah_start'] = Variable<int>(surahStart.value);
    }
    if (ayahStart.present) {
      map['ayah_start'] = Variable<int>(ayahStart.value);
    }
    if (surahEnd.present) {
      map['surah_end'] = Variable<int>(surahEnd.value);
    }
    if (ayahEnd.present) {
      map['ayah_end'] = Variable<int>(ayahEnd.value);
    }
    if (versesRecited.present) {
      map['verses_recited'] = Variable<int>(versesRecited.value);
    }
    if (wordsRecited.present) {
      map['words_recited'] = Variable<int>(wordsRecited.value);
    }
    if (memorizationMistakesCount.present) {
      map['memorization_mistakes_count'] = Variable<int>(
        memorizationMistakesCount.value,
      );
    }
    if (tajweedMistakesCount.present) {
      map['tajweed_mistakes_count'] = Variable<int>(tajweedMistakesCount.value);
    }
    if (audioFilePath.present) {
      map['audio_file_path'] = Variable<String>(audioFilePath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TilawaSessionsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('mode: $mode, ')
          ..write('surahStart: $surahStart, ')
          ..write('ayahStart: $ayahStart, ')
          ..write('surahEnd: $surahEnd, ')
          ..write('ayahEnd: $ayahEnd, ')
          ..write('versesRecited: $versesRecited, ')
          ..write('wordsRecited: $wordsRecited, ')
          ..write('memorizationMistakesCount: $memorizationMistakesCount, ')
          ..write('tajweedMistakesCount: $tajweedMistakesCount, ')
          ..write('audioFilePath: $audioFilePath, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $TilawaMistakesTable extends TilawaMistakes
    with TableInfo<$TilawaMistakesTable, TilawaMistakeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TilawaMistakesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIndexMeta = const VerificationMeta(
    'wordIndex',
  );
  @override
  late final GeneratedColumn<int> wordIndex = GeneratedColumn<int>(
    'word_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordTextMeta = const VerificationMeta(
    'wordText',
  );
  @override
  late final GeneratedColumn<String> wordText = GeneratedColumn<String>(
    'word_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorTypeMeta = const VerificationMeta(
    'errorType',
  );
  @override
  late final GeneratedColumn<String> errorType = GeneratedColumn<String>(
    'error_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioOffsetMsMeta = const VerificationMeta(
    'audioOffsetMs',
  );
  @override
  late final GeneratedColumn<int> audioOffsetMs = GeneratedColumn<int>(
    'audio_offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _resolvedMeta = const VerificationMeta(
    'resolved',
  );
  @override
  late final GeneratedColumn<bool> resolved = GeneratedColumn<bool>(
    'resolved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resolved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    sessionId,
    surah,
    ayah,
    wordIndex,
    wordText,
    category,
    errorType,
    audioOffsetMs,
    resolved,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tilawa_mistakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TilawaMistakeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('word_index')) {
      context.handle(
        _wordIndexMeta,
        wordIndex.isAcceptableOrUnknown(data['word_index']!, _wordIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIndexMeta);
    }
    if (data.containsKey('word_text')) {
      context.handle(
        _wordTextMeta,
        wordText.isAcceptableOrUnknown(data['word_text']!, _wordTextMeta),
      );
    } else if (isInserting) {
      context.missing(_wordTextMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('error_type')) {
      context.handle(
        _errorTypeMeta,
        errorType.isAcceptableOrUnknown(data['error_type']!, _errorTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_errorTypeMeta);
    }
    if (data.containsKey('audio_offset_ms')) {
      context.handle(
        _audioOffsetMsMeta,
        audioOffsetMs.isAcceptableOrUnknown(
          data['audio_offset_ms']!,
          _audioOffsetMsMeta,
        ),
      );
    }
    if (data.containsKey('resolved')) {
      context.handle(
        _resolvedMeta,
        resolved.isAcceptableOrUnknown(data['resolved']!, _resolvedMeta),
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
  TilawaMistakeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TilawaMistakeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      wordIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_index'],
      )!,
      wordText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_text'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      errorType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_type'],
      )!,
      audioOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_offset_ms'],
      )!,
      resolved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resolved'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TilawaMistakesTable createAlias(String alias) {
    return $TilawaMistakesTable(attachedDatabase, alias);
  }
}

class TilawaMistakeRow extends DataClass
    implements Insertable<TilawaMistakeRow> {
  final int id;
  final int sessionId;
  final int surah;
  final int ayah;
  final int wordIndex;
  final String wordText;

  /// `memorization` or `pronunciation`.
  final String category;

  /// `wrong_word`, `omitted_word`, `added_word`, `skipped_passage`,
  /// `harakat`, `shadda`, `madd`, `ghunna`, `tafkheem`, `qalqalah`, `makharij`.
  final String errorType;

  /// Offset from session WAV start in milliseconds.
  final int audioOffsetMs;
  final bool resolved;
  final DateTime createdAt;
  const TilawaMistakeRow({
    required this.id,
    required this.sessionId,
    required this.surah,
    required this.ayah,
    required this.wordIndex,
    required this.wordText,
    required this.category,
    required this.errorType,
    required this.audioOffsetMs,
    required this.resolved,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['word_index'] = Variable<int>(wordIndex);
    map['word_text'] = Variable<String>(wordText);
    map['category'] = Variable<String>(category);
    map['error_type'] = Variable<String>(errorType);
    map['audio_offset_ms'] = Variable<int>(audioOffsetMs);
    map['resolved'] = Variable<bool>(resolved);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TilawaMistakesCompanion toCompanion(bool nullToAbsent) {
    return TilawaMistakesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      surah: Value(surah),
      ayah: Value(ayah),
      wordIndex: Value(wordIndex),
      wordText: Value(wordText),
      category: Value(category),
      errorType: Value(errorType),
      audioOffsetMs: Value(audioOffsetMs),
      resolved: Value(resolved),
      createdAt: Value(createdAt),
    );
  }

  factory TilawaMistakeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TilawaMistakeRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      wordIndex: serializer.fromJson<int>(json['wordIndex']),
      wordText: serializer.fromJson<String>(json['wordText']),
      category: serializer.fromJson<String>(json['category']),
      errorType: serializer.fromJson<String>(json['errorType']),
      audioOffsetMs: serializer.fromJson<int>(json['audioOffsetMs']),
      resolved: serializer.fromJson<bool>(json['resolved']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'wordIndex': serializer.toJson<int>(wordIndex),
      'wordText': serializer.toJson<String>(wordText),
      'category': serializer.toJson<String>(category),
      'errorType': serializer.toJson<String>(errorType),
      'audioOffsetMs': serializer.toJson<int>(audioOffsetMs),
      'resolved': serializer.toJson<bool>(resolved),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TilawaMistakeRow copyWith({
    int? id,
    int? sessionId,
    int? surah,
    int? ayah,
    int? wordIndex,
    String? wordText,
    String? category,
    String? errorType,
    int? audioOffsetMs,
    bool? resolved,
    DateTime? createdAt,
  }) => TilawaMistakeRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    wordIndex: wordIndex ?? this.wordIndex,
    wordText: wordText ?? this.wordText,
    category: category ?? this.category,
    errorType: errorType ?? this.errorType,
    audioOffsetMs: audioOffsetMs ?? this.audioOffsetMs,
    resolved: resolved ?? this.resolved,
    createdAt: createdAt ?? this.createdAt,
  );
  TilawaMistakeRow copyWithCompanion(TilawaMistakesCompanion data) {
    return TilawaMistakeRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      wordIndex: data.wordIndex.present ? data.wordIndex.value : this.wordIndex,
      wordText: data.wordText.present ? data.wordText.value : this.wordText,
      category: data.category.present ? data.category.value : this.category,
      errorType: data.errorType.present ? data.errorType.value : this.errorType,
      audioOffsetMs: data.audioOffsetMs.present
          ? data.audioOffsetMs.value
          : this.audioOffsetMs,
      resolved: data.resolved.present ? data.resolved.value : this.resolved,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TilawaMistakeRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('wordIndex: $wordIndex, ')
          ..write('wordText: $wordText, ')
          ..write('category: $category, ')
          ..write('errorType: $errorType, ')
          ..write('audioOffsetMs: $audioOffsetMs, ')
          ..write('resolved: $resolved, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    surah,
    ayah,
    wordIndex,
    wordText,
    category,
    errorType,
    audioOffsetMs,
    resolved,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TilawaMistakeRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.wordIndex == this.wordIndex &&
          other.wordText == this.wordText &&
          other.category == this.category &&
          other.errorType == this.errorType &&
          other.audioOffsetMs == this.audioOffsetMs &&
          other.resolved == this.resolved &&
          other.createdAt == this.createdAt);
}

class TilawaMistakesCompanion extends UpdateCompanion<TilawaMistakeRow> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<int> wordIndex;
  final Value<String> wordText;
  final Value<String> category;
  final Value<String> errorType;
  final Value<int> audioOffsetMs;
  final Value<bool> resolved;
  final Value<DateTime> createdAt;
  const TilawaMistakesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.wordIndex = const Value.absent(),
    this.wordText = const Value.absent(),
    this.category = const Value.absent(),
    this.errorType = const Value.absent(),
    this.audioOffsetMs = const Value.absent(),
    this.resolved = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TilawaMistakesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int surah,
    required int ayah,
    required int wordIndex,
    required String wordText,
    required String category,
    required String errorType,
    this.audioOffsetMs = const Value.absent(),
    this.resolved = const Value.absent(),
    required DateTime createdAt,
  }) : sessionId = Value(sessionId),
       surah = Value(surah),
       ayah = Value(ayah),
       wordIndex = Value(wordIndex),
       wordText = Value(wordText),
       category = Value(category),
       errorType = Value(errorType),
       createdAt = Value(createdAt);
  static Insertable<TilawaMistakeRow> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<int>? wordIndex,
    Expression<String>? wordText,
    Expression<String>? category,
    Expression<String>? errorType,
    Expression<int>? audioOffsetMs,
    Expression<bool>? resolved,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (wordIndex != null) 'word_index': wordIndex,
      if (wordText != null) 'word_text': wordText,
      if (category != null) 'category': category,
      if (errorType != null) 'error_type': errorType,
      if (audioOffsetMs != null) 'audio_offset_ms': audioOffsetMs,
      if (resolved != null) 'resolved': resolved,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TilawaMistakesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? surah,
    Value<int>? ayah,
    Value<int>? wordIndex,
    Value<String>? wordText,
    Value<String>? category,
    Value<String>? errorType,
    Value<int>? audioOffsetMs,
    Value<bool>? resolved,
    Value<DateTime>? createdAt,
  }) {
    return TilawaMistakesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      wordIndex: wordIndex ?? this.wordIndex,
      wordText: wordText ?? this.wordText,
      category: category ?? this.category,
      errorType: errorType ?? this.errorType,
      audioOffsetMs: audioOffsetMs ?? this.audioOffsetMs,
      resolved: resolved ?? this.resolved,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (wordIndex.present) {
      map['word_index'] = Variable<int>(wordIndex.value);
    }
    if (wordText.present) {
      map['word_text'] = Variable<String>(wordText.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (errorType.present) {
      map['error_type'] = Variable<String>(errorType.value);
    }
    if (audioOffsetMs.present) {
      map['audio_offset_ms'] = Variable<int>(audioOffsetMs.value);
    }
    if (resolved.present) {
      map['resolved'] = Variable<bool>(resolved.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TilawaMistakesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('wordIndex: $wordIndex, ')
          ..write('wordText: $wordText, ')
          ..write('category: $category, ')
          ..write('errorType: $errorType, ')
          ..write('audioOffsetMs: $audioOffsetMs, ')
          ..write('resolved: $resolved, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TilawaHifzGoalsTable extends TilawaHifzGoals
    with TableInfo<$TilawaHifzGoalsTable, TilawaHifzGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TilawaHifzGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<int> targetValue = GeneratedColumn<int>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    title,
    type,
    targetValue,
    active,
    reminderTime,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tilawa_hifz_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<TilawaHifzGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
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
  TilawaHifzGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TilawaHifzGoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_value'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TilawaHifzGoalsTable createAlias(String alias) {
    return $TilawaHifzGoalsTable(attachedDatabase, alias);
  }
}

class TilawaHifzGoalRow extends DataClass
    implements Insertable<TilawaHifzGoalRow> {
  final int id;
  final String title;

  /// `daily_minutes`, `daily_ayahs`, `daily_pages`, or `surah_target`.
  final String type;
  final int targetValue;
  final bool active;

  /// Optional daily reminder in `HH:mm` format.
  final String? reminderTime;
  final DateTime createdAt;
  const TilawaHifzGoalRow({
    required this.id,
    required this.title,
    required this.type,
    required this.targetValue,
    required this.active,
    this.reminderTime,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['target_value'] = Variable<int>(targetValue);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<String>(reminderTime);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TilawaHifzGoalsCompanion toCompanion(bool nullToAbsent) {
    return TilawaHifzGoalsCompanion(
      id: Value(id),
      title: Value(title),
      type: Value(type),
      targetValue: Value(targetValue),
      active: Value(active),
      reminderTime: reminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTime),
      createdAt: Value(createdAt),
    );
  }

  factory TilawaHifzGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TilawaHifzGoalRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      targetValue: serializer.fromJson<int>(json['targetValue']),
      active: serializer.fromJson<bool>(json['active']),
      reminderTime: serializer.fromJson<String?>(json['reminderTime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'targetValue': serializer.toJson<int>(targetValue),
      'active': serializer.toJson<bool>(active),
      'reminderTime': serializer.toJson<String?>(reminderTime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TilawaHifzGoalRow copyWith({
    int? id,
    String? title,
    String? type,
    int? targetValue,
    bool? active,
    Value<String?> reminderTime = const Value.absent(),
    DateTime? createdAt,
  }) => TilawaHifzGoalRow(
    id: id ?? this.id,
    title: title ?? this.title,
    type: type ?? this.type,
    targetValue: targetValue ?? this.targetValue,
    active: active ?? this.active,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    createdAt: createdAt ?? this.createdAt,
  );
  TilawaHifzGoalRow copyWithCompanion(TilawaHifzGoalsCompanion data) {
    return TilawaHifzGoalRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      active: data.active.present ? data.active.value : this.active,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TilawaHifzGoalRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('targetValue: $targetValue, ')
          ..write('active: $active, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    type,
    targetValue,
    active,
    reminderTime,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TilawaHifzGoalRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.type == this.type &&
          other.targetValue == this.targetValue &&
          other.active == this.active &&
          other.reminderTime == this.reminderTime &&
          other.createdAt == this.createdAt);
}

class TilawaHifzGoalsCompanion extends UpdateCompanion<TilawaHifzGoalRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> type;
  final Value<int> targetValue;
  final Value<bool> active;
  final Value<String?> reminderTime;
  final Value<DateTime> createdAt;
  const TilawaHifzGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.active = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TilawaHifzGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String type,
    required int targetValue,
    this.active = const Value.absent(),
    this.reminderTime = const Value.absent(),
    required DateTime createdAt,
  }) : title = Value(title),
       type = Value(type),
       targetValue = Value(targetValue),
       createdAt = Value(createdAt);
  static Insertable<TilawaHifzGoalRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? type,
    Expression<int>? targetValue,
    Expression<bool>? active,
    Expression<String>? reminderTime,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (targetValue != null) 'target_value': targetValue,
      if (active != null) 'active': active,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TilawaHifzGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? type,
    Value<int>? targetValue,
    Value<bool>? active,
    Value<String?>? reminderTime,
    Value<DateTime>? createdAt,
  }) {
    return TilawaHifzGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
      active: active ?? this.active,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<int>(targetValue.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TilawaHifzGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('targetValue: $targetValue, ')
          ..write('active: $active, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UserBadgesTable extends UserBadges
    with TableInfo<$UserBadgesTable, UserBadgeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserBadgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _badgeKeyMeta = const VerificationMeta(
    'badgeKey',
  );
  @override
  late final GeneratedColumn<String> badgeKey = GeneratedColumn<String>(
    'badge_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressValueMeta = const VerificationMeta(
    'progressValue',
  );
  @override
  late final GeneratedColumn<int> progressValue = GeneratedColumn<int>(
    'progress_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [badgeKey, unlockedAt, progressValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_badges';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserBadgeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('badge_key')) {
      context.handle(
        _badgeKeyMeta,
        badgeKey.isAcceptableOrUnknown(data['badge_key']!, _badgeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_badgeKeyMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('progress_value')) {
      context.handle(
        _progressValueMeta,
        progressValue.isAcceptableOrUnknown(
          data['progress_value']!,
          _progressValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {badgeKey};
  @override
  UserBadgeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserBadgeRow(
      badgeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}badge_key'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
      progressValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress_value'],
      )!,
    );
  }

  @override
  $UserBadgesTable createAlias(String alias) {
    return $UserBadgesTable(attachedDatabase, alias);
  }
}

class UserBadgeRow extends DataClass implements Insertable<UserBadgeRow> {
  final String badgeKey;
  final DateTime unlockedAt;
  final int progressValue;
  const UserBadgeRow({
    required this.badgeKey,
    required this.unlockedAt,
    required this.progressValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['badge_key'] = Variable<String>(badgeKey);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    map['progress_value'] = Variable<int>(progressValue);
    return map;
  }

  UserBadgesCompanion toCompanion(bool nullToAbsent) {
    return UserBadgesCompanion(
      badgeKey: Value(badgeKey),
      unlockedAt: Value(unlockedAt),
      progressValue: Value(progressValue),
    );
  }

  factory UserBadgeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserBadgeRow(
      badgeKey: serializer.fromJson<String>(json['badgeKey']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
      progressValue: serializer.fromJson<int>(json['progressValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'badgeKey': serializer.toJson<String>(badgeKey),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
      'progressValue': serializer.toJson<int>(progressValue),
    };
  }

  UserBadgeRow copyWith({
    String? badgeKey,
    DateTime? unlockedAt,
    int? progressValue,
  }) => UserBadgeRow(
    badgeKey: badgeKey ?? this.badgeKey,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    progressValue: progressValue ?? this.progressValue,
  );
  UserBadgeRow copyWithCompanion(UserBadgesCompanion data) {
    return UserBadgeRow(
      badgeKey: data.badgeKey.present ? data.badgeKey.value : this.badgeKey,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      progressValue: data.progressValue.present
          ? data.progressValue.value
          : this.progressValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserBadgeRow(')
          ..write('badgeKey: $badgeKey, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('progressValue: $progressValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(badgeKey, unlockedAt, progressValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserBadgeRow &&
          other.badgeKey == this.badgeKey &&
          other.unlockedAt == this.unlockedAt &&
          other.progressValue == this.progressValue);
}

class UserBadgesCompanion extends UpdateCompanion<UserBadgeRow> {
  final Value<String> badgeKey;
  final Value<DateTime> unlockedAt;
  final Value<int> progressValue;
  final Value<int> rowid;
  const UserBadgesCompanion({
    this.badgeKey = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.progressValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserBadgesCompanion.insert({
    required String badgeKey,
    required DateTime unlockedAt,
    this.progressValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : badgeKey = Value(badgeKey),
       unlockedAt = Value(unlockedAt);
  static Insertable<UserBadgeRow> custom({
    Expression<String>? badgeKey,
    Expression<DateTime>? unlockedAt,
    Expression<int>? progressValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (badgeKey != null) 'badge_key': badgeKey,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (progressValue != null) 'progress_value': progressValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserBadgesCompanion copyWith({
    Value<String>? badgeKey,
    Value<DateTime>? unlockedAt,
    Value<int>? progressValue,
    Value<int>? rowid,
  }) {
    return UserBadgesCompanion(
      badgeKey: badgeKey ?? this.badgeKey,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progressValue: progressValue ?? this.progressValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (badgeKey.present) {
      map['badge_key'] = Variable<String>(badgeKey.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (progressValue.present) {
      map['progress_value'] = Variable<int>(progressValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserBadgesCompanion(')
          ..write('badgeKey: $badgeKey, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('progressValue: $progressValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoryEntriesTable extends SearchHistoryEntries
    with TableInfo<$SearchHistoryEntriesTable, SearchHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _queryTextMeta = const VerificationMeta(
    'queryText',
  );
  @override
  late final GeneratedColumn<String> queryText = GeneratedColumn<String>(
    'query_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedSurahMeta = const VerificationMeta(
    'matchedSurah',
  );
  @override
  late final GeneratedColumn<int> matchedSurah = GeneratedColumn<int>(
    'matched_surah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchedAyahMeta = const VerificationMeta(
    'matchedAyah',
  );
  @override
  late final GeneratedColumn<int> matchedAyah = GeneratedColumn<int>(
    'matched_ayah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    queryText,
    source,
    matchedSurah,
    matchedAyah,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('query_text')) {
      context.handle(
        _queryTextMeta,
        queryText.isAcceptableOrUnknown(data['query_text']!, _queryTextMeta),
      );
    } else if (isInserting) {
      context.missing(_queryTextMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('matched_surah')) {
      context.handle(
        _matchedSurahMeta,
        matchedSurah.isAcceptableOrUnknown(
          data['matched_surah']!,
          _matchedSurahMeta,
        ),
      );
    }
    if (data.containsKey('matched_ayah')) {
      context.handle(
        _matchedAyahMeta,
        matchedAyah.isAcceptableOrUnknown(
          data['matched_ayah']!,
          _matchedAyahMeta,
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
  SearchHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      queryText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_text'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      matchedSurah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}matched_surah'],
      ),
      matchedAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}matched_ayah'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SearchHistoryEntriesTable createAlias(String alias) {
    return $SearchHistoryEntriesTable(attachedDatabase, alias);
  }
}

class SearchHistoryRow extends DataClass
    implements Insertable<SearchHistoryRow> {
  final int id;
  final String queryText;

  /// `voice` or `text`.
  final String source;
  final int? matchedSurah;
  final int? matchedAyah;
  final DateTime createdAt;
  const SearchHistoryRow({
    required this.id,
    required this.queryText,
    required this.source,
    this.matchedSurah,
    this.matchedAyah,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['query_text'] = Variable<String>(queryText);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || matchedSurah != null) {
      map['matched_surah'] = Variable<int>(matchedSurah);
    }
    if (!nullToAbsent || matchedAyah != null) {
      map['matched_ayah'] = Variable<int>(matchedAyah);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SearchHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryEntriesCompanion(
      id: Value(id),
      queryText: Value(queryText),
      source: Value(source),
      matchedSurah: matchedSurah == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedSurah),
      matchedAyah: matchedAyah == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedAyah),
      createdAt: Value(createdAt),
    );
  }

  factory SearchHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      queryText: serializer.fromJson<String>(json['queryText']),
      source: serializer.fromJson<String>(json['source']),
      matchedSurah: serializer.fromJson<int?>(json['matchedSurah']),
      matchedAyah: serializer.fromJson<int?>(json['matchedAyah']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'queryText': serializer.toJson<String>(queryText),
      'source': serializer.toJson<String>(source),
      'matchedSurah': serializer.toJson<int?>(matchedSurah),
      'matchedAyah': serializer.toJson<int?>(matchedAyah),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SearchHistoryRow copyWith({
    int? id,
    String? queryText,
    String? source,
    Value<int?> matchedSurah = const Value.absent(),
    Value<int?> matchedAyah = const Value.absent(),
    DateTime? createdAt,
  }) => SearchHistoryRow(
    id: id ?? this.id,
    queryText: queryText ?? this.queryText,
    source: source ?? this.source,
    matchedSurah: matchedSurah.present ? matchedSurah.value : this.matchedSurah,
    matchedAyah: matchedAyah.present ? matchedAyah.value : this.matchedAyah,
    createdAt: createdAt ?? this.createdAt,
  );
  SearchHistoryRow copyWithCompanion(SearchHistoryEntriesCompanion data) {
    return SearchHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      queryText: data.queryText.present ? data.queryText.value : this.queryText,
      source: data.source.present ? data.source.value : this.source,
      matchedSurah: data.matchedSurah.present
          ? data.matchedSurah.value
          : this.matchedSurah,
      matchedAyah: data.matchedAyah.present
          ? data.matchedAyah.value
          : this.matchedAyah,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryRow(')
          ..write('id: $id, ')
          ..write('queryText: $queryText, ')
          ..write('source: $source, ')
          ..write('matchedSurah: $matchedSurah, ')
          ..write('matchedAyah: $matchedAyah, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, queryText, source, matchedSurah, matchedAyah, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryRow &&
          other.id == this.id &&
          other.queryText == this.queryText &&
          other.source == this.source &&
          other.matchedSurah == this.matchedSurah &&
          other.matchedAyah == this.matchedAyah &&
          other.createdAt == this.createdAt);
}

class SearchHistoryEntriesCompanion extends UpdateCompanion<SearchHistoryRow> {
  final Value<int> id;
  final Value<String> queryText;
  final Value<String> source;
  final Value<int?> matchedSurah;
  final Value<int?> matchedAyah;
  final Value<DateTime> createdAt;
  const SearchHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.queryText = const Value.absent(),
    this.source = const Value.absent(),
    this.matchedSurah = const Value.absent(),
    this.matchedAyah = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SearchHistoryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String queryText,
    required String source,
    this.matchedSurah = const Value.absent(),
    this.matchedAyah = const Value.absent(),
    required DateTime createdAt,
  }) : queryText = Value(queryText),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<SearchHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? queryText,
    Expression<String>? source,
    Expression<int>? matchedSurah,
    Expression<int>? matchedAyah,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (queryText != null) 'query_text': queryText,
      if (source != null) 'source': source,
      if (matchedSurah != null) 'matched_surah': matchedSurah,
      if (matchedAyah != null) 'matched_ayah': matchedAyah,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SearchHistoryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? queryText,
    Value<String>? source,
    Value<int?>? matchedSurah,
    Value<int?>? matchedAyah,
    Value<DateTime>? createdAt,
  }) {
    return SearchHistoryEntriesCompanion(
      id: id ?? this.id,
      queryText: queryText ?? this.queryText,
      source: source ?? this.source,
      matchedSurah: matchedSurah ?? this.matchedSurah,
      matchedAyah: matchedAyah ?? this.matchedAyah,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (queryText.present) {
      map['query_text'] = Variable<String>(queryText.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (matchedSurah.present) {
      map['matched_surah'] = Variable<int>(matchedSurah.value);
    }
    if (matchedAyah.present) {
      map['matched_ayah'] = Variable<int>(matchedAyah.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('queryText: $queryText, ')
          ..write('source: $source, ')
          ..write('matchedSurah: $matchedSurah, ')
          ..write('matchedAyah: $matchedAyah, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DownloadItemsTable extends DownloadItems
    with TableInfo<$DownloadItemsTable, DownloadItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    itemId,
    title,
    updatedAt,
    device,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, itemId, device},
  ];
  @override
  DownloadItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
    );
  }

  @override
  $DownloadItemsTable createAlias(String alias) {
    return $DownloadItemsTable(attachedDatabase, alias);
  }
}

class DownloadItemRow extends DataClass implements Insertable<DownloadItemRow> {
  final int id;

  /// `pack`, `book`, `tafsir`, `recitation`, `adhan` or `model`.
  final String kind;

  /// The item's own id (a pack id, `rec-<reciter>-<surah>`, a muezzin's
  /// slug, a model id).
  final String itemId;

  /// The item's name as its device showed it, for the offer on another
  /// device.
  final String title;
  final DateTime updatedAt;
  final String device;
  const DownloadItemRow({
    required this.id,
    required this.kind,
    required this.itemId,
    required this.title,
    required this.updatedAt,
    required this.device,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['item_id'] = Variable<String>(itemId);
    map['title'] = Variable<String>(title);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['device'] = Variable<String>(device);
    return map;
  }

  DownloadItemsCompanion toCompanion(bool nullToAbsent) {
    return DownloadItemsCompanion(
      id: Value(id),
      kind: Value(kind),
      itemId: Value(itemId),
      title: Value(title),
      updatedAt: Value(updatedAt),
      device: Value(device),
    );
  }

  factory DownloadItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadItemRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      itemId: serializer.fromJson<String>(json['itemId']),
      title: serializer.fromJson<String>(json['title']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      device: serializer.fromJson<String>(json['device']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'itemId': serializer.toJson<String>(itemId),
      'title': serializer.toJson<String>(title),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'device': serializer.toJson<String>(device),
    };
  }

  DownloadItemRow copyWith({
    int? id,
    String? kind,
    String? itemId,
    String? title,
    DateTime? updatedAt,
    String? device,
  }) => DownloadItemRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    itemId: itemId ?? this.itemId,
    title: title ?? this.title,
    updatedAt: updatedAt ?? this.updatedAt,
    device: device ?? this.device,
  );
  DownloadItemRow copyWithCompanion(DownloadItemsCompanion data) {
    return DownloadItemRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      title: data.title.present ? data.title.value : this.title,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      device: data.device.present ? data.device.value : this.device,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadItemRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, itemId, title, updatedAt, device);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadItemRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.itemId == this.itemId &&
          other.title == this.title &&
          other.updatedAt == this.updatedAt &&
          other.device == this.device);
}

class DownloadItemsCompanion extends UpdateCompanion<DownloadItemRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> itemId;
  final Value<String> title;
  final Value<DateTime> updatedAt;
  final Value<String> device;
  const DownloadItemsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.itemId = const Value.absent(),
    this.title = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.device = const Value.absent(),
  });
  DownloadItemsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String itemId,
    this.title = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.device = const Value.absent(),
  }) : kind = Value(kind),
       itemId = Value(itemId);
  static Insertable<DownloadItemRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? itemId,
    Expression<String>? title,
    Expression<DateTime>? updatedAt,
    Expression<String>? device,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (itemId != null) 'item_id': itemId,
      if (title != null) 'title': title,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (device != null) 'device': device,
    });
  }

  DownloadItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? itemId,
    Value<String>? title,
    Value<DateTime>? updatedAt,
    Value<String>? device,
  }) {
    return DownloadItemsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      itemId: itemId ?? this.itemId,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      device: device ?? this.device,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadItemsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDatabase extends GeneratedDatabase {
  _$UserDatabase(QueryExecutor e) : super(e);
  $UserDatabaseManager get managers => $UserDatabaseManager(this);
  late final $BookmarkSetsTable bookmarkSets = $BookmarkSetsTable(this);
  late final $ReadingPositionsTable readingPositions = $ReadingPositionsTable(
    this,
  );
  late final $KhatmasTable khatmas = $KhatmasTable(this);
  late final $KhatmaLogsTable khatmaLogs = $KhatmaLogsTable(this);
  late final $ReadingSessionsTable readingSessions = $ReadingSessionsTable(
    this,
  );
  late final $ListeningSessionsTable listeningSessions =
      $ListeningSessionsTable(this);
  late final $ReflectionsTable reflections = $ReflectionsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SrsItemsTable srsItems = $SrsItemsTable(this);
  late final $MemorizationsTable memorizations = $MemorizationsTable(this);
  late final $KhatmaPausesTable khatmaPauses = $KhatmaPausesTable(this);
  late final $SessionAttributionsTable sessionAttributions =
      $SessionAttributionsTable(this);
  late final $KhatmaCoveragesTable khatmaCoverages = $KhatmaCoveragesTable(
    this,
  );
  late final $DailyStatsTable dailyStats = $DailyStatsTable(this);
  late final $RecitationSessionsTable recitationSessions =
      $RecitationSessionsTable(this);
  late final $RecitationVersesTable recitationVerses = $RecitationVersesTable(
    this,
  );
  late final $RecitationWordsTable recitationWords = $RecitationWordsTable(
    this,
  );
  late final $HifzGoalsTable hifzGoals = $HifzGoalsTable(this);
  late final $TasbihDhikrsTable tasbihDhikrs = $TasbihDhikrsTable(this);
  late final $TasbihDaysTable tasbihDays = $TasbihDaysTable(this);
  late final $SyncJournalTable syncJournal = $SyncJournalTable(this);
  late final $PrayerLogsTable prayerLogs = $PrayerLogsTable(this);
  late final $QadaCountsTable qadaCounts = $QadaCountsTable(this);
  late final $QiblaPlacesTable qiblaPlaces = $QiblaPlacesTable(this);
  late final $QiblaSpotsTable qiblaSpots = $QiblaSpotsTable(this);
  late final $SuggestionStatesTable suggestionStates = $SuggestionStatesTable(
    this,
  );
  late final $FeatureUsagesTable featureUsages = $FeatureUsagesTable(this);
  late final $TilawaSessionsTable tilawaSessions = $TilawaSessionsTable(this);
  late final $TilawaMistakesTable tilawaMistakes = $TilawaMistakesTable(this);
  late final $TilawaHifzGoalsTable tilawaHifzGoals = $TilawaHifzGoalsTable(
    this,
  );
  late final $UserBadgesTable userBadges = $UserBadgesTable(this);
  late final $SearchHistoryEntriesTable searchHistoryEntries =
      $SearchHistoryEntriesTable(this);
  late final $DownloadItemsTable downloadItems = $DownloadItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bookmarkSets,
    readingPositions,
    khatmas,
    khatmaLogs,
    readingSessions,
    listeningSessions,
    reflections,
    outbox,
    srsItems,
    memorizations,
    khatmaPauses,
    sessionAttributions,
    khatmaCoverages,
    dailyStats,
    recitationSessions,
    recitationVerses,
    recitationWords,
    hifzGoals,
    tasbihDhikrs,
    tasbihDays,
    syncJournal,
    prayerLogs,
    qadaCounts,
    qiblaPlaces,
    qiblaSpots,
    suggestionStates,
    featureUsages,
    tilawaSessions,
    tilawaMistakes,
    tilawaHifzGoals,
    userBadges,
    searchHistoryEntries,
    downloadItems,
  ];
}

typedef $$BookmarkSetsTableCreateCompanionBuilder =
    BookmarkSetsCompanion Function({
      Value<int> id,
      required String name,
      required int color,
      required int surah,
      required int ayah,
      required int page,
      Value<int> sortOrder,
      required DateTime updatedAt,
      Value<String?> kind,
      Value<String?> uuid,
      Value<String?> look,
      Value<String?> material,
    });
typedef $$BookmarkSetsTableUpdateCompanionBuilder =
    BookmarkSetsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> color,
      Value<int> surah,
      Value<int> ayah,
      Value<int> page,
      Value<int> sortOrder,
      Value<DateTime> updatedAt,
      Value<String?> kind,
      Value<String?> uuid,
      Value<String?> look,
      Value<String?> material,
    });

class $$BookmarkSetsTableFilterComposer
    extends Composer<_$UserDatabase, $BookmarkSetsTable> {
  $$BookmarkSetsTableFilterComposer({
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

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get look => $composableBuilder(
    column: $table.look,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarkSetsTableOrderingComposer
    extends Composer<_$UserDatabase, $BookmarkSetsTable> {
  $$BookmarkSetsTableOrderingComposer({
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

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get look => $composableBuilder(
    column: $table.look,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarkSetsTableAnnotationComposer
    extends Composer<_$UserDatabase, $BookmarkSetsTable> {
  $$BookmarkSetsTableAnnotationComposer({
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

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get look =>
      $composableBuilder(column: $table.look, builder: (column) => column);

  GeneratedColumn<String> get material =>
      $composableBuilder(column: $table.material, builder: (column) => column);
}

class $$BookmarkSetsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $BookmarkSetsTable,
          BookmarkSetRow,
          $$BookmarkSetsTableFilterComposer,
          $$BookmarkSetsTableOrderingComposer,
          $$BookmarkSetsTableAnnotationComposer,
          $$BookmarkSetsTableCreateCompanionBuilder,
          $$BookmarkSetsTableUpdateCompanionBuilder,
          (
            BookmarkSetRow,
            BaseReferences<_$UserDatabase, $BookmarkSetsTable, BookmarkSetRow>,
          ),
          BookmarkSetRow,
          PrefetchHooks Function()
        > {
  $$BookmarkSetsTableTableManager(_$UserDatabase db, $BookmarkSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarkSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarkSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarkSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> uuid = const Value.absent(),
                Value<String?> look = const Value.absent(),
                Value<String?> material = const Value.absent(),
              }) => BookmarkSetsCompanion(
                id: id,
                name: name,
                color: color,
                surah: surah,
                ayah: ayah,
                page: page,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                kind: kind,
                uuid: uuid,
                look: look,
                material: material,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int color,
                required int surah,
                required int ayah,
                required int page,
                Value<int> sortOrder = const Value.absent(),
                required DateTime updatedAt,
                Value<String?> kind = const Value.absent(),
                Value<String?> uuid = const Value.absent(),
                Value<String?> look = const Value.absent(),
                Value<String?> material = const Value.absent(),
              }) => BookmarkSetsCompanion.insert(
                id: id,
                name: name,
                color: color,
                surah: surah,
                ayah: ayah,
                page: page,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                kind: kind,
                uuid: uuid,
                look: look,
                material: material,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarkSetsTable, BookmarkSetRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $BookmarkSetsTable,
                    BookmarkSetRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarkSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $BookmarkSetsTable,
      BookmarkSetRow,
      $$BookmarkSetsTableFilterComposer,
      $$BookmarkSetsTableOrderingComposer,
      $$BookmarkSetsTableAnnotationComposer,
      $$BookmarkSetsTableCreateCompanionBuilder,
      $$BookmarkSetsTableUpdateCompanionBuilder,
      (
        BookmarkSetRow,
        BaseReferences<_$UserDatabase, $BookmarkSetsTable, BookmarkSetRow>,
      ),
      BookmarkSetRow,
      PrefetchHooks Function()
    >;
typedef $$ReadingPositionsTableCreateCompanionBuilder =
    ReadingPositionsCompanion Function({
      Value<int> id,
      required String edition,
      required String view,
      required int surah,
      required int ayah,
      required int page,
      required DateTime updatedAt,
    });
typedef $$ReadingPositionsTableUpdateCompanionBuilder =
    ReadingPositionsCompanion Function({
      Value<int> id,
      Value<String> edition,
      Value<String> view,
      Value<int> surah,
      Value<int> ayah,
      Value<int> page,
      Value<DateTime> updatedAt,
    });

class $$ReadingPositionsTableFilterComposer
    extends Composer<_$UserDatabase, $ReadingPositionsTable> {
  $$ReadingPositionsTableFilterComposer({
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

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingPositionsTableOrderingComposer
    extends Composer<_$UserDatabase, $ReadingPositionsTable> {
  $$ReadingPositionsTableOrderingComposer({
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

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingPositionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $ReadingPositionsTable> {
  $$ReadingPositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumn<String> get view =>
      $composableBuilder(column: $table.view, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReadingPositionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ReadingPositionsTable,
          ReadingPositionRow,
          $$ReadingPositionsTableFilterComposer,
          $$ReadingPositionsTableOrderingComposer,
          $$ReadingPositionsTableAnnotationComposer,
          $$ReadingPositionsTableCreateCompanionBuilder,
          $$ReadingPositionsTableUpdateCompanionBuilder,
          (
            ReadingPositionRow,
            BaseReferences<
              _$UserDatabase,
              $ReadingPositionsTable,
              ReadingPositionRow
            >,
          ),
          ReadingPositionRow,
          PrefetchHooks Function()
        > {
  $$ReadingPositionsTableTableManager(
    _$UserDatabase db,
    $ReadingPositionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingPositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingPositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingPositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> edition = const Value.absent(),
                Value<String> view = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReadingPositionsCompanion(
                id: id,
                edition: edition,
                view: view,
                surah: surah,
                ayah: ayah,
                page: page,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String edition,
                required String view,
                required int surah,
                required int ayah,
                required int page,
                required DateTime updatedAt,
              }) => ReadingPositionsCompanion.insert(
                id: id,
                edition: edition,
                view: view,
                surah: surah,
                ayah: ayah,
                page: page,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingPositionsTable, ReadingPositionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $ReadingPositionsTable,
                    ReadingPositionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingPositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ReadingPositionsTable,
      ReadingPositionRow,
      $$ReadingPositionsTableFilterComposer,
      $$ReadingPositionsTableOrderingComposer,
      $$ReadingPositionsTableAnnotationComposer,
      $$ReadingPositionsTableCreateCompanionBuilder,
      $$ReadingPositionsTableUpdateCompanionBuilder,
      (
        ReadingPositionRow,
        BaseReferences<
          _$UserDatabase,
          $ReadingPositionsTable,
          ReadingPositionRow
        >,
      ),
      ReadingPositionRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmasTableCreateCompanionBuilder = KhatmasCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  required String title,
  required String edition,
  Value<String> unit,
  required String startDate,
  required String targetDate,
  Value<double?> dailyPortion,
  Value<int?> reminderTime,
  Value<String?> rebasedOn,
  Value<DateTime?> completedAt,
  Value<DateTime> createdAt,
  Value<String> kind,
  Value<int?> rangeStart,
  Value<int?> rangeEnd,
  Value<int?> startAt,
  Value<String> pacingMode,
  Value<String> scheduleMode,
  Value<double?> dailyWeight,
  Value<String> restWeekdays,
  Value<String> countingMode,
  Value<bool> isPrimary,
  Value<String> status,
  Value<bool> autoRestart,
  Value<String?> presetId,
  Value<String?> aheadChoice,
  Value<String> reminderKinds,
  Value<String?> recovery,
});
typedef $$KhatmasTableUpdateCompanionBuilder = KhatmasCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String> title,
  Value<String> edition,
  Value<String> unit,
  Value<String> startDate,
  Value<String> targetDate,
  Value<double?> dailyPortion,
  Value<int?> reminderTime,
  Value<String?> rebasedOn,
  Value<DateTime?> completedAt,
  Value<DateTime> createdAt,
  Value<String> kind,
  Value<int?> rangeStart,
  Value<int?> rangeEnd,
  Value<int?> startAt,
  Value<String> pacingMode,
  Value<String> scheduleMode,
  Value<double?> dailyWeight,
  Value<String> restWeekdays,
  Value<String> countingMode,
  Value<bool> isPrimary,
  Value<String> status,
  Value<bool> autoRestart,
  Value<String?> presetId,
  Value<String?> aheadChoice,
  Value<String> reminderKinds,
  Value<String?> recovery,
});

class $$KhatmasTableFilterComposer
    extends Composer<_$UserDatabase, $KhatmasTable> {
  $$KhatmasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyPortion => $composableBuilder(
    column: $table.dailyPortion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rebasedOn => $composableBuilder(
    column: $table.rebasedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pacingMode => $composableBuilder(
    column: $table.pacingMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleMode => $composableBuilder(
    column: $table.scheduleMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyWeight => $composableBuilder(
    column: $table.dailyWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get restWeekdays => $composableBuilder(
    column: $table.restWeekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countingMode => $composableBuilder(
    column: $table.countingMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoRestart => $composableBuilder(
    column: $table.autoRestart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presetId => $composableBuilder(
    column: $table.presetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aheadChoice => $composableBuilder(
    column: $table.aheadChoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderKinds => $composableBuilder(
    column: $table.reminderKinds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recovery => $composableBuilder(
    column: $table.recovery,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmasTableOrderingComposer
    extends Composer<_$UserDatabase, $KhatmasTable> {
  $$KhatmasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyPortion => $composableBuilder(
    column: $table.dailyPortion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rebasedOn => $composableBuilder(
    column: $table.rebasedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pacingMode => $composableBuilder(
    column: $table.pacingMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleMode => $composableBuilder(
    column: $table.scheduleMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyWeight => $composableBuilder(
    column: $table.dailyWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get restWeekdays => $composableBuilder(
    column: $table.restWeekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countingMode => $composableBuilder(
    column: $table.countingMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoRestart => $composableBuilder(
    column: $table.autoRestart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presetId => $composableBuilder(
    column: $table.presetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aheadChoice => $composableBuilder(
    column: $table.aheadChoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderKinds => $composableBuilder(
    column: $table.reminderKinds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recovery => $composableBuilder(
    column: $table.recovery,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmasTableAnnotationComposer
    extends Composer<_$UserDatabase, $KhatmasTable> {
  $$KhatmasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dailyPortion => $composableBuilder(
    column: $table.dailyPortion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rebasedOn =>
      $composableBuilder(column: $table.rebasedOn, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => column);

  GeneratedColumn<int> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<String> get pacingMode => $composableBuilder(
    column: $table.pacingMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduleMode => $composableBuilder(
    column: $table.scheduleMode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dailyWeight => $composableBuilder(
    column: $table.dailyWeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get restWeekdays => $composableBuilder(
    column: $table.restWeekdays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get countingMode => $composableBuilder(
    column: $table.countingMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get autoRestart => $composableBuilder(
    column: $table.autoRestart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presetId =>
      $composableBuilder(column: $table.presetId, builder: (column) => column);

  GeneratedColumn<String> get aheadChoice => $composableBuilder(
    column: $table.aheadChoice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderKinds => $composableBuilder(
    column: $table.reminderKinds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recovery =>
      $composableBuilder(column: $table.recovery, builder: (column) => column);
}

class $$KhatmasTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $KhatmasTable,
          KhatmaRow,
          $$KhatmasTableFilterComposer,
          $$KhatmasTableOrderingComposer,
          $$KhatmasTableAnnotationComposer,
          $$KhatmasTableCreateCompanionBuilder,
          $$KhatmasTableUpdateCompanionBuilder,
          (KhatmaRow, BaseReferences<_$UserDatabase, $KhatmasTable, KhatmaRow>),
          KhatmaRow,
          PrefetchHooks Function()
        > {
  $$KhatmasTableTableManager(_$UserDatabase db, $KhatmasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> edition = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> targetDate = const Value.absent(),
                Value<double?> dailyPortion = const Value.absent(),
                Value<int?> reminderTime = const Value.absent(),
                Value<String?> rebasedOn = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> rangeStart = const Value.absent(),
                Value<int?> rangeEnd = const Value.absent(),
                Value<int?> startAt = const Value.absent(),
                Value<String> pacingMode = const Value.absent(),
                Value<String> scheduleMode = const Value.absent(),
                Value<double?> dailyWeight = const Value.absent(),
                Value<String> restWeekdays = const Value.absent(),
                Value<String> countingMode = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> autoRestart = const Value.absent(),
                Value<String?> presetId = const Value.absent(),
                Value<String?> aheadChoice = const Value.absent(),
                Value<String> reminderKinds = const Value.absent(),
                Value<String?> recovery = const Value.absent(),
              }) => KhatmasCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                title: title,
                edition: edition,
                unit: unit,
                startDate: startDate,
                targetDate: targetDate,
                dailyPortion: dailyPortion,
                reminderTime: reminderTime,
                rebasedOn: rebasedOn,
                completedAt: completedAt,
                createdAt: createdAt,
                kind: kind,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                startAt: startAt,
                pacingMode: pacingMode,
                scheduleMode: scheduleMode,
                dailyWeight: dailyWeight,
                restWeekdays: restWeekdays,
                countingMode: countingMode,
                isPrimary: isPrimary,
                status: status,
                autoRestart: autoRestart,
                presetId: presetId,
                aheadChoice: aheadChoice,
                reminderKinds: reminderKinds,
                recovery: recovery,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String title,
                required String edition,
                Value<String> unit = const Value.absent(),
                required String startDate,
                required String targetDate,
                Value<double?> dailyPortion = const Value.absent(),
                Value<int?> reminderTime = const Value.absent(),
                Value<String?> rebasedOn = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> rangeStart = const Value.absent(),
                Value<int?> rangeEnd = const Value.absent(),
                Value<int?> startAt = const Value.absent(),
                Value<String> pacingMode = const Value.absent(),
                Value<String> scheduleMode = const Value.absent(),
                Value<double?> dailyWeight = const Value.absent(),
                Value<String> restWeekdays = const Value.absent(),
                Value<String> countingMode = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> autoRestart = const Value.absent(),
                Value<String?> presetId = const Value.absent(),
                Value<String?> aheadChoice = const Value.absent(),
                Value<String> reminderKinds = const Value.absent(),
                Value<String?> recovery = const Value.absent(),
              }) => KhatmasCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                title: title,
                edition: edition,
                unit: unit,
                startDate: startDate,
                targetDate: targetDate,
                dailyPortion: dailyPortion,
                reminderTime: reminderTime,
                rebasedOn: rebasedOn,
                completedAt: completedAt,
                createdAt: createdAt,
                kind: kind,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                startAt: startAt,
                pacingMode: pacingMode,
                scheduleMode: scheduleMode,
                dailyWeight: dailyWeight,
                restWeekdays: restWeekdays,
                countingMode: countingMode,
                isPrimary: isPrimary,
                status: status,
                autoRestart: autoRestart,
                presetId: presetId,
                aheadChoice: aheadChoice,
                reminderKinds: reminderKinds,
                recovery: recovery,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmasTable, KhatmaRow>(table),
                  BaseReferences<_$UserDatabase, $KhatmasTable, KhatmaRow>(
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

typedef $$KhatmasTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $KhatmasTable,
      KhatmaRow,
      $$KhatmasTableFilterComposer,
      $$KhatmasTableOrderingComposer,
      $$KhatmasTableAnnotationComposer,
      $$KhatmasTableCreateCompanionBuilder,
      $$KhatmasTableUpdateCompanionBuilder,
      (KhatmaRow, BaseReferences<_$UserDatabase, $KhatmasTable, KhatmaRow>),
      KhatmaRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmaLogsTableCreateCompanionBuilder = KhatmaLogsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  required String khatmaUuid,
  required String date,
  required int fromPage,
  required int toPage,
});
typedef $$KhatmaLogsTableUpdateCompanionBuilder = KhatmaLogsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String> khatmaUuid,
  Value<String> date,
  Value<int> fromPage,
  Value<int> toPage,
});

class $$KhatmaLogsTableFilterComposer
    extends Composer<_$UserDatabase, $KhatmaLogsTable> {
  $$KhatmaLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromPage => $composableBuilder(
    column: $table.fromPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toPage => $composableBuilder(
    column: $table.toPage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmaLogsTableOrderingComposer
    extends Composer<_$UserDatabase, $KhatmaLogsTable> {
  $$KhatmaLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromPage => $composableBuilder(
    column: $table.fromPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toPage => $composableBuilder(
    column: $table.toPage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmaLogsTableAnnotationComposer
    extends Composer<_$UserDatabase, $KhatmaLogsTable> {
  $$KhatmaLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get fromPage =>
      $composableBuilder(column: $table.fromPage, builder: (column) => column);

  GeneratedColumn<int> get toPage =>
      $composableBuilder(column: $table.toPage, builder: (column) => column);
}

class $$KhatmaLogsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $KhatmaLogsTable,
          KhatmaLogRow,
          $$KhatmaLogsTableFilterComposer,
          $$KhatmaLogsTableOrderingComposer,
          $$KhatmaLogsTableAnnotationComposer,
          $$KhatmaLogsTableCreateCompanionBuilder,
          $$KhatmaLogsTableUpdateCompanionBuilder,
          (
            KhatmaLogRow,
            BaseReferences<_$UserDatabase, $KhatmaLogsTable, KhatmaLogRow>,
          ),
          KhatmaLogRow,
          PrefetchHooks Function()
        > {
  $$KhatmaLogsTableTableManager(_$UserDatabase db, $KhatmaLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmaLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmaLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmaLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> khatmaUuid = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> fromPage = const Value.absent(),
                Value<int> toPage = const Value.absent(),
              }) => KhatmaLogsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                khatmaUuid: khatmaUuid,
                date: date,
                fromPage: fromPage,
                toPage: toPage,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String khatmaUuid,
                required String date,
                required int fromPage,
                required int toPage,
              }) => KhatmaLogsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                khatmaUuid: khatmaUuid,
                date: date,
                fromPage: fromPage,
                toPage: toPage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmaLogsTable, KhatmaLogRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $KhatmaLogsTable,
                    KhatmaLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmaLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $KhatmaLogsTable,
      KhatmaLogRow,
      $$KhatmaLogsTableFilterComposer,
      $$KhatmaLogsTableOrderingComposer,
      $$KhatmaLogsTableAnnotationComposer,
      $$KhatmaLogsTableCreateCompanionBuilder,
      $$KhatmaLogsTableUpdateCompanionBuilder,
      (
        KhatmaLogRow,
        BaseReferences<_$UserDatabase, $KhatmaLogsTable, KhatmaLogRow>,
      ),
      KhatmaLogRow,
      PrefetchHooks Function()
    >;
typedef $$ReadingSessionsTableCreateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required DateTime startedAt,
      required DateTime endedAt,
      required int pages,
      Value<String> mode,
      Value<String?> edition,
      Value<String> source,
      Value<String> entryPoint,
      Value<int?> activeSeconds,
      Value<String> ranges,
    });
typedef $$ReadingSessionsTableUpdateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<DateTime> startedAt,
      Value<DateTime> endedAt,
      Value<int> pages,
      Value<String> mode,
      Value<String?> edition,
      Value<String> source,
      Value<String> entryPoint,
      Value<int?> activeSeconds,
      Value<String> ranges,
    });

class $$ReadingSessionsTableFilterComposer
    extends Composer<_$UserDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryPoint => $composableBuilder(
    column: $table.entryPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ranges => $composableBuilder(
    column: $table.ranges,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingSessionsTableOrderingComposer
    extends Composer<_$UserDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryPoint => $composableBuilder(
    column: $table.entryPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ranges => $composableBuilder(
    column: $table.ranges,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingSessionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get pages =>
      $composableBuilder(column: $table.pages, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get entryPoint => $composableBuilder(
    column: $table.entryPoint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ranges =>
      $composableBuilder(column: $table.ranges, builder: (column) => column);
}

class $$ReadingSessionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ReadingSessionsTable,
          ReadingSessionRow,
          $$ReadingSessionsTableFilterComposer,
          $$ReadingSessionsTableOrderingComposer,
          $$ReadingSessionsTableAnnotationComposer,
          $$ReadingSessionsTableCreateCompanionBuilder,
          $$ReadingSessionsTableUpdateCompanionBuilder,
          (
            ReadingSessionRow,
            BaseReferences<
              _$UserDatabase,
              $ReadingSessionsTable,
              ReadingSessionRow
            >,
          ),
          ReadingSessionRow,
          PrefetchHooks Function()
        > {
  $$ReadingSessionsTableTableManager(
    _$UserDatabase db,
    $ReadingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<int> pages = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> entryPoint = const Value.absent(),
                Value<int?> activeSeconds = const Value.absent(),
                Value<String> ranges = const Value.absent(),
              }) => ReadingSessionsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                pages: pages,
                mode: mode,
                edition: edition,
                source: source,
                entryPoint: entryPoint,
                activeSeconds: activeSeconds,
                ranges: ranges,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                required DateTime endedAt,
                required int pages,
                Value<String> mode = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> entryPoint = const Value.absent(),
                Value<int?> activeSeconds = const Value.absent(),
                Value<String> ranges = const Value.absent(),
              }) => ReadingSessionsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                pages: pages,
                mode: mode,
                edition: edition,
                source: source,
                entryPoint: entryPoint,
                activeSeconds: activeSeconds,
                ranges: ranges,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingSessionsTable, ReadingSessionRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $ReadingSessionsTable,
                    ReadingSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ReadingSessionsTable,
      ReadingSessionRow,
      $$ReadingSessionsTableFilterComposer,
      $$ReadingSessionsTableOrderingComposer,
      $$ReadingSessionsTableAnnotationComposer,
      $$ReadingSessionsTableCreateCompanionBuilder,
      $$ReadingSessionsTableUpdateCompanionBuilder,
      (
        ReadingSessionRow,
        BaseReferences<
          _$UserDatabase,
          $ReadingSessionsTable,
          ReadingSessionRow
        >,
      ),
      ReadingSessionRow,
      PrefetchHooks Function()
    >;
typedef $$ListeningSessionsTableCreateCompanionBuilder =
    ListeningSessionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required DateTime startedAt,
      required int seconds,
      required int reciterId,
    });
typedef $$ListeningSessionsTableUpdateCompanionBuilder =
    ListeningSessionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<DateTime> startedAt,
      Value<int> seconds,
      Value<int> reciterId,
    });

class $$ListeningSessionsTableFilterComposer
    extends Composer<_$UserDatabase, $ListeningSessionsTable> {
  $$ListeningSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListeningSessionsTableOrderingComposer
    extends Composer<_$UserDatabase, $ListeningSessionsTable> {
  $$ListeningSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListeningSessionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $ListeningSessionsTable> {
  $$ListeningSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get reciterId =>
      $composableBuilder(column: $table.reciterId, builder: (column) => column);
}

class $$ListeningSessionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ListeningSessionsTable,
          ListeningSessionRow,
          $$ListeningSessionsTableFilterComposer,
          $$ListeningSessionsTableOrderingComposer,
          $$ListeningSessionsTableAnnotationComposer,
          $$ListeningSessionsTableCreateCompanionBuilder,
          $$ListeningSessionsTableUpdateCompanionBuilder,
          (
            ListeningSessionRow,
            BaseReferences<
              _$UserDatabase,
              $ListeningSessionsTable,
              ListeningSessionRow
            >,
          ),
          ListeningSessionRow,
          PrefetchHooks Function()
        > {
  $$ListeningSessionsTableTableManager(
    _$UserDatabase db,
    $ListeningSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListeningSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListeningSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListeningSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> reciterId = const Value.absent(),
              }) => ListeningSessionsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                startedAt: startedAt,
                seconds: seconds,
                reciterId: reciterId,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                required int seconds,
                required int reciterId,
              }) => ListeningSessionsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                startedAt: startedAt,
                seconds: seconds,
                reciterId: reciterId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListeningSessionsTable, ListeningSessionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $ListeningSessionsTable,
                    ListeningSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListeningSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ListeningSessionsTable,
      ListeningSessionRow,
      $$ListeningSessionsTableFilterComposer,
      $$ListeningSessionsTableOrderingComposer,
      $$ListeningSessionsTableAnnotationComposer,
      $$ListeningSessionsTableCreateCompanionBuilder,
      $$ListeningSessionsTableUpdateCompanionBuilder,
      (
        ListeningSessionRow,
        BaseReferences<
          _$UserDatabase,
          $ListeningSessionsTable,
          ListeningSessionRow
        >,
      ),
      ListeningSessionRow,
      PrefetchHooks Function()
    >;
typedef $$ReflectionsTableCreateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required int surah,
      required int ayah,
      Value<String?> additionalVerses,
      required String body,
      Value<DateTime> createdAt,
    });
typedef $$ReflectionsTableUpdateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<int> surah,
      Value<int> ayah,
      Value<String?> additionalVerses,
      Value<String> body,
      Value<DateTime> createdAt,
    });

class $$ReflectionsTableFilterComposer
    extends Composer<_$UserDatabase, $ReflectionsTable> {
  $$ReflectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get additionalVerses => $composableBuilder(
    column: $table.additionalVerses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReflectionsTableOrderingComposer
    extends Composer<_$UserDatabase, $ReflectionsTable> {
  $$ReflectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get additionalVerses => $composableBuilder(
    column: $table.additionalVerses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReflectionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $ReflectionsTable> {
  $$ReflectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get additionalVerses => $composableBuilder(
    column: $table.additionalVerses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ReflectionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ReflectionsTable,
          ReflectionRow,
          $$ReflectionsTableFilterComposer,
          $$ReflectionsTableOrderingComposer,
          $$ReflectionsTableAnnotationComposer,
          $$ReflectionsTableCreateCompanionBuilder,
          $$ReflectionsTableUpdateCompanionBuilder,
          (
            ReflectionRow,
            BaseReferences<_$UserDatabase, $ReflectionsTable, ReflectionRow>,
          ),
          ReflectionRow,
          PrefetchHooks Function()
        > {
  $$ReflectionsTableTableManager(_$UserDatabase db, $ReflectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReflectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReflectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReflectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String?> additionalVerses = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ReflectionsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                surah: surah,
                ayah: ayah,
                additionalVerses: additionalVerses,
                body: body,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int surah,
                required int ayah,
                Value<String?> additionalVerses = const Value.absent(),
                required String body,
                Value<DateTime> createdAt = const Value.absent(),
              }) => ReflectionsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                surah: surah,
                ayah: ayah,
                additionalVerses: additionalVerses,
                body: body,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReflectionsTable, ReflectionRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $ReflectionsTable,
                    ReflectionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReflectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ReflectionsTable,
      ReflectionRow,
      $$ReflectionsTableFilterComposer,
      $$ReflectionsTableOrderingComposer,
      $$ReflectionsTableAnnotationComposer,
      $$ReflectionsTableCreateCompanionBuilder,
      $$ReflectionsTableUpdateCompanionBuilder,
      (
        ReflectionRow,
        BaseReferences<_$UserDatabase, $ReflectionsTable, ReflectionRow>,
      ),
      ReflectionRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String entity,
  required String rowUuid,
  required String op,
  required String payload,
  Value<DateTime> createdAt,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> entity,
  Value<String> rowUuid,
  Value<String> op,
  Value<String> payload,
  Value<DateTime> createdAt,
});

class $$OutboxTableFilterComposer
    extends Composer<_$UserDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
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

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowUuid => $composableBuilder(
    column: $table.rowUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$UserDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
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

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowUuid => $composableBuilder(
    column: $table.rowUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$UserDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get rowUuid =>
      $composableBuilder(column: $table.rowUuid, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$UserDatabase, $OutboxTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$UserDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> rowUuid = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                entity: entity,
                rowUuid: rowUuid,
                op: op,
                payload: payload,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entity,
                required String rowUuid,
                required String op,
                required String payload,
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                entity: entity,
                rowUuid: rowUuid,
                op: op,
                payload: payload,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxRow>(table),
                  BaseReferences<_$UserDatabase, $OutboxTable, OutboxRow>(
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

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$UserDatabase, $OutboxTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SrsItemsTableCreateCompanionBuilder = SrsItemsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  required String unit,
  required String fromRef,
  required String toRef,
  required double stability,
  required double difficulty,
  required DateTime dueAt,
  Value<int> reps,
  Value<int> lapses,
  Value<DateTime?> lastReviewAt,
});
typedef $$SrsItemsTableUpdateCompanionBuilder = SrsItemsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String> unit,
  Value<String> fromRef,
  Value<String> toRef,
  Value<double> stability,
  Value<double> difficulty,
  Value<DateTime> dueAt,
  Value<int> reps,
  Value<int> lapses,
  Value<DateTime?> lastReviewAt,
});

class $$SrsItemsTableFilterComposer
    extends Composer<_$UserDatabase, $SrsItemsTable> {
  $$SrsItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromRef => $composableBuilder(
    column: $table.fromRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toRef => $composableBuilder(
    column: $table.toRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SrsItemsTableOrderingComposer
    extends Composer<_$UserDatabase, $SrsItemsTable> {
  $$SrsItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromRef => $composableBuilder(
    column: $table.fromRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toRef => $composableBuilder(
    column: $table.toRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SrsItemsTableAnnotationComposer
    extends Composer<_$UserDatabase, $SrsItemsTable> {
  $$SrsItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get fromRef =>
      $composableBuilder(column: $table.fromRef, builder: (column) => column);

  GeneratedColumn<String> get toRef =>
      $composableBuilder(column: $table.toRef, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => column,
  );
}

class $$SrsItemsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $SrsItemsTable,
          SrsItemRow,
          $$SrsItemsTableFilterComposer,
          $$SrsItemsTableOrderingComposer,
          $$SrsItemsTableAnnotationComposer,
          $$SrsItemsTableCreateCompanionBuilder,
          $$SrsItemsTableUpdateCompanionBuilder,
          (
            SrsItemRow,
            BaseReferences<_$UserDatabase, $SrsItemsTable, SrsItemRow>,
          ),
          SrsItemRow,
          PrefetchHooks Function()
        > {
  $$SrsItemsTableTableManager(_$UserDatabase db, $SrsItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SrsItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SrsItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SrsItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> fromRef = const Value.absent(),
                Value<String> toRef = const Value.absent(),
                Value<double> stability = const Value.absent(),
                Value<double> difficulty = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewAt = const Value.absent(),
              }) => SrsItemsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                unit: unit,
                fromRef: fromRef,
                toRef: toRef,
                stability: stability,
                difficulty: difficulty,
                dueAt: dueAt,
                reps: reps,
                lapses: lapses,
                lastReviewAt: lastReviewAt,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String unit,
                required String fromRef,
                required String toRef,
                required double stability,
                required double difficulty,
                required DateTime dueAt,
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewAt = const Value.absent(),
              }) => SrsItemsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                unit: unit,
                fromRef: fromRef,
                toRef: toRef,
                stability: stability,
                difficulty: difficulty,
                dueAt: dueAt,
                reps: reps,
                lapses: lapses,
                lastReviewAt: lastReviewAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SrsItemsTable, SrsItemRow>(table),
                  BaseReferences<_$UserDatabase, $SrsItemsTable, SrsItemRow>(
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

typedef $$SrsItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $SrsItemsTable,
      SrsItemRow,
      $$SrsItemsTableFilterComposer,
      $$SrsItemsTableOrderingComposer,
      $$SrsItemsTableAnnotationComposer,
      $$SrsItemsTableCreateCompanionBuilder,
      $$SrsItemsTableUpdateCompanionBuilder,
      (SrsItemRow, BaseReferences<_$UserDatabase, $SrsItemsTable, SrsItemRow>),
      SrsItemRow,
      PrefetchHooks Function()
    >;
typedef $$MemorizationsTableCreateCompanionBuilder =
    MemorizationsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required String unit,
      required String ref,
      required int strength,
    });
typedef $$MemorizationsTableUpdateCompanionBuilder =
    MemorizationsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<String> unit,
      Value<String> ref,
      Value<int> strength,
    });

class $$MemorizationsTableFilterComposer
    extends Composer<_$UserDatabase, $MemorizationsTable> {
  $$MemorizationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemorizationsTableOrderingComposer
    extends Composer<_$UserDatabase, $MemorizationsTable> {
  $$MemorizationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemorizationsTableAnnotationComposer
    extends Composer<_$UserDatabase, $MemorizationsTable> {
  $$MemorizationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<int> get strength =>
      $composableBuilder(column: $table.strength, builder: (column) => column);
}

class $$MemorizationsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $MemorizationsTable,
          MemorizationRow,
          $$MemorizationsTableFilterComposer,
          $$MemorizationsTableOrderingComposer,
          $$MemorizationsTableAnnotationComposer,
          $$MemorizationsTableCreateCompanionBuilder,
          $$MemorizationsTableUpdateCompanionBuilder,
          (
            MemorizationRow,
            BaseReferences<
              _$UserDatabase,
              $MemorizationsTable,
              MemorizationRow
            >,
          ),
          MemorizationRow,
          PrefetchHooks Function()
        > {
  $$MemorizationsTableTableManager(_$UserDatabase db, $MemorizationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemorizationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemorizationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemorizationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<int> strength = const Value.absent(),
              }) => MemorizationsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                unit: unit,
                ref: ref,
                strength: strength,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String unit,
                required String ref,
                required int strength,
              }) => MemorizationsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                unit: unit,
                ref: ref,
                strength: strength,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemorizationsTable, MemorizationRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $MemorizationsTable,
                    MemorizationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorizationsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $MemorizationsTable,
      MemorizationRow,
      $$MemorizationsTableFilterComposer,
      $$MemorizationsTableOrderingComposer,
      $$MemorizationsTableAnnotationComposer,
      $$MemorizationsTableCreateCompanionBuilder,
      $$MemorizationsTableUpdateCompanionBuilder,
      (
        MemorizationRow,
        BaseReferences<_$UserDatabase, $MemorizationsTable, MemorizationRow>,
      ),
      MemorizationRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmaPausesTableCreateCompanionBuilder =
    KhatmaPausesCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required String khatmaUuid,
      required String fromDay,
      Value<String?> toDay,
    });
typedef $$KhatmaPausesTableUpdateCompanionBuilder =
    KhatmaPausesCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<String> khatmaUuid,
      Value<String> fromDay,
      Value<String?> toDay,
    });

class $$KhatmaPausesTableFilterComposer
    extends Composer<_$UserDatabase, $KhatmaPausesTable> {
  $$KhatmaPausesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmaPausesTableOrderingComposer
    extends Composer<_$UserDatabase, $KhatmaPausesTable> {
  $$KhatmaPausesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmaPausesTableAnnotationComposer
    extends Composer<_$UserDatabase, $KhatmaPausesTable> {
  $$KhatmaPausesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get toDay =>
      $composableBuilder(column: $table.toDay, builder: (column) => column);
}

class $$KhatmaPausesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $KhatmaPausesTable,
          KhatmaPauseRow,
          $$KhatmaPausesTableFilterComposer,
          $$KhatmaPausesTableOrderingComposer,
          $$KhatmaPausesTableAnnotationComposer,
          $$KhatmaPausesTableCreateCompanionBuilder,
          $$KhatmaPausesTableUpdateCompanionBuilder,
          (
            KhatmaPauseRow,
            BaseReferences<_$UserDatabase, $KhatmaPausesTable, KhatmaPauseRow>,
          ),
          KhatmaPauseRow,
          PrefetchHooks Function()
        > {
  $$KhatmaPausesTableTableManager(_$UserDatabase db, $KhatmaPausesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmaPausesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmaPausesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmaPausesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> khatmaUuid = const Value.absent(),
                Value<String> fromDay = const Value.absent(),
                Value<String?> toDay = const Value.absent(),
              }) => KhatmaPausesCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                khatmaUuid: khatmaUuid,
                fromDay: fromDay,
                toDay: toDay,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String khatmaUuid,
                required String fromDay,
                Value<String?> toDay = const Value.absent(),
              }) => KhatmaPausesCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                khatmaUuid: khatmaUuid,
                fromDay: fromDay,
                toDay: toDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmaPausesTable, KhatmaPauseRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $KhatmaPausesTable,
                    KhatmaPauseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmaPausesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $KhatmaPausesTable,
      KhatmaPauseRow,
      $$KhatmaPausesTableFilterComposer,
      $$KhatmaPausesTableOrderingComposer,
      $$KhatmaPausesTableAnnotationComposer,
      $$KhatmaPausesTableCreateCompanionBuilder,
      $$KhatmaPausesTableUpdateCompanionBuilder,
      (
        KhatmaPauseRow,
        BaseReferences<_$UserDatabase, $KhatmaPausesTable, KhatmaPauseRow>,
      ),
      KhatmaPauseRow,
      PrefetchHooks Function()
    >;
typedef $$SessionAttributionsTableCreateCompanionBuilder =
    SessionAttributionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required String sessionUuid,
      required String khatmaUuid,
      required String ranges,
      required double newWeight,
      required String decidedBy,
      Value<bool> undone,
      required String day,
      required DateTime at,
    });
typedef $$SessionAttributionsTableUpdateCompanionBuilder =
    SessionAttributionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<String> sessionUuid,
      Value<String> khatmaUuid,
      Value<String> ranges,
      Value<double> newWeight,
      Value<String> decidedBy,
      Value<bool> undone,
      Value<String> day,
      Value<DateTime> at,
    });

class $$SessionAttributionsTableFilterComposer
    extends Composer<_$UserDatabase, $SessionAttributionsTable> {
  $$SessionAttributionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionUuid => $composableBuilder(
    column: $table.sessionUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ranges => $composableBuilder(
    column: $table.ranges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get newWeight => $composableBuilder(
    column: $table.newWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get undone => $composableBuilder(
    column: $table.undone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionAttributionsTableOrderingComposer
    extends Composer<_$UserDatabase, $SessionAttributionsTable> {
  $$SessionAttributionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionUuid => $composableBuilder(
    column: $table.sessionUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ranges => $composableBuilder(
    column: $table.ranges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get newWeight => $composableBuilder(
    column: $table.newWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get undone => $composableBuilder(
    column: $table.undone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionAttributionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $SessionAttributionsTable> {
  $$SessionAttributionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionUuid => $composableBuilder(
    column: $table.sessionUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ranges =>
      $composableBuilder(column: $table.ranges, builder: (column) => column);

  GeneratedColumn<double> get newWeight =>
      $composableBuilder(column: $table.newWeight, builder: (column) => column);

  GeneratedColumn<String> get decidedBy =>
      $composableBuilder(column: $table.decidedBy, builder: (column) => column);

  GeneratedColumn<bool> get undone =>
      $composableBuilder(column: $table.undone, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$SessionAttributionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $SessionAttributionsTable,
          SessionAttributionRow,
          $$SessionAttributionsTableFilterComposer,
          $$SessionAttributionsTableOrderingComposer,
          $$SessionAttributionsTableAnnotationComposer,
          $$SessionAttributionsTableCreateCompanionBuilder,
          $$SessionAttributionsTableUpdateCompanionBuilder,
          (
            SessionAttributionRow,
            BaseReferences<
              _$UserDatabase,
              $SessionAttributionsTable,
              SessionAttributionRow
            >,
          ),
          SessionAttributionRow,
          PrefetchHooks Function()
        > {
  $$SessionAttributionsTableTableManager(
    _$UserDatabase db,
    $SessionAttributionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionAttributionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionAttributionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SessionAttributionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> sessionUuid = const Value.absent(),
                Value<String> khatmaUuid = const Value.absent(),
                Value<String> ranges = const Value.absent(),
                Value<double> newWeight = const Value.absent(),
                Value<String> decidedBy = const Value.absent(),
                Value<bool> undone = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => SessionAttributionsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                sessionUuid: sessionUuid,
                khatmaUuid: khatmaUuid,
                ranges: ranges,
                newWeight: newWeight,
                decidedBy: decidedBy,
                undone: undone,
                day: day,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String sessionUuid,
                required String khatmaUuid,
                required String ranges,
                required double newWeight,
                required String decidedBy,
                Value<bool> undone = const Value.absent(),
                required String day,
                required DateTime at,
              }) => SessionAttributionsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                sessionUuid: sessionUuid,
                khatmaUuid: khatmaUuid,
                ranges: ranges,
                newWeight: newWeight,
                decidedBy: decidedBy,
                undone: undone,
                day: day,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionAttributionsTable, SessionAttributionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $SessionAttributionsTable,
                    SessionAttributionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionAttributionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $SessionAttributionsTable,
      SessionAttributionRow,
      $$SessionAttributionsTableFilterComposer,
      $$SessionAttributionsTableOrderingComposer,
      $$SessionAttributionsTableAnnotationComposer,
      $$SessionAttributionsTableCreateCompanionBuilder,
      $$SessionAttributionsTableUpdateCompanionBuilder,
      (
        SessionAttributionRow,
        BaseReferences<
          _$UserDatabase,
          $SessionAttributionsTable,
          SessionAttributionRow
        >,
      ),
      SessionAttributionRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmaCoveragesTableCreateCompanionBuilder =
    KhatmaCoveragesCompanion Function({
      required String khatmaUuid,
      required String ranges,
      required double coveredWeight,
      Value<int?> frontier,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$KhatmaCoveragesTableUpdateCompanionBuilder =
    KhatmaCoveragesCompanion Function({
      Value<String> khatmaUuid,
      Value<String> ranges,
      Value<double> coveredWeight,
      Value<int?> frontier,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$KhatmaCoveragesTableFilterComposer
    extends Composer<_$UserDatabase, $KhatmaCoveragesTable> {
  $$KhatmaCoveragesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ranges => $composableBuilder(
    column: $table.ranges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coveredWeight => $composableBuilder(
    column: $table.coveredWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frontier => $composableBuilder(
    column: $table.frontier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmaCoveragesTableOrderingComposer
    extends Composer<_$UserDatabase, $KhatmaCoveragesTable> {
  $$KhatmaCoveragesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ranges => $composableBuilder(
    column: $table.ranges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coveredWeight => $composableBuilder(
    column: $table.coveredWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frontier => $composableBuilder(
    column: $table.frontier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmaCoveragesTableAnnotationComposer
    extends Composer<_$UserDatabase, $KhatmaCoveragesTable> {
  $$KhatmaCoveragesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ranges =>
      $composableBuilder(column: $table.ranges, builder: (column) => column);

  GeneratedColumn<double> get coveredWeight => $composableBuilder(
    column: $table.coveredWeight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get frontier =>
      $composableBuilder(column: $table.frontier, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KhatmaCoveragesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $KhatmaCoveragesTable,
          KhatmaCoverageRow,
          $$KhatmaCoveragesTableFilterComposer,
          $$KhatmaCoveragesTableOrderingComposer,
          $$KhatmaCoveragesTableAnnotationComposer,
          $$KhatmaCoveragesTableCreateCompanionBuilder,
          $$KhatmaCoveragesTableUpdateCompanionBuilder,
          (
            KhatmaCoverageRow,
            BaseReferences<
              _$UserDatabase,
              $KhatmaCoveragesTable,
              KhatmaCoverageRow
            >,
          ),
          KhatmaCoverageRow,
          PrefetchHooks Function()
        > {
  $$KhatmaCoveragesTableTableManager(
    _$UserDatabase db,
    $KhatmaCoveragesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmaCoveragesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmaCoveragesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmaCoveragesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> khatmaUuid = const Value.absent(),
                Value<String> ranges = const Value.absent(),
                Value<double> coveredWeight = const Value.absent(),
                Value<int?> frontier = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KhatmaCoveragesCompanion(
                khatmaUuid: khatmaUuid,
                ranges: ranges,
                coveredWeight: coveredWeight,
                frontier: frontier,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String khatmaUuid,
                required String ranges,
                required double coveredWeight,
                Value<int?> frontier = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KhatmaCoveragesCompanion.insert(
                khatmaUuid: khatmaUuid,
                ranges: ranges,
                coveredWeight: coveredWeight,
                frontier: frontier,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmaCoveragesTable, KhatmaCoverageRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $KhatmaCoveragesTable,
                    KhatmaCoverageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmaCoveragesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $KhatmaCoveragesTable,
      KhatmaCoverageRow,
      $$KhatmaCoveragesTableFilterComposer,
      $$KhatmaCoveragesTableOrderingComposer,
      $$KhatmaCoveragesTableAnnotationComposer,
      $$KhatmaCoveragesTableCreateCompanionBuilder,
      $$KhatmaCoveragesTableUpdateCompanionBuilder,
      (
        KhatmaCoverageRow,
        BaseReferences<
          _$UserDatabase,
          $KhatmaCoveragesTable,
          KhatmaCoverageRow
        >,
      ),
      KhatmaCoverageRow,
      PrefetchHooks Function()
    >;
typedef $$DailyStatsTableCreateCompanionBuilder = DailyStatsCompanion Function({
  required String khatmaUuid,
  required String day,
  required double weightRead,
  required int sessions,
  required int seconds,
  Value<double?> target,
  Value<int> rowid,
});
typedef $$DailyStatsTableUpdateCompanionBuilder = DailyStatsCompanion Function({
  Value<String> khatmaUuid,
  Value<String> day,
  Value<double> weightRead,
  Value<int> sessions,
  Value<int> seconds,
  Value<double?> target,
  Value<int> rowid,
});

class $$DailyStatsTableFilterComposer
    extends Composer<_$UserDatabase, $DailyStatsTable> {
  $$DailyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightRead => $composableBuilder(
    column: $table.weightRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessions => $composableBuilder(
    column: $table.sessions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStatsTableOrderingComposer
    extends Composer<_$UserDatabase, $DailyStatsTable> {
  $$DailyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightRead => $composableBuilder(
    column: $table.weightRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessions => $composableBuilder(
    column: $table.sessions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStatsTableAnnotationComposer
    extends Composer<_$UserDatabase, $DailyStatsTable> {
  $$DailyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get khatmaUuid => $composableBuilder(
    column: $table.khatmaUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get weightRead => $composableBuilder(
    column: $table.weightRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessions =>
      $composableBuilder(column: $table.sessions, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);
}

class $$DailyStatsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $DailyStatsTable,
          DailyStatRow,
          $$DailyStatsTableFilterComposer,
          $$DailyStatsTableOrderingComposer,
          $$DailyStatsTableAnnotationComposer,
          $$DailyStatsTableCreateCompanionBuilder,
          $$DailyStatsTableUpdateCompanionBuilder,
          (
            DailyStatRow,
            BaseReferences<_$UserDatabase, $DailyStatsTable, DailyStatRow>,
          ),
          DailyStatRow,
          PrefetchHooks Function()
        > {
  $$DailyStatsTableTableManager(_$UserDatabase db, $DailyStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> khatmaUuid = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<double> weightRead = const Value.absent(),
                Value<int> sessions = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<double?> target = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion(
                khatmaUuid: khatmaUuid,
                day: day,
                weightRead: weightRead,
                sessions: sessions,
                seconds: seconds,
                target: target,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String khatmaUuid,
                required String day,
                required double weightRead,
                required int sessions,
                required int seconds,
                Value<double?> target = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion.insert(
                khatmaUuid: khatmaUuid,
                day: day,
                weightRead: weightRead,
                sessions: sessions,
                seconds: seconds,
                target: target,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyStatsTable, DailyStatRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $DailyStatsTable,
                    DailyStatRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $DailyStatsTable,
      DailyStatRow,
      $$DailyStatsTableFilterComposer,
      $$DailyStatsTableOrderingComposer,
      $$DailyStatsTableAnnotationComposer,
      $$DailyStatsTableCreateCompanionBuilder,
      $$DailyStatsTableUpdateCompanionBuilder,
      (
        DailyStatRow,
        BaseReferences<_$UserDatabase, $DailyStatsTable, DailyStatRow>,
      ),
      DailyStatRow,
      PrefetchHooks Function()
    >;
typedef $$RecitationSessionsTableCreateCompanionBuilder =
    RecitationSessionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required String kind,
      required int fromVerse,
      required int toVerse,
      required DateTime startedAt,
      required DateTime endedAt,
      Value<double?> accuracy,
      Value<String?> sensitivity,
    });
typedef $$RecitationSessionsTableUpdateCompanionBuilder =
    RecitationSessionsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<String> kind,
      Value<int> fromVerse,
      Value<int> toVerse,
      Value<DateTime> startedAt,
      Value<DateTime> endedAt,
      Value<double?> accuracy,
      Value<String?> sensitivity,
    });

class $$RecitationSessionsTableFilterComposer
    extends Composer<_$UserDatabase, $RecitationSessionsTable> {
  $$RecitationSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromVerse => $composableBuilder(
    column: $table.fromVerse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toVerse => $composableBuilder(
    column: $table.toVerse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sensitivity => $composableBuilder(
    column: $table.sensitivity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecitationSessionsTableOrderingComposer
    extends Composer<_$UserDatabase, $RecitationSessionsTable> {
  $$RecitationSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromVerse => $composableBuilder(
    column: $table.fromVerse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toVerse => $composableBuilder(
    column: $table.toVerse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sensitivity => $composableBuilder(
    column: $table.sensitivity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitationSessionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $RecitationSessionsTable> {
  $$RecitationSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get fromVerse =>
      $composableBuilder(column: $table.fromVerse, builder: (column) => column);

  GeneratedColumn<int> get toVerse =>
      $composableBuilder(column: $table.toVerse, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<String> get sensitivity => $composableBuilder(
    column: $table.sensitivity,
    builder: (column) => column,
  );
}

class $$RecitationSessionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $RecitationSessionsTable,
          RecitationSessionRow,
          $$RecitationSessionsTableFilterComposer,
          $$RecitationSessionsTableOrderingComposer,
          $$RecitationSessionsTableAnnotationComposer,
          $$RecitationSessionsTableCreateCompanionBuilder,
          $$RecitationSessionsTableUpdateCompanionBuilder,
          (
            RecitationSessionRow,
            BaseReferences<
              _$UserDatabase,
              $RecitationSessionsTable,
              RecitationSessionRow
            >,
          ),
          RecitationSessionRow,
          PrefetchHooks Function()
        > {
  $$RecitationSessionsTableTableManager(
    _$UserDatabase db,
    $RecitationSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitationSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitationSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitationSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> fromVerse = const Value.absent(),
                Value<int> toVerse = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<String?> sensitivity = const Value.absent(),
              }) => RecitationSessionsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                kind: kind,
                fromVerse: fromVerse,
                toVerse: toVerse,
                startedAt: startedAt,
                endedAt: endedAt,
                accuracy: accuracy,
                sensitivity: sensitivity,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String kind,
                required int fromVerse,
                required int toVerse,
                required DateTime startedAt,
                required DateTime endedAt,
                Value<double?> accuracy = const Value.absent(),
                Value<String?> sensitivity = const Value.absent(),
              }) => RecitationSessionsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                kind: kind,
                fromVerse: fromVerse,
                toVerse: toVerse,
                startedAt: startedAt,
                endedAt: endedAt,
                accuracy: accuracy,
                sensitivity: sensitivity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecitationSessionsTable, RecitationSessionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $RecitationSessionsTable,
                    RecitationSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecitationSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $RecitationSessionsTable,
      RecitationSessionRow,
      $$RecitationSessionsTableFilterComposer,
      $$RecitationSessionsTableOrderingComposer,
      $$RecitationSessionsTableAnnotationComposer,
      $$RecitationSessionsTableCreateCompanionBuilder,
      $$RecitationSessionsTableUpdateCompanionBuilder,
      (
        RecitationSessionRow,
        BaseReferences<
          _$UserDatabase,
          $RecitationSessionsTable,
          RecitationSessionRow
        >,
      ),
      RecitationSessionRow,
      PrefetchHooks Function()
    >;
typedef $$RecitationVersesTableCreateCompanionBuilder =
    RecitationVersesCompanion Function({
      Value<int> id,
      required String session,
      required int verse,
      Value<double?> accuracy,
      Value<int> words,
      Value<int> wrong,
      Value<int> skipped,
      Value<int> corrected,
      Value<int> doubtful,
      required DateTime at,
    });
typedef $$RecitationVersesTableUpdateCompanionBuilder =
    RecitationVersesCompanion Function({
      Value<int> id,
      Value<String> session,
      Value<int> verse,
      Value<double?> accuracy,
      Value<int> words,
      Value<int> wrong,
      Value<int> skipped,
      Value<int> corrected,
      Value<int> doubtful,
      Value<DateTime> at,
    });

class $$RecitationVersesTableFilterComposer
    extends Composer<_$UserDatabase, $RecitationVersesTable> {
  $$RecitationVersesTableFilterComposer({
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

  ColumnFilters<String> get session => $composableBuilder(
    column: $table.session,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get corrected => $composableBuilder(
    column: $table.corrected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doubtful => $composableBuilder(
    column: $table.doubtful,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecitationVersesTableOrderingComposer
    extends Composer<_$UserDatabase, $RecitationVersesTable> {
  $$RecitationVersesTableOrderingComposer({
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

  ColumnOrderings<String> get session => $composableBuilder(
    column: $table.session,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get corrected => $composableBuilder(
    column: $table.corrected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doubtful => $composableBuilder(
    column: $table.doubtful,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitationVersesTableAnnotationComposer
    extends Composer<_$UserDatabase, $RecitationVersesTable> {
  $$RecitationVersesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get session =>
      $composableBuilder(column: $table.session, builder: (column) => column);

  GeneratedColumn<int> get verse =>
      $composableBuilder(column: $table.verse, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<int> get words =>
      $composableBuilder(column: $table.words, builder: (column) => column);

  GeneratedColumn<int> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);

  GeneratedColumn<int> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  GeneratedColumn<int> get corrected =>
      $composableBuilder(column: $table.corrected, builder: (column) => column);

  GeneratedColumn<int> get doubtful =>
      $composableBuilder(column: $table.doubtful, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$RecitationVersesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $RecitationVersesTable,
          RecitationVerseRow,
          $$RecitationVersesTableFilterComposer,
          $$RecitationVersesTableOrderingComposer,
          $$RecitationVersesTableAnnotationComposer,
          $$RecitationVersesTableCreateCompanionBuilder,
          $$RecitationVersesTableUpdateCompanionBuilder,
          (
            RecitationVerseRow,
            BaseReferences<
              _$UserDatabase,
              $RecitationVersesTable,
              RecitationVerseRow
            >,
          ),
          RecitationVerseRow,
          PrefetchHooks Function()
        > {
  $$RecitationVersesTableTableManager(
    _$UserDatabase db,
    $RecitationVersesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitationVersesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitationVersesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitationVersesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> session = const Value.absent(),
                Value<int> verse = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<int> words = const Value.absent(),
                Value<int> wrong = const Value.absent(),
                Value<int> skipped = const Value.absent(),
                Value<int> corrected = const Value.absent(),
                Value<int> doubtful = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => RecitationVersesCompanion(
                id: id,
                session: session,
                verse: verse,
                accuracy: accuracy,
                words: words,
                wrong: wrong,
                skipped: skipped,
                corrected: corrected,
                doubtful: doubtful,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String session,
                required int verse,
                Value<double?> accuracy = const Value.absent(),
                Value<int> words = const Value.absent(),
                Value<int> wrong = const Value.absent(),
                Value<int> skipped = const Value.absent(),
                Value<int> corrected = const Value.absent(),
                Value<int> doubtful = const Value.absent(),
                required DateTime at,
              }) => RecitationVersesCompanion.insert(
                id: id,
                session: session,
                verse: verse,
                accuracy: accuracy,
                words: words,
                wrong: wrong,
                skipped: skipped,
                corrected: corrected,
                doubtful: doubtful,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecitationVersesTable, RecitationVerseRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $RecitationVersesTable,
                    RecitationVerseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecitationVersesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $RecitationVersesTable,
      RecitationVerseRow,
      $$RecitationVersesTableFilterComposer,
      $$RecitationVersesTableOrderingComposer,
      $$RecitationVersesTableAnnotationComposer,
      $$RecitationVersesTableCreateCompanionBuilder,
      $$RecitationVersesTableUpdateCompanionBuilder,
      (
        RecitationVerseRow,
        BaseReferences<
          _$UserDatabase,
          $RecitationVersesTable,
          RecitationVerseRow
        >,
      ),
      RecitationVerseRow,
      PrefetchHooks Function()
    >;
typedef $$RecitationWordsTableCreateCompanionBuilder =
    RecitationWordsCompanion Function({
      Value<int> id,
      required String session,
      required int verse,
      required int word,
      required String kind,
      required DateTime at,
    });
typedef $$RecitationWordsTableUpdateCompanionBuilder =
    RecitationWordsCompanion Function({
      Value<int> id,
      Value<String> session,
      Value<int> verse,
      Value<int> word,
      Value<String> kind,
      Value<DateTime> at,
    });

class $$RecitationWordsTableFilterComposer
    extends Composer<_$UserDatabase, $RecitationWordsTable> {
  $$RecitationWordsTableFilterComposer({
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

  ColumnFilters<String> get session => $composableBuilder(
    column: $table.session,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecitationWordsTableOrderingComposer
    extends Composer<_$UserDatabase, $RecitationWordsTable> {
  $$RecitationWordsTableOrderingComposer({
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

  ColumnOrderings<String> get session => $composableBuilder(
    column: $table.session,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitationWordsTableAnnotationComposer
    extends Composer<_$UserDatabase, $RecitationWordsTable> {
  $$RecitationWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get session =>
      $composableBuilder(column: $table.session, builder: (column) => column);

  GeneratedColumn<int> get verse =>
      $composableBuilder(column: $table.verse, builder: (column) => column);

  GeneratedColumn<int> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$RecitationWordsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $RecitationWordsTable,
          RecitationWordRow,
          $$RecitationWordsTableFilterComposer,
          $$RecitationWordsTableOrderingComposer,
          $$RecitationWordsTableAnnotationComposer,
          $$RecitationWordsTableCreateCompanionBuilder,
          $$RecitationWordsTableUpdateCompanionBuilder,
          (
            RecitationWordRow,
            BaseReferences<
              _$UserDatabase,
              $RecitationWordsTable,
              RecitationWordRow
            >,
          ),
          RecitationWordRow,
          PrefetchHooks Function()
        > {
  $$RecitationWordsTableTableManager(
    _$UserDatabase db,
    $RecitationWordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitationWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitationWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitationWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> session = const Value.absent(),
                Value<int> verse = const Value.absent(),
                Value<int> word = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => RecitationWordsCompanion(
                id: id,
                session: session,
                verse: verse,
                word: word,
                kind: kind,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String session,
                required int verse,
                required int word,
                required String kind,
                required DateTime at,
              }) => RecitationWordsCompanion.insert(
                id: id,
                session: session,
                verse: verse,
                word: word,
                kind: kind,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecitationWordsTable, RecitationWordRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $RecitationWordsTable,
                    RecitationWordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecitationWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $RecitationWordsTable,
      RecitationWordRow,
      $$RecitationWordsTableFilterComposer,
      $$RecitationWordsTableOrderingComposer,
      $$RecitationWordsTableAnnotationComposer,
      $$RecitationWordsTableCreateCompanionBuilder,
      $$RecitationWordsTableUpdateCompanionBuilder,
      (
        RecitationWordRow,
        BaseReferences<
          _$UserDatabase,
          $RecitationWordsTable,
          RecitationWordRow
        >,
      ),
      RecitationWordRow,
      PrefetchHooks Function()
    >;
typedef $$HifzGoalsTableCreateCompanionBuilder = HifzGoalsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String?> template,
  required int rangeStart,
  required int rangeEnd,
  required String startDate,
  Value<String?> targetDate,
  Value<String?> planFrom,
  Value<double?> dailyWeight,
  Value<String> unit,
  Value<String> status,
  Value<String> pauses,
  Value<String?> recovery,
  Value<int?> reminderTime,
  Value<bool> review,
});
typedef $$HifzGoalsTableUpdateCompanionBuilder = HifzGoalsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String?> template,
  Value<int> rangeStart,
  Value<int> rangeEnd,
  Value<String> startDate,
  Value<String?> targetDate,
  Value<String?> planFrom,
  Value<double?> dailyWeight,
  Value<String> unit,
  Value<String> status,
  Value<String> pauses,
  Value<String?> recovery,
  Value<int?> reminderTime,
  Value<bool> review,
});

class $$HifzGoalsTableFilterComposer
    extends Composer<_$UserDatabase, $HifzGoalsTable> {
  $$HifzGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get template => $composableBuilder(
    column: $table.template,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planFrom => $composableBuilder(
    column: $table.planFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyWeight => $composableBuilder(
    column: $table.dailyWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pauses => $composableBuilder(
    column: $table.pauses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recovery => $composableBuilder(
    column: $table.recovery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HifzGoalsTableOrderingComposer
    extends Composer<_$UserDatabase, $HifzGoalsTable> {
  $$HifzGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get template => $composableBuilder(
    column: $table.template,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planFrom => $composableBuilder(
    column: $table.planFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyWeight => $composableBuilder(
    column: $table.dailyWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pauses => $composableBuilder(
    column: $table.pauses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recovery => $composableBuilder(
    column: $table.recovery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HifzGoalsTableAnnotationComposer
    extends Composer<_$UserDatabase, $HifzGoalsTable> {
  $$HifzGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get template =>
      $composableBuilder(column: $table.template, builder: (column) => column);

  GeneratedColumn<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planFrom =>
      $composableBuilder(column: $table.planFrom, builder: (column) => column);

  GeneratedColumn<double> get dailyWeight => $composableBuilder(
    column: $table.dailyWeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get pauses =>
      $composableBuilder(column: $table.pauses, builder: (column) => column);

  GeneratedColumn<String> get recovery =>
      $composableBuilder(column: $table.recovery, builder: (column) => column);

  GeneratedColumn<int> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get review =>
      $composableBuilder(column: $table.review, builder: (column) => column);
}

class $$HifzGoalsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $HifzGoalsTable,
          HifzGoalRow,
          $$HifzGoalsTableFilterComposer,
          $$HifzGoalsTableOrderingComposer,
          $$HifzGoalsTableAnnotationComposer,
          $$HifzGoalsTableCreateCompanionBuilder,
          $$HifzGoalsTableUpdateCompanionBuilder,
          (
            HifzGoalRow,
            BaseReferences<_$UserDatabase, $HifzGoalsTable, HifzGoalRow>,
          ),
          HifzGoalRow,
          PrefetchHooks Function()
        > {
  $$HifzGoalsTableTableManager(_$UserDatabase db, $HifzGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HifzGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HifzGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HifzGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String?> template = const Value.absent(),
                Value<int> rangeStart = const Value.absent(),
                Value<int> rangeEnd = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<String?> planFrom = const Value.absent(),
                Value<double?> dailyWeight = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> pauses = const Value.absent(),
                Value<String?> recovery = const Value.absent(),
                Value<int?> reminderTime = const Value.absent(),
                Value<bool> review = const Value.absent(),
              }) => HifzGoalsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                template: template,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                startDate: startDate,
                targetDate: targetDate,
                planFrom: planFrom,
                dailyWeight: dailyWeight,
                unit: unit,
                status: status,
                pauses: pauses,
                recovery: recovery,
                reminderTime: reminderTime,
                review: review,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String?> template = const Value.absent(),
                required int rangeStart,
                required int rangeEnd,
                required String startDate,
                Value<String?> targetDate = const Value.absent(),
                Value<String?> planFrom = const Value.absent(),
                Value<double?> dailyWeight = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> pauses = const Value.absent(),
                Value<String?> recovery = const Value.absent(),
                Value<int?> reminderTime = const Value.absent(),
                Value<bool> review = const Value.absent(),
              }) => HifzGoalsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                template: template,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                startDate: startDate,
                targetDate: targetDate,
                planFrom: planFrom,
                dailyWeight: dailyWeight,
                unit: unit,
                status: status,
                pauses: pauses,
                recovery: recovery,
                reminderTime: reminderTime,
                review: review,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HifzGoalsTable, HifzGoalRow>(table),
                  BaseReferences<_$UserDatabase, $HifzGoalsTable, HifzGoalRow>(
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

typedef $$HifzGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $HifzGoalsTable,
      HifzGoalRow,
      $$HifzGoalsTableFilterComposer,
      $$HifzGoalsTableOrderingComposer,
      $$HifzGoalsTableAnnotationComposer,
      $$HifzGoalsTableCreateCompanionBuilder,
      $$HifzGoalsTableUpdateCompanionBuilder,
      (
        HifzGoalRow,
        BaseReferences<_$UserDatabase, $HifzGoalsTable, HifzGoalRow>,
      ),
      HifzGoalRow,
      PrefetchHooks Function()
    >;
typedef $$TasbihDhikrsTableCreateCompanionBuilder =
    TasbihDhikrsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required String body,
      Value<String?> reference,
      Value<int?> target,
      Value<int> sortOrder,
    });
typedef $$TasbihDhikrsTableUpdateCompanionBuilder =
    TasbihDhikrsCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<String> body,
      Value<String?> reference,
      Value<int?> target,
      Value<int> sortOrder,
    });

class $$TasbihDhikrsTableFilterComposer
    extends Composer<_$UserDatabase, $TasbihDhikrsTable> {
  $$TasbihDhikrsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasbihDhikrsTableOrderingComposer
    extends Composer<_$UserDatabase, $TasbihDhikrsTable> {
  $$TasbihDhikrsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasbihDhikrsTableAnnotationComposer
    extends Composer<_$UserDatabase, $TasbihDhikrsTable> {
  $$TasbihDhikrsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$TasbihDhikrsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $TasbihDhikrsTable,
          TasbihDhikrRow,
          $$TasbihDhikrsTableFilterComposer,
          $$TasbihDhikrsTableOrderingComposer,
          $$TasbihDhikrsTableAnnotationComposer,
          $$TasbihDhikrsTableCreateCompanionBuilder,
          $$TasbihDhikrsTableUpdateCompanionBuilder,
          (
            TasbihDhikrRow,
            BaseReferences<_$UserDatabase, $TasbihDhikrsTable, TasbihDhikrRow>,
          ),
          TasbihDhikrRow,
          PrefetchHooks Function()
        > {
  $$TasbihDhikrsTableTableManager(_$UserDatabase db, $TasbihDhikrsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbihDhikrsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbihDhikrsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbihDhikrsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int?> target = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => TasbihDhikrsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                body: body,
                reference: reference,
                target: target,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String body,
                Value<String?> reference = const Value.absent(),
                Value<int?> target = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => TasbihDhikrsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                body: body,
                reference: reference,
                target: target,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasbihDhikrsTable, TasbihDhikrRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $TasbihDhikrsTable,
                    TasbihDhikrRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasbihDhikrsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $TasbihDhikrsTable,
      TasbihDhikrRow,
      $$TasbihDhikrsTableFilterComposer,
      $$TasbihDhikrsTableOrderingComposer,
      $$TasbihDhikrsTableAnnotationComposer,
      $$TasbihDhikrsTableCreateCompanionBuilder,
      $$TasbihDhikrsTableUpdateCompanionBuilder,
      (
        TasbihDhikrRow,
        BaseReferences<_$UserDatabase, $TasbihDhikrsTable, TasbihDhikrRow>,
      ),
      TasbihDhikrRow,
      PrefetchHooks Function()
    >;
typedef $$TasbihDaysTableCreateCompanionBuilder = TasbihDaysCompanion Function({
  Value<int> id,
  required String day,
  required String dhikr,
  Value<int> count,
  Value<int> rounds,
  Value<DateTime> updatedAt,
  Value<String> device,
});
typedef $$TasbihDaysTableUpdateCompanionBuilder = TasbihDaysCompanion Function({
  Value<int> id,
  Value<String> day,
  Value<String> dhikr,
  Value<int> count,
  Value<int> rounds,
  Value<DateTime> updatedAt,
  Value<String> device,
});

class $$TasbihDaysTableFilterComposer
    extends Composer<_$UserDatabase, $TasbihDaysTable> {
  $$TasbihDaysTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dhikr => $composableBuilder(
    column: $table.dhikr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasbihDaysTableOrderingComposer
    extends Composer<_$UserDatabase, $TasbihDaysTable> {
  $$TasbihDaysTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dhikr => $composableBuilder(
    column: $table.dhikr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasbihDaysTableAnnotationComposer
    extends Composer<_$UserDatabase, $TasbihDaysTable> {
  $$TasbihDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get dhikr =>
      $composableBuilder(column: $table.dhikr, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<int> get rounds =>
      $composableBuilder(column: $table.rounds, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);
}

class $$TasbihDaysTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $TasbihDaysTable,
          TasbihDayRow,
          $$TasbihDaysTableFilterComposer,
          $$TasbihDaysTableOrderingComposer,
          $$TasbihDaysTableAnnotationComposer,
          $$TasbihDaysTableCreateCompanionBuilder,
          $$TasbihDaysTableUpdateCompanionBuilder,
          (
            TasbihDayRow,
            BaseReferences<_$UserDatabase, $TasbihDaysTable, TasbihDayRow>,
          ),
          TasbihDayRow,
          PrefetchHooks Function()
        > {
  $$TasbihDaysTableTableManager(_$UserDatabase db, $TasbihDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbihDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbihDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbihDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> dhikr = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> device = const Value.absent(),
              }) => TasbihDaysCompanion(
                id: id,
                day: day,
                dhikr: dhikr,
                count: count,
                rounds: rounds,
                updatedAt: updatedAt,
                device: device,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String day,
                required String dhikr,
                Value<int> count = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> device = const Value.absent(),
              }) => TasbihDaysCompanion.insert(
                id: id,
                day: day,
                dhikr: dhikr,
                count: count,
                rounds: rounds,
                updatedAt: updatedAt,
                device: device,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasbihDaysTable, TasbihDayRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $TasbihDaysTable,
                    TasbihDayRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasbihDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $TasbihDaysTable,
      TasbihDayRow,
      $$TasbihDaysTableFilterComposer,
      $$TasbihDaysTableOrderingComposer,
      $$TasbihDaysTableAnnotationComposer,
      $$TasbihDaysTableCreateCompanionBuilder,
      $$TasbihDaysTableUpdateCompanionBuilder,
      (
        TasbihDayRow,
        BaseReferences<_$UserDatabase, $TasbihDaysTable, TasbihDayRow>,
      ),
      TasbihDayRow,
      PrefetchHooks Function()
    >;
typedef $$SyncJournalTableCreateCompanionBuilder =
    SyncJournalCompanion Function({
      required String entity,
      required String recordKey,
      Value<String?> hash,
      required int updatedAt,
      required String deviceId,
      Value<bool> deleted,
      Value<int> rowid,
    });
typedef $$SyncJournalTableUpdateCompanionBuilder =
    SyncJournalCompanion Function({
      Value<String> entity,
      Value<String> recordKey,
      Value<String?> hash,
      Value<int> updatedAt,
      Value<String> deviceId,
      Value<bool> deleted,
      Value<int> rowid,
    });

class $$SyncJournalTableFilterComposer
    extends Composer<_$UserDatabase, $SyncJournalTable> {
  $$SyncJournalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordKey => $composableBuilder(
    column: $table.recordKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncJournalTableOrderingComposer
    extends Composer<_$UserDatabase, $SyncJournalTable> {
  $$SyncJournalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordKey => $composableBuilder(
    column: $table.recordKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncJournalTableAnnotationComposer
    extends Composer<_$UserDatabase, $SyncJournalTable> {
  $$SyncJournalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get recordKey =>
      $composableBuilder(column: $table.recordKey, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);
}

class $$SyncJournalTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $SyncJournalTable,
          SyncJournalRow,
          $$SyncJournalTableFilterComposer,
          $$SyncJournalTableOrderingComposer,
          $$SyncJournalTableAnnotationComposer,
          $$SyncJournalTableCreateCompanionBuilder,
          $$SyncJournalTableUpdateCompanionBuilder,
          (
            SyncJournalRow,
            BaseReferences<_$UserDatabase, $SyncJournalTable, SyncJournalRow>,
          ),
          SyncJournalRow,
          PrefetchHooks Function()
        > {
  $$SyncJournalTableTableManager(_$UserDatabase db, $SyncJournalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncJournalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncJournalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncJournalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entity = const Value.absent(),
                Value<String> recordKey = const Value.absent(),
                Value<String?> hash = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncJournalCompanion(
                entity: entity,
                recordKey: recordKey,
                hash: hash,
                updatedAt: updatedAt,
                deviceId: deviceId,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entity,
                required String recordKey,
                Value<String?> hash = const Value.absent(),
                required int updatedAt,
                required String deviceId,
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncJournalCompanion.insert(
                entity: entity,
                recordKey: recordKey,
                hash: hash,
                updatedAt: updatedAt,
                deviceId: deviceId,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncJournalTable, SyncJournalRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $SyncJournalTable,
                    SyncJournalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncJournalTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $SyncJournalTable,
      SyncJournalRow,
      $$SyncJournalTableFilterComposer,
      $$SyncJournalTableOrderingComposer,
      $$SyncJournalTableAnnotationComposer,
      $$SyncJournalTableCreateCompanionBuilder,
      $$SyncJournalTableUpdateCompanionBuilder,
      (
        SyncJournalRow,
        BaseReferences<_$UserDatabase, $SyncJournalTable, SyncJournalRow>,
      ),
      SyncJournalRow,
      PrefetchHooks Function()
    >;
typedef $$PrayerLogsTableCreateCompanionBuilder = PrayerLogsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  required String day,
  required String prayer,
  required String how,
});
typedef $$PrayerLogsTableUpdateCompanionBuilder = PrayerLogsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String> day,
  Value<String> prayer,
  Value<String> how,
});

class $$PrayerLogsTableFilterComposer
    extends Composer<_$UserDatabase, $PrayerLogsTable> {
  $$PrayerLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get how => $composableBuilder(
    column: $table.how,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerLogsTableOrderingComposer
    extends Composer<_$UserDatabase, $PrayerLogsTable> {
  $$PrayerLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get how => $composableBuilder(
    column: $table.how,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerLogsTableAnnotationComposer
    extends Composer<_$UserDatabase, $PrayerLogsTable> {
  $$PrayerLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<String> get how =>
      $composableBuilder(column: $table.how, builder: (column) => column);
}

class $$PrayerLogsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $PrayerLogsTable,
          PrayerLogRow,
          $$PrayerLogsTableFilterComposer,
          $$PrayerLogsTableOrderingComposer,
          $$PrayerLogsTableAnnotationComposer,
          $$PrayerLogsTableCreateCompanionBuilder,
          $$PrayerLogsTableUpdateCompanionBuilder,
          (
            PrayerLogRow,
            BaseReferences<_$UserDatabase, $PrayerLogsTable, PrayerLogRow>,
          ),
          PrayerLogRow,
          PrefetchHooks Function()
        > {
  $$PrayerLogsTableTableManager(_$UserDatabase db, $PrayerLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> prayer = const Value.absent(),
                Value<String> how = const Value.absent(),
              }) => PrayerLogsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                day: day,
                prayer: prayer,
                how: how,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String day,
                required String prayer,
                required String how,
              }) => PrayerLogsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                day: day,
                prayer: prayer,
                how: how,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerLogsTable, PrayerLogRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $PrayerLogsTable,
                    PrayerLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $PrayerLogsTable,
      PrayerLogRow,
      $$PrayerLogsTableFilterComposer,
      $$PrayerLogsTableOrderingComposer,
      $$PrayerLogsTableAnnotationComposer,
      $$PrayerLogsTableCreateCompanionBuilder,
      $$PrayerLogsTableUpdateCompanionBuilder,
      (
        PrayerLogRow,
        BaseReferences<_$UserDatabase, $PrayerLogsTable, PrayerLogRow>,
      ),
      PrayerLogRow,
      PrefetchHooks Function()
    >;
typedef $$QadaCountsTableCreateCompanionBuilder = QadaCountsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  required String prayer,
  Value<int> count,
});
typedef $$QadaCountsTableUpdateCompanionBuilder = QadaCountsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String> prayer,
  Value<int> count,
});

class $$QadaCountsTableFilterComposer
    extends Composer<_$UserDatabase, $QadaCountsTable> {
  $$QadaCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QadaCountsTableOrderingComposer
    extends Composer<_$UserDatabase, $QadaCountsTable> {
  $$QadaCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QadaCountsTableAnnotationComposer
    extends Composer<_$UserDatabase, $QadaCountsTable> {
  $$QadaCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$QadaCountsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $QadaCountsTable,
          QadaRow,
          $$QadaCountsTableFilterComposer,
          $$QadaCountsTableOrderingComposer,
          $$QadaCountsTableAnnotationComposer,
          $$QadaCountsTableCreateCompanionBuilder,
          $$QadaCountsTableUpdateCompanionBuilder,
          (QadaRow, BaseReferences<_$UserDatabase, $QadaCountsTable, QadaRow>),
          QadaRow,
          PrefetchHooks Function()
        > {
  $$QadaCountsTableTableManager(_$UserDatabase db, $QadaCountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QadaCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QadaCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QadaCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> prayer = const Value.absent(),
                Value<int> count = const Value.absent(),
              }) => QadaCountsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                prayer: prayer,
                count: count,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String prayer,
                Value<int> count = const Value.absent(),
              }) => QadaCountsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                prayer: prayer,
                count: count,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QadaCountsTable, QadaRow>(table),
                  BaseReferences<_$UserDatabase, $QadaCountsTable, QadaRow>(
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

typedef $$QadaCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $QadaCountsTable,
      QadaRow,
      $$QadaCountsTableFilterComposer,
      $$QadaCountsTableOrderingComposer,
      $$QadaCountsTableAnnotationComposer,
      $$QadaCountsTableCreateCompanionBuilder,
      $$QadaCountsTableUpdateCompanionBuilder,
      (QadaRow, BaseReferences<_$UserDatabase, $QadaCountsTable, QadaRow>),
      QadaRow,
      PrefetchHooks Function()
    >;
typedef $$QiblaPlacesTableCreateCompanionBuilder =
    QiblaPlacesCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      required String kind,
      required String name,
      Value<double?> lat,
      Value<double?> lon,
      Value<DateTime> createdAt,
    });
typedef $$QiblaPlacesTableUpdateCompanionBuilder =
    QiblaPlacesCompanion Function({
      Value<String> uuid,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> id,
      Value<String> kind,
      Value<String> name,
      Value<double?> lat,
      Value<double?> lon,
      Value<DateTime> createdAt,
    });

class $$QiblaPlacesTableFilterComposer
    extends Composer<_$UserDatabase, $QiblaPlacesTable> {
  $$QiblaPlacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QiblaPlacesTableOrderingComposer
    extends Composer<_$UserDatabase, $QiblaPlacesTable> {
  $$QiblaPlacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QiblaPlacesTableAnnotationComposer
    extends Composer<_$UserDatabase, $QiblaPlacesTable> {
  $$QiblaPlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QiblaPlacesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $QiblaPlacesTable,
          QiblaPlaceRow,
          $$QiblaPlacesTableFilterComposer,
          $$QiblaPlacesTableOrderingComposer,
          $$QiblaPlacesTableAnnotationComposer,
          $$QiblaPlacesTableCreateCompanionBuilder,
          $$QiblaPlacesTableUpdateCompanionBuilder,
          (
            QiblaPlaceRow,
            BaseReferences<_$UserDatabase, $QiblaPlacesTable, QiblaPlaceRow>,
          ),
          QiblaPlaceRow,
          PrefetchHooks Function()
        > {
  $$QiblaPlacesTableTableManager(_$UserDatabase db, $QiblaPlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QiblaPlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QiblaPlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QiblaPlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => QiblaPlacesCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                kind: kind,
                name: name,
                lat: lat,
                lon: lon,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String kind,
                required String name,
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => QiblaPlacesCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                kind: kind,
                name: name,
                lat: lat,
                lon: lon,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QiblaPlacesTable, QiblaPlaceRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $QiblaPlacesTable,
                    QiblaPlaceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QiblaPlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $QiblaPlacesTable,
      QiblaPlaceRow,
      $$QiblaPlacesTableFilterComposer,
      $$QiblaPlacesTableOrderingComposer,
      $$QiblaPlacesTableAnnotationComposer,
      $$QiblaPlacesTableCreateCompanionBuilder,
      $$QiblaPlacesTableUpdateCompanionBuilder,
      (
        QiblaPlaceRow,
        BaseReferences<_$UserDatabase, $QiblaPlacesTable, QiblaPlaceRow>,
      ),
      QiblaPlaceRow,
      PrefetchHooks Function()
    >;
typedef $$QiblaSpotsTableCreateCompanionBuilder = QiblaSpotsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  required String place,
  required String kind,
  required String name,
  Value<String> mark,
  Value<String> photo,
  Value<double?> bearing,
  Value<double?> accuracy,
  Value<DateTime> createdAt,
});
typedef $$QiblaSpotsTableUpdateCompanionBuilder = QiblaSpotsCompanion Function({
  Value<String> uuid,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> id,
  Value<String> place,
  Value<String> kind,
  Value<String> name,
  Value<String> mark,
  Value<String> photo,
  Value<double?> bearing,
  Value<double?> accuracy,
  Value<DateTime> createdAt,
});

class $$QiblaSpotsTableFilterComposer
    extends Composer<_$UserDatabase, $QiblaSpotsTable> {
  $$QiblaSpotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mark => $composableBuilder(
    column: $table.mark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bearing => $composableBuilder(
    column: $table.bearing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QiblaSpotsTableOrderingComposer
    extends Composer<_$UserDatabase, $QiblaSpotsTable> {
  $$QiblaSpotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mark => $composableBuilder(
    column: $table.mark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bearing => $composableBuilder(
    column: $table.bearing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QiblaSpotsTableAnnotationComposer
    extends Composer<_$UserDatabase, $QiblaSpotsTable> {
  $$QiblaSpotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get mark =>
      $composableBuilder(column: $table.mark, builder: (column) => column);

  GeneratedColumn<String> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<double> get bearing =>
      $composableBuilder(column: $table.bearing, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QiblaSpotsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $QiblaSpotsTable,
          QiblaSpotRow,
          $$QiblaSpotsTableFilterComposer,
          $$QiblaSpotsTableOrderingComposer,
          $$QiblaSpotsTableAnnotationComposer,
          $$QiblaSpotsTableCreateCompanionBuilder,
          $$QiblaSpotsTableUpdateCompanionBuilder,
          (
            QiblaSpotRow,
            BaseReferences<_$UserDatabase, $QiblaSpotsTable, QiblaSpotRow>,
          ),
          QiblaSpotRow,
          PrefetchHooks Function()
        > {
  $$QiblaSpotsTableTableManager(_$UserDatabase db, $QiblaSpotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QiblaSpotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QiblaSpotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QiblaSpotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> place = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> mark = const Value.absent(),
                Value<String> photo = const Value.absent(),
                Value<double?> bearing = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => QiblaSpotsCompanion(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                place: place,
                kind: kind,
                name: name,
                mark: mark,
                photo: photo,
                bearing: bearing,
                accuracy: accuracy,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String place,
                required String kind,
                required String name,
                Value<String> mark = const Value.absent(),
                Value<String> photo = const Value.absent(),
                Value<double?> bearing = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => QiblaSpotsCompanion.insert(
                uuid: uuid,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                place: place,
                kind: kind,
                name: name,
                mark: mark,
                photo: photo,
                bearing: bearing,
                accuracy: accuracy,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QiblaSpotsTable, QiblaSpotRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $QiblaSpotsTable,
                    QiblaSpotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QiblaSpotsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $QiblaSpotsTable,
      QiblaSpotRow,
      $$QiblaSpotsTableFilterComposer,
      $$QiblaSpotsTableOrderingComposer,
      $$QiblaSpotsTableAnnotationComposer,
      $$QiblaSpotsTableCreateCompanionBuilder,
      $$QiblaSpotsTableUpdateCompanionBuilder,
      (
        QiblaSpotRow,
        BaseReferences<_$UserDatabase, $QiblaSpotsTable, QiblaSpotRow>,
      ),
      QiblaSpotRow,
      PrefetchHooks Function()
    >;
typedef $$SuggestionStatesTableCreateCompanionBuilder =
    SuggestionStatesCompanion Function({
      required String suggestionKey,
      required String kind,
      Value<DateTime?> shownAt,
      Value<DateTime?> dismissedAt,
      Value<DateTime?> actedAt,
      Value<DateTime?> snoozeUntil,
      Value<int> snoozes,
      Value<bool?> enabled,
      Value<bool> seenFeature,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$SuggestionStatesTableUpdateCompanionBuilder =
    SuggestionStatesCompanion Function({
      Value<String> suggestionKey,
      Value<String> kind,
      Value<DateTime?> shownAt,
      Value<DateTime?> dismissedAt,
      Value<DateTime?> actedAt,
      Value<DateTime?> snoozeUntil,
      Value<int> snoozes,
      Value<bool?> enabled,
      Value<bool> seenFeature,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SuggestionStatesTableFilterComposer
    extends Composer<_$UserDatabase, $SuggestionStatesTable> {
  $$SuggestionStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get suggestionKey => $composableBuilder(
    column: $table.suggestionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get shownAt => $composableBuilder(
    column: $table.shownAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actedAt => $composableBuilder(
    column: $table.actedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozes => $composableBuilder(
    column: $table.snoozes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seenFeature => $composableBuilder(
    column: $table.seenFeature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SuggestionStatesTableOrderingComposer
    extends Composer<_$UserDatabase, $SuggestionStatesTable> {
  $$SuggestionStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get suggestionKey => $composableBuilder(
    column: $table.suggestionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get shownAt => $composableBuilder(
    column: $table.shownAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actedAt => $composableBuilder(
    column: $table.actedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozes => $composableBuilder(
    column: $table.snoozes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seenFeature => $composableBuilder(
    column: $table.seenFeature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuggestionStatesTableAnnotationComposer
    extends Composer<_$UserDatabase, $SuggestionStatesTable> {
  $$SuggestionStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get suggestionKey => $composableBuilder(
    column: $table.suggestionKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get shownAt =>
      $composableBuilder(column: $table.shownAt, builder: (column) => column);

  GeneratedColumn<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get actedAt =>
      $composableBuilder(column: $table.actedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozes =>
      $composableBuilder(column: $table.snoozes, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get seenFeature => $composableBuilder(
    column: $table.seenFeature,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SuggestionStatesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $SuggestionStatesTable,
          SuggestionStateRow,
          $$SuggestionStatesTableFilterComposer,
          $$SuggestionStatesTableOrderingComposer,
          $$SuggestionStatesTableAnnotationComposer,
          $$SuggestionStatesTableCreateCompanionBuilder,
          $$SuggestionStatesTableUpdateCompanionBuilder,
          (
            SuggestionStateRow,
            BaseReferences<
              _$UserDatabase,
              $SuggestionStatesTable,
              SuggestionStateRow
            >,
          ),
          SuggestionStateRow,
          PrefetchHooks Function()
        > {
  $$SuggestionStatesTableTableManager(
    _$UserDatabase db,
    $SuggestionStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuggestionStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuggestionStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuggestionStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> suggestionKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime?> shownAt = const Value.absent(),
                Value<DateTime?> dismissedAt = const Value.absent(),
                Value<DateTime?> actedAt = const Value.absent(),
                Value<DateTime?> snoozeUntil = const Value.absent(),
                Value<int> snoozes = const Value.absent(),
                Value<bool?> enabled = const Value.absent(),
                Value<bool> seenFeature = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionStatesCompanion(
                suggestionKey: suggestionKey,
                kind: kind,
                shownAt: shownAt,
                dismissedAt: dismissedAt,
                actedAt: actedAt,
                snoozeUntil: snoozeUntil,
                snoozes: snoozes,
                enabled: enabled,
                seenFeature: seenFeature,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String suggestionKey,
                required String kind,
                Value<DateTime?> shownAt = const Value.absent(),
                Value<DateTime?> dismissedAt = const Value.absent(),
                Value<DateTime?> actedAt = const Value.absent(),
                Value<DateTime?> snoozeUntil = const Value.absent(),
                Value<int> snoozes = const Value.absent(),
                Value<bool?> enabled = const Value.absent(),
                Value<bool> seenFeature = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionStatesCompanion.insert(
                suggestionKey: suggestionKey,
                kind: kind,
                shownAt: shownAt,
                dismissedAt: dismissedAt,
                actedAt: actedAt,
                snoozeUntil: snoozeUntil,
                snoozes: snoozes,
                enabled: enabled,
                seenFeature: seenFeature,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuggestionStatesTable, SuggestionStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $SuggestionStatesTable,
                    SuggestionStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SuggestionStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $SuggestionStatesTable,
      SuggestionStateRow,
      $$SuggestionStatesTableFilterComposer,
      $$SuggestionStatesTableOrderingComposer,
      $$SuggestionStatesTableAnnotationComposer,
      $$SuggestionStatesTableCreateCompanionBuilder,
      $$SuggestionStatesTableUpdateCompanionBuilder,
      (
        SuggestionStateRow,
        BaseReferences<
          _$UserDatabase,
          $SuggestionStatesTable,
          SuggestionStateRow
        >,
      ),
      SuggestionStateRow,
      PrefetchHooks Function()
    >;
typedef $$FeatureUsagesTableCreateCompanionBuilder =
    FeatureUsagesCompanion Function({
      required String feature,
      required DateTime firstUsedAt,
      required DateTime lastUsedAt,
      Value<int> uses,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$FeatureUsagesTableUpdateCompanionBuilder =
    FeatureUsagesCompanion Function({
      Value<String> feature,
      Value<DateTime> firstUsedAt,
      Value<DateTime> lastUsedAt,
      Value<int> uses,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$FeatureUsagesTableFilterComposer
    extends Composer<_$UserDatabase, $FeatureUsagesTable> {
  $$FeatureUsagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstUsedAt => $composableBuilder(
    column: $table.firstUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeatureUsagesTableOrderingComposer
    extends Composer<_$UserDatabase, $FeatureUsagesTable> {
  $$FeatureUsagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstUsedAt => $composableBuilder(
    column: $table.firstUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeatureUsagesTableAnnotationComposer
    extends Composer<_$UserDatabase, $FeatureUsagesTable> {
  $$FeatureUsagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<DateTime> get firstUsedAt => $composableBuilder(
    column: $table.firstUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uses =>
      $composableBuilder(column: $table.uses, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FeatureUsagesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $FeatureUsagesTable,
          FeatureUsageRow,
          $$FeatureUsagesTableFilterComposer,
          $$FeatureUsagesTableOrderingComposer,
          $$FeatureUsagesTableAnnotationComposer,
          $$FeatureUsagesTableCreateCompanionBuilder,
          $$FeatureUsagesTableUpdateCompanionBuilder,
          (
            FeatureUsageRow,
            BaseReferences<
              _$UserDatabase,
              $FeatureUsagesTable,
              FeatureUsageRow
            >,
          ),
          FeatureUsageRow,
          PrefetchHooks Function()
        > {
  $$FeatureUsagesTableTableManager(_$UserDatabase db, $FeatureUsagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeatureUsagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeatureUsagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeatureUsagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> feature = const Value.absent(),
                Value<DateTime> firstUsedAt = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeatureUsagesCompanion(
                feature: feature,
                firstUsedAt: firstUsedAt,
                lastUsedAt: lastUsedAt,
                uses: uses,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String feature,
                required DateTime firstUsedAt,
                required DateTime lastUsedAt,
                Value<int> uses = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeatureUsagesCompanion.insert(
                feature: feature,
                firstUsedAt: firstUsedAt,
                lastUsedAt: lastUsedAt,
                uses: uses,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeatureUsagesTable, FeatureUsageRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $FeatureUsagesTable,
                    FeatureUsageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeatureUsagesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $FeatureUsagesTable,
      FeatureUsageRow,
      $$FeatureUsagesTableFilterComposer,
      $$FeatureUsagesTableOrderingComposer,
      $$FeatureUsagesTableAnnotationComposer,
      $$FeatureUsagesTableCreateCompanionBuilder,
      $$FeatureUsagesTableUpdateCompanionBuilder,
      (
        FeatureUsageRow,
        BaseReferences<_$UserDatabase, $FeatureUsagesTable, FeatureUsageRow>,
      ),
      FeatureUsageRow,
      PrefetchHooks Function()
    >;
typedef $$TilawaSessionsTableCreateCompanionBuilder =
    TilawaSessionsCompanion Function({
      Value<int> id,
      required DateTime startedAt,
      required DateTime endedAt,
      Value<int> durationSec,
      required String mode,
      required int surahStart,
      required int ayahStart,
      required int surahEnd,
      required int ayahEnd,
      Value<int> versesRecited,
      Value<int> wordsRecited,
      Value<int> memorizationMistakesCount,
      Value<int> tajweedMistakesCount,
      Value<String?> audioFilePath,
      Value<String?> notes,
    });
typedef $$TilawaSessionsTableUpdateCompanionBuilder =
    TilawaSessionsCompanion Function({
      Value<int> id,
      Value<DateTime> startedAt,
      Value<DateTime> endedAt,
      Value<int> durationSec,
      Value<String> mode,
      Value<int> surahStart,
      Value<int> ayahStart,
      Value<int> surahEnd,
      Value<int> ayahEnd,
      Value<int> versesRecited,
      Value<int> wordsRecited,
      Value<int> memorizationMistakesCount,
      Value<int> tajweedMistakesCount,
      Value<String?> audioFilePath,
      Value<String?> notes,
    });

class $$TilawaSessionsTableFilterComposer
    extends Composer<_$UserDatabase, $TilawaSessionsTable> {
  $$TilawaSessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahStart => $composableBuilder(
    column: $table.surahStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahStart => $composableBuilder(
    column: $table.ayahStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahEnd => $composableBuilder(
    column: $table.surahEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahEnd => $composableBuilder(
    column: $table.ayahEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versesRecited => $composableBuilder(
    column: $table.versesRecited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordsRecited => $composableBuilder(
    column: $table.wordsRecited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memorizationMistakesCount => $composableBuilder(
    column: $table.memorizationMistakesCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tajweedMistakesCount => $composableBuilder(
    column: $table.tajweedMistakesCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFilePath => $composableBuilder(
    column: $table.audioFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TilawaSessionsTableOrderingComposer
    extends Composer<_$UserDatabase, $TilawaSessionsTable> {
  $$TilawaSessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahStart => $composableBuilder(
    column: $table.surahStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahStart => $composableBuilder(
    column: $table.ayahStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahEnd => $composableBuilder(
    column: $table.surahEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahEnd => $composableBuilder(
    column: $table.ayahEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versesRecited => $composableBuilder(
    column: $table.versesRecited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordsRecited => $composableBuilder(
    column: $table.wordsRecited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memorizationMistakesCount => $composableBuilder(
    column: $table.memorizationMistakesCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tajweedMistakesCount => $composableBuilder(
    column: $table.tajweedMistakesCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFilePath => $composableBuilder(
    column: $table.audioFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TilawaSessionsTableAnnotationComposer
    extends Composer<_$UserDatabase, $TilawaSessionsTable> {
  $$TilawaSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get surahStart => $composableBuilder(
    column: $table.surahStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahStart =>
      $composableBuilder(column: $table.ayahStart, builder: (column) => column);

  GeneratedColumn<int> get surahEnd =>
      $composableBuilder(column: $table.surahEnd, builder: (column) => column);

  GeneratedColumn<int> get ayahEnd =>
      $composableBuilder(column: $table.ayahEnd, builder: (column) => column);

  GeneratedColumn<int> get versesRecited => $composableBuilder(
    column: $table.versesRecited,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordsRecited => $composableBuilder(
    column: $table.wordsRecited,
    builder: (column) => column,
  );

  GeneratedColumn<int> get memorizationMistakesCount => $composableBuilder(
    column: $table.memorizationMistakesCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tajweedMistakesCount => $composableBuilder(
    column: $table.tajweedMistakesCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFilePath => $composableBuilder(
    column: $table.audioFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$TilawaSessionsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $TilawaSessionsTable,
          TilawaSessionRow,
          $$TilawaSessionsTableFilterComposer,
          $$TilawaSessionsTableOrderingComposer,
          $$TilawaSessionsTableAnnotationComposer,
          $$TilawaSessionsTableCreateCompanionBuilder,
          $$TilawaSessionsTableUpdateCompanionBuilder,
          (
            TilawaSessionRow,
            BaseReferences<
              _$UserDatabase,
              $TilawaSessionsTable,
              TilawaSessionRow
            >,
          ),
          TilawaSessionRow,
          PrefetchHooks Function()
        > {
  $$TilawaSessionsTableTableManager(
    _$UserDatabase db,
    $TilawaSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TilawaSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TilawaSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TilawaSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> surahStart = const Value.absent(),
                Value<int> ayahStart = const Value.absent(),
                Value<int> surahEnd = const Value.absent(),
                Value<int> ayahEnd = const Value.absent(),
                Value<int> versesRecited = const Value.absent(),
                Value<int> wordsRecited = const Value.absent(),
                Value<int> memorizationMistakesCount = const Value.absent(),
                Value<int> tajweedMistakesCount = const Value.absent(),
                Value<String?> audioFilePath = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => TilawaSessionsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                durationSec: durationSec,
                mode: mode,
                surahStart: surahStart,
                ayahStart: ayahStart,
                surahEnd: surahEnd,
                ayahEnd: ayahEnd,
                versesRecited: versesRecited,
                wordsRecited: wordsRecited,
                memorizationMistakesCount: memorizationMistakesCount,
                tajweedMistakesCount: tajweedMistakesCount,
                audioFilePath: audioFilePath,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                required DateTime endedAt,
                Value<int> durationSec = const Value.absent(),
                required String mode,
                required int surahStart,
                required int ayahStart,
                required int surahEnd,
                required int ayahEnd,
                Value<int> versesRecited = const Value.absent(),
                Value<int> wordsRecited = const Value.absent(),
                Value<int> memorizationMistakesCount = const Value.absent(),
                Value<int> tajweedMistakesCount = const Value.absent(),
                Value<String?> audioFilePath = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => TilawaSessionsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                durationSec: durationSec,
                mode: mode,
                surahStart: surahStart,
                ayahStart: ayahStart,
                surahEnd: surahEnd,
                ayahEnd: ayahEnd,
                versesRecited: versesRecited,
                wordsRecited: wordsRecited,
                memorizationMistakesCount: memorizationMistakesCount,
                tajweedMistakesCount: tajweedMistakesCount,
                audioFilePath: audioFilePath,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TilawaSessionsTable, TilawaSessionRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $TilawaSessionsTable,
                    TilawaSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TilawaSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $TilawaSessionsTable,
      TilawaSessionRow,
      $$TilawaSessionsTableFilterComposer,
      $$TilawaSessionsTableOrderingComposer,
      $$TilawaSessionsTableAnnotationComposer,
      $$TilawaSessionsTableCreateCompanionBuilder,
      $$TilawaSessionsTableUpdateCompanionBuilder,
      (
        TilawaSessionRow,
        BaseReferences<_$UserDatabase, $TilawaSessionsTable, TilawaSessionRow>,
      ),
      TilawaSessionRow,
      PrefetchHooks Function()
    >;
typedef $$TilawaMistakesTableCreateCompanionBuilder =
    TilawaMistakesCompanion Function({
      Value<int> id,
      required int sessionId,
      required int surah,
      required int ayah,
      required int wordIndex,
      required String wordText,
      required String category,
      required String errorType,
      Value<int> audioOffsetMs,
      Value<bool> resolved,
      required DateTime createdAt,
    });
typedef $$TilawaMistakesTableUpdateCompanionBuilder =
    TilawaMistakesCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int> surah,
      Value<int> ayah,
      Value<int> wordIndex,
      Value<String> wordText,
      Value<String> category,
      Value<String> errorType,
      Value<int> audioOffsetMs,
      Value<bool> resolved,
      Value<DateTime> createdAt,
    });

class $$TilawaMistakesTableFilterComposer
    extends Composer<_$UserDatabase, $TilawaMistakesTable> {
  $$TilawaMistakesTableFilterComposer({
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

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordIndex => $composableBuilder(
    column: $table.wordIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordText => $composableBuilder(
    column: $table.wordText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorType => $composableBuilder(
    column: $table.errorType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioOffsetMs => $composableBuilder(
    column: $table.audioOffsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TilawaMistakesTableOrderingComposer
    extends Composer<_$UserDatabase, $TilawaMistakesTable> {
  $$TilawaMistakesTableOrderingComposer({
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

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordIndex => $composableBuilder(
    column: $table.wordIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordText => $composableBuilder(
    column: $table.wordText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorType => $composableBuilder(
    column: $table.errorType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioOffsetMs => $composableBuilder(
    column: $table.audioOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TilawaMistakesTableAnnotationComposer
    extends Composer<_$UserDatabase, $TilawaMistakesTable> {
  $$TilawaMistakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<int> get wordIndex =>
      $composableBuilder(column: $table.wordIndex, builder: (column) => column);

  GeneratedColumn<String> get wordText =>
      $composableBuilder(column: $table.wordText, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get errorType =>
      $composableBuilder(column: $table.errorType, builder: (column) => column);

  GeneratedColumn<int> get audioOffsetMs => $composableBuilder(
    column: $table.audioOffsetMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get resolved =>
      $composableBuilder(column: $table.resolved, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TilawaMistakesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $TilawaMistakesTable,
          TilawaMistakeRow,
          $$TilawaMistakesTableFilterComposer,
          $$TilawaMistakesTableOrderingComposer,
          $$TilawaMistakesTableAnnotationComposer,
          $$TilawaMistakesTableCreateCompanionBuilder,
          $$TilawaMistakesTableUpdateCompanionBuilder,
          (
            TilawaMistakeRow,
            BaseReferences<
              _$UserDatabase,
              $TilawaMistakesTable,
              TilawaMistakeRow
            >,
          ),
          TilawaMistakeRow,
          PrefetchHooks Function()
        > {
  $$TilawaMistakesTableTableManager(
    _$UserDatabase db,
    $TilawaMistakesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TilawaMistakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TilawaMistakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TilawaMistakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<int> wordIndex = const Value.absent(),
                Value<String> wordText = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> errorType = const Value.absent(),
                Value<int> audioOffsetMs = const Value.absent(),
                Value<bool> resolved = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TilawaMistakesCompanion(
                id: id,
                sessionId: sessionId,
                surah: surah,
                ayah: ayah,
                wordIndex: wordIndex,
                wordText: wordText,
                category: category,
                errorType: errorType,
                audioOffsetMs: audioOffsetMs,
                resolved: resolved,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required int surah,
                required int ayah,
                required int wordIndex,
                required String wordText,
                required String category,
                required String errorType,
                Value<int> audioOffsetMs = const Value.absent(),
                Value<bool> resolved = const Value.absent(),
                required DateTime createdAt,
              }) => TilawaMistakesCompanion.insert(
                id: id,
                sessionId: sessionId,
                surah: surah,
                ayah: ayah,
                wordIndex: wordIndex,
                wordText: wordText,
                category: category,
                errorType: errorType,
                audioOffsetMs: audioOffsetMs,
                resolved: resolved,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TilawaMistakesTable, TilawaMistakeRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $TilawaMistakesTable,
                    TilawaMistakeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TilawaMistakesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $TilawaMistakesTable,
      TilawaMistakeRow,
      $$TilawaMistakesTableFilterComposer,
      $$TilawaMistakesTableOrderingComposer,
      $$TilawaMistakesTableAnnotationComposer,
      $$TilawaMistakesTableCreateCompanionBuilder,
      $$TilawaMistakesTableUpdateCompanionBuilder,
      (
        TilawaMistakeRow,
        BaseReferences<_$UserDatabase, $TilawaMistakesTable, TilawaMistakeRow>,
      ),
      TilawaMistakeRow,
      PrefetchHooks Function()
    >;
typedef $$TilawaHifzGoalsTableCreateCompanionBuilder =
    TilawaHifzGoalsCompanion Function({
      Value<int> id,
      required String title,
      required String type,
      required int targetValue,
      Value<bool> active,
      Value<String?> reminderTime,
      required DateTime createdAt,
    });
typedef $$TilawaHifzGoalsTableUpdateCompanionBuilder =
    TilawaHifzGoalsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> type,
      Value<int> targetValue,
      Value<bool> active,
      Value<String?> reminderTime,
      Value<DateTime> createdAt,
    });

class $$TilawaHifzGoalsTableFilterComposer
    extends Composer<_$UserDatabase, $TilawaHifzGoalsTable> {
  $$TilawaHifzGoalsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TilawaHifzGoalsTableOrderingComposer
    extends Composer<_$UserDatabase, $TilawaHifzGoalsTable> {
  $$TilawaHifzGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TilawaHifzGoalsTableAnnotationComposer
    extends Composer<_$UserDatabase, $TilawaHifzGoalsTable> {
  $$TilawaHifzGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TilawaHifzGoalsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $TilawaHifzGoalsTable,
          TilawaHifzGoalRow,
          $$TilawaHifzGoalsTableFilterComposer,
          $$TilawaHifzGoalsTableOrderingComposer,
          $$TilawaHifzGoalsTableAnnotationComposer,
          $$TilawaHifzGoalsTableCreateCompanionBuilder,
          $$TilawaHifzGoalsTableUpdateCompanionBuilder,
          (
            TilawaHifzGoalRow,
            BaseReferences<
              _$UserDatabase,
              $TilawaHifzGoalsTable,
              TilawaHifzGoalRow
            >,
          ),
          TilawaHifzGoalRow,
          PrefetchHooks Function()
        > {
  $$TilawaHifzGoalsTableTableManager(
    _$UserDatabase db,
    $TilawaHifzGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TilawaHifzGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TilawaHifzGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TilawaHifzGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> targetValue = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> reminderTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TilawaHifzGoalsCompanion(
                id: id,
                title: title,
                type: type,
                targetValue: targetValue,
                active: active,
                reminderTime: reminderTime,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String type,
                required int targetValue,
                Value<bool> active = const Value.absent(),
                Value<String?> reminderTime = const Value.absent(),
                required DateTime createdAt,
              }) => TilawaHifzGoalsCompanion.insert(
                id: id,
                title: title,
                type: type,
                targetValue: targetValue,
                active: active,
                reminderTime: reminderTime,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TilawaHifzGoalsTable, TilawaHifzGoalRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $TilawaHifzGoalsTable,
                    TilawaHifzGoalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TilawaHifzGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $TilawaHifzGoalsTable,
      TilawaHifzGoalRow,
      $$TilawaHifzGoalsTableFilterComposer,
      $$TilawaHifzGoalsTableOrderingComposer,
      $$TilawaHifzGoalsTableAnnotationComposer,
      $$TilawaHifzGoalsTableCreateCompanionBuilder,
      $$TilawaHifzGoalsTableUpdateCompanionBuilder,
      (
        TilawaHifzGoalRow,
        BaseReferences<
          _$UserDatabase,
          $TilawaHifzGoalsTable,
          TilawaHifzGoalRow
        >,
      ),
      TilawaHifzGoalRow,
      PrefetchHooks Function()
    >;
typedef $$UserBadgesTableCreateCompanionBuilder = UserBadgesCompanion Function({
  required String badgeKey,
  required DateTime unlockedAt,
  Value<int> progressValue,
  Value<int> rowid,
});
typedef $$UserBadgesTableUpdateCompanionBuilder = UserBadgesCompanion Function({
  Value<String> badgeKey,
  Value<DateTime> unlockedAt,
  Value<int> progressValue,
  Value<int> rowid,
});

class $$UserBadgesTableFilterComposer
    extends Composer<_$UserDatabase, $UserBadgesTable> {
  $$UserBadgesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get badgeKey => $composableBuilder(
    column: $table.badgeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserBadgesTableOrderingComposer
    extends Composer<_$UserDatabase, $UserBadgesTable> {
  $$UserBadgesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get badgeKey => $composableBuilder(
    column: $table.badgeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserBadgesTableAnnotationComposer
    extends Composer<_$UserDatabase, $UserBadgesTable> {
  $$UserBadgesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get badgeKey =>
      $composableBuilder(column: $table.badgeKey, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => column,
  );
}

class $$UserBadgesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $UserBadgesTable,
          UserBadgeRow,
          $$UserBadgesTableFilterComposer,
          $$UserBadgesTableOrderingComposer,
          $$UserBadgesTableAnnotationComposer,
          $$UserBadgesTableCreateCompanionBuilder,
          $$UserBadgesTableUpdateCompanionBuilder,
          (
            UserBadgeRow,
            BaseReferences<_$UserDatabase, $UserBadgesTable, UserBadgeRow>,
          ),
          UserBadgeRow,
          PrefetchHooks Function()
        > {
  $$UserBadgesTableTableManager(_$UserDatabase db, $UserBadgesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserBadgesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserBadgesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserBadgesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> badgeKey = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<int> progressValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserBadgesCompanion(
                badgeKey: badgeKey,
                unlockedAt: unlockedAt,
                progressValue: progressValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String badgeKey,
                required DateTime unlockedAt,
                Value<int> progressValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserBadgesCompanion.insert(
                badgeKey: badgeKey,
                unlockedAt: unlockedAt,
                progressValue: progressValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserBadgesTable, UserBadgeRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $UserBadgesTable,
                    UserBadgeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserBadgesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $UserBadgesTable,
      UserBadgeRow,
      $$UserBadgesTableFilterComposer,
      $$UserBadgesTableOrderingComposer,
      $$UserBadgesTableAnnotationComposer,
      $$UserBadgesTableCreateCompanionBuilder,
      $$UserBadgesTableUpdateCompanionBuilder,
      (
        UserBadgeRow,
        BaseReferences<_$UserDatabase, $UserBadgesTable, UserBadgeRow>,
      ),
      UserBadgeRow,
      PrefetchHooks Function()
    >;
typedef $$SearchHistoryEntriesTableCreateCompanionBuilder =
    SearchHistoryEntriesCompanion Function({
      Value<int> id,
      required String queryText,
      required String source,
      Value<int?> matchedSurah,
      Value<int?> matchedAyah,
      required DateTime createdAt,
    });
typedef $$SearchHistoryEntriesTableUpdateCompanionBuilder =
    SearchHistoryEntriesCompanion Function({
      Value<int> id,
      Value<String> queryText,
      Value<String> source,
      Value<int?> matchedSurah,
      Value<int?> matchedAyah,
      Value<DateTime> createdAt,
    });

class $$SearchHistoryEntriesTableFilterComposer
    extends Composer<_$UserDatabase, $SearchHistoryEntriesTable> {
  $$SearchHistoryEntriesTableFilterComposer({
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

  ColumnFilters<String> get queryText => $composableBuilder(
    column: $table.queryText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchedSurah => $composableBuilder(
    column: $table.matchedSurah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchedAyah => $composableBuilder(
    column: $table.matchedAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchHistoryEntriesTableOrderingComposer
    extends Composer<_$UserDatabase, $SearchHistoryEntriesTable> {
  $$SearchHistoryEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get queryText => $composableBuilder(
    column: $table.queryText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchedSurah => $composableBuilder(
    column: $table.matchedSurah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchedAyah => $composableBuilder(
    column: $table.matchedAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchHistoryEntriesTableAnnotationComposer
    extends Composer<_$UserDatabase, $SearchHistoryEntriesTable> {
  $$SearchHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get queryText =>
      $composableBuilder(column: $table.queryText, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get matchedSurah => $composableBuilder(
    column: $table.matchedSurah,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchedAyah => $composableBuilder(
    column: $table.matchedAyah,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SearchHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $SearchHistoryEntriesTable,
          SearchHistoryRow,
          $$SearchHistoryEntriesTableFilterComposer,
          $$SearchHistoryEntriesTableOrderingComposer,
          $$SearchHistoryEntriesTableAnnotationComposer,
          $$SearchHistoryEntriesTableCreateCompanionBuilder,
          $$SearchHistoryEntriesTableUpdateCompanionBuilder,
          (
            SearchHistoryRow,
            BaseReferences<
              _$UserDatabase,
              $SearchHistoryEntriesTable,
              SearchHistoryRow
            >,
          ),
          SearchHistoryRow,
          PrefetchHooks Function()
        > {
  $$SearchHistoryEntriesTableTableManager(
    _$UserDatabase db,
    $SearchHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchHistoryEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SearchHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> queryText = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> matchedSurah = const Value.absent(),
                Value<int?> matchedAyah = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SearchHistoryEntriesCompanion(
                id: id,
                queryText: queryText,
                source: source,
                matchedSurah: matchedSurah,
                matchedAyah: matchedAyah,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String queryText,
                required String source,
                Value<int?> matchedSurah = const Value.absent(),
                Value<int?> matchedAyah = const Value.absent(),
                required DateTime createdAt,
              }) => SearchHistoryEntriesCompanion.insert(
                id: id,
                queryText: queryText,
                source: source,
                matchedSurah: matchedSurah,
                matchedAyah: matchedAyah,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchHistoryEntriesTable, SearchHistoryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $SearchHistoryEntriesTable,
                    SearchHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $SearchHistoryEntriesTable,
      SearchHistoryRow,
      $$SearchHistoryEntriesTableFilterComposer,
      $$SearchHistoryEntriesTableOrderingComposer,
      $$SearchHistoryEntriesTableAnnotationComposer,
      $$SearchHistoryEntriesTableCreateCompanionBuilder,
      $$SearchHistoryEntriesTableUpdateCompanionBuilder,
      (
        SearchHistoryRow,
        BaseReferences<
          _$UserDatabase,
          $SearchHistoryEntriesTable,
          SearchHistoryRow
        >,
      ),
      SearchHistoryRow,
      PrefetchHooks Function()
    >;

typedef $$DownloadItemsTableCreateCompanionBuilder =
    DownloadItemsCompanion Function({
      Value<int> id,
      required String kind,
      required String itemId,
      Value<String> title,
      Value<DateTime> updatedAt,
      Value<String> device,
    });
typedef $$DownloadItemsTableUpdateCompanionBuilder =
    DownloadItemsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> itemId,
      Value<String> title,
      Value<DateTime> updatedAt,
      Value<String> device,
    });

class $$DownloadItemsTableFilterComposer
    extends Composer<_$UserDatabase, $DownloadItemsTable> {
  $$DownloadItemsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadItemsTableOrderingComposer
    extends Composer<_$UserDatabase, $DownloadItemsTable> {
  $$DownloadItemsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadItemsTableAnnotationComposer
    extends Composer<_$UserDatabase, $DownloadItemsTable> {
  $$DownloadItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);
}

class $$DownloadItemsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $DownloadItemsTable,
          DownloadItemRow,
          $$DownloadItemsTableFilterComposer,
          $$DownloadItemsTableOrderingComposer,
          $$DownloadItemsTableAnnotationComposer,
          $$DownloadItemsTableCreateCompanionBuilder,
          $$DownloadItemsTableUpdateCompanionBuilder,
          (
            DownloadItemRow,
            BaseReferences<
              _$UserDatabase,
              $DownloadItemsTable,
              DownloadItemRow
            >,
          ),
          DownloadItemRow,
          PrefetchHooks Function()
        > {
  $$DownloadItemsTableTableManager(_$UserDatabase db, $DownloadItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> device = const Value.absent(),
              }) => DownloadItemsCompanion(
                id: id,
                kind: kind,
                itemId: itemId,
                title: title,
                updatedAt: updatedAt,
                device: device,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String itemId,
                Value<String> title = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> device = const Value.absent(),
              }) => DownloadItemsCompanion.insert(
                id: id,
                kind: kind,
                itemId: itemId,
                title: title,
                updatedAt: updatedAt,
                device: device,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadItemsTable, DownloadItemRow>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $DownloadItemsTable,
                    DownloadItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $DownloadItemsTable,
      DownloadItemRow,
      $$DownloadItemsTableFilterComposer,
      $$DownloadItemsTableOrderingComposer,
      $$DownloadItemsTableAnnotationComposer,
      $$DownloadItemsTableCreateCompanionBuilder,
      $$DownloadItemsTableUpdateCompanionBuilder,
      (
        DownloadItemRow,
        BaseReferences<_$UserDatabase, $DownloadItemsTable, DownloadItemRow>,
      ),
      DownloadItemRow,
      PrefetchHooks Function()
    >;

class $UserDatabaseManager {
  final _$UserDatabase _db;
  $UserDatabaseManager(this._db);
  $$BookmarkSetsTableTableManager get bookmarkSets =>
      $$BookmarkSetsTableTableManager(_db, _db.bookmarkSets);
  $$ReadingPositionsTableTableManager get readingPositions =>
      $$ReadingPositionsTableTableManager(_db, _db.readingPositions);
  $$KhatmasTableTableManager get khatmas =>
      $$KhatmasTableTableManager(_db, _db.khatmas);
  $$KhatmaLogsTableTableManager get khatmaLogs =>
      $$KhatmaLogsTableTableManager(_db, _db.khatmaLogs);
  $$ReadingSessionsTableTableManager get readingSessions =>
      $$ReadingSessionsTableTableManager(_db, _db.readingSessions);
  $$ListeningSessionsTableTableManager get listeningSessions =>
      $$ListeningSessionsTableTableManager(_db, _db.listeningSessions);
  $$ReflectionsTableTableManager get reflections =>
      $$ReflectionsTableTableManager(_db, _db.reflections);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SrsItemsTableTableManager get srsItems =>
      $$SrsItemsTableTableManager(_db, _db.srsItems);
  $$MemorizationsTableTableManager get memorizations =>
      $$MemorizationsTableTableManager(_db, _db.memorizations);
  $$KhatmaPausesTableTableManager get khatmaPauses =>
      $$KhatmaPausesTableTableManager(_db, _db.khatmaPauses);
  $$SessionAttributionsTableTableManager get sessionAttributions =>
      $$SessionAttributionsTableTableManager(_db, _db.sessionAttributions);
  $$KhatmaCoveragesTableTableManager get khatmaCoverages =>
      $$KhatmaCoveragesTableTableManager(_db, _db.khatmaCoverages);
  $$DailyStatsTableTableManager get dailyStats =>
      $$DailyStatsTableTableManager(_db, _db.dailyStats);
  $$RecitationSessionsTableTableManager get recitationSessions =>
      $$RecitationSessionsTableTableManager(_db, _db.recitationSessions);
  $$RecitationVersesTableTableManager get recitationVerses =>
      $$RecitationVersesTableTableManager(_db, _db.recitationVerses);
  $$RecitationWordsTableTableManager get recitationWords =>
      $$RecitationWordsTableTableManager(_db, _db.recitationWords);
  $$HifzGoalsTableTableManager get hifzGoals =>
      $$HifzGoalsTableTableManager(_db, _db.hifzGoals);
  $$TasbihDhikrsTableTableManager get tasbihDhikrs =>
      $$TasbihDhikrsTableTableManager(_db, _db.tasbihDhikrs);
  $$TasbihDaysTableTableManager get tasbihDays =>
      $$TasbihDaysTableTableManager(_db, _db.tasbihDays);
  $$SyncJournalTableTableManager get syncJournal =>
      $$SyncJournalTableTableManager(_db, _db.syncJournal);
  $$PrayerLogsTableTableManager get prayerLogs =>
      $$PrayerLogsTableTableManager(_db, _db.prayerLogs);
  $$QadaCountsTableTableManager get qadaCounts =>
      $$QadaCountsTableTableManager(_db, _db.qadaCounts);
  $$QiblaPlacesTableTableManager get qiblaPlaces =>
      $$QiblaPlacesTableTableManager(_db, _db.qiblaPlaces);
  $$QiblaSpotsTableTableManager get qiblaSpots =>
      $$QiblaSpotsTableTableManager(_db, _db.qiblaSpots);
  $$SuggestionStatesTableTableManager get suggestionStates =>
      $$SuggestionStatesTableTableManager(_db, _db.suggestionStates);
  $$FeatureUsagesTableTableManager get featureUsages =>
      $$FeatureUsagesTableTableManager(_db, _db.featureUsages);
  $$TilawaSessionsTableTableManager get tilawaSessions =>
      $$TilawaSessionsTableTableManager(_db, _db.tilawaSessions);
  $$TilawaMistakesTableTableManager get tilawaMistakes =>
      $$TilawaMistakesTableTableManager(_db, _db.tilawaMistakes);
  $$TilawaHifzGoalsTableTableManager get tilawaHifzGoals =>
      $$TilawaHifzGoalsTableTableManager(_db, _db.tilawaHifzGoals);
  $$UserBadgesTableTableManager get userBadges =>
      $$UserBadgesTableTableManager(_db, _db.userBadges);
  $$SearchHistoryEntriesTableTableManager get searchHistoryEntries =>
      $$SearchHistoryEntriesTableTableManager(_db, _db.searchHistoryEntries);
  $$DownloadItemsTableTableManager get downloadItems =>
      $$DownloadItemsTableTableManager(_db, _db.downloadItems);
}
