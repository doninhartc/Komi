// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LibraryFoldersTable extends LibraryFolders
    with TableInfo<$LibraryFoldersTable, LibraryFolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryFoldersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _recursiveMeta = const VerificationMeta(
    'recursive',
  );
  @override
  late final GeneratedColumn<bool> recursive = GeneratedColumn<bool>(
    'recursive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recursive" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastScannedAtMeta = const VerificationMeta(
    'lastScannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastScannedAt =
      GeneratedColumn<DateTime>(
        'last_scanned_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    recursive,
    createdAt,
    lastScannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryFolderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('recursive')) {
      context.handle(
        _recursiveMeta,
        recursive.isAcceptableOrUnknown(data['recursive']!, _recursiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('last_scanned_at')) {
      context.handle(
        _lastScannedAtMeta,
        lastScannedAt.isAcceptableOrUnknown(
          data['last_scanned_at']!,
          _lastScannedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryFolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryFolderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      recursive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recursive'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastScannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_scanned_at'],
      ),
    );
  }

  @override
  $LibraryFoldersTable createAlias(String alias) {
    return $LibraryFoldersTable(attachedDatabase, alias);
  }
}

class LibraryFolderRow extends DataClass
    implements Insertable<LibraryFolderRow> {
  final int id;
  final String path;
  final bool recursive;
  final DateTime createdAt;
  final DateTime? lastScannedAt;
  const LibraryFolderRow({
    required this.id,
    required this.path,
    required this.recursive,
    required this.createdAt,
    this.lastScannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['recursive'] = Variable<bool>(recursive);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastScannedAt != null) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt);
    }
    return map;
  }

  LibraryFoldersCompanion toCompanion(bool nullToAbsent) {
    return LibraryFoldersCompanion(
      id: Value(id),
      path: Value(path),
      recursive: Value(recursive),
      createdAt: Value(createdAt),
      lastScannedAt: lastScannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScannedAt),
    );
  }

  factory LibraryFolderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryFolderRow(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      recursive: serializer.fromJson<bool>(json['recursive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastScannedAt: serializer.fromJson<DateTime?>(json['lastScannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'recursive': serializer.toJson<bool>(recursive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastScannedAt': serializer.toJson<DateTime?>(lastScannedAt),
    };
  }

  LibraryFolderRow copyWith({
    int? id,
    String? path,
    bool? recursive,
    DateTime? createdAt,
    Value<DateTime?> lastScannedAt = const Value.absent(),
  }) => LibraryFolderRow(
    id: id ?? this.id,
    path: path ?? this.path,
    recursive: recursive ?? this.recursive,
    createdAt: createdAt ?? this.createdAt,
    lastScannedAt: lastScannedAt.present
        ? lastScannedAt.value
        : this.lastScannedAt,
  );
  LibraryFolderRow copyWithCompanion(LibraryFoldersCompanion data) {
    return LibraryFolderRow(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      recursive: data.recursive.present ? data.recursive.value : this.recursive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastScannedAt: data.lastScannedAt.present
          ? data.lastScannedAt.value
          : this.lastScannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryFolderRow(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('recursive: $recursive, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, path, recursive, createdAt, lastScannedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryFolderRow &&
          other.id == this.id &&
          other.path == this.path &&
          other.recursive == this.recursive &&
          other.createdAt == this.createdAt &&
          other.lastScannedAt == this.lastScannedAt);
}

class LibraryFoldersCompanion extends UpdateCompanion<LibraryFolderRow> {
  final Value<int> id;
  final Value<String> path;
  final Value<bool> recursive;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastScannedAt;
  const LibraryFoldersCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.recursive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
  });
  LibraryFoldersCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    this.recursive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
  }) : path = Value(path);
  static Insertable<LibraryFolderRow> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<bool>? recursive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastScannedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (recursive != null) 'recursive': recursive,
      if (createdAt != null) 'created_at': createdAt,
      if (lastScannedAt != null) 'last_scanned_at': lastScannedAt,
    });
  }

  LibraryFoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<bool>? recursive,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastScannedAt,
  }) {
    return LibraryFoldersCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      recursive: recursive ?? this.recursive,
      createdAt: createdAt ?? this.createdAt,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (recursive.present) {
      map['recursive'] = Variable<bool>(recursive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastScannedAt.present) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryFoldersCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('recursive: $recursive, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }
}

class $SeriesTableTable extends SeriesTable
    with TableInfo<$SeriesTableTable, SeriesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeriesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newSyncId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  @override
  List<GeneratedColumn> get $columns => [id, syncId, name, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'series';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeriesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeriesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeriesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $SeriesTableTable createAlias(String alias) {
    return $SeriesTableTable(attachedDatabase, alias);
  }
}

class SeriesRow extends DataClass implements Insertable<SeriesRow> {
  final int id;
  final String? syncId;
  final String name;
  final String? description;
  const SeriesRow({
    required this.id,
    this.syncId,
    required this.name,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  SeriesTableCompanion toCompanion(bool nullToAbsent) {
    return SeriesTableCompanion(
      id: Value(id),
      syncId: syncId == null && nullToAbsent
          ? const Value.absent()
          : Value(syncId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory SeriesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeriesRow(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
    };
  }

  SeriesRow copyWith({
    int? id,
    Value<String?> syncId = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
  }) => SeriesRow(
    id: id ?? this.id,
    syncId: syncId.present ? syncId.value : this.syncId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
  );
  SeriesRow copyWithCompanion(SeriesTableCompanion data) {
    return SeriesRow(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeriesRow(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncId, name, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeriesRow &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.name == this.name &&
          other.description == this.description);
}

class SeriesTableCompanion extends UpdateCompanion<SeriesRow> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<String> name;
  final Value<String?> description;
  const SeriesTableCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
  });
  SeriesTableCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
  }) : name = Value(name);
  static Insertable<SeriesRow> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<String>? name,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
    });
  }

  SeriesTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? syncId,
    Value<String>? name,
    Value<String?>? description,
  }) {
    return SeriesTableCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeriesTableCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $ComicsTable extends Comics with TableInfo<$ComicsTable, ComicRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComicsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newSyncId,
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
  static const VerificationMeta _originalTitleMeta = const VerificationMeta(
    'originalTitle',
  );
  @override
  late final GeneratedColumn<String> originalTitle = GeneratedColumn<String>(
    'original_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SourceType, String> sourceType =
      GeneratedColumn<String>(
        'source_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SourceType>($ComicsTable.$convertersourceType);
  static const VerificationMeta _sourcePathMeta = const VerificationMeta(
    'sourcePath',
  );
  @override
  late final GeneratedColumn<String> sourcePath = GeneratedColumn<String>(
    'source_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdentifierMeta = const VerificationMeta(
    'sourceIdentifier',
  );
  @override
  late final GeneratedColumn<String> sourceIdentifier = GeneratedColumn<String>(
    'source_identifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<int> seriesId = GeneratedColumn<int>(
    'series_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES series (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _seriesNumberMeta = const VerificationMeta(
    'seriesNumber',
  );
  @override
  late final GeneratedColumn<double> seriesNumber = GeneratedColumn<double>(
    'series_number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _libraryFolderIdMeta = const VerificationMeta(
    'libraryFolderId',
  );
  @override
  late final GeneratedColumn<int> libraryFolderId = GeneratedColumn<int>(
    'library_folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_folders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isReadLaterMeta = const VerificationMeta(
    'isReadLater',
  );
  @override
  late final GeneratedColumn<bool> isReadLater = GeneratedColumn<bool>(
    'is_read_later',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read_later" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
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
    defaultValue: currentDateAndTime,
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    syncId,
    title,
    originalTitle,
    description,
    coverPath,
    sourceType,
    sourcePath,
    sourceIdentifier,
    fingerprint,
    seriesId,
    seriesNumber,
    libraryFolderId,
    author,
    artist,
    publisher,
    genre,
    pageCount,
    isFavorite,
    isReadLater,
    isAvailable,
    isCompleted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comics';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComicRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('original_title')) {
      context.handle(
        _originalTitleMeta,
        originalTitle.isAcceptableOrUnknown(
          data['original_title']!,
          _originalTitleMeta,
        ),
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
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('source_path')) {
      context.handle(
        _sourcePathMeta,
        sourcePath.isAcceptableOrUnknown(data['source_path']!, _sourcePathMeta),
      );
    } else if (isInserting) {
      context.missing(_sourcePathMeta);
    }
    if (data.containsKey('source_identifier')) {
      context.handle(
        _sourceIdentifierMeta,
        sourceIdentifier.isAcceptableOrUnknown(
          data['source_identifier']!,
          _sourceIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceIdentifierMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    }
    if (data.containsKey('series_number')) {
      context.handle(
        _seriesNumberMeta,
        seriesNumber.isAcceptableOrUnknown(
          data['series_number']!,
          _seriesNumberMeta,
        ),
      );
    }
    if (data.containsKey('library_folder_id')) {
      context.handle(
        _libraryFolderIdMeta,
        libraryFolderId.isAcceptableOrUnknown(
          data['library_folder_id']!,
          _libraryFolderIdMeta,
        ),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('is_read_later')) {
      context.handle(
        _isReadLaterMeta,
        isReadLater.isAcceptableOrUnknown(
          data['is_read_later']!,
          _isReadLaterMeta,
        ),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ComicRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComicRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      originalTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_title'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      sourceType: $ComicsTable.$convertersourceType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source_type'],
        )!,
      ),
      sourcePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_path'],
      )!,
      sourceIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_identifier'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}series_id'],
      ),
      seriesNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}series_number'],
      ),
      libraryFolderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_folder_id'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      isReadLater: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read_later'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ComicsTable createAlias(String alias) {
    return $ComicsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SourceType, String, String> $convertersourceType =
      const EnumNameConverter<SourceType>(SourceType.values);
}

class ComicRow extends DataClass implements Insertable<ComicRow> {
  final int id;

  /// Identificador estável entre aparelhos (sincronização opcional).
  final String? syncId;
  final String title;
  final String? originalTitle;
  final String? description;
  final String? coverPath;
  final SourceType sourceType;
  final String sourcePath;

  /// Identificador estável para controle de duplicidade (seção 15).
  final String sourceIdentifier;

  /// Acréscimo: impressão digital do conteúdo para revinculação (RF-005).
  final String? fingerprint;
  final int? seriesId;

  /// Acréscimo: posição da obra na série (ComicInfo `Number`).
  final double? seriesNumber;

  /// Acréscimo: pasta da biblioteca de origem.
  final int? libraryFolderId;
  final String? author;
  final String? artist;
  final String? publisher;
  final String? genre;
  final int pageCount;
  final bool isFavorite;
  final bool isReadLater;
  final bool isAvailable;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ComicRow({
    required this.id,
    this.syncId,
    required this.title,
    this.originalTitle,
    this.description,
    this.coverPath,
    required this.sourceType,
    required this.sourcePath,
    required this.sourceIdentifier,
    this.fingerprint,
    this.seriesId,
    this.seriesNumber,
    this.libraryFolderId,
    this.author,
    this.artist,
    this.publisher,
    this.genre,
    required this.pageCount,
    required this.isFavorite,
    required this.isReadLater,
    required this.isAvailable,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || originalTitle != null) {
      map['original_title'] = Variable<String>(originalTitle);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    {
      map['source_type'] = Variable<String>(
        $ComicsTable.$convertersourceType.toSql(sourceType),
      );
    }
    map['source_path'] = Variable<String>(sourcePath);
    map['source_identifier'] = Variable<String>(sourceIdentifier);
    if (!nullToAbsent || fingerprint != null) {
      map['fingerprint'] = Variable<String>(fingerprint);
    }
    if (!nullToAbsent || seriesId != null) {
      map['series_id'] = Variable<int>(seriesId);
    }
    if (!nullToAbsent || seriesNumber != null) {
      map['series_number'] = Variable<double>(seriesNumber);
    }
    if (!nullToAbsent || libraryFolderId != null) {
      map['library_folder_id'] = Variable<int>(libraryFolderId);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || publisher != null) {
      map['publisher'] = Variable<String>(publisher);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    map['page_count'] = Variable<int>(pageCount);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_read_later'] = Variable<bool>(isReadLater);
    map['is_available'] = Variable<bool>(isAvailable);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ComicsCompanion toCompanion(bool nullToAbsent) {
    return ComicsCompanion(
      id: Value(id),
      syncId: syncId == null && nullToAbsent
          ? const Value.absent()
          : Value(syncId),
      title: Value(title),
      originalTitle: originalTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(originalTitle),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      sourceType: Value(sourceType),
      sourcePath: Value(sourcePath),
      sourceIdentifier: Value(sourceIdentifier),
      fingerprint: fingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprint),
      seriesId: seriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesId),
      seriesNumber: seriesNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesNumber),
      libraryFolderId: libraryFolderId == null && nullToAbsent
          ? const Value.absent()
          : Value(libraryFolderId),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      publisher: publisher == null && nullToAbsent
          ? const Value.absent()
          : Value(publisher),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      pageCount: Value(pageCount),
      isFavorite: Value(isFavorite),
      isReadLater: Value(isReadLater),
      isAvailable: Value(isAvailable),
      isCompleted: Value(isCompleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ComicRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComicRow(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      title: serializer.fromJson<String>(json['title']),
      originalTitle: serializer.fromJson<String?>(json['originalTitle']),
      description: serializer.fromJson<String?>(json['description']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      sourceType: $ComicsTable.$convertersourceType.fromJson(
        serializer.fromJson<String>(json['sourceType']),
      ),
      sourcePath: serializer.fromJson<String>(json['sourcePath']),
      sourceIdentifier: serializer.fromJson<String>(json['sourceIdentifier']),
      fingerprint: serializer.fromJson<String?>(json['fingerprint']),
      seriesId: serializer.fromJson<int?>(json['seriesId']),
      seriesNumber: serializer.fromJson<double?>(json['seriesNumber']),
      libraryFolderId: serializer.fromJson<int?>(json['libraryFolderId']),
      author: serializer.fromJson<String?>(json['author']),
      artist: serializer.fromJson<String?>(json['artist']),
      publisher: serializer.fromJson<String?>(json['publisher']),
      genre: serializer.fromJson<String?>(json['genre']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isReadLater: serializer.fromJson<bool>(json['isReadLater']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'title': serializer.toJson<String>(title),
      'originalTitle': serializer.toJson<String?>(originalTitle),
      'description': serializer.toJson<String?>(description),
      'coverPath': serializer.toJson<String?>(coverPath),
      'sourceType': serializer.toJson<String>(
        $ComicsTable.$convertersourceType.toJson(sourceType),
      ),
      'sourcePath': serializer.toJson<String>(sourcePath),
      'sourceIdentifier': serializer.toJson<String>(sourceIdentifier),
      'fingerprint': serializer.toJson<String?>(fingerprint),
      'seriesId': serializer.toJson<int?>(seriesId),
      'seriesNumber': serializer.toJson<double?>(seriesNumber),
      'libraryFolderId': serializer.toJson<int?>(libraryFolderId),
      'author': serializer.toJson<String?>(author),
      'artist': serializer.toJson<String?>(artist),
      'publisher': serializer.toJson<String?>(publisher),
      'genre': serializer.toJson<String?>(genre),
      'pageCount': serializer.toJson<int>(pageCount),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isReadLater': serializer.toJson<bool>(isReadLater),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ComicRow copyWith({
    int? id,
    Value<String?> syncId = const Value.absent(),
    String? title,
    Value<String?> originalTitle = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    SourceType? sourceType,
    String? sourcePath,
    String? sourceIdentifier,
    Value<String?> fingerprint = const Value.absent(),
    Value<int?> seriesId = const Value.absent(),
    Value<double?> seriesNumber = const Value.absent(),
    Value<int?> libraryFolderId = const Value.absent(),
    Value<String?> author = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    Value<String?> publisher = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    int? pageCount,
    bool? isFavorite,
    bool? isReadLater,
    bool? isAvailable,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ComicRow(
    id: id ?? this.id,
    syncId: syncId.present ? syncId.value : this.syncId,
    title: title ?? this.title,
    originalTitle: originalTitle.present
        ? originalTitle.value
        : this.originalTitle,
    description: description.present ? description.value : this.description,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    sourceType: sourceType ?? this.sourceType,
    sourcePath: sourcePath ?? this.sourcePath,
    sourceIdentifier: sourceIdentifier ?? this.sourceIdentifier,
    fingerprint: fingerprint.present ? fingerprint.value : this.fingerprint,
    seriesId: seriesId.present ? seriesId.value : this.seriesId,
    seriesNumber: seriesNumber.present ? seriesNumber.value : this.seriesNumber,
    libraryFolderId: libraryFolderId.present
        ? libraryFolderId.value
        : this.libraryFolderId,
    author: author.present ? author.value : this.author,
    artist: artist.present ? artist.value : this.artist,
    publisher: publisher.present ? publisher.value : this.publisher,
    genre: genre.present ? genre.value : this.genre,
    pageCount: pageCount ?? this.pageCount,
    isFavorite: isFavorite ?? this.isFavorite,
    isReadLater: isReadLater ?? this.isReadLater,
    isAvailable: isAvailable ?? this.isAvailable,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ComicRow copyWithCompanion(ComicsCompanion data) {
    return ComicRow(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      title: data.title.present ? data.title.value : this.title,
      originalTitle: data.originalTitle.present
          ? data.originalTitle.value
          : this.originalTitle,
      description: data.description.present
          ? data.description.value
          : this.description,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourcePath: data.sourcePath.present
          ? data.sourcePath.value
          : this.sourcePath,
      sourceIdentifier: data.sourceIdentifier.present
          ? data.sourceIdentifier.value
          : this.sourceIdentifier,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      seriesNumber: data.seriesNumber.present
          ? data.seriesNumber.value
          : this.seriesNumber,
      libraryFolderId: data.libraryFolderId.present
          ? data.libraryFolderId.value
          : this.libraryFolderId,
      author: data.author.present ? data.author.value : this.author,
      artist: data.artist.present ? data.artist.value : this.artist,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      genre: data.genre.present ? data.genre.value : this.genre,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isReadLater: data.isReadLater.present
          ? data.isReadLater.value
          : this.isReadLater,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComicRow(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('title: $title, ')
          ..write('originalTitle: $originalTitle, ')
          ..write('description: $description, ')
          ..write('coverPath: $coverPath, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('sourceIdentifier: $sourceIdentifier, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('seriesId: $seriesId, ')
          ..write('seriesNumber: $seriesNumber, ')
          ..write('libraryFolderId: $libraryFolderId, ')
          ..write('author: $author, ')
          ..write('artist: $artist, ')
          ..write('publisher: $publisher, ')
          ..write('genre: $genre, ')
          ..write('pageCount: $pageCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isReadLater: $isReadLater, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    syncId,
    title,
    originalTitle,
    description,
    coverPath,
    sourceType,
    sourcePath,
    sourceIdentifier,
    fingerprint,
    seriesId,
    seriesNumber,
    libraryFolderId,
    author,
    artist,
    publisher,
    genre,
    pageCount,
    isFavorite,
    isReadLater,
    isAvailable,
    isCompleted,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComicRow &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.title == this.title &&
          other.originalTitle == this.originalTitle &&
          other.description == this.description &&
          other.coverPath == this.coverPath &&
          other.sourceType == this.sourceType &&
          other.sourcePath == this.sourcePath &&
          other.sourceIdentifier == this.sourceIdentifier &&
          other.fingerprint == this.fingerprint &&
          other.seriesId == this.seriesId &&
          other.seriesNumber == this.seriesNumber &&
          other.libraryFolderId == this.libraryFolderId &&
          other.author == this.author &&
          other.artist == this.artist &&
          other.publisher == this.publisher &&
          other.genre == this.genre &&
          other.pageCount == this.pageCount &&
          other.isFavorite == this.isFavorite &&
          other.isReadLater == this.isReadLater &&
          other.isAvailable == this.isAvailable &&
          other.isCompleted == this.isCompleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ComicsCompanion extends UpdateCompanion<ComicRow> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<String> title;
  final Value<String?> originalTitle;
  final Value<String?> description;
  final Value<String?> coverPath;
  final Value<SourceType> sourceType;
  final Value<String> sourcePath;
  final Value<String> sourceIdentifier;
  final Value<String?> fingerprint;
  final Value<int?> seriesId;
  final Value<double?> seriesNumber;
  final Value<int?> libraryFolderId;
  final Value<String?> author;
  final Value<String?> artist;
  final Value<String?> publisher;
  final Value<String?> genre;
  final Value<int> pageCount;
  final Value<bool> isFavorite;
  final Value<bool> isReadLater;
  final Value<bool> isAvailable;
  final Value<bool> isCompleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ComicsCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.title = const Value.absent(),
    this.originalTitle = const Value.absent(),
    this.description = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourcePath = const Value.absent(),
    this.sourceIdentifier = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.seriesNumber = const Value.absent(),
    this.libraryFolderId = const Value.absent(),
    this.author = const Value.absent(),
    this.artist = const Value.absent(),
    this.publisher = const Value.absent(),
    this.genre = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isReadLater = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ComicsCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    required String title,
    this.originalTitle = const Value.absent(),
    this.description = const Value.absent(),
    this.coverPath = const Value.absent(),
    required SourceType sourceType,
    required String sourcePath,
    required String sourceIdentifier,
    this.fingerprint = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.seriesNumber = const Value.absent(),
    this.libraryFolderId = const Value.absent(),
    this.author = const Value.absent(),
    this.artist = const Value.absent(),
    this.publisher = const Value.absent(),
    this.genre = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isReadLater = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : title = Value(title),
       sourceType = Value(sourceType),
       sourcePath = Value(sourcePath),
       sourceIdentifier = Value(sourceIdentifier);
  static Insertable<ComicRow> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<String>? title,
    Expression<String>? originalTitle,
    Expression<String>? description,
    Expression<String>? coverPath,
    Expression<String>? sourceType,
    Expression<String>? sourcePath,
    Expression<String>? sourceIdentifier,
    Expression<String>? fingerprint,
    Expression<int>? seriesId,
    Expression<double>? seriesNumber,
    Expression<int>? libraryFolderId,
    Expression<String>? author,
    Expression<String>? artist,
    Expression<String>? publisher,
    Expression<String>? genre,
    Expression<int>? pageCount,
    Expression<bool>? isFavorite,
    Expression<bool>? isReadLater,
    Expression<bool>? isAvailable,
    Expression<bool>? isCompleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (title != null) 'title': title,
      if (originalTitle != null) 'original_title': originalTitle,
      if (description != null) 'description': description,
      if (coverPath != null) 'cover_path': coverPath,
      if (sourceType != null) 'source_type': sourceType,
      if (sourcePath != null) 'source_path': sourcePath,
      if (sourceIdentifier != null) 'source_identifier': sourceIdentifier,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (seriesId != null) 'series_id': seriesId,
      if (seriesNumber != null) 'series_number': seriesNumber,
      if (libraryFolderId != null) 'library_folder_id': libraryFolderId,
      if (author != null) 'author': author,
      if (artist != null) 'artist': artist,
      if (publisher != null) 'publisher': publisher,
      if (genre != null) 'genre': genre,
      if (pageCount != null) 'page_count': pageCount,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isReadLater != null) 'is_read_later': isReadLater,
      if (isAvailable != null) 'is_available': isAvailable,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ComicsCompanion copyWith({
    Value<int>? id,
    Value<String?>? syncId,
    Value<String>? title,
    Value<String?>? originalTitle,
    Value<String?>? description,
    Value<String?>? coverPath,
    Value<SourceType>? sourceType,
    Value<String>? sourcePath,
    Value<String>? sourceIdentifier,
    Value<String?>? fingerprint,
    Value<int?>? seriesId,
    Value<double?>? seriesNumber,
    Value<int?>? libraryFolderId,
    Value<String?>? author,
    Value<String?>? artist,
    Value<String?>? publisher,
    Value<String?>? genre,
    Value<int>? pageCount,
    Value<bool>? isFavorite,
    Value<bool>? isReadLater,
    Value<bool>? isAvailable,
    Value<bool>? isCompleted,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ComicsCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      description: description ?? this.description,
      coverPath: coverPath ?? this.coverPath,
      sourceType: sourceType ?? this.sourceType,
      sourcePath: sourcePath ?? this.sourcePath,
      sourceIdentifier: sourceIdentifier ?? this.sourceIdentifier,
      fingerprint: fingerprint ?? this.fingerprint,
      seriesId: seriesId ?? this.seriesId,
      seriesNumber: seriesNumber ?? this.seriesNumber,
      libraryFolderId: libraryFolderId ?? this.libraryFolderId,
      author: author ?? this.author,
      artist: artist ?? this.artist,
      publisher: publisher ?? this.publisher,
      genre: genre ?? this.genre,
      pageCount: pageCount ?? this.pageCount,
      isFavorite: isFavorite ?? this.isFavorite,
      isReadLater: isReadLater ?? this.isReadLater,
      isAvailable: isAvailable ?? this.isAvailable,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (originalTitle.present) {
      map['original_title'] = Variable<String>(originalTitle.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(
        $ComicsTable.$convertersourceType.toSql(sourceType.value),
      );
    }
    if (sourcePath.present) {
      map['source_path'] = Variable<String>(sourcePath.value);
    }
    if (sourceIdentifier.present) {
      map['source_identifier'] = Variable<String>(sourceIdentifier.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<int>(seriesId.value);
    }
    if (seriesNumber.present) {
      map['series_number'] = Variable<double>(seriesNumber.value);
    }
    if (libraryFolderId.present) {
      map['library_folder_id'] = Variable<int>(libraryFolderId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isReadLater.present) {
      map['is_read_later'] = Variable<bool>(isReadLater.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComicsCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('title: $title, ')
          ..write('originalTitle: $originalTitle, ')
          ..write('description: $description, ')
          ..write('coverPath: $coverPath, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('sourceIdentifier: $sourceIdentifier, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('seriesId: $seriesId, ')
          ..write('seriesNumber: $seriesNumber, ')
          ..write('libraryFolderId: $libraryFolderId, ')
          ..write('author: $author, ')
          ..write('artist: $artist, ')
          ..write('publisher: $publisher, ')
          ..write('genre: $genre, ')
          ..write('pageCount: $pageCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isReadLater: $isReadLater, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, CollectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newSyncId,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    syncId,
    updatedAt,
    name,
    description,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  CollectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class CollectionRow extends DataClass implements Insertable<CollectionRow> {
  final int id;
  final String? syncId;

  /// Atualizada por gatilhos do banco (nome, descrição e obras da coleção).
  /// Nula = vale a data de criação.
  final DateTime? updatedAt;
  final String name;
  final String? description;
  final DateTime createdAt;
  const CollectionRow({
    required this.id,
    this.syncId,
    this.updatedAt,
    required this.name,
    this.description,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      syncId: syncId == null && nullToAbsent
          ? const Value.absent()
          : Value(syncId),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      createdAt: Value(createdAt),
    );
  }

  factory CollectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionRow(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CollectionRow copyWith({
    int? id,
    Value<String?> syncId = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    DateTime? createdAt,
  }) => CollectionRow(
    id: id ?? this.id,
    syncId: syncId.present ? syncId.value : this.syncId,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    createdAt: createdAt ?? this.createdAt,
  );
  CollectionRow copyWithCompanion(CollectionsCompanion data) {
    return CollectionRow(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionRow(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, syncId, updatedAt, name, description, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionRow &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.description == this.description &&
          other.createdAt == this.createdAt);
}

class CollectionsCompanion extends UpdateCompanion<CollectionRow> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<DateTime?> updatedAt;
  final Value<String> name;
  final Value<String?> description;
  final Value<DateTime> createdAt;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CollectionRow> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CollectionsCompanion copyWith({
    Value<int>? id,
    Value<String?>? syncId,
    Value<DateTime?>? updatedAt,
    Value<String>? name,
    Value<String?>? description,
    Value<DateTime>? createdAt,
  }) {
    return CollectionsCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionComicsTable extends CollectionComics
    with TableInfo<$CollectionComicsTable, CollectionComicRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionComicsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES collections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [collectionId, comicId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_comics';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionComicRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collectionId, comicId};
  @override
  CollectionComicRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionComicRow(
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      )!,
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $CollectionComicsTable createAlias(String alias) {
    return $CollectionComicsTable(attachedDatabase, alias);
  }
}

class CollectionComicRow extends DataClass
    implements Insertable<CollectionComicRow> {
  final int collectionId;
  final int comicId;
  final int position;
  const CollectionComicRow({
    required this.collectionId,
    required this.comicId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection_id'] = Variable<int>(collectionId);
    map['comic_id'] = Variable<int>(comicId);
    map['position'] = Variable<int>(position);
    return map;
  }

  CollectionComicsCompanion toCompanion(bool nullToAbsent) {
    return CollectionComicsCompanion(
      collectionId: Value(collectionId),
      comicId: Value(comicId),
      position: Value(position),
    );
  }

  factory CollectionComicRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionComicRow(
      collectionId: serializer.fromJson<int>(json['collectionId']),
      comicId: serializer.fromJson<int>(json['comicId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collectionId': serializer.toJson<int>(collectionId),
      'comicId': serializer.toJson<int>(comicId),
      'position': serializer.toJson<int>(position),
    };
  }

  CollectionComicRow copyWith({
    int? collectionId,
    int? comicId,
    int? position,
  }) => CollectionComicRow(
    collectionId: collectionId ?? this.collectionId,
    comicId: comicId ?? this.comicId,
    position: position ?? this.position,
  );
  CollectionComicRow copyWithCompanion(CollectionComicsCompanion data) {
    return CollectionComicRow(
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionComicRow(')
          ..write('collectionId: $collectionId, ')
          ..write('comicId: $comicId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collectionId, comicId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionComicRow &&
          other.collectionId == this.collectionId &&
          other.comicId == this.comicId &&
          other.position == this.position);
}

class CollectionComicsCompanion extends UpdateCompanion<CollectionComicRow> {
  final Value<int> collectionId;
  final Value<int> comicId;
  final Value<int> position;
  final Value<int> rowid;
  const CollectionComicsCompanion({
    this.collectionId = const Value.absent(),
    this.comicId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionComicsCompanion.insert({
    required int collectionId,
    required int comicId,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : collectionId = Value(collectionId),
       comicId = Value(comicId);
  static Insertable<CollectionComicRow> custom({
    Expression<int>? collectionId,
    Expression<int>? comicId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collectionId != null) 'collection_id': collectionId,
      if (comicId != null) 'comic_id': comicId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionComicsCompanion copyWith({
    Value<int>? collectionId,
    Value<int>? comicId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return CollectionComicsCompanion(
      collectionId: collectionId ?? this.collectionId,
      comicId: comicId ?? this.comicId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionComicsCompanion(')
          ..write('collectionId: $collectionId, ')
          ..write('comicId: $comicId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTableTable extends ReadingProgressTable
    with TableInfo<$ReadingProgressTableTable, ReadingProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _currentPageMeta = const VerificationMeta(
    'currentPage',
  );
  @override
  late final GeneratedColumn<int> currentPage = GeneratedColumn<int>(
    'current_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _highestPageMeta = const VerificationMeta(
    'highestPage',
  );
  @override
  late final GeneratedColumn<int> highestPage = GeneratedColumn<int>(
    'highest_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressPercentMeta = const VerificationMeta(
    'progressPercent',
  );
  @override
  late final GeneratedColumn<double> progressPercent = GeneratedColumn<double>(
    'progress_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _zoomScaleMeta = const VerificationMeta(
    'zoomScale',
  );
  @override
  late final GeneratedColumn<double> zoomScale = GeneratedColumn<double>(
    'zoom_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _panXMeta = const VerificationMeta('panX');
  @override
  late final GeneratedColumn<double> panX = GeneratedColumn<double>(
    'pan_x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _panYMeta = const VerificationMeta('panY');
  @override
  late final GeneratedColumn<double> panY = GeneratedColumn<double>(
    'pan_y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
    'last_read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    comicId,
    currentPage,
    highestPage,
    progressPercent,
    zoomScale,
    panX,
    panY,
    lastReadAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('current_page')) {
      context.handle(
        _currentPageMeta,
        currentPage.isAcceptableOrUnknown(
          data['current_page']!,
          _currentPageMeta,
        ),
      );
    }
    if (data.containsKey('highest_page')) {
      context.handle(
        _highestPageMeta,
        highestPage.isAcceptableOrUnknown(
          data['highest_page']!,
          _highestPageMeta,
        ),
      );
    }
    if (data.containsKey('progress_percent')) {
      context.handle(
        _progressPercentMeta,
        progressPercent.isAcceptableOrUnknown(
          data['progress_percent']!,
          _progressPercentMeta,
        ),
      );
    }
    if (data.containsKey('zoom_scale')) {
      context.handle(
        _zoomScaleMeta,
        zoomScale.isAcceptableOrUnknown(data['zoom_scale']!, _zoomScaleMeta),
      );
    }
    if (data.containsKey('pan_x')) {
      context.handle(
        _panXMeta,
        panX.isAcceptableOrUnknown(data['pan_x']!, _panXMeta),
      );
    }
    if (data.containsKey('pan_y')) {
      context.handle(
        _panYMeta,
        panY.isAcceptableOrUnknown(data['pan_y']!, _panYMeta),
      );
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      currentPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_page'],
      )!,
      highestPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highest_page'],
      )!,
      progressPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress_percent'],
      )!,
      zoomScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zoom_scale'],
      )!,
      panX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pan_x'],
      )!,
      panY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pan_y'],
      )!,
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingProgressTableTable createAlias(String alias) {
    return $ReadingProgressTableTable(attachedDatabase, alias);
  }
}

class ReadingProgressRow extends DataClass
    implements Insertable<ReadingProgressRow> {
  final int id;
  final int comicId;
  final int currentPage;
  final int highestPage;
  final double progressPercent;
  final double zoomScale;
  final double panX;
  final double panY;
  final DateTime? lastReadAt;
  final DateTime updatedAt;
  const ReadingProgressRow({
    required this.id,
    required this.comicId,
    required this.currentPage,
    required this.highestPage,
    required this.progressPercent,
    required this.zoomScale,
    required this.panX,
    required this.panY,
    this.lastReadAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['comic_id'] = Variable<int>(comicId);
    map['current_page'] = Variable<int>(currentPage);
    map['highest_page'] = Variable<int>(highestPage);
    map['progress_percent'] = Variable<double>(progressPercent);
    map['zoom_scale'] = Variable<double>(zoomScale);
    map['pan_x'] = Variable<double>(panX);
    map['pan_y'] = Variable<double>(panY);
    if (!nullToAbsent || lastReadAt != null) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingProgressTableCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressTableCompanion(
      id: Value(id),
      comicId: Value(comicId),
      currentPage: Value(currentPage),
      highestPage: Value(highestPage),
      progressPercent: Value(progressPercent),
      zoomScale: Value(zoomScale),
      panX: Value(panX),
      panY: Value(panY),
      lastReadAt: lastReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressRow(
      id: serializer.fromJson<int>(json['id']),
      comicId: serializer.fromJson<int>(json['comicId']),
      currentPage: serializer.fromJson<int>(json['currentPage']),
      highestPage: serializer.fromJson<int>(json['highestPage']),
      progressPercent: serializer.fromJson<double>(json['progressPercent']),
      zoomScale: serializer.fromJson<double>(json['zoomScale']),
      panX: serializer.fromJson<double>(json['panX']),
      panY: serializer.fromJson<double>(json['panY']),
      lastReadAt: serializer.fromJson<DateTime?>(json['lastReadAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'comicId': serializer.toJson<int>(comicId),
      'currentPage': serializer.toJson<int>(currentPage),
      'highestPage': serializer.toJson<int>(highestPage),
      'progressPercent': serializer.toJson<double>(progressPercent),
      'zoomScale': serializer.toJson<double>(zoomScale),
      'panX': serializer.toJson<double>(panX),
      'panY': serializer.toJson<double>(panY),
      'lastReadAt': serializer.toJson<DateTime?>(lastReadAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingProgressRow copyWith({
    int? id,
    int? comicId,
    int? currentPage,
    int? highestPage,
    double? progressPercent,
    double? zoomScale,
    double? panX,
    double? panY,
    Value<DateTime?> lastReadAt = const Value.absent(),
    DateTime? updatedAt,
  }) => ReadingProgressRow(
    id: id ?? this.id,
    comicId: comicId ?? this.comicId,
    currentPage: currentPage ?? this.currentPage,
    highestPage: highestPage ?? this.highestPage,
    progressPercent: progressPercent ?? this.progressPercent,
    zoomScale: zoomScale ?? this.zoomScale,
    panX: panX ?? this.panX,
    panY: panY ?? this.panY,
    lastReadAt: lastReadAt.present ? lastReadAt.value : this.lastReadAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingProgressRow copyWithCompanion(ReadingProgressTableCompanion data) {
    return ReadingProgressRow(
      id: data.id.present ? data.id.value : this.id,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      currentPage: data.currentPage.present
          ? data.currentPage.value
          : this.currentPage,
      highestPage: data.highestPage.present
          ? data.highestPage.value
          : this.highestPage,
      progressPercent: data.progressPercent.present
          ? data.progressPercent.value
          : this.progressPercent,
      zoomScale: data.zoomScale.present ? data.zoomScale.value : this.zoomScale,
      panX: data.panX.present ? data.panX.value : this.panX,
      panY: data.panY.present ? data.panY.value : this.panY,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressRow(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('currentPage: $currentPage, ')
          ..write('highestPage: $highestPage, ')
          ..write('progressPercent: $progressPercent, ')
          ..write('zoomScale: $zoomScale, ')
          ..write('panX: $panX, ')
          ..write('panY: $panY, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    comicId,
    currentPage,
    highestPage,
    progressPercent,
    zoomScale,
    panX,
    panY,
    lastReadAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressRow &&
          other.id == this.id &&
          other.comicId == this.comicId &&
          other.currentPage == this.currentPage &&
          other.highestPage == this.highestPage &&
          other.progressPercent == this.progressPercent &&
          other.zoomScale == this.zoomScale &&
          other.panX == this.panX &&
          other.panY == this.panY &&
          other.lastReadAt == this.lastReadAt &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressTableCompanion
    extends UpdateCompanion<ReadingProgressRow> {
  final Value<int> id;
  final Value<int> comicId;
  final Value<int> currentPage;
  final Value<int> highestPage;
  final Value<double> progressPercent;
  final Value<double> zoomScale;
  final Value<double> panX;
  final Value<double> panY;
  final Value<DateTime?> lastReadAt;
  final Value<DateTime> updatedAt;
  const ReadingProgressTableCompanion({
    this.id = const Value.absent(),
    this.comicId = const Value.absent(),
    this.currentPage = const Value.absent(),
    this.highestPage = const Value.absent(),
    this.progressPercent = const Value.absent(),
    this.zoomScale = const Value.absent(),
    this.panX = const Value.absent(),
    this.panY = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingProgressTableCompanion.insert({
    this.id = const Value.absent(),
    required int comicId,
    this.currentPage = const Value.absent(),
    this.highestPage = const Value.absent(),
    this.progressPercent = const Value.absent(),
    this.zoomScale = const Value.absent(),
    this.panX = const Value.absent(),
    this.panY = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : comicId = Value(comicId);
  static Insertable<ReadingProgressRow> custom({
    Expression<int>? id,
    Expression<int>? comicId,
    Expression<int>? currentPage,
    Expression<int>? highestPage,
    Expression<double>? progressPercent,
    Expression<double>? zoomScale,
    Expression<double>? panX,
    Expression<double>? panY,
    Expression<DateTime>? lastReadAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comicId != null) 'comic_id': comicId,
      if (currentPage != null) 'current_page': currentPage,
      if (highestPage != null) 'highest_page': highestPage,
      if (progressPercent != null) 'progress_percent': progressPercent,
      if (zoomScale != null) 'zoom_scale': zoomScale,
      if (panX != null) 'pan_x': panX,
      if (panY != null) 'pan_y': panY,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingProgressTableCompanion copyWith({
    Value<int>? id,
    Value<int>? comicId,
    Value<int>? currentPage,
    Value<int>? highestPage,
    Value<double>? progressPercent,
    Value<double>? zoomScale,
    Value<double>? panX,
    Value<double>? panY,
    Value<DateTime?>? lastReadAt,
    Value<DateTime>? updatedAt,
  }) {
    return ReadingProgressTableCompanion(
      id: id ?? this.id,
      comicId: comicId ?? this.comicId,
      currentPage: currentPage ?? this.currentPage,
      highestPage: highestPage ?? this.highestPage,
      progressPercent: progressPercent ?? this.progressPercent,
      zoomScale: zoomScale ?? this.zoomScale,
      panX: panX ?? this.panX,
      panY: panY ?? this.panY,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (currentPage.present) {
      map['current_page'] = Variable<int>(currentPage.value);
    }
    if (highestPage.present) {
      map['highest_page'] = Variable<int>(highestPage.value);
    }
    if (progressPercent.present) {
      map['progress_percent'] = Variable<double>(progressPercent.value);
    }
    if (zoomScale.present) {
      map['zoom_scale'] = Variable<double>(zoomScale.value);
    }
    if (panX.present) {
      map['pan_x'] = Variable<double>(panX.value);
    }
    if (panY.present) {
      map['pan_y'] = Variable<double>(panY.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressTableCompanion(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('currentPage: $currentPage, ')
          ..write('highestPage: $highestPage, ')
          ..write('progressPercent: $progressPercent, ')
          ..write('zoomScale: $zoomScale, ')
          ..write('panX: $panX, ')
          ..write('panY: $panY, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingStateHistoryTable extends ReadingStateHistory
    with TableInfo<$ReadingStateHistoryTable, ReadingStateHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingStateHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _zoomScaleMeta = const VerificationMeta(
    'zoomScale',
  );
  @override
  late final GeneratedColumn<double> zoomScale = GeneratedColumn<double>(
    'zoom_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _panXMeta = const VerificationMeta('panX');
  @override
  late final GeneratedColumn<double> panX = GeneratedColumn<double>(
    'pan_x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _panYMeta = const VerificationMeta('panY');
  @override
  late final GeneratedColumn<double> panY = GeneratedColumn<double>(
    'pan_y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _isValidMeta = const VerificationMeta(
    'isValid',
  );
  @override
  late final GeneratedColumn<bool> isValid = GeneratedColumn<bool>(
    'is_valid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_valid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    comicId,
    page,
    zoomScale,
    panX,
    panY,
    savedAt,
    isValid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_state_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingStateHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('zoom_scale')) {
      context.handle(
        _zoomScaleMeta,
        zoomScale.isAcceptableOrUnknown(data['zoom_scale']!, _zoomScaleMeta),
      );
    }
    if (data.containsKey('pan_x')) {
      context.handle(
        _panXMeta,
        panX.isAcceptableOrUnknown(data['pan_x']!, _panXMeta),
      );
    }
    if (data.containsKey('pan_y')) {
      context.handle(
        _panYMeta,
        panY.isAcceptableOrUnknown(data['pan_y']!, _panYMeta),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    if (data.containsKey('is_valid')) {
      context.handle(
        _isValidMeta,
        isValid.isAcceptableOrUnknown(data['is_valid']!, _isValidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingStateHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingStateHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      zoomScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zoom_scale'],
      )!,
      panX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pan_x'],
      )!,
      panY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pan_y'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      isValid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_valid'],
      )!,
    );
  }

  @override
  $ReadingStateHistoryTable createAlias(String alias) {
    return $ReadingStateHistoryTable(attachedDatabase, alias);
  }
}

class ReadingStateHistoryRow extends DataClass
    implements Insertable<ReadingStateHistoryRow> {
  final int id;
  final int comicId;
  final int page;
  final double zoomScale;
  final double panX;
  final double panY;
  final DateTime savedAt;
  final bool isValid;
  const ReadingStateHistoryRow({
    required this.id,
    required this.comicId,
    required this.page,
    required this.zoomScale,
    required this.panX,
    required this.panY,
    required this.savedAt,
    required this.isValid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['comic_id'] = Variable<int>(comicId);
    map['page'] = Variable<int>(page);
    map['zoom_scale'] = Variable<double>(zoomScale);
    map['pan_x'] = Variable<double>(panX);
    map['pan_y'] = Variable<double>(panY);
    map['saved_at'] = Variable<DateTime>(savedAt);
    map['is_valid'] = Variable<bool>(isValid);
    return map;
  }

  ReadingStateHistoryCompanion toCompanion(bool nullToAbsent) {
    return ReadingStateHistoryCompanion(
      id: Value(id),
      comicId: Value(comicId),
      page: Value(page),
      zoomScale: Value(zoomScale),
      panX: Value(panX),
      panY: Value(panY),
      savedAt: Value(savedAt),
      isValid: Value(isValid),
    );
  }

  factory ReadingStateHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingStateHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      comicId: serializer.fromJson<int>(json['comicId']),
      page: serializer.fromJson<int>(json['page']),
      zoomScale: serializer.fromJson<double>(json['zoomScale']),
      panX: serializer.fromJson<double>(json['panX']),
      panY: serializer.fromJson<double>(json['panY']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      isValid: serializer.fromJson<bool>(json['isValid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'comicId': serializer.toJson<int>(comicId),
      'page': serializer.toJson<int>(page),
      'zoomScale': serializer.toJson<double>(zoomScale),
      'panX': serializer.toJson<double>(panX),
      'panY': serializer.toJson<double>(panY),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'isValid': serializer.toJson<bool>(isValid),
    };
  }

  ReadingStateHistoryRow copyWith({
    int? id,
    int? comicId,
    int? page,
    double? zoomScale,
    double? panX,
    double? panY,
    DateTime? savedAt,
    bool? isValid,
  }) => ReadingStateHistoryRow(
    id: id ?? this.id,
    comicId: comicId ?? this.comicId,
    page: page ?? this.page,
    zoomScale: zoomScale ?? this.zoomScale,
    panX: panX ?? this.panX,
    panY: panY ?? this.panY,
    savedAt: savedAt ?? this.savedAt,
    isValid: isValid ?? this.isValid,
  );
  ReadingStateHistoryRow copyWithCompanion(ReadingStateHistoryCompanion data) {
    return ReadingStateHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      page: data.page.present ? data.page.value : this.page,
      zoomScale: data.zoomScale.present ? data.zoomScale.value : this.zoomScale,
      panX: data.panX.present ? data.panX.value : this.panX,
      panY: data.panY.present ? data.panY.value : this.panY,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      isValid: data.isValid.present ? data.isValid.value : this.isValid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingStateHistoryRow(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('page: $page, ')
          ..write('zoomScale: $zoomScale, ')
          ..write('panX: $panX, ')
          ..write('panY: $panY, ')
          ..write('savedAt: $savedAt, ')
          ..write('isValid: $isValid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, comicId, page, zoomScale, panX, panY, savedAt, isValid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingStateHistoryRow &&
          other.id == this.id &&
          other.comicId == this.comicId &&
          other.page == this.page &&
          other.zoomScale == this.zoomScale &&
          other.panX == this.panX &&
          other.panY == this.panY &&
          other.savedAt == this.savedAt &&
          other.isValid == this.isValid);
}

class ReadingStateHistoryCompanion
    extends UpdateCompanion<ReadingStateHistoryRow> {
  final Value<int> id;
  final Value<int> comicId;
  final Value<int> page;
  final Value<double> zoomScale;
  final Value<double> panX;
  final Value<double> panY;
  final Value<DateTime> savedAt;
  final Value<bool> isValid;
  const ReadingStateHistoryCompanion({
    this.id = const Value.absent(),
    this.comicId = const Value.absent(),
    this.page = const Value.absent(),
    this.zoomScale = const Value.absent(),
    this.panX = const Value.absent(),
    this.panY = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.isValid = const Value.absent(),
  });
  ReadingStateHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int comicId,
    required int page,
    this.zoomScale = const Value.absent(),
    this.panX = const Value.absent(),
    this.panY = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.isValid = const Value.absent(),
  }) : comicId = Value(comicId),
       page = Value(page);
  static Insertable<ReadingStateHistoryRow> custom({
    Expression<int>? id,
    Expression<int>? comicId,
    Expression<int>? page,
    Expression<double>? zoomScale,
    Expression<double>? panX,
    Expression<double>? panY,
    Expression<DateTime>? savedAt,
    Expression<bool>? isValid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comicId != null) 'comic_id': comicId,
      if (page != null) 'page': page,
      if (zoomScale != null) 'zoom_scale': zoomScale,
      if (panX != null) 'pan_x': panX,
      if (panY != null) 'pan_y': panY,
      if (savedAt != null) 'saved_at': savedAt,
      if (isValid != null) 'is_valid': isValid,
    });
  }

  ReadingStateHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? comicId,
    Value<int>? page,
    Value<double>? zoomScale,
    Value<double>? panX,
    Value<double>? panY,
    Value<DateTime>? savedAt,
    Value<bool>? isValid,
  }) {
    return ReadingStateHistoryCompanion(
      id: id ?? this.id,
      comicId: comicId ?? this.comicId,
      page: page ?? this.page,
      zoomScale: zoomScale ?? this.zoomScale,
      panX: panX ?? this.panX,
      panY: panY ?? this.panY,
      savedAt: savedAt ?? this.savedAt,
      isValid: isValid ?? this.isValid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (zoomScale.present) {
      map['zoom_scale'] = Variable<double>(zoomScale.value);
    }
    if (panX.present) {
      map['pan_x'] = Variable<double>(panX.value);
    }
    if (panY.present) {
      map['pan_y'] = Variable<double>(panY.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (isValid.present) {
      map['is_valid'] = Variable<bool>(isValid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingStateHistoryCompanion(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('page: $page, ')
          ..write('zoomScale: $zoomScale, ')
          ..write('panX: $panX, ')
          ..write('panY: $panY, ')
          ..write('savedAt: $savedAt, ')
          ..write('isValid: $isValid')
          ..write(')'))
        .toString();
  }
}

class $PageViewStatesTable extends PageViewStates
    with TableInfo<$PageViewStatesTable, PageViewStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PageViewStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _zoomScaleMeta = const VerificationMeta(
    'zoomScale',
  );
  @override
  late final GeneratedColumn<double> zoomScale = GeneratedColumn<double>(
    'zoom_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _panXMeta = const VerificationMeta('panX');
  @override
  late final GeneratedColumn<double> panX = GeneratedColumn<double>(
    'pan_x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _panYMeta = const VerificationMeta('panY');
  @override
  late final GeneratedColumn<double> panY = GeneratedColumn<double>(
    'pan_y',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    comicId,
    page,
    zoomScale,
    panX,
    panY,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'page_view_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<PageViewStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('zoom_scale')) {
      context.handle(
        _zoomScaleMeta,
        zoomScale.isAcceptableOrUnknown(data['zoom_scale']!, _zoomScaleMeta),
      );
    }
    if (data.containsKey('pan_x')) {
      context.handle(
        _panXMeta,
        panX.isAcceptableOrUnknown(data['pan_x']!, _panXMeta),
      );
    }
    if (data.containsKey('pan_y')) {
      context.handle(
        _panYMeta,
        panY.isAcceptableOrUnknown(data['pan_y']!, _panYMeta),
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
  Set<GeneratedColumn> get $primaryKey => {comicId, page};
  @override
  PageViewStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageViewStateRow(
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      zoomScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zoom_scale'],
      )!,
      panX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pan_x'],
      )!,
      panY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pan_y'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PageViewStatesTable createAlias(String alias) {
    return $PageViewStatesTable(attachedDatabase, alias);
  }
}

class PageViewStateRow extends DataClass
    implements Insertable<PageViewStateRow> {
  final int comicId;
  final int page;
  final double zoomScale;
  final double panX;
  final double panY;
  final DateTime updatedAt;
  const PageViewStateRow({
    required this.comicId,
    required this.page,
    required this.zoomScale,
    required this.panX,
    required this.panY,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comic_id'] = Variable<int>(comicId);
    map['page'] = Variable<int>(page);
    map['zoom_scale'] = Variable<double>(zoomScale);
    map['pan_x'] = Variable<double>(panX);
    map['pan_y'] = Variable<double>(panY);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PageViewStatesCompanion toCompanion(bool nullToAbsent) {
    return PageViewStatesCompanion(
      comicId: Value(comicId),
      page: Value(page),
      zoomScale: Value(zoomScale),
      panX: Value(panX),
      panY: Value(panY),
      updatedAt: Value(updatedAt),
    );
  }

  factory PageViewStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageViewStateRow(
      comicId: serializer.fromJson<int>(json['comicId']),
      page: serializer.fromJson<int>(json['page']),
      zoomScale: serializer.fromJson<double>(json['zoomScale']),
      panX: serializer.fromJson<double>(json['panX']),
      panY: serializer.fromJson<double>(json['panY']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comicId': serializer.toJson<int>(comicId),
      'page': serializer.toJson<int>(page),
      'zoomScale': serializer.toJson<double>(zoomScale),
      'panX': serializer.toJson<double>(panX),
      'panY': serializer.toJson<double>(panY),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PageViewStateRow copyWith({
    int? comicId,
    int? page,
    double? zoomScale,
    double? panX,
    double? panY,
    DateTime? updatedAt,
  }) => PageViewStateRow(
    comicId: comicId ?? this.comicId,
    page: page ?? this.page,
    zoomScale: zoomScale ?? this.zoomScale,
    panX: panX ?? this.panX,
    panY: panY ?? this.panY,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PageViewStateRow copyWithCompanion(PageViewStatesCompanion data) {
    return PageViewStateRow(
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      page: data.page.present ? data.page.value : this.page,
      zoomScale: data.zoomScale.present ? data.zoomScale.value : this.zoomScale,
      panX: data.panX.present ? data.panX.value : this.panX,
      panY: data.panY.present ? data.panY.value : this.panY,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageViewStateRow(')
          ..write('comicId: $comicId, ')
          ..write('page: $page, ')
          ..write('zoomScale: $zoomScale, ')
          ..write('panX: $panX, ')
          ..write('panY: $panY, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(comicId, page, zoomScale, panX, panY, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageViewStateRow &&
          other.comicId == this.comicId &&
          other.page == this.page &&
          other.zoomScale == this.zoomScale &&
          other.panX == this.panX &&
          other.panY == this.panY &&
          other.updatedAt == this.updatedAt);
}

class PageViewStatesCompanion extends UpdateCompanion<PageViewStateRow> {
  final Value<int> comicId;
  final Value<int> page;
  final Value<double> zoomScale;
  final Value<double> panX;
  final Value<double> panY;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PageViewStatesCompanion({
    this.comicId = const Value.absent(),
    this.page = const Value.absent(),
    this.zoomScale = const Value.absent(),
    this.panX = const Value.absent(),
    this.panY = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PageViewStatesCompanion.insert({
    required int comicId,
    required int page,
    this.zoomScale = const Value.absent(),
    this.panX = const Value.absent(),
    this.panY = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : comicId = Value(comicId),
       page = Value(page);
  static Insertable<PageViewStateRow> custom({
    Expression<int>? comicId,
    Expression<int>? page,
    Expression<double>? zoomScale,
    Expression<double>? panX,
    Expression<double>? panY,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comicId != null) 'comic_id': comicId,
      if (page != null) 'page': page,
      if (zoomScale != null) 'zoom_scale': zoomScale,
      if (panX != null) 'pan_x': panX,
      if (panY != null) 'pan_y': panY,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PageViewStatesCompanion copyWith({
    Value<int>? comicId,
    Value<int>? page,
    Value<double>? zoomScale,
    Value<double>? panX,
    Value<double>? panY,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PageViewStatesCompanion(
      comicId: comicId ?? this.comicId,
      page: page ?? this.page,
      zoomScale: zoomScale ?? this.zoomScale,
      panX: panX ?? this.panX,
      panY: panY ?? this.panY,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (zoomScale.present) {
      map['zoom_scale'] = Variable<double>(zoomScale.value);
    }
    if (panX.present) {
      map['pan_x'] = Variable<double>(panX.value);
    }
    if (panY.present) {
      map['pan_y'] = Variable<double>(panY.value);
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
    return (StringBuffer('PageViewStatesCompanion(')
          ..write('comicId: $comicId, ')
          ..write('page: $page, ')
          ..write('zoomScale: $zoomScale, ')
          ..write('panX: $panX, ')
          ..write('panY: $panY, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingHistoryTable extends ReadingHistory
    with TableInfo<$ReadingHistoryTable, ReadingHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, comicId, openedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
    );
  }

  @override
  $ReadingHistoryTable createAlias(String alias) {
    return $ReadingHistoryTable(attachedDatabase, alias);
  }
}

class ReadingHistoryRow extends DataClass
    implements Insertable<ReadingHistoryRow> {
  final int id;
  final int comicId;
  final DateTime openedAt;
  const ReadingHistoryRow({
    required this.id,
    required this.comicId,
    required this.openedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['comic_id'] = Variable<int>(comicId);
    map['opened_at'] = Variable<DateTime>(openedAt);
    return map;
  }

  ReadingHistoryCompanion toCompanion(bool nullToAbsent) {
    return ReadingHistoryCompanion(
      id: Value(id),
      comicId: Value(comicId),
      openedAt: Value(openedAt),
    );
  }

  factory ReadingHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      comicId: serializer.fromJson<int>(json['comicId']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'comicId': serializer.toJson<int>(comicId),
      'openedAt': serializer.toJson<DateTime>(openedAt),
    };
  }

  ReadingHistoryRow copyWith({int? id, int? comicId, DateTime? openedAt}) =>
      ReadingHistoryRow(
        id: id ?? this.id,
        comicId: comicId ?? this.comicId,
        openedAt: openedAt ?? this.openedAt,
      );
  ReadingHistoryRow copyWithCompanion(ReadingHistoryCompanion data) {
    return ReadingHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryRow(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, comicId, openedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingHistoryRow &&
          other.id == this.id &&
          other.comicId == this.comicId &&
          other.openedAt == this.openedAt);
}

class ReadingHistoryCompanion extends UpdateCompanion<ReadingHistoryRow> {
  final Value<int> id;
  final Value<int> comicId;
  final Value<DateTime> openedAt;
  const ReadingHistoryCompanion({
    this.id = const Value.absent(),
    this.comicId = const Value.absent(),
    this.openedAt = const Value.absent(),
  });
  ReadingHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int comicId,
    this.openedAt = const Value.absent(),
  }) : comicId = Value(comicId);
  static Insertable<ReadingHistoryRow> custom({
    Expression<int>? id,
    Expression<int>? comicId,
    Expression<DateTime>? openedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comicId != null) 'comic_id': comicId,
      if (openedAt != null) 'opened_at': openedAt,
    });
  }

  ReadingHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? comicId,
    Value<DateTime>? openedAt,
  }) {
    return ReadingHistoryCompanion(
      id: id ?? this.id,
      comicId: comicId ?? this.comicId,
      openedAt: openedAt ?? this.openedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryCompanion(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newSyncId,
  );
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    syncId,
    comicId,
    pageNumber,
    title,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      ),
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final int id;
  final String? syncId;
  final int comicId;
  final int pageNumber;
  final String? title;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BookmarkRow({
    required this.id,
    this.syncId,
    required this.comicId,
    required this.pageNumber,
    this.title,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['comic_id'] = Variable<int>(comicId);
    map['page_number'] = Variable<int>(pageNumber);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      syncId: syncId == null && nullToAbsent
          ? const Value.absent()
          : Value(syncId),
      comicId: Value(comicId),
      pageNumber: Value(pageNumber),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      comicId: serializer.fromJson<int>(json['comicId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      title: serializer.fromJson<String?>(json['title']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'comicId': serializer.toJson<int>(comicId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'title': serializer.toJson<String?>(title),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BookmarkRow copyWith({
    int? id,
    Value<String?> syncId = const Value.absent(),
    int? comicId,
    int? pageNumber,
    Value<String?> title = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BookmarkRow(
    id: id ?? this.id,
    syncId: syncId.present ? syncId.value : this.syncId,
    comicId: comicId ?? this.comicId,
    pageNumber: pageNumber ?? this.pageNumber,
    title: title.present ? title.value : this.title,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookmarkRow copyWithCompanion(BookmarksCompanion data) {
    return BookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('comicId: $comicId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    syncId,
    comicId,
    pageNumber,
    title,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.comicId == this.comicId &&
          other.pageNumber == this.pageNumber &&
          other.title == this.title &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BookmarksCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<int> comicId;
  final Value<int> pageNumber;
  final Value<String?> title;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.comicId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    required int comicId,
    required int pageNumber,
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : comicId = Value(comicId),
       pageNumber = Value(pageNumber);
  static Insertable<BookmarkRow> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<int>? comicId,
    Expression<int>? pageNumber,
    Expression<String>? title,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (comicId != null) 'comic_id': comicId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String?>? syncId,
    Value<int>? comicId,
    Value<int>? pageNumber,
    Value<String?>? title,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      comicId: comicId ?? this.comicId,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('comicId: $comicId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CropsTable extends Crops with TableInfo<$CropsTable, CropRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CropsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    comicId,
    pageNumber,
    imagePath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'crops';
  @override
  VerificationContext validateIntegrity(
    Insertable<CropRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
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
  CropRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CropRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CropsTable createAlias(String alias) {
    return $CropsTable(attachedDatabase, alias);
  }
}

class CropRow extends DataClass implements Insertable<CropRow> {
  final int id;
  final int comicId;
  final int pageNumber;
  final String imagePath;
  final DateTime createdAt;
  const CropRow({
    required this.id,
    required this.comicId,
    required this.pageNumber,
    required this.imagePath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['comic_id'] = Variable<int>(comicId);
    map['page_number'] = Variable<int>(pageNumber);
    map['image_path'] = Variable<String>(imagePath);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CropsCompanion toCompanion(bool nullToAbsent) {
    return CropsCompanion(
      id: Value(id),
      comicId: Value(comicId),
      pageNumber: Value(pageNumber),
      imagePath: Value(imagePath),
      createdAt: Value(createdAt),
    );
  }

  factory CropRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CropRow(
      id: serializer.fromJson<int>(json['id']),
      comicId: serializer.fromJson<int>(json['comicId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'comicId': serializer.toJson<int>(comicId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'imagePath': serializer.toJson<String>(imagePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CropRow copyWith({
    int? id,
    int? comicId,
    int? pageNumber,
    String? imagePath,
    DateTime? createdAt,
  }) => CropRow(
    id: id ?? this.id,
    comicId: comicId ?? this.comicId,
    pageNumber: pageNumber ?? this.pageNumber,
    imagePath: imagePath ?? this.imagePath,
    createdAt: createdAt ?? this.createdAt,
  );
  CropRow copyWithCompanion(CropsCompanion data) {
    return CropRow(
      id: data.id.present ? data.id.value : this.id,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CropRow(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('imagePath: $imagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, comicId, pageNumber, imagePath, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CropRow &&
          other.id == this.id &&
          other.comicId == this.comicId &&
          other.pageNumber == this.pageNumber &&
          other.imagePath == this.imagePath &&
          other.createdAt == this.createdAt);
}

class CropsCompanion extends UpdateCompanion<CropRow> {
  final Value<int> id;
  final Value<int> comicId;
  final Value<int> pageNumber;
  final Value<String> imagePath;
  final Value<DateTime> createdAt;
  const CropsCompanion({
    this.id = const Value.absent(),
    this.comicId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CropsCompanion.insert({
    this.id = const Value.absent(),
    required int comicId,
    required int pageNumber,
    required String imagePath,
    this.createdAt = const Value.absent(),
  }) : comicId = Value(comicId),
       pageNumber = Value(pageNumber),
       imagePath = Value(imagePath);
  static Insertable<CropRow> custom({
    Expression<int>? id,
    Expression<int>? comicId,
    Expression<int>? pageNumber,
    Expression<String>? imagePath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comicId != null) 'comic_id': comicId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (imagePath != null) 'image_path': imagePath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CropsCompanion copyWith({
    Value<int>? id,
    Value<int>? comicId,
    Value<int>? pageNumber,
    Value<String>? imagePath,
    Value<DateTime>? createdAt,
  }) {
    return CropsCompanion(
      id: id ?? this.id,
      comicId: comicId ?? this.comicId,
      pageNumber: pageNumber ?? this.pageNumber,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CropsCompanion(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('imagePath: $imagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReaderSettingsTableTable extends ReaderSettingsTable
    with TableInfo<$ReaderSettingsTableTable, ReaderSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReaderSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReadingDirection, String>
  readingDirection =
      GeneratedColumn<String>(
        'reading_direction',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReadingDirection>(
        $ReaderSettingsTableTable.$converterreadingDirection,
      );
  @override
  late final GeneratedColumnWithTypeConverter<PageMode, String> pageMode =
      GeneratedColumn<String>(
        'page_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PageMode>($ReaderSettingsTableTable.$converterpageMode);
  @override
  late final GeneratedColumnWithTypeConverter<FitMode, String> fitMode =
      GeneratedColumn<String>(
        'fit_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FitMode>($ReaderSettingsTableTable.$converterfitMode);
  static const VerificationMeta _volumeKeysEnabledMeta = const VerificationMeta(
    'volumeKeysEnabled',
  );
  @override
  late final GeneratedColumn<bool> volumeKeysEnabled = GeneratedColumn<bool>(
    'volume_keys_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("volume_keys_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _bubbleZoomEnabledMeta = const VerificationMeta(
    'bubbleZoomEnabled',
  );
  @override
  late final GeneratedColumn<bool> bubbleZoomEnabled = GeneratedColumn<bool>(
    'bubble_zoom_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bubble_zoom_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BubbleZoomMode, String>
  bubbleZoomMode =
      GeneratedColumn<String>(
        'bubble_zoom_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BubbleZoomMode>(
        $ReaderSettingsTableTable.$converterbubbleZoomMode,
      );
  static const VerificationMeta _bubbleZoomSpeedMeta = const VerificationMeta(
    'bubbleZoomSpeed',
  );
  @override
  late final GeneratedColumn<double> bubbleZoomSpeed = GeneratedColumn<double>(
    'bubble_zoom_speed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    readingDirection,
    pageMode,
    fitMode,
    volumeKeysEnabled,
    bubbleZoomEnabled,
    bubbleZoomMode,
    bubbleZoomSpeed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reader_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReaderSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('volume_keys_enabled')) {
      context.handle(
        _volumeKeysEnabledMeta,
        volumeKeysEnabled.isAcceptableOrUnknown(
          data['volume_keys_enabled']!,
          _volumeKeysEnabledMeta,
        ),
      );
    }
    if (data.containsKey('bubble_zoom_enabled')) {
      context.handle(
        _bubbleZoomEnabledMeta,
        bubbleZoomEnabled.isAcceptableOrUnknown(
          data['bubble_zoom_enabled']!,
          _bubbleZoomEnabledMeta,
        ),
      );
    }
    if (data.containsKey('bubble_zoom_speed')) {
      context.handle(
        _bubbleZoomSpeedMeta,
        bubbleZoomSpeed.isAcceptableOrUnknown(
          data['bubble_zoom_speed']!,
          _bubbleZoomSpeedMeta,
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReaderSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReaderSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      readingDirection: $ReaderSettingsTableTable.$converterreadingDirection
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}reading_direction'],
            )!,
          ),
      pageMode: $ReaderSettingsTableTable.$converterpageMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}page_mode'],
        )!,
      ),
      fitMode: $ReaderSettingsTableTable.$converterfitMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fit_mode'],
        )!,
      ),
      volumeKeysEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}volume_keys_enabled'],
      )!,
      bubbleZoomEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bubble_zoom_enabled'],
      )!,
      bubbleZoomMode: $ReaderSettingsTableTable.$converterbubbleZoomMode
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}bubble_zoom_mode'],
            )!,
          ),
      bubbleZoomSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bubble_zoom_speed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReaderSettingsTableTable createAlias(String alias) {
    return $ReaderSettingsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReadingDirection, String, String>
  $converterreadingDirection = const EnumNameConverter<ReadingDirection>(
    ReadingDirection.values,
  );
  static JsonTypeConverter2<PageMode, String, String> $converterpageMode =
      const EnumNameConverter<PageMode>(PageMode.values);
  static JsonTypeConverter2<FitMode, String, String> $converterfitMode =
      const EnumNameConverter<FitMode>(FitMode.values);
  static JsonTypeConverter2<BubbleZoomMode, String, String>
  $converterbubbleZoomMode = const EnumNameConverter<BubbleZoomMode>(
    BubbleZoomMode.values,
  );
}

class ReaderSettingsRow extends DataClass
    implements Insertable<ReaderSettingsRow> {
  final int id;
  final ReadingDirection readingDirection;
  final PageMode pageMode;
  final FitMode fitMode;
  final bool volumeKeysEnabled;
  final bool bubbleZoomEnabled;
  final BubbleZoomMode bubbleZoomMode;
  final double bubbleZoomSpeed;
  final DateTime updatedAt;
  const ReaderSettingsRow({
    required this.id,
    required this.readingDirection,
    required this.pageMode,
    required this.fitMode,
    required this.volumeKeysEnabled,
    required this.bubbleZoomEnabled,
    required this.bubbleZoomMode,
    required this.bubbleZoomSpeed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['reading_direction'] = Variable<String>(
        $ReaderSettingsTableTable.$converterreadingDirection.toSql(
          readingDirection,
        ),
      );
    }
    {
      map['page_mode'] = Variable<String>(
        $ReaderSettingsTableTable.$converterpageMode.toSql(pageMode),
      );
    }
    {
      map['fit_mode'] = Variable<String>(
        $ReaderSettingsTableTable.$converterfitMode.toSql(fitMode),
      );
    }
    map['volume_keys_enabled'] = Variable<bool>(volumeKeysEnabled);
    map['bubble_zoom_enabled'] = Variable<bool>(bubbleZoomEnabled);
    {
      map['bubble_zoom_mode'] = Variable<String>(
        $ReaderSettingsTableTable.$converterbubbleZoomMode.toSql(
          bubbleZoomMode,
        ),
      );
    }
    map['bubble_zoom_speed'] = Variable<double>(bubbleZoomSpeed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReaderSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return ReaderSettingsTableCompanion(
      id: Value(id),
      readingDirection: Value(readingDirection),
      pageMode: Value(pageMode),
      fitMode: Value(fitMode),
      volumeKeysEnabled: Value(volumeKeysEnabled),
      bubbleZoomEnabled: Value(bubbleZoomEnabled),
      bubbleZoomMode: Value(bubbleZoomMode),
      bubbleZoomSpeed: Value(bubbleZoomSpeed),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReaderSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReaderSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      readingDirection: $ReaderSettingsTableTable.$converterreadingDirection
          .fromJson(serializer.fromJson<String>(json['readingDirection'])),
      pageMode: $ReaderSettingsTableTable.$converterpageMode.fromJson(
        serializer.fromJson<String>(json['pageMode']),
      ),
      fitMode: $ReaderSettingsTableTable.$converterfitMode.fromJson(
        serializer.fromJson<String>(json['fitMode']),
      ),
      volumeKeysEnabled: serializer.fromJson<bool>(json['volumeKeysEnabled']),
      bubbleZoomEnabled: serializer.fromJson<bool>(json['bubbleZoomEnabled']),
      bubbleZoomMode: $ReaderSettingsTableTable.$converterbubbleZoomMode
          .fromJson(serializer.fromJson<String>(json['bubbleZoomMode'])),
      bubbleZoomSpeed: serializer.fromJson<double>(json['bubbleZoomSpeed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'readingDirection': serializer.toJson<String>(
        $ReaderSettingsTableTable.$converterreadingDirection.toJson(
          readingDirection,
        ),
      ),
      'pageMode': serializer.toJson<String>(
        $ReaderSettingsTableTable.$converterpageMode.toJson(pageMode),
      ),
      'fitMode': serializer.toJson<String>(
        $ReaderSettingsTableTable.$converterfitMode.toJson(fitMode),
      ),
      'volumeKeysEnabled': serializer.toJson<bool>(volumeKeysEnabled),
      'bubbleZoomEnabled': serializer.toJson<bool>(bubbleZoomEnabled),
      'bubbleZoomMode': serializer.toJson<String>(
        $ReaderSettingsTableTable.$converterbubbleZoomMode.toJson(
          bubbleZoomMode,
        ),
      ),
      'bubbleZoomSpeed': serializer.toJson<double>(bubbleZoomSpeed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReaderSettingsRow copyWith({
    int? id,
    ReadingDirection? readingDirection,
    PageMode? pageMode,
    FitMode? fitMode,
    bool? volumeKeysEnabled,
    bool? bubbleZoomEnabled,
    BubbleZoomMode? bubbleZoomMode,
    double? bubbleZoomSpeed,
    DateTime? updatedAt,
  }) => ReaderSettingsRow(
    id: id ?? this.id,
    readingDirection: readingDirection ?? this.readingDirection,
    pageMode: pageMode ?? this.pageMode,
    fitMode: fitMode ?? this.fitMode,
    volumeKeysEnabled: volumeKeysEnabled ?? this.volumeKeysEnabled,
    bubbleZoomEnabled: bubbleZoomEnabled ?? this.bubbleZoomEnabled,
    bubbleZoomMode: bubbleZoomMode ?? this.bubbleZoomMode,
    bubbleZoomSpeed: bubbleZoomSpeed ?? this.bubbleZoomSpeed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReaderSettingsRow copyWithCompanion(ReaderSettingsTableCompanion data) {
    return ReaderSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      readingDirection: data.readingDirection.present
          ? data.readingDirection.value
          : this.readingDirection,
      pageMode: data.pageMode.present ? data.pageMode.value : this.pageMode,
      fitMode: data.fitMode.present ? data.fitMode.value : this.fitMode,
      volumeKeysEnabled: data.volumeKeysEnabled.present
          ? data.volumeKeysEnabled.value
          : this.volumeKeysEnabled,
      bubbleZoomEnabled: data.bubbleZoomEnabled.present
          ? data.bubbleZoomEnabled.value
          : this.bubbleZoomEnabled,
      bubbleZoomMode: data.bubbleZoomMode.present
          ? data.bubbleZoomMode.value
          : this.bubbleZoomMode,
      bubbleZoomSpeed: data.bubbleZoomSpeed.present
          ? data.bubbleZoomSpeed.value
          : this.bubbleZoomSpeed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReaderSettingsRow(')
          ..write('id: $id, ')
          ..write('readingDirection: $readingDirection, ')
          ..write('pageMode: $pageMode, ')
          ..write('fitMode: $fitMode, ')
          ..write('volumeKeysEnabled: $volumeKeysEnabled, ')
          ..write('bubbleZoomEnabled: $bubbleZoomEnabled, ')
          ..write('bubbleZoomMode: $bubbleZoomMode, ')
          ..write('bubbleZoomSpeed: $bubbleZoomSpeed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    readingDirection,
    pageMode,
    fitMode,
    volumeKeysEnabled,
    bubbleZoomEnabled,
    bubbleZoomMode,
    bubbleZoomSpeed,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReaderSettingsRow &&
          other.id == this.id &&
          other.readingDirection == this.readingDirection &&
          other.pageMode == this.pageMode &&
          other.fitMode == this.fitMode &&
          other.volumeKeysEnabled == this.volumeKeysEnabled &&
          other.bubbleZoomEnabled == this.bubbleZoomEnabled &&
          other.bubbleZoomMode == this.bubbleZoomMode &&
          other.bubbleZoomSpeed == this.bubbleZoomSpeed &&
          other.updatedAt == this.updatedAt);
}

class ReaderSettingsTableCompanion extends UpdateCompanion<ReaderSettingsRow> {
  final Value<int> id;
  final Value<ReadingDirection> readingDirection;
  final Value<PageMode> pageMode;
  final Value<FitMode> fitMode;
  final Value<bool> volumeKeysEnabled;
  final Value<bool> bubbleZoomEnabled;
  final Value<BubbleZoomMode> bubbleZoomMode;
  final Value<double> bubbleZoomSpeed;
  final Value<DateTime> updatedAt;
  const ReaderSettingsTableCompanion({
    this.id = const Value.absent(),
    this.readingDirection = const Value.absent(),
    this.pageMode = const Value.absent(),
    this.fitMode = const Value.absent(),
    this.volumeKeysEnabled = const Value.absent(),
    this.bubbleZoomEnabled = const Value.absent(),
    this.bubbleZoomMode = const Value.absent(),
    this.bubbleZoomSpeed = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReaderSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required ReadingDirection readingDirection,
    required PageMode pageMode,
    required FitMode fitMode,
    this.volumeKeysEnabled = const Value.absent(),
    this.bubbleZoomEnabled = const Value.absent(),
    required BubbleZoomMode bubbleZoomMode,
    this.bubbleZoomSpeed = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : readingDirection = Value(readingDirection),
       pageMode = Value(pageMode),
       fitMode = Value(fitMode),
       bubbleZoomMode = Value(bubbleZoomMode);
  static Insertable<ReaderSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? readingDirection,
    Expression<String>? pageMode,
    Expression<String>? fitMode,
    Expression<bool>? volumeKeysEnabled,
    Expression<bool>? bubbleZoomEnabled,
    Expression<String>? bubbleZoomMode,
    Expression<double>? bubbleZoomSpeed,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (readingDirection != null) 'reading_direction': readingDirection,
      if (pageMode != null) 'page_mode': pageMode,
      if (fitMode != null) 'fit_mode': fitMode,
      if (volumeKeysEnabled != null) 'volume_keys_enabled': volumeKeysEnabled,
      if (bubbleZoomEnabled != null) 'bubble_zoom_enabled': bubbleZoomEnabled,
      if (bubbleZoomMode != null) 'bubble_zoom_mode': bubbleZoomMode,
      if (bubbleZoomSpeed != null) 'bubble_zoom_speed': bubbleZoomSpeed,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReaderSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<ReadingDirection>? readingDirection,
    Value<PageMode>? pageMode,
    Value<FitMode>? fitMode,
    Value<bool>? volumeKeysEnabled,
    Value<bool>? bubbleZoomEnabled,
    Value<BubbleZoomMode>? bubbleZoomMode,
    Value<double>? bubbleZoomSpeed,
    Value<DateTime>? updatedAt,
  }) {
    return ReaderSettingsTableCompanion(
      id: id ?? this.id,
      readingDirection: readingDirection ?? this.readingDirection,
      pageMode: pageMode ?? this.pageMode,
      fitMode: fitMode ?? this.fitMode,
      volumeKeysEnabled: volumeKeysEnabled ?? this.volumeKeysEnabled,
      bubbleZoomEnabled: bubbleZoomEnabled ?? this.bubbleZoomEnabled,
      bubbleZoomMode: bubbleZoomMode ?? this.bubbleZoomMode,
      bubbleZoomSpeed: bubbleZoomSpeed ?? this.bubbleZoomSpeed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (readingDirection.present) {
      map['reading_direction'] = Variable<String>(
        $ReaderSettingsTableTable.$converterreadingDirection.toSql(
          readingDirection.value,
        ),
      );
    }
    if (pageMode.present) {
      map['page_mode'] = Variable<String>(
        $ReaderSettingsTableTable.$converterpageMode.toSql(pageMode.value),
      );
    }
    if (fitMode.present) {
      map['fit_mode'] = Variable<String>(
        $ReaderSettingsTableTable.$converterfitMode.toSql(fitMode.value),
      );
    }
    if (volumeKeysEnabled.present) {
      map['volume_keys_enabled'] = Variable<bool>(volumeKeysEnabled.value);
    }
    if (bubbleZoomEnabled.present) {
      map['bubble_zoom_enabled'] = Variable<bool>(bubbleZoomEnabled.value);
    }
    if (bubbleZoomMode.present) {
      map['bubble_zoom_mode'] = Variable<String>(
        $ReaderSettingsTableTable.$converterbubbleZoomMode.toSql(
          bubbleZoomMode.value,
        ),
      );
    }
    if (bubbleZoomSpeed.present) {
      map['bubble_zoom_speed'] = Variable<double>(bubbleZoomSpeed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReaderSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('readingDirection: $readingDirection, ')
          ..write('pageMode: $pageMode, ')
          ..write('fitMode: $fitMode, ')
          ..write('volumeKeysEnabled: $volumeKeysEnabled, ')
          ..write('bubbleZoomEnabled: $bubbleZoomEnabled, ')
          ..write('bubbleZoomMode: $bubbleZoomMode, ')
          ..write('bubbleZoomSpeed: $bubbleZoomSpeed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BubbleZoomCategoriesTable extends BubbleZoomCategories
    with TableInfo<$BubbleZoomCategoriesTable, BubbleZoomCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BubbleZoomCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _settingsIdMeta = const VerificationMeta(
    'settingsId',
  );
  @override
  late final GeneratedColumn<int> settingsId = GeneratedColumn<int>(
    'settings_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reader_settings (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BubbleCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BubbleCategory>(
        $BubbleZoomCategoriesTable.$convertercategory,
      );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, settingsId, category, isEnabled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bubble_zoom_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<BubbleZoomCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('settings_id')) {
      context.handle(
        _settingsIdMeta,
        settingsId.isAcceptableOrUnknown(data['settings_id']!, _settingsIdMeta),
      );
    } else if (isInserting) {
      context.missing(_settingsIdMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {settingsId, category},
  ];
  @override
  BubbleZoomCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BubbleZoomCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      settingsId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}settings_id'],
      )!,
      category: $BubbleZoomCategoriesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $BubbleZoomCategoriesTable createAlias(String alias) {
    return $BubbleZoomCategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BubbleCategory, String, String> $convertercategory =
      const EnumNameConverter<BubbleCategory>(BubbleCategory.values);
}

class BubbleZoomCategoryRow extends DataClass
    implements Insertable<BubbleZoomCategoryRow> {
  final int id;
  final int settingsId;
  final BubbleCategory category;
  final bool isEnabled;
  const BubbleZoomCategoryRow({
    required this.id,
    required this.settingsId,
    required this.category,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['settings_id'] = Variable<int>(settingsId);
    {
      map['category'] = Variable<String>(
        $BubbleZoomCategoriesTable.$convertercategory.toSql(category),
      );
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  BubbleZoomCategoriesCompanion toCompanion(bool nullToAbsent) {
    return BubbleZoomCategoriesCompanion(
      id: Value(id),
      settingsId: Value(settingsId),
      category: Value(category),
      isEnabled: Value(isEnabled),
    );
  }

  factory BubbleZoomCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BubbleZoomCategoryRow(
      id: serializer.fromJson<int>(json['id']),
      settingsId: serializer.fromJson<int>(json['settingsId']),
      category: $BubbleZoomCategoriesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'settingsId': serializer.toJson<int>(settingsId),
      'category': serializer.toJson<String>(
        $BubbleZoomCategoriesTable.$convertercategory.toJson(category),
      ),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  BubbleZoomCategoryRow copyWith({
    int? id,
    int? settingsId,
    BubbleCategory? category,
    bool? isEnabled,
  }) => BubbleZoomCategoryRow(
    id: id ?? this.id,
    settingsId: settingsId ?? this.settingsId,
    category: category ?? this.category,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  BubbleZoomCategoryRow copyWithCompanion(BubbleZoomCategoriesCompanion data) {
    return BubbleZoomCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      settingsId: data.settingsId.present
          ? data.settingsId.value
          : this.settingsId,
      category: data.category.present ? data.category.value : this.category,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BubbleZoomCategoryRow(')
          ..write('id: $id, ')
          ..write('settingsId: $settingsId, ')
          ..write('category: $category, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, settingsId, category, isEnabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BubbleZoomCategoryRow &&
          other.id == this.id &&
          other.settingsId == this.settingsId &&
          other.category == this.category &&
          other.isEnabled == this.isEnabled);
}

class BubbleZoomCategoriesCompanion
    extends UpdateCompanion<BubbleZoomCategoryRow> {
  final Value<int> id;
  final Value<int> settingsId;
  final Value<BubbleCategory> category;
  final Value<bool> isEnabled;
  const BubbleZoomCategoriesCompanion({
    this.id = const Value.absent(),
    this.settingsId = const Value.absent(),
    this.category = const Value.absent(),
    this.isEnabled = const Value.absent(),
  });
  BubbleZoomCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required int settingsId,
    required BubbleCategory category,
    this.isEnabled = const Value.absent(),
  }) : settingsId = Value(settingsId),
       category = Value(category);
  static Insertable<BubbleZoomCategoryRow> custom({
    Expression<int>? id,
    Expression<int>? settingsId,
    Expression<String>? category,
    Expression<bool>? isEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (settingsId != null) 'settings_id': settingsId,
      if (category != null) 'category': category,
      if (isEnabled != null) 'is_enabled': isEnabled,
    });
  }

  BubbleZoomCategoriesCompanion copyWith({
    Value<int>? id,
    Value<int>? settingsId,
    Value<BubbleCategory>? category,
    Value<bool>? isEnabled,
  }) {
    return BubbleZoomCategoriesCompanion(
      id: id ?? this.id,
      settingsId: settingsId ?? this.settingsId,
      category: category ?? this.category,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (settingsId.present) {
      map['settings_id'] = Variable<int>(settingsId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $BubbleZoomCategoriesTable.$convertercategory.toSql(category.value),
      );
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BubbleZoomCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('settingsId: $settingsId, ')
          ..write('category: $category, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }
}

class $ScanHistoryTable extends ScanHistory
    with TableInfo<$ScanHistoryTable, ScanHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScanHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _rootPathMeta = const VerificationMeta(
    'rootPath',
  );
  @override
  late final GeneratedColumn<String> rootPath = GeneratedColumn<String>(
    'root_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filesFoundMeta = const VerificationMeta(
    'filesFound',
  );
  @override
  late final GeneratedColumn<int> filesFound = GeneratedColumn<int>(
    'files_found',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _comicsAddedMeta = const VerificationMeta(
    'comicsAdded',
  );
  @override
  late final GeneratedColumn<int> comicsAdded = GeneratedColumn<int>(
    'comics_added',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorsCountMeta = const VerificationMeta(
    'errorsCount',
  );
  @override
  late final GeneratedColumn<int> errorsCount = GeneratedColumn<int>(
    'errors_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProcessStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProcessStatus>($ScanHistoryTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rootPath,
    startedAt,
    finishedAt,
    filesFound,
    comicsAdded,
    errorsCount,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scan_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScanHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('root_path')) {
      context.handle(
        _rootPathMeta,
        rootPath.isAcceptableOrUnknown(data['root_path']!, _rootPathMeta),
      );
    } else if (isInserting) {
      context.missing(_rootPathMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('files_found')) {
      context.handle(
        _filesFoundMeta,
        filesFound.isAcceptableOrUnknown(data['files_found']!, _filesFoundMeta),
      );
    }
    if (data.containsKey('comics_added')) {
      context.handle(
        _comicsAddedMeta,
        comicsAdded.isAcceptableOrUnknown(
          data['comics_added']!,
          _comicsAddedMeta,
        ),
      );
    }
    if (data.containsKey('errors_count')) {
      context.handle(
        _errorsCountMeta,
        errorsCount.isAcceptableOrUnknown(
          data['errors_count']!,
          _errorsCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScanHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScanHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      rootPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_path'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      filesFound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}files_found'],
      )!,
      comicsAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comics_added'],
      )!,
      errorsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}errors_count'],
      )!,
      status: $ScanHistoryTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $ScanHistoryTable createAlias(String alias) {
    return $ScanHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProcessStatus, String, String> $converterstatus =
      const EnumNameConverter<ProcessStatus>(ProcessStatus.values);
}

class ScanHistoryRow extends DataClass implements Insertable<ScanHistoryRow> {
  final int id;
  final String rootPath;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int filesFound;
  final int comicsAdded;
  final int errorsCount;
  final ProcessStatus status;
  const ScanHistoryRow({
    required this.id,
    required this.rootPath,
    required this.startedAt,
    this.finishedAt,
    required this.filesFound,
    required this.comicsAdded,
    required this.errorsCount,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['root_path'] = Variable<String>(rootPath);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['files_found'] = Variable<int>(filesFound);
    map['comics_added'] = Variable<int>(comicsAdded);
    map['errors_count'] = Variable<int>(errorsCount);
    {
      map['status'] = Variable<String>(
        $ScanHistoryTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  ScanHistoryCompanion toCompanion(bool nullToAbsent) {
    return ScanHistoryCompanion(
      id: Value(id),
      rootPath: Value(rootPath),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      filesFound: Value(filesFound),
      comicsAdded: Value(comicsAdded),
      errorsCount: Value(errorsCount),
      status: Value(status),
    );
  }

  factory ScanHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScanHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      rootPath: serializer.fromJson<String>(json['rootPath']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      filesFound: serializer.fromJson<int>(json['filesFound']),
      comicsAdded: serializer.fromJson<int>(json['comicsAdded']),
      errorsCount: serializer.fromJson<int>(json['errorsCount']),
      status: $ScanHistoryTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rootPath': serializer.toJson<String>(rootPath),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'filesFound': serializer.toJson<int>(filesFound),
      'comicsAdded': serializer.toJson<int>(comicsAdded),
      'errorsCount': serializer.toJson<int>(errorsCount),
      'status': serializer.toJson<String>(
        $ScanHistoryTable.$converterstatus.toJson(status),
      ),
    };
  }

  ScanHistoryRow copyWith({
    int? id,
    String? rootPath,
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    int? filesFound,
    int? comicsAdded,
    int? errorsCount,
    ProcessStatus? status,
  }) => ScanHistoryRow(
    id: id ?? this.id,
    rootPath: rootPath ?? this.rootPath,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    filesFound: filesFound ?? this.filesFound,
    comicsAdded: comicsAdded ?? this.comicsAdded,
    errorsCount: errorsCount ?? this.errorsCount,
    status: status ?? this.status,
  );
  ScanHistoryRow copyWithCompanion(ScanHistoryCompanion data) {
    return ScanHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      rootPath: data.rootPath.present ? data.rootPath.value : this.rootPath,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      filesFound: data.filesFound.present
          ? data.filesFound.value
          : this.filesFound,
      comicsAdded: data.comicsAdded.present
          ? data.comicsAdded.value
          : this.comicsAdded,
      errorsCount: data.errorsCount.present
          ? data.errorsCount.value
          : this.errorsCount,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryRow(')
          ..write('id: $id, ')
          ..write('rootPath: $rootPath, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('filesFound: $filesFound, ')
          ..write('comicsAdded: $comicsAdded, ')
          ..write('errorsCount: $errorsCount, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    rootPath,
    startedAt,
    finishedAt,
    filesFound,
    comicsAdded,
    errorsCount,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScanHistoryRow &&
          other.id == this.id &&
          other.rootPath == this.rootPath &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.filesFound == this.filesFound &&
          other.comicsAdded == this.comicsAdded &&
          other.errorsCount == this.errorsCount &&
          other.status == this.status);
}

class ScanHistoryCompanion extends UpdateCompanion<ScanHistoryRow> {
  final Value<int> id;
  final Value<String> rootPath;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int> filesFound;
  final Value<int> comicsAdded;
  final Value<int> errorsCount;
  final Value<ProcessStatus> status;
  const ScanHistoryCompanion({
    this.id = const Value.absent(),
    this.rootPath = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.filesFound = const Value.absent(),
    this.comicsAdded = const Value.absent(),
    this.errorsCount = const Value.absent(),
    this.status = const Value.absent(),
  });
  ScanHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String rootPath,
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.filesFound = const Value.absent(),
    this.comicsAdded = const Value.absent(),
    this.errorsCount = const Value.absent(),
    required ProcessStatus status,
  }) : rootPath = Value(rootPath),
       status = Value(status);
  static Insertable<ScanHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? rootPath,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? filesFound,
    Expression<int>? comicsAdded,
    Expression<int>? errorsCount,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rootPath != null) 'root_path': rootPath,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (filesFound != null) 'files_found': filesFound,
      if (comicsAdded != null) 'comics_added': comicsAdded,
      if (errorsCount != null) 'errors_count': errorsCount,
      if (status != null) 'status': status,
    });
  }

  ScanHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? rootPath,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<int>? filesFound,
    Value<int>? comicsAdded,
    Value<int>? errorsCount,
    Value<ProcessStatus>? status,
  }) {
    return ScanHistoryCompanion(
      id: id ?? this.id,
      rootPath: rootPath ?? this.rootPath,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      filesFound: filesFound ?? this.filesFound,
      comicsAdded: comicsAdded ?? this.comicsAdded,
      errorsCount: errorsCount ?? this.errorsCount,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rootPath.present) {
      map['root_path'] = Variable<String>(rootPath.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (filesFound.present) {
      map['files_found'] = Variable<int>(filesFound.value);
    }
    if (comicsAdded.present) {
      map['comics_added'] = Variable<int>(comicsAdded.value);
    }
    if (errorsCount.present) {
      map['errors_count'] = Variable<int>(errorsCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ScanHistoryTable.$converterstatus.toSql(status.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryCompanion(')
          ..write('id: $id, ')
          ..write('rootPath: $rootPath, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('filesFound: $filesFound, ')
          ..write('comicsAdded: $comicsAdded, ')
          ..write('errorsCount: $errorsCount, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $BackupHistoryTable extends BackupHistory
    with TableInfo<$BackupHistoryTable, BackupHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BackupHistoryTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<BackupOperation, String>
  operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<BackupOperation>($BackupHistoryTable.$converteroperation);
  static const VerificationMeta _destinationMeta = const VerificationMeta(
    'destination',
  );
  @override
  late final GeneratedColumn<String> destination = GeneratedColumn<String>(
    'destination',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProcessStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProcessStatus>($BackupHistoryTable.$converterstatus);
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operation,
    destination,
    filePath,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backup_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<BackupHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('destination')) {
      context.handle(
        _destinationMeta,
        destination.isAcceptableOrUnknown(
          data['destination']!,
          _destinationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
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
  BackupHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      operation: $BackupHistoryTable.$converteroperation.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}operation'],
        )!,
      ),
      destination: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      status: $BackupHistoryTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BackupHistoryTable createAlias(String alias) {
    return $BackupHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BackupOperation, String, String>
  $converteroperation = const EnumNameConverter<BackupOperation>(
    BackupOperation.values,
  );
  static JsonTypeConverter2<ProcessStatus, String, String> $converterstatus =
      const EnumNameConverter<ProcessStatus>(ProcessStatus.values);
}

class BackupHistoryRow extends DataClass
    implements Insertable<BackupHistoryRow> {
  final int id;
  final BackupOperation operation;
  final String destination;
  final String? filePath;
  final ProcessStatus status;
  final DateTime createdAt;
  const BackupHistoryRow({
    required this.id,
    required this.operation,
    required this.destination,
    this.filePath,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['operation'] = Variable<String>(
        $BackupHistoryTable.$converteroperation.toSql(operation),
      );
    }
    map['destination'] = Variable<String>(destination);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    {
      map['status'] = Variable<String>(
        $BackupHistoryTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BackupHistoryCompanion toCompanion(bool nullToAbsent) {
    return BackupHistoryCompanion(
      id: Value(id),
      operation: Value(operation),
      destination: Value(destination),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory BackupHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      operation: $BackupHistoryTable.$converteroperation.fromJson(
        serializer.fromJson<String>(json['operation']),
      ),
      destination: serializer.fromJson<String>(json['destination']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      status: $BackupHistoryTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'operation': serializer.toJson<String>(
        $BackupHistoryTable.$converteroperation.toJson(operation),
      ),
      'destination': serializer.toJson<String>(destination),
      'filePath': serializer.toJson<String?>(filePath),
      'status': serializer.toJson<String>(
        $BackupHistoryTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BackupHistoryRow copyWith({
    int? id,
    BackupOperation? operation,
    String? destination,
    Value<String?> filePath = const Value.absent(),
    ProcessStatus? status,
    DateTime? createdAt,
  }) => BackupHistoryRow(
    id: id ?? this.id,
    operation: operation ?? this.operation,
    destination: destination ?? this.destination,
    filePath: filePath.present ? filePath.value : this.filePath,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  BackupHistoryRow copyWithCompanion(BackupHistoryCompanion data) {
    return BackupHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      operation: data.operation.present ? data.operation.value : this.operation,
      destination: data.destination.present
          ? data.destination.value
          : this.destination,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupHistoryRow(')
          ..write('id: $id, ')
          ..write('operation: $operation, ')
          ..write('destination: $destination, ')
          ..write('filePath: $filePath, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, operation, destination, filePath, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupHistoryRow &&
          other.id == this.id &&
          other.operation == this.operation &&
          other.destination == this.destination &&
          other.filePath == this.filePath &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class BackupHistoryCompanion extends UpdateCompanion<BackupHistoryRow> {
  final Value<int> id;
  final Value<BackupOperation> operation;
  final Value<String> destination;
  final Value<String?> filePath;
  final Value<ProcessStatus> status;
  final Value<DateTime> createdAt;
  const BackupHistoryCompanion({
    this.id = const Value.absent(),
    this.operation = const Value.absent(),
    this.destination = const Value.absent(),
    this.filePath = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BackupHistoryCompanion.insert({
    this.id = const Value.absent(),
    required BackupOperation operation,
    required String destination,
    this.filePath = const Value.absent(),
    required ProcessStatus status,
    this.createdAt = const Value.absent(),
  }) : operation = Value(operation),
       destination = Value(destination),
       status = Value(status);
  static Insertable<BackupHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? operation,
    Expression<String>? destination,
    Expression<String>? filePath,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operation != null) 'operation': operation,
      if (destination != null) 'destination': destination,
      if (filePath != null) 'file_path': filePath,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BackupHistoryCompanion copyWith({
    Value<int>? id,
    Value<BackupOperation>? operation,
    Value<String>? destination,
    Value<String?>? filePath,
    Value<ProcessStatus>? status,
    Value<DateTime>? createdAt,
  }) {
    return BackupHistoryCompanion(
      id: id ?? this.id,
      operation: operation ?? this.operation,
      destination: destination ?? this.destination,
      filePath: filePath ?? this.filePath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(
        $BackupHistoryTable.$converteroperation.toSql(operation.value),
      );
    }
    if (destination.present) {
      map['destination'] = Variable<String>(destination.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $BackupHistoryTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackupHistoryCompanion(')
          ..write('id: $id, ')
          ..write('operation: $operation, ')
          ..write('destination: $destination, ')
          ..write('filePath: $filePath, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferenceRow> instance, {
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
  AppPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferenceRow(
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
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreferenceRow extends DataClass
    implements Insertable<AppPreferenceRow> {
  final String key;
  final String value;
  const AppPreferenceRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory AppPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferenceRow(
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

  AppPreferenceRow copyWith({String? key, String? value}) =>
      AppPreferenceRow(key: key ?? this.key, value: value ?? this.value);
  AppPreferenceRow copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreferenceRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceRow(')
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
      (other is AppPreferenceRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreferenceRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppPreferenceRow> custom({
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

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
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
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountTable extends Account with TableInfo<$AccountTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _googleSubMeta = const VerificationMeta(
    'googleSub',
  );
  @override
  late final GeneratedColumn<String> googleSub = GeneratedColumn<String>(
    'google_sub',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scopesMeta = const VerificationMeta('scopes');
  @override
  late final GeneratedColumn<String> scopes = GeneratedColumn<String>(
    'scopes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _syncEnabledMeta = const VerificationMeta(
    'syncEnabled',
  );
  @override
  late final GeneratedColumn<bool> syncEnabled = GeneratedColumn<bool>(
    'sync_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _connectedAtMeta = const VerificationMeta(
    'connectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> connectedAt = GeneratedColumn<DateTime>(
    'connected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    googleSub,
    email,
    displayName,
    scopes,
    syncEnabled,
    connectedAt,
    lastSyncAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('google_sub')) {
      context.handle(
        _googleSubMeta,
        googleSub.isAcceptableOrUnknown(data['google_sub']!, _googleSubMeta),
      );
    } else if (isInserting) {
      context.missing(_googleSubMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('scopes')) {
      context.handle(
        _scopesMeta,
        scopes.isAcceptableOrUnknown(data['scopes']!, _scopesMeta),
      );
    }
    if (data.containsKey('sync_enabled')) {
      context.handle(
        _syncEnabledMeta,
        syncEnabled.isAcceptableOrUnknown(
          data['sync_enabled']!,
          _syncEnabledMeta,
        ),
      );
    }
    if (data.containsKey('connected_at')) {
      context.handle(
        _connectedAtMeta,
        connectedAt.isAcceptableOrUnknown(
          data['connected_at']!,
          _connectedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      googleSub: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}google_sub'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      scopes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scopes'],
      )!,
      syncEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_enabled'],
      )!,
      connectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}connected_at'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
    );
  }

  @override
  $AccountTable createAlias(String alias) {
    return $AccountTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final int id;
  final String googleSub;
  final String email;
  final String? displayName;
  final String scopes;
  final bool syncEnabled;
  final DateTime connectedAt;
  final DateTime? lastSyncAt;
  const AccountRow({
    required this.id,
    required this.googleSub,
    required this.email,
    this.displayName,
    required this.scopes,
    required this.syncEnabled,
    required this.connectedAt,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['google_sub'] = Variable<String>(googleSub);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['scopes'] = Variable<String>(scopes);
    map['sync_enabled'] = Variable<bool>(syncEnabled);
    map['connected_at'] = Variable<DateTime>(connectedAt);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    return map;
  }

  AccountCompanion toCompanion(bool nullToAbsent) {
    return AccountCompanion(
      id: Value(id),
      googleSub: Value(googleSub),
      email: Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      scopes: Value(scopes),
      syncEnabled: Value(syncEnabled),
      connectedAt: Value(connectedAt),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<int>(json['id']),
      googleSub: serializer.fromJson<String>(json['googleSub']),
      email: serializer.fromJson<String>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      scopes: serializer.fromJson<String>(json['scopes']),
      syncEnabled: serializer.fromJson<bool>(json['syncEnabled']),
      connectedAt: serializer.fromJson<DateTime>(json['connectedAt']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'googleSub': serializer.toJson<String>(googleSub),
      'email': serializer.toJson<String>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'scopes': serializer.toJson<String>(scopes),
      'syncEnabled': serializer.toJson<bool>(syncEnabled),
      'connectedAt': serializer.toJson<DateTime>(connectedAt),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
    };
  }

  AccountRow copyWith({
    int? id,
    String? googleSub,
    String? email,
    Value<String?> displayName = const Value.absent(),
    String? scopes,
    bool? syncEnabled,
    DateTime? connectedAt,
    Value<DateTime?> lastSyncAt = const Value.absent(),
  }) => AccountRow(
    id: id ?? this.id,
    googleSub: googleSub ?? this.googleSub,
    email: email ?? this.email,
    displayName: displayName.present ? displayName.value : this.displayName,
    scopes: scopes ?? this.scopes,
    syncEnabled: syncEnabled ?? this.syncEnabled,
    connectedAt: connectedAt ?? this.connectedAt,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  AccountRow copyWithCompanion(AccountCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      googleSub: data.googleSub.present ? data.googleSub.value : this.googleSub,
      email: data.email.present ? data.email.value : this.email,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      scopes: data.scopes.present ? data.scopes.value : this.scopes,
      syncEnabled: data.syncEnabled.present
          ? data.syncEnabled.value
          : this.syncEnabled,
      connectedAt: data.connectedAt.present
          ? data.connectedAt.value
          : this.connectedAt,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('googleSub: $googleSub, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('scopes: $scopes, ')
          ..write('syncEnabled: $syncEnabled, ')
          ..write('connectedAt: $connectedAt, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    googleSub,
    email,
    displayName,
    scopes,
    syncEnabled,
    connectedAt,
    lastSyncAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.googleSub == this.googleSub &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.scopes == this.scopes &&
          other.syncEnabled == this.syncEnabled &&
          other.connectedAt == this.connectedAt &&
          other.lastSyncAt == this.lastSyncAt);
}

class AccountCompanion extends UpdateCompanion<AccountRow> {
  final Value<int> id;
  final Value<String> googleSub;
  final Value<String> email;
  final Value<String?> displayName;
  final Value<String> scopes;
  final Value<bool> syncEnabled;
  final Value<DateTime> connectedAt;
  final Value<DateTime?> lastSyncAt;
  const AccountCompanion({
    this.id = const Value.absent(),
    this.googleSub = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.scopes = const Value.absent(),
    this.syncEnabled = const Value.absent(),
    this.connectedAt = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
  });
  AccountCompanion.insert({
    this.id = const Value.absent(),
    required String googleSub,
    required String email,
    this.displayName = const Value.absent(),
    this.scopes = const Value.absent(),
    this.syncEnabled = const Value.absent(),
    this.connectedAt = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
  }) : googleSub = Value(googleSub),
       email = Value(email);
  static Insertable<AccountRow> custom({
    Expression<int>? id,
    Expression<String>? googleSub,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? scopes,
    Expression<bool>? syncEnabled,
    Expression<DateTime>? connectedAt,
    Expression<DateTime>? lastSyncAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (googleSub != null) 'google_sub': googleSub,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (scopes != null) 'scopes': scopes,
      if (syncEnabled != null) 'sync_enabled': syncEnabled,
      if (connectedAt != null) 'connected_at': connectedAt,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
    });
  }

  AccountCompanion copyWith({
    Value<int>? id,
    Value<String>? googleSub,
    Value<String>? email,
    Value<String?>? displayName,
    Value<String>? scopes,
    Value<bool>? syncEnabled,
    Value<DateTime>? connectedAt,
    Value<DateTime?>? lastSyncAt,
  }) {
    return AccountCompanion(
      id: id ?? this.id,
      googleSub: googleSub ?? this.googleSub,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      scopes: scopes ?? this.scopes,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      connectedAt: connectedAt ?? this.connectedAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (googleSub.present) {
      map['google_sub'] = Variable<String>(googleSub.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (scopes.present) {
      map['scopes'] = Variable<String>(scopes.value);
    }
    if (syncEnabled.present) {
      map['sync_enabled'] = Variable<bool>(syncEnabled.value);
    }
    if (connectedAt.present) {
      map['connected_at'] = Variable<DateTime>(connectedAt.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountCompanion(')
          ..write('id: $id, ')
          ..write('googleSub: $googleSub, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('scopes: $scopes, ')
          ..write('syncEnabled: $syncEnabled, ')
          ..write('connectedAt: $connectedAt, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }
}

class $DriveLinksTable extends DriveLinks
    with TableInfo<$DriveLinksTable, DriveLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DriveLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<int> comicId = GeneratedColumn<int>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _driveFileIdMeta = const VerificationMeta(
    'driveFileId',
  );
  @override
  late final GeneratedColumn<String> driveFileId = GeneratedColumn<String>(
    'drive_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _md5ChecksumMeta = const VerificationMeta(
    'md5Checksum',
  );
  @override
  late final GeneratedColumn<String> md5Checksum = GeneratedColumn<String>(
    'md5_checksum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedTimeMeta = const VerificationMeta(
    'modifiedTime',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedTime = GeneratedColumn<DateTime>(
    'modified_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    comicId,
    driveFileId,
    md5Checksum,
    modifiedTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drive_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<DriveLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    }
    if (data.containsKey('drive_file_id')) {
      context.handle(
        _driveFileIdMeta,
        driveFileId.isAcceptableOrUnknown(
          data['drive_file_id']!,
          _driveFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_driveFileIdMeta);
    }
    if (data.containsKey('md5_checksum')) {
      context.handle(
        _md5ChecksumMeta,
        md5Checksum.isAcceptableOrUnknown(
          data['md5_checksum']!,
          _md5ChecksumMeta,
        ),
      );
    }
    if (data.containsKey('modified_time')) {
      context.handle(
        _modifiedTimeMeta,
        modifiedTime.isAcceptableOrUnknown(
          data['modified_time']!,
          _modifiedTimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comicId};
  @override
  DriveLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriveLinkRow(
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comic_id'],
      )!,
      driveFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drive_file_id'],
      )!,
      md5Checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}md5_checksum'],
      ),
      modifiedTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_time'],
      ),
    );
  }

  @override
  $DriveLinksTable createAlias(String alias) {
    return $DriveLinksTable(attachedDatabase, alias);
  }
}

class DriveLinkRow extends DataClass implements Insertable<DriveLinkRow> {
  final int comicId;
  final String driveFileId;
  final String? md5Checksum;
  final DateTime? modifiedTime;
  const DriveLinkRow({
    required this.comicId,
    required this.driveFileId,
    this.md5Checksum,
    this.modifiedTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comic_id'] = Variable<int>(comicId);
    map['drive_file_id'] = Variable<String>(driveFileId);
    if (!nullToAbsent || md5Checksum != null) {
      map['md5_checksum'] = Variable<String>(md5Checksum);
    }
    if (!nullToAbsent || modifiedTime != null) {
      map['modified_time'] = Variable<DateTime>(modifiedTime);
    }
    return map;
  }

  DriveLinksCompanion toCompanion(bool nullToAbsent) {
    return DriveLinksCompanion(
      comicId: Value(comicId),
      driveFileId: Value(driveFileId),
      md5Checksum: md5Checksum == null && nullToAbsent
          ? const Value.absent()
          : Value(md5Checksum),
      modifiedTime: modifiedTime == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedTime),
    );
  }

  factory DriveLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriveLinkRow(
      comicId: serializer.fromJson<int>(json['comicId']),
      driveFileId: serializer.fromJson<String>(json['driveFileId']),
      md5Checksum: serializer.fromJson<String?>(json['md5Checksum']),
      modifiedTime: serializer.fromJson<DateTime?>(json['modifiedTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comicId': serializer.toJson<int>(comicId),
      'driveFileId': serializer.toJson<String>(driveFileId),
      'md5Checksum': serializer.toJson<String?>(md5Checksum),
      'modifiedTime': serializer.toJson<DateTime?>(modifiedTime),
    };
  }

  DriveLinkRow copyWith({
    int? comicId,
    String? driveFileId,
    Value<String?> md5Checksum = const Value.absent(),
    Value<DateTime?> modifiedTime = const Value.absent(),
  }) => DriveLinkRow(
    comicId: comicId ?? this.comicId,
    driveFileId: driveFileId ?? this.driveFileId,
    md5Checksum: md5Checksum.present ? md5Checksum.value : this.md5Checksum,
    modifiedTime: modifiedTime.present ? modifiedTime.value : this.modifiedTime,
  );
  DriveLinkRow copyWithCompanion(DriveLinksCompanion data) {
    return DriveLinkRow(
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      driveFileId: data.driveFileId.present
          ? data.driveFileId.value
          : this.driveFileId,
      md5Checksum: data.md5Checksum.present
          ? data.md5Checksum.value
          : this.md5Checksum,
      modifiedTime: data.modifiedTime.present
          ? data.modifiedTime.value
          : this.modifiedTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriveLinkRow(')
          ..write('comicId: $comicId, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('md5Checksum: $md5Checksum, ')
          ..write('modifiedTime: $modifiedTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(comicId, driveFileId, md5Checksum, modifiedTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriveLinkRow &&
          other.comicId == this.comicId &&
          other.driveFileId == this.driveFileId &&
          other.md5Checksum == this.md5Checksum &&
          other.modifiedTime == this.modifiedTime);
}

class DriveLinksCompanion extends UpdateCompanion<DriveLinkRow> {
  final Value<int> comicId;
  final Value<String> driveFileId;
  final Value<String?> md5Checksum;
  final Value<DateTime?> modifiedTime;
  const DriveLinksCompanion({
    this.comicId = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.md5Checksum = const Value.absent(),
    this.modifiedTime = const Value.absent(),
  });
  DriveLinksCompanion.insert({
    this.comicId = const Value.absent(),
    required String driveFileId,
    this.md5Checksum = const Value.absent(),
    this.modifiedTime = const Value.absent(),
  }) : driveFileId = Value(driveFileId);
  static Insertable<DriveLinkRow> custom({
    Expression<int>? comicId,
    Expression<String>? driveFileId,
    Expression<String>? md5Checksum,
    Expression<DateTime>? modifiedTime,
  }) {
    return RawValuesInsertable({
      if (comicId != null) 'comic_id': comicId,
      if (driveFileId != null) 'drive_file_id': driveFileId,
      if (md5Checksum != null) 'md5_checksum': md5Checksum,
      if (modifiedTime != null) 'modified_time': modifiedTime,
    });
  }

  DriveLinksCompanion copyWith({
    Value<int>? comicId,
    Value<String>? driveFileId,
    Value<String?>? md5Checksum,
    Value<DateTime?>? modifiedTime,
  }) {
    return DriveLinksCompanion(
      comicId: comicId ?? this.comicId,
      driveFileId: driveFileId ?? this.driveFileId,
      md5Checksum: md5Checksum ?? this.md5Checksum,
      modifiedTime: modifiedTime ?? this.modifiedTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comicId.present) {
      map['comic_id'] = Variable<int>(comicId.value);
    }
    if (driveFileId.present) {
      map['drive_file_id'] = Variable<String>(driveFileId.value);
    }
    if (md5Checksum.present) {
      map['md5_checksum'] = Variable<String>(md5Checksum.value);
    }
    if (modifiedTime.present) {
      map['modified_time'] = Variable<DateTime>(modifiedTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DriveLinksCompanion(')
          ..write('comicId: $comicId, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('md5Checksum: $md5Checksum, ')
          ..write('modifiedTime: $modifiedTime')
          ..write(')'))
        .toString();
  }
}

class $SyncTombstonesTable extends SyncTombstones
    with TableInfo<$SyncTombstonesTable, SyncTombstoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncTombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [syncId, kind, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncTombstoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  SyncTombstoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncTombstoneRow(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
    );
  }

  @override
  $SyncTombstonesTable createAlias(String alias) {
    return $SyncTombstonesTable(attachedDatabase, alias);
  }
}

class SyncTombstoneRow extends DataClass
    implements Insertable<SyncTombstoneRow> {
  final String syncId;
  final String kind;
  final DateTime deletedAt;
  const SyncTombstoneRow({
    required this.syncId,
    required this.kind,
    required this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['kind'] = Variable<String>(kind);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    return map;
  }

  SyncTombstonesCompanion toCompanion(bool nullToAbsent) {
    return SyncTombstonesCompanion(
      syncId: Value(syncId),
      kind: Value(kind),
      deletedAt: Value(deletedAt),
    );
  }

  factory SyncTombstoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncTombstoneRow(
      syncId: serializer.fromJson<String>(json['syncId']),
      kind: serializer.fromJson<String>(json['kind']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'kind': serializer.toJson<String>(kind),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  SyncTombstoneRow copyWith({
    String? syncId,
    String? kind,
    DateTime? deletedAt,
  }) => SyncTombstoneRow(
    syncId: syncId ?? this.syncId,
    kind: kind ?? this.kind,
    deletedAt: deletedAt ?? this.deletedAt,
  );
  SyncTombstoneRow copyWithCompanion(SyncTombstonesCompanion data) {
    return SyncTombstoneRow(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      kind: data.kind.present ? data.kind.value : this.kind,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstoneRow(')
          ..write('syncId: $syncId, ')
          ..write('kind: $kind, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(syncId, kind, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncTombstoneRow &&
          other.syncId == this.syncId &&
          other.kind == this.kind &&
          other.deletedAt == this.deletedAt);
}

class SyncTombstonesCompanion extends UpdateCompanion<SyncTombstoneRow> {
  final Value<String> syncId;
  final Value<String> kind;
  final Value<DateTime> deletedAt;
  final Value<int> rowid;
  const SyncTombstonesCompanion({
    this.syncId = const Value.absent(),
    this.kind = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncTombstonesCompanion.insert({
    required String syncId,
    required String kind,
    required DateTime deletedAt,
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       kind = Value(kind),
       deletedAt = Value(deletedAt);
  static Insertable<SyncTombstoneRow> custom({
    Expression<String>? syncId,
    Expression<String>? kind,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (kind != null) 'kind': kind,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncTombstonesCompanion copyWith({
    Value<String>? syncId,
    Value<String>? kind,
    Value<DateTime>? deletedAt,
    Value<int>? rowid,
  }) {
    return SyncTombstonesCompanion(
      syncId: syncId ?? this.syncId,
      kind: kind ?? this.kind,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstonesCompanion(')
          ..write('syncId: $syncId, ')
          ..write('kind: $kind, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LibraryFoldersTable libraryFolders = $LibraryFoldersTable(this);
  late final $SeriesTableTable seriesTable = $SeriesTableTable(this);
  late final $ComicsTable comics = $ComicsTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $CollectionComicsTable collectionComics = $CollectionComicsTable(
    this,
  );
  late final $ReadingProgressTableTable readingProgressTable =
      $ReadingProgressTableTable(this);
  late final $ReadingStateHistoryTable readingStateHistory =
      $ReadingStateHistoryTable(this);
  late final $PageViewStatesTable pageViewStates = $PageViewStatesTable(this);
  late final $ReadingHistoryTable readingHistory = $ReadingHistoryTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $CropsTable crops = $CropsTable(this);
  late final $ReaderSettingsTableTable readerSettingsTable =
      $ReaderSettingsTableTable(this);
  late final $BubbleZoomCategoriesTable bubbleZoomCategories =
      $BubbleZoomCategoriesTable(this);
  late final $ScanHistoryTable scanHistory = $ScanHistoryTable(this);
  late final $BackupHistoryTable backupHistory = $BackupHistoryTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $AccountTable account = $AccountTable(this);
  late final $DriveLinksTable driveLinks = $DriveLinksTable(this);
  late final $SyncTombstonesTable syncTombstones = $SyncTombstonesTable(this);
  late final Index comicsTitleIdx = Index(
    'comics_title_idx',
    'CREATE INDEX comics_title_idx ON comics (title)',
  );
  late final Index comicsFingerprintIdx = Index(
    'comics_fingerprint_idx',
    'CREATE INDEX comics_fingerprint_idx ON comics (fingerprint)',
  );
  late final Index comicsCreatedAtIdx = Index(
    'comics_created_at_idx',
    'CREATE INDEX comics_created_at_idx ON comics (created_at)',
  );
  late final Index stateHistoryComicIdx = Index(
    'state_history_comic_idx',
    'CREATE INDEX state_history_comic_idx ON reading_state_history (comic_id, saved_at)',
  );
  late final Index readingHistoryOpenedIdx = Index(
    'reading_history_opened_idx',
    'CREATE INDEX reading_history_opened_idx ON reading_history (opened_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    libraryFolders,
    seriesTable,
    comics,
    collections,
    collectionComics,
    readingProgressTable,
    readingStateHistory,
    pageViewStates,
    readingHistory,
    bookmarks,
    crops,
    readerSettingsTable,
    bubbleZoomCategories,
    scanHistory,
    backupHistory,
    appPreferences,
    account,
    driveLinks,
    syncTombstones,
    comicsTitleIdx,
    comicsFingerprintIdx,
    comicsCreatedAtIdx,
    stateHistoryComicIdx,
    readingHistoryOpenedIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'series',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('comics', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('comics', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'collections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('collection_comics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('collection_comics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_state_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('page_view_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bookmarks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('crops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reader_settings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bubble_zoom_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('drive_links', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LibraryFoldersTableCreateCompanionBuilder =
    LibraryFoldersCompanion Function({
      Value<int> id,
      required String path,
      Value<bool> recursive,
      Value<DateTime> createdAt,
      Value<DateTime?> lastScannedAt,
    });
typedef $$LibraryFoldersTableUpdateCompanionBuilder =
    LibraryFoldersCompanion Function({
      Value<int> id,
      Value<String> path,
      Value<bool> recursive,
      Value<DateTime> createdAt,
      Value<DateTime?> lastScannedAt,
    });

final class $$LibraryFoldersTableReferences
    extends
        BaseReferences<_$AppDatabase, $LibraryFoldersTable, LibraryFolderRow> {
  $$LibraryFoldersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ComicsTable, List<ComicRow>> _comicsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.comics,
    aliasName: 'library_folders__id__comics__library_folder_id',
  );

  $$ComicsTableProcessedTableManager get comicsRefs {
    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.libraryFolderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comicsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibraryFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryFoldersTable> {
  $$LibraryFoldersTableFilterComposer({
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

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recursive => $composableBuilder(
    column: $table.recursive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> comicsRefs(
    Expression<bool> Function($$ComicsTableFilterComposer f) f,
  ) {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.libraryFolderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryFoldersTable> {
  $$LibraryFoldersTableOrderingComposer({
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

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recursive => $composableBuilder(
    column: $table.recursive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryFoldersTable> {
  $$LibraryFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<bool> get recursive =>
      $composableBuilder(column: $table.recursive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => column,
  );

  Expression<T> comicsRefs<T extends Object>(
    Expression<T> Function($$ComicsTableAnnotationComposer a) f,
  ) {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.libraryFolderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryFoldersTable,
          LibraryFolderRow,
          $$LibraryFoldersTableFilterComposer,
          $$LibraryFoldersTableOrderingComposer,
          $$LibraryFoldersTableAnnotationComposer,
          $$LibraryFoldersTableCreateCompanionBuilder,
          $$LibraryFoldersTableUpdateCompanionBuilder,
          (LibraryFolderRow, $$LibraryFoldersTableReferences),
          LibraryFolderRow,
          PrefetchHooks Function({bool comicsRefs})
        > {
  $$LibraryFoldersTableTableManager(
    _$AppDatabase db,
    $LibraryFoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<bool> recursive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
              }) => LibraryFoldersCompanion(
                id: id,
                path: path,
                recursive: recursive,
                createdAt: createdAt,
                lastScannedAt: lastScannedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                Value<bool> recursive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
              }) => LibraryFoldersCompanion.insert(
                id: id,
                path: path,
                recursive: recursive,
                createdAt: createdAt,
                lastScannedAt: lastScannedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryFoldersTable, LibraryFolderRow>(table),
                  $$LibraryFoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (comicsRefs) db.comics],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (comicsRefs)
                    await $_getPrefetchedDataByColumns<
                      LibraryFolderRow,
                      $LibraryFoldersTable,
                      ComicRow,
                      $ComicsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LibraryFoldersTableReferences
                          ._comicsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LibraryFoldersTableReferences(
                            db,
                            table,
                            p0,
                          ).comicsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'library_folder_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LibraryFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryFoldersTable,
      LibraryFolderRow,
      $$LibraryFoldersTableFilterComposer,
      $$LibraryFoldersTableOrderingComposer,
      $$LibraryFoldersTableAnnotationComposer,
      $$LibraryFoldersTableCreateCompanionBuilder,
      $$LibraryFoldersTableUpdateCompanionBuilder,
      (LibraryFolderRow, $$LibraryFoldersTableReferences),
      LibraryFolderRow,
      PrefetchHooks Function({bool comicsRefs})
    >;
typedef $$SeriesTableTableCreateCompanionBuilder =
    SeriesTableCompanion Function({
      Value<int> id,
      Value<String?> syncId,
      required String name,
      Value<String?> description,
    });
typedef $$SeriesTableTableUpdateCompanionBuilder =
    SeriesTableCompanion Function({
      Value<int> id,
      Value<String?> syncId,
      Value<String> name,
      Value<String?> description,
    });

final class $$SeriesTableTableReferences
    extends BaseReferences<_$AppDatabase, $SeriesTableTable, SeriesRow> {
  $$SeriesTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComicsTable, List<ComicRow>> _comicsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.comics,
    aliasName: 'series__id__comics__series_id',
  );

  $$ComicsTableProcessedTableManager get comicsRefs {
    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.seriesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comicsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SeriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $SeriesTableTable> {
  $$SeriesTableTableFilterComposer({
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

  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> comicsRefs(
    Expression<bool> Function($$ComicsTableFilterComposer f) f,
  ) {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SeriesTableTable> {
  $$SeriesTableTableOrderingComposer({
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

  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeriesTableTable> {
  $$SeriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  Expression<T> comicsRefs<T extends Object>(
    Expression<T> Function($$ComicsTableAnnotationComposer a) f,
  ) {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeriesTableTable,
          SeriesRow,
          $$SeriesTableTableFilterComposer,
          $$SeriesTableTableOrderingComposer,
          $$SeriesTableTableAnnotationComposer,
          $$SeriesTableTableCreateCompanionBuilder,
          $$SeriesTableTableUpdateCompanionBuilder,
          (SeriesRow, $$SeriesTableTableReferences),
          SeriesRow,
          PrefetchHooks Function({bool comicsRefs})
        > {
  $$SeriesTableTableTableManager(_$AppDatabase db, $SeriesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => SeriesTableCompanion(
                id: id,
                syncId: syncId,
                name: name,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
              }) => SeriesTableCompanion.insert(
                id: id,
                syncId: syncId,
                name: name,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeriesTableTable, SeriesRow>(table),
                  $$SeriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (comicsRefs) db.comics],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (comicsRefs)
                    await $_getPrefetchedDataByColumns<
                      SeriesRow,
                      $SeriesTableTable,
                      ComicRow,
                      $ComicsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SeriesTableTableReferences
                          ._comicsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SeriesTableTableReferences(
                            db,
                            table,
                            p0,
                          ).comicsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'series_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SeriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeriesTableTable,
      SeriesRow,
      $$SeriesTableTableFilterComposer,
      $$SeriesTableTableOrderingComposer,
      $$SeriesTableTableAnnotationComposer,
      $$SeriesTableTableCreateCompanionBuilder,
      $$SeriesTableTableUpdateCompanionBuilder,
      (SeriesRow, $$SeriesTableTableReferences),
      SeriesRow,
      PrefetchHooks Function({bool comicsRefs})
    >;
typedef $$ComicsTableCreateCompanionBuilder = ComicsCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  required String title,
  Value<String?> originalTitle,
  Value<String?> description,
  Value<String?> coverPath,
  required SourceType sourceType,
  required String sourcePath,
  required String sourceIdentifier,
  Value<String?> fingerprint,
  Value<int?> seriesId,
  Value<double?> seriesNumber,
  Value<int?> libraryFolderId,
  Value<String?> author,
  Value<String?> artist,
  Value<String?> publisher,
  Value<String?> genre,
  Value<int> pageCount,
  Value<bool> isFavorite,
  Value<bool> isReadLater,
  Value<bool> isAvailable,
  Value<bool> isCompleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ComicsTableUpdateCompanionBuilder = ComicsCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  Value<String> title,
  Value<String?> originalTitle,
  Value<String?> description,
  Value<String?> coverPath,
  Value<SourceType> sourceType,
  Value<String> sourcePath,
  Value<String> sourceIdentifier,
  Value<String?> fingerprint,
  Value<int?> seriesId,
  Value<double?> seriesNumber,
  Value<int?> libraryFolderId,
  Value<String?> author,
  Value<String?> artist,
  Value<String?> publisher,
  Value<String?> genre,
  Value<int> pageCount,
  Value<bool> isFavorite,
  Value<bool> isReadLater,
  Value<bool> isAvailable,
  Value<bool> isCompleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ComicsTableReferences
    extends BaseReferences<_$AppDatabase, $ComicsTable, ComicRow> {
  $$ComicsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SeriesTableTable _seriesIdTable(_$AppDatabase db) =>
      db.seriesTable.createAlias('comics__series_id__series__id');

  $$SeriesTableTableProcessedTableManager? get seriesId {
    final $_column = $_itemColumn<int>('series_id');
    if ($_column == null) return null;
    final manager = $$SeriesTableTableTableManager(
      $_db,
      $_db.seriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seriesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LibraryFoldersTable _libraryFolderIdTable(_$AppDatabase db) => db
      .libraryFolders
      .createAlias('comics__library_folder_id__library_folders__id');

  $$LibraryFoldersTableProcessedTableManager? get libraryFolderId {
    final $_column = $_itemColumn<int>('library_folder_id');
    if ($_column == null) return null;
    final manager = $$LibraryFoldersTableTableManager(
      $_db,
      $_db.libraryFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryFolderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CollectionComicsTable, List<CollectionComicRow>>
  _collectionComicsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.collectionComics,
    aliasName: 'comics__id__collection_comics__comic_id',
  );

  $$CollectionComicsTableProcessedTableManager get collectionComicsRefs {
    final manager = $$CollectionComicsTableTableManager(
      $_db,
      $_db.collectionComics,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _collectionComicsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReadingProgressTableTable,
    List<ReadingProgressRow>
  >
  _readingProgressTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.readingProgressTable,
        aliasName: 'comics__id__reading_progress__comic_id',
      );

  $$ReadingProgressTableTableProcessedTableManager
  get readingProgressTableRefs {
    final manager = $$ReadingProgressTableTableTableManager(
      $_db,
      $_db.readingProgressTable,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingProgressTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReadingStateHistoryTable,
    List<ReadingStateHistoryRow>
  >
  _readingStateHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.readingStateHistory,
        aliasName: 'comics__id__reading_state_history__comic_id',
      );

  $$ReadingStateHistoryTableProcessedTableManager get readingStateHistoryRefs {
    final manager = $$ReadingStateHistoryTableTableManager(
      $_db,
      $_db.readingStateHistory,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingStateHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PageViewStatesTable, List<PageViewStateRow>>
  _pageViewStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pageViewStates,
    aliasName: 'comics__id__page_view_states__comic_id',
  );

  $$PageViewStatesTableProcessedTableManager get pageViewStatesRefs {
    final manager = $$PageViewStatesTableTableManager(
      $_db,
      $_db.pageViewStates,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pageViewStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingHistoryTable, List<ReadingHistoryRow>>
  _readingHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.readingHistory,
    aliasName: 'comics__id__reading_history__comic_id',
  );

  $$ReadingHistoryTableProcessedTableManager get readingHistoryRefs {
    final manager = $$ReadingHistoryTableTableManager(
      $_db,
      $_db.readingHistory,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_readingHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookmarksTable, List<BookmarkRow>>
  _bookmarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: 'comics__id__bookmarks__comic_id',
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager(
      $_db,
      $_db.bookmarks,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CropsTable, List<CropRow>> _cropsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.crops,
    aliasName: 'comics__id__crops__comic_id',
  );

  $$CropsTableProcessedTableManager get cropsRefs {
    final manager = $$CropsTableTableManager(
      $_db,
      $_db.crops,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cropsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DriveLinksTable, List<DriveLinkRow>>
  _driveLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.driveLinks,
    aliasName: 'comics__id__drive_links__comic_id',
  );

  $$DriveLinksTableProcessedTableManager get driveLinksRefs {
    final manager = $$DriveLinksTableTableManager(
      $_db,
      $_db.driveLinks,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_driveLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComicsTableFilterComposer
    extends Composer<_$AppDatabase, $ComicsTable> {
  $$ComicsTableFilterComposer({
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

  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SourceType, SourceType, String>
  get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceIdentifier => $composableBuilder(
    column: $table.sourceIdentifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get seriesNumber => $composableBuilder(
    column: $table.seriesNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReadLater => $composableBuilder(
    column: $table.isReadLater,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SeriesTableTableFilterComposer get seriesId {
    final $$SeriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableFilterComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableFilterComposer get libraryFolderId {
    final $$LibraryFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryFolderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableFilterComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> collectionComicsRefs(
    Expression<bool> Function($$CollectionComicsTableFilterComposer f) f,
  ) {
    final $$CollectionComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionComics,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionComicsTableFilterComposer(
            $db: $db,
            $table: $db.collectionComics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressTableRefs(
    Expression<bool> Function($$ReadingProgressTableTableFilterComposer f) f,
  ) {
    final $$ReadingProgressTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgressTable,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableTableFilterComposer(
            $db: $db,
            $table: $db.readingProgressTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingStateHistoryRefs(
    Expression<bool> Function($$ReadingStateHistoryTableFilterComposer f) f,
  ) {
    final $$ReadingStateHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingStateHistory,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingStateHistoryTableFilterComposer(
            $db: $db,
            $table: $db.readingStateHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pageViewStatesRefs(
    Expression<bool> Function($$PageViewStatesTableFilterComposer f) f,
  ) {
    final $$PageViewStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pageViewStates,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PageViewStatesTableFilterComposer(
            $db: $db,
            $table: $db.pageViewStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingHistoryRefs(
    Expression<bool> Function($$ReadingHistoryTableFilterComposer f) f,
  ) {
    final $$ReadingHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingHistory,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingHistoryTableFilterComposer(
            $db: $db,
            $table: $db.readingHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cropsRefs(
    Expression<bool> Function($$CropsTableFilterComposer f) f,
  ) {
    final $$CropsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.crops,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CropsTableFilterComposer(
            $db: $db,
            $table: $db.crops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> driveLinksRefs(
    Expression<bool> Function($$DriveLinksTableFilterComposer f) f,
  ) {
    final $$DriveLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.driveLinks,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriveLinksTableFilterComposer(
            $db: $db,
            $table: $db.driveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComicsTableOrderingComposer
    extends Composer<_$AppDatabase, $ComicsTable> {
  $$ComicsTableOrderingComposer({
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

  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceIdentifier => $composableBuilder(
    column: $table.sourceIdentifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get seriesNumber => $composableBuilder(
    column: $table.seriesNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReadLater => $composableBuilder(
    column: $table.isReadLater,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SeriesTableTableOrderingComposer get seriesId {
    final $$SeriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableOrderingComposer get libraryFolderId {
    final $$LibraryFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryFolderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComicsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComicsTable> {
  $$ComicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SourceType, String> get sourceType =>
      $composableBuilder(
        column: $table.sourceType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceIdentifier => $composableBuilder(
    column: $table.sourceIdentifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<double> get seriesNumber => $composableBuilder(
    column: $table.seriesNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReadLater => $composableBuilder(
    column: $table.isReadLater,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SeriesTableTableAnnotationComposer get seriesId {
    final $$SeriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryFoldersTableAnnotationComposer get libraryFolderId {
    final $$LibraryFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryFolderId,
      referencedTable: $db.libraryFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> collectionComicsRefs<T extends Object>(
    Expression<T> Function($$CollectionComicsTableAnnotationComposer a) f,
  ) {
    final $$CollectionComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionComics,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.collectionComics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressTableRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressTableTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.readingProgressTable,
          getReferencedColumn: (t) => t.comicId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReadingProgressTableTableAnnotationComposer(
                $db: $db,
                $table: $db.readingProgressTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> readingStateHistoryRefs<T extends Object>(
    Expression<T> Function($$ReadingStateHistoryTableAnnotationComposer a) f,
  ) {
    final $$ReadingStateHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.readingStateHistory,
          getReferencedColumn: (t) => t.comicId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReadingStateHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.readingStateHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pageViewStatesRefs<T extends Object>(
    Expression<T> Function($$PageViewStatesTableAnnotationComposer a) f,
  ) {
    final $$PageViewStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pageViewStates,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PageViewStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.pageViewStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingHistoryRefs<T extends Object>(
    Expression<T> Function($$ReadingHistoryTableAnnotationComposer a) f,
  ) {
    final $$ReadingHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingHistory,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.readingHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cropsRefs<T extends Object>(
    Expression<T> Function($$CropsTableAnnotationComposer a) f,
  ) {
    final $$CropsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.crops,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CropsTableAnnotationComposer(
            $db: $db,
            $table: $db.crops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> driveLinksRefs<T extends Object>(
    Expression<T> Function($$DriveLinksTableAnnotationComposer a) f,
  ) {
    final $$DriveLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.driveLinks,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriveLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.driveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComicsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComicsTable,
          ComicRow,
          $$ComicsTableFilterComposer,
          $$ComicsTableOrderingComposer,
          $$ComicsTableAnnotationComposer,
          $$ComicsTableCreateCompanionBuilder,
          $$ComicsTableUpdateCompanionBuilder,
          (ComicRow, $$ComicsTableReferences),
          ComicRow,
          PrefetchHooks Function({
            bool seriesId,
            bool libraryFolderId,
            bool collectionComicsRefs,
            bool readingProgressTableRefs,
            bool readingStateHistoryRefs,
            bool pageViewStatesRefs,
            bool readingHistoryRefs,
            bool bookmarksRefs,
            bool cropsRefs,
            bool driveLinksRefs,
          })
        > {
  $$ComicsTableTableManager(_$AppDatabase db, $ComicsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> originalTitle = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<SourceType> sourceType = const Value.absent(),
                Value<String> sourcePath = const Value.absent(),
                Value<String> sourceIdentifier = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<int?> seriesId = const Value.absent(),
                Value<double?> seriesNumber = const Value.absent(),
                Value<int?> libraryFolderId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isReadLater = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ComicsCompanion(
                id: id,
                syncId: syncId,
                title: title,
                originalTitle: originalTitle,
                description: description,
                coverPath: coverPath,
                sourceType: sourceType,
                sourcePath: sourcePath,
                sourceIdentifier: sourceIdentifier,
                fingerprint: fingerprint,
                seriesId: seriesId,
                seriesNumber: seriesNumber,
                libraryFolderId: libraryFolderId,
                author: author,
                artist: artist,
                publisher: publisher,
                genre: genre,
                pageCount: pageCount,
                isFavorite: isFavorite,
                isReadLater: isReadLater,
                isAvailable: isAvailable,
                isCompleted: isCompleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                required String title,
                Value<String?> originalTitle = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                required SourceType sourceType,
                required String sourcePath,
                required String sourceIdentifier,
                Value<String?> fingerprint = const Value.absent(),
                Value<int?> seriesId = const Value.absent(),
                Value<double?> seriesNumber = const Value.absent(),
                Value<int?> libraryFolderId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isReadLater = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ComicsCompanion.insert(
                id: id,
                syncId: syncId,
                title: title,
                originalTitle: originalTitle,
                description: description,
                coverPath: coverPath,
                sourceType: sourceType,
                sourcePath: sourcePath,
                sourceIdentifier: sourceIdentifier,
                fingerprint: fingerprint,
                seriesId: seriesId,
                seriesNumber: seriesNumber,
                libraryFolderId: libraryFolderId,
                author: author,
                artist: artist,
                publisher: publisher,
                genre: genre,
                pageCount: pageCount,
                isFavorite: isFavorite,
                isReadLater: isReadLater,
                isAvailable: isAvailable,
                isCompleted: isCompleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComicsTable, ComicRow>(table),
                  $$ComicsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                seriesId = false,
                libraryFolderId = false,
                collectionComicsRefs = false,
                readingProgressTableRefs = false,
                readingStateHistoryRefs = false,
                pageViewStatesRefs = false,
                readingHistoryRefs = false,
                bookmarksRefs = false,
                cropsRefs = false,
                driveLinksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (collectionComicsRefs) db.collectionComics,
                    if (readingProgressTableRefs) db.readingProgressTable,
                    if (readingStateHistoryRefs) db.readingStateHistory,
                    if (pageViewStatesRefs) db.pageViewStates,
                    if (readingHistoryRefs) db.readingHistory,
                    if (bookmarksRefs) db.bookmarks,
                    if (cropsRefs) db.crops,
                    if (driveLinksRefs) db.driveLinks,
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
                        if (seriesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.seriesId,
                            referencedTable: $$ComicsTableReferences
                                ._seriesIdTable(db),
                            referencedColumn: $$ComicsTableReferences
                                ._seriesIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (libraryFolderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libraryFolderId,
                            referencedTable: $$ComicsTableReferences
                                ._libraryFolderIdTable(db),
                            referencedColumn: $$ComicsTableReferences
                                ._libraryFolderIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (collectionComicsRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          CollectionComicRow,
                          $CollectionComicsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._collectionComicsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).collectionComicsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (readingProgressTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          ReadingProgressRow,
                          $ReadingProgressTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._readingProgressTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (readingStateHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          ReadingStateHistoryRow,
                          $ReadingStateHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._readingStateHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingStateHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (pageViewStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          PageViewStateRow,
                          $PageViewStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._pageViewStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).pageViewStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (readingHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          ReadingHistoryRow,
                          $ReadingHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._readingHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (bookmarksRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          BookmarkRow,
                          $BookmarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._bookmarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (cropsRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          CropRow,
                          $CropsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._cropsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(db, table, p0).cropsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                      if (driveLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          ComicRow,
                          $ComicsTable,
                          DriveLinkRow,
                          $DriveLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._driveLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).driveLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comic_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComicsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComicsTable,
      ComicRow,
      $$ComicsTableFilterComposer,
      $$ComicsTableOrderingComposer,
      $$ComicsTableAnnotationComposer,
      $$ComicsTableCreateCompanionBuilder,
      $$ComicsTableUpdateCompanionBuilder,
      (ComicRow, $$ComicsTableReferences),
      ComicRow,
      PrefetchHooks Function({
        bool seriesId,
        bool libraryFolderId,
        bool collectionComicsRefs,
        bool readingProgressTableRefs,
        bool readingStateHistoryRefs,
        bool pageViewStatesRefs,
        bool readingHistoryRefs,
        bool bookmarksRefs,
        bool cropsRefs,
        bool driveLinksRefs,
      })
    >;
typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<String?> syncId,
      Value<DateTime?> updatedAt,
      required String name,
      Value<String?> description,
      Value<DateTime> createdAt,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<String?> syncId,
      Value<DateTime?> updatedAt,
      Value<String> name,
      Value<String?> description,
      Value<DateTime> createdAt,
    });

final class $$CollectionsTableReferences
    extends BaseReferences<_$AppDatabase, $CollectionsTable, CollectionRow> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CollectionComicsTable, List<CollectionComicRow>>
  _collectionComicsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.collectionComics,
    aliasName: 'collections__id__collection_comics__collection_id',
  );

  $$CollectionComicsTableProcessedTableManager get collectionComicsRefs {
    final manager = $$CollectionComicsTableTableManager(
      $_db,
      $_db.collectionComics,
    ).filter((f) => f.collectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _collectionComicsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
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

  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> collectionComicsRefs(
    Expression<bool> Function($$CollectionComicsTableFilterComposer f) f,
  ) {
    final $$CollectionComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionComics,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionComicsTableFilterComposer(
            $db: $db,
            $table: $db.collectionComics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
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

  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> collectionComicsRefs<T extends Object>(
    Expression<T> Function($$CollectionComicsTableAnnotationComposer a) f,
  ) {
    final $$CollectionComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionComics,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.collectionComics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionsTable,
          CollectionRow,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (CollectionRow, $$CollectionsTableReferences),
          CollectionRow,
          PrefetchHooks Function({bool collectionComicsRefs})
        > {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CollectionsCompanion(
                id: id,
                syncId: syncId,
                updatedAt: updatedAt,
                name: name,
                description: description,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CollectionsCompanion.insert(
                id: id,
                syncId: syncId,
                updatedAt: updatedAt,
                name: name,
                description: description,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CollectionsTable, CollectionRow>(table),
                  $$CollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({collectionComicsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (collectionComicsRefs) db.collectionComics,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (collectionComicsRefs)
                    await $_getPrefetchedDataByColumns<
                      CollectionRow,
                      $CollectionsTable,
                      CollectionComicRow,
                      $CollectionComicsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CollectionsTableReferences
                          ._collectionComicsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CollectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).collectionComicsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'collection_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionsTable,
      CollectionRow,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (CollectionRow, $$CollectionsTableReferences),
      CollectionRow,
      PrefetchHooks Function({bool collectionComicsRefs})
    >;
typedef $$CollectionComicsTableCreateCompanionBuilder =
    CollectionComicsCompanion Function({
      required int collectionId,
      required int comicId,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$CollectionComicsTableUpdateCompanionBuilder =
    CollectionComicsCompanion Function({
      Value<int> collectionId,
      Value<int> comicId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$CollectionComicsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CollectionComicsTable,
          CollectionComicRow
        > {
  $$CollectionComicsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CollectionsTable _collectionIdTable(_$AppDatabase db) => db
      .collections
      .createAlias('collection_comics__collection_id__collections__id');

  $$CollectionsTableProcessedTableManager get collectionId {
    final $_column = $_itemColumn<int>('collection_id')!;

    final manager = $$CollectionsTableTableManager(
      $_db,
      $_db.collections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_collectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('collection_comics__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CollectionComicsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionComicsTable> {
  $$CollectionComicsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$CollectionsTableFilterComposer get collectionId {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableFilterComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionComicsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionComicsTable> {
  $$CollectionComicsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$CollectionsTableOrderingComposer get collectionId {
    final $$CollectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableOrderingComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionComicsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionComicsTable> {
  $$CollectionComicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$CollectionsTableAnnotationComposer get collectionId {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionComicsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionComicsTable,
          CollectionComicRow,
          $$CollectionComicsTableFilterComposer,
          $$CollectionComicsTableOrderingComposer,
          $$CollectionComicsTableAnnotationComposer,
          $$CollectionComicsTableCreateCompanionBuilder,
          $$CollectionComicsTableUpdateCompanionBuilder,
          (CollectionComicRow, $$CollectionComicsTableReferences),
          CollectionComicRow,
          PrefetchHooks Function({bool collectionId, bool comicId})
        > {
  $$CollectionComicsTableTableManager(
    _$AppDatabase db,
    $CollectionComicsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionComicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionComicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionComicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> collectionId = const Value.absent(),
                Value<int> comicId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectionComicsCompanion(
                collectionId: collectionId,
                comicId: comicId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int collectionId,
                required int comicId,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectionComicsCompanion.insert(
                collectionId: collectionId,
                comicId: comicId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CollectionComicsTable, CollectionComicRow>(
                    table,
                  ),
                  $$CollectionComicsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({collectionId = false, comicId = false}) {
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
                    if (collectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.collectionId,
                        referencedTable: $$CollectionComicsTableReferences
                            ._collectionIdTable(db),
                        referencedColumn: $$CollectionComicsTableReferences
                            ._collectionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$CollectionComicsTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$CollectionComicsTableReferences
                            ._comicIdTable(db)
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

typedef $$CollectionComicsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionComicsTable,
      CollectionComicRow,
      $$CollectionComicsTableFilterComposer,
      $$CollectionComicsTableOrderingComposer,
      $$CollectionComicsTableAnnotationComposer,
      $$CollectionComicsTableCreateCompanionBuilder,
      $$CollectionComicsTableUpdateCompanionBuilder,
      (CollectionComicRow, $$CollectionComicsTableReferences),
      CollectionComicRow,
      PrefetchHooks Function({bool collectionId, bool comicId})
    >;
typedef $$ReadingProgressTableTableCreateCompanionBuilder =
    ReadingProgressTableCompanion Function({
      Value<int> id,
      required int comicId,
      Value<int> currentPage,
      Value<int> highestPage,
      Value<double> progressPercent,
      Value<double> zoomScale,
      Value<double> panX,
      Value<double> panY,
      Value<DateTime?> lastReadAt,
      Value<DateTime> updatedAt,
    });
typedef $$ReadingProgressTableTableUpdateCompanionBuilder =
    ReadingProgressTableCompanion Function({
      Value<int> id,
      Value<int> comicId,
      Value<int> currentPage,
      Value<int> highestPage,
      Value<double> progressPercent,
      Value<double> zoomScale,
      Value<double> panX,
      Value<double> panY,
      Value<DateTime?> lastReadAt,
      Value<DateTime> updatedAt,
    });

final class $$ReadingProgressTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReadingProgressTableTable,
          ReadingProgressRow
        > {
  $$ReadingProgressTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('reading_progress__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressTableTable> {
  $$ReadingProgressTableTableFilterComposer({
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

  ColumnFilters<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highestPage => $composableBuilder(
    column: $table.highestPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progressPercent => $composableBuilder(
    column: $table.progressPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zoomScale => $composableBuilder(
    column: $table.zoomScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get panX => $composableBuilder(
    column: $table.panX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get panY => $composableBuilder(
    column: $table.panY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressTableTable> {
  $$ReadingProgressTableTableOrderingComposer({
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

  ColumnOrderings<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highestPage => $composableBuilder(
    column: $table.highestPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progressPercent => $composableBuilder(
    column: $table.progressPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zoomScale => $composableBuilder(
    column: $table.zoomScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get panX => $composableBuilder(
    column: $table.panX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get panY => $composableBuilder(
    column: $table.panY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressTableTable> {
  $$ReadingProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get highestPage => $composableBuilder(
    column: $table.highestPage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progressPercent => $composableBuilder(
    column: $table.progressPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get zoomScale =>
      $composableBuilder(column: $table.zoomScale, builder: (column) => column);

  GeneratedColumn<double> get panX =>
      $composableBuilder(column: $table.panX, builder: (column) => column);

  GeneratedColumn<double> get panY =>
      $composableBuilder(column: $table.panY, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingProgressTableTable,
          ReadingProgressRow,
          $$ReadingProgressTableTableFilterComposer,
          $$ReadingProgressTableTableOrderingComposer,
          $$ReadingProgressTableTableAnnotationComposer,
          $$ReadingProgressTableTableCreateCompanionBuilder,
          $$ReadingProgressTableTableUpdateCompanionBuilder,
          (ReadingProgressRow, $$ReadingProgressTableTableReferences),
          ReadingProgressRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$ReadingProgressTableTableTableManager(
    _$AppDatabase db,
    $ReadingProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> comicId = const Value.absent(),
                Value<int> currentPage = const Value.absent(),
                Value<int> highestPage = const Value.absent(),
                Value<double> progressPercent = const Value.absent(),
                Value<double> zoomScale = const Value.absent(),
                Value<double> panX = const Value.absent(),
                Value<double> panY = const Value.absent(),
                Value<DateTime?> lastReadAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReadingProgressTableCompanion(
                id: id,
                comicId: comicId,
                currentPage: currentPage,
                highestPage: highestPage,
                progressPercent: progressPercent,
                zoomScale: zoomScale,
                panX: panX,
                panY: panY,
                lastReadAt: lastReadAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int comicId,
                Value<int> currentPage = const Value.absent(),
                Value<int> highestPage = const Value.absent(),
                Value<double> progressPercent = const Value.absent(),
                Value<double> zoomScale = const Value.absent(),
                Value<double> panX = const Value.absent(),
                Value<double> panY = const Value.absent(),
                Value<DateTime?> lastReadAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReadingProgressTableCompanion.insert(
                id: id,
                comicId: comicId,
                currentPage: currentPage,
                highestPage: highestPage,
                progressPercent: progressPercent,
                zoomScale: zoomScale,
                panX: panX,
                panY: panY,
                lastReadAt: lastReadAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingProgressTableTable, ReadingProgressRow>(
                    table,
                  ),
                  $$ReadingProgressTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$ReadingProgressTableTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$ReadingProgressTableTableReferences
                            ._comicIdTable(db)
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

typedef $$ReadingProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingProgressTableTable,
      ReadingProgressRow,
      $$ReadingProgressTableTableFilterComposer,
      $$ReadingProgressTableTableOrderingComposer,
      $$ReadingProgressTableTableAnnotationComposer,
      $$ReadingProgressTableTableCreateCompanionBuilder,
      $$ReadingProgressTableTableUpdateCompanionBuilder,
      (ReadingProgressRow, $$ReadingProgressTableTableReferences),
      ReadingProgressRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$ReadingStateHistoryTableCreateCompanionBuilder =
    ReadingStateHistoryCompanion Function({
      Value<int> id,
      required int comicId,
      required int page,
      Value<double> zoomScale,
      Value<double> panX,
      Value<double> panY,
      Value<DateTime> savedAt,
      Value<bool> isValid,
    });
typedef $$ReadingStateHistoryTableUpdateCompanionBuilder =
    ReadingStateHistoryCompanion Function({
      Value<int> id,
      Value<int> comicId,
      Value<int> page,
      Value<double> zoomScale,
      Value<double> panX,
      Value<double> panY,
      Value<DateTime> savedAt,
      Value<bool> isValid,
    });

final class $$ReadingStateHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReadingStateHistoryTable,
          ReadingStateHistoryRow
        > {
  $$ReadingStateHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('reading_state_history__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingStateHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingStateHistoryTable> {
  $$ReadingStateHistoryTableFilterComposer({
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

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zoomScale => $composableBuilder(
    column: $table.zoomScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get panX => $composableBuilder(
    column: $table.panX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get panY => $composableBuilder(
    column: $table.panY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isValid => $composableBuilder(
    column: $table.isValid,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStateHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingStateHistoryTable> {
  $$ReadingStateHistoryTableOrderingComposer({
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

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zoomScale => $composableBuilder(
    column: $table.zoomScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get panX => $composableBuilder(
    column: $table.panX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get panY => $composableBuilder(
    column: $table.panY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isValid => $composableBuilder(
    column: $table.isValid,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStateHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingStateHistoryTable> {
  $$ReadingStateHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<double> get zoomScale =>
      $composableBuilder(column: $table.zoomScale, builder: (column) => column);

  GeneratedColumn<double> get panX =>
      $composableBuilder(column: $table.panX, builder: (column) => column);

  GeneratedColumn<double> get panY =>
      $composableBuilder(column: $table.panY, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<bool> get isValid =>
      $composableBuilder(column: $table.isValid, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStateHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingStateHistoryTable,
          ReadingStateHistoryRow,
          $$ReadingStateHistoryTableFilterComposer,
          $$ReadingStateHistoryTableOrderingComposer,
          $$ReadingStateHistoryTableAnnotationComposer,
          $$ReadingStateHistoryTableCreateCompanionBuilder,
          $$ReadingStateHistoryTableUpdateCompanionBuilder,
          (ReadingStateHistoryRow, $$ReadingStateHistoryTableReferences),
          ReadingStateHistoryRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$ReadingStateHistoryTableTableManager(
    _$AppDatabase db,
    $ReadingStateHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingStateHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingStateHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReadingStateHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> comicId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<double> zoomScale = const Value.absent(),
                Value<double> panX = const Value.absent(),
                Value<double> panY = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<bool> isValid = const Value.absent(),
              }) => ReadingStateHistoryCompanion(
                id: id,
                comicId: comicId,
                page: page,
                zoomScale: zoomScale,
                panX: panX,
                panY: panY,
                savedAt: savedAt,
                isValid: isValid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int comicId,
                required int page,
                Value<double> zoomScale = const Value.absent(),
                Value<double> panX = const Value.absent(),
                Value<double> panY = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<bool> isValid = const Value.absent(),
              }) => ReadingStateHistoryCompanion.insert(
                id: id,
                comicId: comicId,
                page: page,
                zoomScale: zoomScale,
                panX: panX,
                panY: panY,
                savedAt: savedAt,
                isValid: isValid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReadingStateHistoryTable,
                    ReadingStateHistoryRow
                  >(table),
                  $$ReadingStateHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$ReadingStateHistoryTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$ReadingStateHistoryTableReferences
                            ._comicIdTable(db)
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

typedef $$ReadingStateHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingStateHistoryTable,
      ReadingStateHistoryRow,
      $$ReadingStateHistoryTableFilterComposer,
      $$ReadingStateHistoryTableOrderingComposer,
      $$ReadingStateHistoryTableAnnotationComposer,
      $$ReadingStateHistoryTableCreateCompanionBuilder,
      $$ReadingStateHistoryTableUpdateCompanionBuilder,
      (ReadingStateHistoryRow, $$ReadingStateHistoryTableReferences),
      ReadingStateHistoryRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$PageViewStatesTableCreateCompanionBuilder =
    PageViewStatesCompanion Function({
      required int comicId,
      required int page,
      Value<double> zoomScale,
      Value<double> panX,
      Value<double> panY,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$PageViewStatesTableUpdateCompanionBuilder =
    PageViewStatesCompanion Function({
      Value<int> comicId,
      Value<int> page,
      Value<double> zoomScale,
      Value<double> panX,
      Value<double> panY,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PageViewStatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PageViewStatesTable, PageViewStateRow> {
  $$PageViewStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('page_view_states__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PageViewStatesTableFilterComposer
    extends Composer<_$AppDatabase, $PageViewStatesTable> {
  $$PageViewStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zoomScale => $composableBuilder(
    column: $table.zoomScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get panX => $composableBuilder(
    column: $table.panX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get panY => $composableBuilder(
    column: $table.panY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageViewStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $PageViewStatesTable> {
  $$PageViewStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zoomScale => $composableBuilder(
    column: $table.zoomScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get panX => $composableBuilder(
    column: $table.panX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get panY => $composableBuilder(
    column: $table.panY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageViewStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PageViewStatesTable> {
  $$PageViewStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<double> get zoomScale =>
      $composableBuilder(column: $table.zoomScale, builder: (column) => column);

  GeneratedColumn<double> get panX =>
      $composableBuilder(column: $table.panX, builder: (column) => column);

  GeneratedColumn<double> get panY =>
      $composableBuilder(column: $table.panY, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageViewStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PageViewStatesTable,
          PageViewStateRow,
          $$PageViewStatesTableFilterComposer,
          $$PageViewStatesTableOrderingComposer,
          $$PageViewStatesTableAnnotationComposer,
          $$PageViewStatesTableCreateCompanionBuilder,
          $$PageViewStatesTableUpdateCompanionBuilder,
          (PageViewStateRow, $$PageViewStatesTableReferences),
          PageViewStateRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$PageViewStatesTableTableManager(
    _$AppDatabase db,
    $PageViewStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PageViewStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PageViewStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PageViewStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> comicId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<double> zoomScale = const Value.absent(),
                Value<double> panX = const Value.absent(),
                Value<double> panY = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageViewStatesCompanion(
                comicId: comicId,
                page: page,
                zoomScale: zoomScale,
                panX: panX,
                panY: panY,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int comicId,
                required int page,
                Value<double> zoomScale = const Value.absent(),
                Value<double> panX = const Value.absent(),
                Value<double> panY = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageViewStatesCompanion.insert(
                comicId: comicId,
                page: page,
                zoomScale: zoomScale,
                panX: panX,
                panY: panY,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PageViewStatesTable, PageViewStateRow>(table),
                  $$PageViewStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$PageViewStatesTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$PageViewStatesTableReferences
                            ._comicIdTable(db)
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

typedef $$PageViewStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PageViewStatesTable,
      PageViewStateRow,
      $$PageViewStatesTableFilterComposer,
      $$PageViewStatesTableOrderingComposer,
      $$PageViewStatesTableAnnotationComposer,
      $$PageViewStatesTableCreateCompanionBuilder,
      $$PageViewStatesTableUpdateCompanionBuilder,
      (PageViewStateRow, $$PageViewStatesTableReferences),
      PageViewStateRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$ReadingHistoryTableCreateCompanionBuilder =
    ReadingHistoryCompanion Function({
      Value<int> id,
      required int comicId,
      Value<DateTime> openedAt,
    });
typedef $$ReadingHistoryTableUpdateCompanionBuilder =
    ReadingHistoryCompanion Function({
      Value<int> id,
      Value<int> comicId,
      Value<DateTime> openedAt,
    });

final class $$ReadingHistoryTableReferences
    extends
        BaseReferences<_$AppDatabase, $ReadingHistoryTable, ReadingHistoryRow> {
  $$ReadingHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('reading_history__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableFilterComposer({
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

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableOrderingComposer({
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

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingHistoryTable,
          ReadingHistoryRow,
          $$ReadingHistoryTableFilterComposer,
          $$ReadingHistoryTableOrderingComposer,
          $$ReadingHistoryTableAnnotationComposer,
          $$ReadingHistoryTableCreateCompanionBuilder,
          $$ReadingHistoryTableUpdateCompanionBuilder,
          (ReadingHistoryRow, $$ReadingHistoryTableReferences),
          ReadingHistoryRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$ReadingHistoryTableTableManager(
    _$AppDatabase db,
    $ReadingHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> comicId = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
              }) => ReadingHistoryCompanion(
                id: id,
                comicId: comicId,
                openedAt: openedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int comicId,
                Value<DateTime> openedAt = const Value.absent(),
              }) => ReadingHistoryCompanion.insert(
                id: id,
                comicId: comicId,
                openedAt: openedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingHistoryTable, ReadingHistoryRow>(table),
                  $$ReadingHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$ReadingHistoryTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$ReadingHistoryTableReferences
                            ._comicIdTable(db)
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

typedef $$ReadingHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingHistoryTable,
      ReadingHistoryRow,
      $$ReadingHistoryTableFilterComposer,
      $$ReadingHistoryTableOrderingComposer,
      $$ReadingHistoryTableAnnotationComposer,
      $$ReadingHistoryTableCreateCompanionBuilder,
      $$ReadingHistoryTableUpdateCompanionBuilder,
      (ReadingHistoryRow, $$ReadingHistoryTableReferences),
      ReadingHistoryRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  required int comicId,
  required int pageNumber,
  Value<String?> title,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  Value<int> comicId,
  Value<int> pageNumber,
  Value<String?> title,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$BookmarksTableReferences
    extends BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('bookmarks__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          BookmarkRow,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (BookmarkRow, $$BookmarksTableReferences),
          BookmarkRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                Value<int> comicId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                syncId: syncId,
                comicId: comicId,
                pageNumber: pageNumber,
                title: title,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
                required int comicId,
                required int pageNumber,
                Value<String?> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                syncId: syncId,
                comicId: comicId,
                pageNumber: pageNumber,
                title: title,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, BookmarkRow>(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$BookmarksTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$BookmarksTableReferences
                            ._comicIdTable(db)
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      BookmarkRow,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (BookmarkRow, $$BookmarksTableReferences),
      BookmarkRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$CropsTableCreateCompanionBuilder = CropsCompanion Function({
  Value<int> id,
  required int comicId,
  required int pageNumber,
  required String imagePath,
  Value<DateTime> createdAt,
});
typedef $$CropsTableUpdateCompanionBuilder = CropsCompanion Function({
  Value<int> id,
  Value<int> comicId,
  Value<int> pageNumber,
  Value<String> imagePath,
  Value<DateTime> createdAt,
});

final class $$CropsTableReferences
    extends BaseReferences<_$AppDatabase, $CropsTable, CropRow> {
  $$CropsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('crops__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CropsTableFilterComposer extends Composer<_$AppDatabase, $CropsTable> {
  $$CropsTableFilterComposer({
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

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CropsTableOrderingComposer
    extends Composer<_$AppDatabase, $CropsTable> {
  $$CropsTableOrderingComposer({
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

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CropsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CropsTable> {
  $$CropsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CropsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CropsTable,
          CropRow,
          $$CropsTableFilterComposer,
          $$CropsTableOrderingComposer,
          $$CropsTableAnnotationComposer,
          $$CropsTableCreateCompanionBuilder,
          $$CropsTableUpdateCompanionBuilder,
          (CropRow, $$CropsTableReferences),
          CropRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$CropsTableTableManager(_$AppDatabase db, $CropsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CropsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CropsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CropsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> comicId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CropsCompanion(
                id: id,
                comicId: comicId,
                pageNumber: pageNumber,
                imagePath: imagePath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int comicId,
                required int pageNumber,
                required String imagePath,
                Value<DateTime> createdAt = const Value.absent(),
              }) => CropsCompanion.insert(
                id: id,
                comicId: comicId,
                pageNumber: pageNumber,
                imagePath: imagePath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CropsTable, CropRow>(table),
                  $$CropsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$CropsTableReferences._comicIdTable(
                          db,
                        ),
                        referencedColumn: $$CropsTableReferences
                            ._comicIdTable(db)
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

typedef $$CropsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CropsTable,
      CropRow,
      $$CropsTableFilterComposer,
      $$CropsTableOrderingComposer,
      $$CropsTableAnnotationComposer,
      $$CropsTableCreateCompanionBuilder,
      $$CropsTableUpdateCompanionBuilder,
      (CropRow, $$CropsTableReferences),
      CropRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$ReaderSettingsTableTableCreateCompanionBuilder =
    ReaderSettingsTableCompanion Function({
      Value<int> id,
      required ReadingDirection readingDirection,
      required PageMode pageMode,
      required FitMode fitMode,
      Value<bool> volumeKeysEnabled,
      Value<bool> bubbleZoomEnabled,
      required BubbleZoomMode bubbleZoomMode,
      Value<double> bubbleZoomSpeed,
      Value<DateTime> updatedAt,
    });
typedef $$ReaderSettingsTableTableUpdateCompanionBuilder =
    ReaderSettingsTableCompanion Function({
      Value<int> id,
      Value<ReadingDirection> readingDirection,
      Value<PageMode> pageMode,
      Value<FitMode> fitMode,
      Value<bool> volumeKeysEnabled,
      Value<bool> bubbleZoomEnabled,
      Value<BubbleZoomMode> bubbleZoomMode,
      Value<double> bubbleZoomSpeed,
      Value<DateTime> updatedAt,
    });

final class $$ReaderSettingsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReaderSettingsTableTable,
          ReaderSettingsRow
        > {
  $$ReaderSettingsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $BubbleZoomCategoriesTable,
    List<BubbleZoomCategoryRow>
  >
  _bubbleZoomCategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bubbleZoomCategories,
        aliasName: 'reader_settings__id__bubble_zoom_categories__settings_id',
      );

  $$BubbleZoomCategoriesTableProcessedTableManager
  get bubbleZoomCategoriesRefs {
    final manager = $$BubbleZoomCategoriesTableTableManager(
      $_db,
      $_db.bubbleZoomCategories,
    ).filter((f) => f.settingsId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bubbleZoomCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReaderSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ReaderSettingsTableTable> {
  $$ReaderSettingsTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ReadingDirection, ReadingDirection, String>
  get readingDirection => $composableBuilder(
    column: $table.readingDirection,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<PageMode, PageMode, String> get pageMode =>
      $composableBuilder(
        column: $table.pageMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FitMode, FitMode, String> get fitMode =>
      $composableBuilder(
        column: $table.fitMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get volumeKeysEnabled => $composableBuilder(
    column: $table.volumeKeysEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bubbleZoomEnabled => $composableBuilder(
    column: $table.bubbleZoomEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BubbleZoomMode, BubbleZoomMode, String>
  get bubbleZoomMode => $composableBuilder(
    column: $table.bubbleZoomMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get bubbleZoomSpeed => $composableBuilder(
    column: $table.bubbleZoomSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bubbleZoomCategoriesRefs(
    Expression<bool> Function($$BubbleZoomCategoriesTableFilterComposer f) f,
  ) {
    final $$BubbleZoomCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bubbleZoomCategories,
      getReferencedColumn: (t) => t.settingsId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BubbleZoomCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.bubbleZoomCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReaderSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ReaderSettingsTableTable> {
  $$ReaderSettingsTableTableOrderingComposer({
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

  ColumnOrderings<String> get readingDirection => $composableBuilder(
    column: $table.readingDirection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageMode => $composableBuilder(
    column: $table.pageMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fitMode => $composableBuilder(
    column: $table.fitMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get volumeKeysEnabled => $composableBuilder(
    column: $table.volumeKeysEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bubbleZoomEnabled => $composableBuilder(
    column: $table.bubbleZoomEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bubbleZoomMode => $composableBuilder(
    column: $table.bubbleZoomMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bubbleZoomSpeed => $composableBuilder(
    column: $table.bubbleZoomSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReaderSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReaderSettingsTableTable> {
  $$ReaderSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReadingDirection, String>
  get readingDirection => $composableBuilder(
    column: $table.readingDirection,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PageMode, String> get pageMode =>
      $composableBuilder(column: $table.pageMode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FitMode, String> get fitMode =>
      $composableBuilder(column: $table.fitMode, builder: (column) => column);

  GeneratedColumn<bool> get volumeKeysEnabled => $composableBuilder(
    column: $table.volumeKeysEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bubbleZoomEnabled => $composableBuilder(
    column: $table.bubbleZoomEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BubbleZoomMode, String> get bubbleZoomMode =>
      $composableBuilder(
        column: $table.bubbleZoomMode,
        builder: (column) => column,
      );

  GeneratedColumn<double> get bubbleZoomSpeed => $composableBuilder(
    column: $table.bubbleZoomSpeed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> bubbleZoomCategoriesRefs<T extends Object>(
    Expression<T> Function($$BubbleZoomCategoriesTableAnnotationComposer a) f,
  ) {
    final $$BubbleZoomCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bubbleZoomCategories,
          getReferencedColumn: (t) => t.settingsId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BubbleZoomCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.bubbleZoomCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReaderSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReaderSettingsTableTable,
          ReaderSettingsRow,
          $$ReaderSettingsTableTableFilterComposer,
          $$ReaderSettingsTableTableOrderingComposer,
          $$ReaderSettingsTableTableAnnotationComposer,
          $$ReaderSettingsTableTableCreateCompanionBuilder,
          $$ReaderSettingsTableTableUpdateCompanionBuilder,
          (ReaderSettingsRow, $$ReaderSettingsTableTableReferences),
          ReaderSettingsRow,
          PrefetchHooks Function({bool bubbleZoomCategoriesRefs})
        > {
  $$ReaderSettingsTableTableTableManager(
    _$AppDatabase db,
    $ReaderSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReaderSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReaderSettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReaderSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ReadingDirection> readingDirection = const Value.absent(),
                Value<PageMode> pageMode = const Value.absent(),
                Value<FitMode> fitMode = const Value.absent(),
                Value<bool> volumeKeysEnabled = const Value.absent(),
                Value<bool> bubbleZoomEnabled = const Value.absent(),
                Value<BubbleZoomMode> bubbleZoomMode = const Value.absent(),
                Value<double> bubbleZoomSpeed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReaderSettingsTableCompanion(
                id: id,
                readingDirection: readingDirection,
                pageMode: pageMode,
                fitMode: fitMode,
                volumeKeysEnabled: volumeKeysEnabled,
                bubbleZoomEnabled: bubbleZoomEnabled,
                bubbleZoomMode: bubbleZoomMode,
                bubbleZoomSpeed: bubbleZoomSpeed,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required ReadingDirection readingDirection,
                required PageMode pageMode,
                required FitMode fitMode,
                Value<bool> volumeKeysEnabled = const Value.absent(),
                Value<bool> bubbleZoomEnabled = const Value.absent(),
                required BubbleZoomMode bubbleZoomMode,
                Value<double> bubbleZoomSpeed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReaderSettingsTableCompanion.insert(
                id: id,
                readingDirection: readingDirection,
                pageMode: pageMode,
                fitMode: fitMode,
                volumeKeysEnabled: volumeKeysEnabled,
                bubbleZoomEnabled: bubbleZoomEnabled,
                bubbleZoomMode: bubbleZoomMode,
                bubbleZoomSpeed: bubbleZoomSpeed,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReaderSettingsTableTable, ReaderSettingsRow>(
                    table,
                  ),
                  $$ReaderSettingsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bubbleZoomCategoriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (bubbleZoomCategoriesRefs) db.bubbleZoomCategories,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bubbleZoomCategoriesRefs)
                    await $_getPrefetchedDataByColumns<
                      ReaderSettingsRow,
                      $ReaderSettingsTableTable,
                      BubbleZoomCategoryRow,
                      $BubbleZoomCategoriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ReaderSettingsTableTableReferences
                          ._bubbleZoomCategoriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ReaderSettingsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).bubbleZoomCategoriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'settings_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReaderSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReaderSettingsTableTable,
      ReaderSettingsRow,
      $$ReaderSettingsTableTableFilterComposer,
      $$ReaderSettingsTableTableOrderingComposer,
      $$ReaderSettingsTableTableAnnotationComposer,
      $$ReaderSettingsTableTableCreateCompanionBuilder,
      $$ReaderSettingsTableTableUpdateCompanionBuilder,
      (ReaderSettingsRow, $$ReaderSettingsTableTableReferences),
      ReaderSettingsRow,
      PrefetchHooks Function({bool bubbleZoomCategoriesRefs})
    >;
typedef $$BubbleZoomCategoriesTableCreateCompanionBuilder =
    BubbleZoomCategoriesCompanion Function({
      Value<int> id,
      required int settingsId,
      required BubbleCategory category,
      Value<bool> isEnabled,
    });
typedef $$BubbleZoomCategoriesTableUpdateCompanionBuilder =
    BubbleZoomCategoriesCompanion Function({
      Value<int> id,
      Value<int> settingsId,
      Value<BubbleCategory> category,
      Value<bool> isEnabled,
    });

final class $$BubbleZoomCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BubbleZoomCategoriesTable,
          BubbleZoomCategoryRow
        > {
  $$BubbleZoomCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ReaderSettingsTableTable _settingsIdTable(_$AppDatabase db) => db
      .readerSettingsTable
      .createAlias('bubble_zoom_categories__settings_id__reader_settings__id');

  $$ReaderSettingsTableTableProcessedTableManager get settingsId {
    final $_column = $_itemColumn<int>('settings_id')!;

    final manager = $$ReaderSettingsTableTableTableManager(
      $_db,
      $_db.readerSettingsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_settingsIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BubbleZoomCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $BubbleZoomCategoriesTable> {
  $$BubbleZoomCategoriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<BubbleCategory, BubbleCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$ReaderSettingsTableTableFilterComposer get settingsId {
    final $$ReaderSettingsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.settingsId,
      referencedTable: $db.readerSettingsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReaderSettingsTableTableFilterComposer(
            $db: $db,
            $table: $db.readerSettingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BubbleZoomCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BubbleZoomCategoriesTable> {
  $$BubbleZoomCategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReaderSettingsTableTableOrderingComposer get settingsId {
    final $$ReaderSettingsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.settingsId,
          referencedTable: $db.readerSettingsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReaderSettingsTableTableOrderingComposer(
                $db: $db,
                $table: $db.readerSettingsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$BubbleZoomCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BubbleZoomCategoriesTable> {
  $$BubbleZoomCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BubbleCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  $$ReaderSettingsTableTableAnnotationComposer get settingsId {
    final $$ReaderSettingsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.settingsId,
          referencedTable: $db.readerSettingsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReaderSettingsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.readerSettingsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$BubbleZoomCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BubbleZoomCategoriesTable,
          BubbleZoomCategoryRow,
          $$BubbleZoomCategoriesTableFilterComposer,
          $$BubbleZoomCategoriesTableOrderingComposer,
          $$BubbleZoomCategoriesTableAnnotationComposer,
          $$BubbleZoomCategoriesTableCreateCompanionBuilder,
          $$BubbleZoomCategoriesTableUpdateCompanionBuilder,
          (BubbleZoomCategoryRow, $$BubbleZoomCategoriesTableReferences),
          BubbleZoomCategoryRow,
          PrefetchHooks Function({bool settingsId})
        > {
  $$BubbleZoomCategoriesTableTableManager(
    _$AppDatabase db,
    $BubbleZoomCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BubbleZoomCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BubbleZoomCategoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BubbleZoomCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> settingsId = const Value.absent(),
                Value<BubbleCategory> category = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => BubbleZoomCategoriesCompanion(
                id: id,
                settingsId: settingsId,
                category: category,
                isEnabled: isEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int settingsId,
                required BubbleCategory category,
                Value<bool> isEnabled = const Value.absent(),
              }) => BubbleZoomCategoriesCompanion.insert(
                id: id,
                settingsId: settingsId,
                category: category,
                isEnabled: isEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BubbleZoomCategoriesTable,
                    BubbleZoomCategoryRow
                  >(table),
                  $$BubbleZoomCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({settingsId = false}) {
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
                    if (settingsId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.settingsId,
                        referencedTable: $$BubbleZoomCategoriesTableReferences
                            ._settingsIdTable(db),
                        referencedColumn: $$BubbleZoomCategoriesTableReferences
                            ._settingsIdTable(db)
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

typedef $$BubbleZoomCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BubbleZoomCategoriesTable,
      BubbleZoomCategoryRow,
      $$BubbleZoomCategoriesTableFilterComposer,
      $$BubbleZoomCategoriesTableOrderingComposer,
      $$BubbleZoomCategoriesTableAnnotationComposer,
      $$BubbleZoomCategoriesTableCreateCompanionBuilder,
      $$BubbleZoomCategoriesTableUpdateCompanionBuilder,
      (BubbleZoomCategoryRow, $$BubbleZoomCategoriesTableReferences),
      BubbleZoomCategoryRow,
      PrefetchHooks Function({bool settingsId})
    >;
typedef $$ScanHistoryTableCreateCompanionBuilder =
    ScanHistoryCompanion Function({
      Value<int> id,
      required String rootPath,
      Value<DateTime> startedAt,
      Value<DateTime?> finishedAt,
      Value<int> filesFound,
      Value<int> comicsAdded,
      Value<int> errorsCount,
      required ProcessStatus status,
    });
typedef $$ScanHistoryTableUpdateCompanionBuilder =
    ScanHistoryCompanion Function({
      Value<int> id,
      Value<String> rootPath,
      Value<DateTime> startedAt,
      Value<DateTime?> finishedAt,
      Value<int> filesFound,
      Value<int> comicsAdded,
      Value<int> errorsCount,
      Value<ProcessStatus> status,
    });

class $$ScanHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ScanHistoryTable> {
  $$ScanHistoryTableFilterComposer({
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

  ColumnFilters<String> get rootPath => $composableBuilder(
    column: $table.rootPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get filesFound => $composableBuilder(
    column: $table.filesFound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get comicsAdded => $composableBuilder(
    column: $table.comicsAdded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errorsCount => $composableBuilder(
    column: $table.errorsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProcessStatus, ProcessStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$ScanHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ScanHistoryTable> {
  $$ScanHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get rootPath => $composableBuilder(
    column: $table.rootPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get filesFound => $composableBuilder(
    column: $table.filesFound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get comicsAdded => $composableBuilder(
    column: $table.comicsAdded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errorsCount => $composableBuilder(
    column: $table.errorsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScanHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScanHistoryTable> {
  $$ScanHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rootPath =>
      $composableBuilder(column: $table.rootPath, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get filesFound => $composableBuilder(
    column: $table.filesFound,
    builder: (column) => column,
  );

  GeneratedColumn<int> get comicsAdded => $composableBuilder(
    column: $table.comicsAdded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get errorsCount => $composableBuilder(
    column: $table.errorsCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ProcessStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$ScanHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScanHistoryTable,
          ScanHistoryRow,
          $$ScanHistoryTableFilterComposer,
          $$ScanHistoryTableOrderingComposer,
          $$ScanHistoryTableAnnotationComposer,
          $$ScanHistoryTableCreateCompanionBuilder,
          $$ScanHistoryTableUpdateCompanionBuilder,
          (
            ScanHistoryRow,
            BaseReferences<_$AppDatabase, $ScanHistoryTable, ScanHistoryRow>,
          ),
          ScanHistoryRow,
          PrefetchHooks Function()
        > {
  $$ScanHistoryTableTableManager(_$AppDatabase db, $ScanHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScanHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScanHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScanHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> rootPath = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> filesFound = const Value.absent(),
                Value<int> comicsAdded = const Value.absent(),
                Value<int> errorsCount = const Value.absent(),
                Value<ProcessStatus> status = const Value.absent(),
              }) => ScanHistoryCompanion(
                id: id,
                rootPath: rootPath,
                startedAt: startedAt,
                finishedAt: finishedAt,
                filesFound: filesFound,
                comicsAdded: comicsAdded,
                errorsCount: errorsCount,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String rootPath,
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> filesFound = const Value.absent(),
                Value<int> comicsAdded = const Value.absent(),
                Value<int> errorsCount = const Value.absent(),
                required ProcessStatus status,
              }) => ScanHistoryCompanion.insert(
                id: id,
                rootPath: rootPath,
                startedAt: startedAt,
                finishedAt: finishedAt,
                filesFound: filesFound,
                comicsAdded: comicsAdded,
                errorsCount: errorsCount,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScanHistoryTable, ScanHistoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScanHistoryTable,
                    ScanHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScanHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScanHistoryTable,
      ScanHistoryRow,
      $$ScanHistoryTableFilterComposer,
      $$ScanHistoryTableOrderingComposer,
      $$ScanHistoryTableAnnotationComposer,
      $$ScanHistoryTableCreateCompanionBuilder,
      $$ScanHistoryTableUpdateCompanionBuilder,
      (
        ScanHistoryRow,
        BaseReferences<_$AppDatabase, $ScanHistoryTable, ScanHistoryRow>,
      ),
      ScanHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$BackupHistoryTableCreateCompanionBuilder =
    BackupHistoryCompanion Function({
      Value<int> id,
      required BackupOperation operation,
      required String destination,
      Value<String?> filePath,
      required ProcessStatus status,
      Value<DateTime> createdAt,
    });
typedef $$BackupHistoryTableUpdateCompanionBuilder =
    BackupHistoryCompanion Function({
      Value<int> id,
      Value<BackupOperation> operation,
      Value<String> destination,
      Value<String?> filePath,
      Value<ProcessStatus> status,
      Value<DateTime> createdAt,
    });

class $$BackupHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableFilterComposer({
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

  ColumnWithTypeConverterFilters<BackupOperation, BackupOperation, String>
  get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProcessStatus, ProcessStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BackupHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BackupHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BackupOperation, String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProcessStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BackupHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BackupHistoryTable,
          BackupHistoryRow,
          $$BackupHistoryTableFilterComposer,
          $$BackupHistoryTableOrderingComposer,
          $$BackupHistoryTableAnnotationComposer,
          $$BackupHistoryTableCreateCompanionBuilder,
          $$BackupHistoryTableUpdateCompanionBuilder,
          (
            BackupHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $BackupHistoryTable,
              BackupHistoryRow
            >,
          ),
          BackupHistoryRow,
          PrefetchHooks Function()
        > {
  $$BackupHistoryTableTableManager(_$AppDatabase db, $BackupHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BackupHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BackupHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BackupHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<BackupOperation> operation = const Value.absent(),
                Value<String> destination = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<ProcessStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BackupHistoryCompanion(
                id: id,
                operation: operation,
                destination: destination,
                filePath: filePath,
                status: status,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required BackupOperation operation,
                required String destination,
                Value<String?> filePath = const Value.absent(),
                required ProcessStatus status,
                Value<DateTime> createdAt = const Value.absent(),
              }) => BackupHistoryCompanion.insert(
                id: id,
                operation: operation,
                destination: destination,
                filePath: filePath,
                status: status,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BackupHistoryTable, BackupHistoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BackupHistoryTable,
                    BackupHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BackupHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BackupHistoryTable,
      BackupHistoryRow,
      $$BackupHistoryTableFilterComposer,
      $$BackupHistoryTableOrderingComposer,
      $$BackupHistoryTableAnnotationComposer,
      $$BackupHistoryTableCreateCompanionBuilder,
      $$BackupHistoryTableUpdateCompanionBuilder,
      (
        BackupHistoryRow,
        BaseReferences<_$AppDatabase, $BackupHistoryTable, BackupHistoryRow>,
      ),
      BackupHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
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

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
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

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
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

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreferenceRow,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreferenceRow,
            BaseReferences<
              _$AppDatabase,
              $AppPreferencesTable,
              AppPreferenceRow
            >,
          ),
          AppPreferenceRow,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppPreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPreferencesTable, AppPreferenceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppPreferencesTable,
                    AppPreferenceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreferenceRow,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreferenceRow,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreferenceRow>,
      ),
      AppPreferenceRow,
      PrefetchHooks Function()
    >;
typedef $$AccountTableCreateCompanionBuilder = AccountCompanion Function({
  Value<int> id,
  required String googleSub,
  required String email,
  Value<String?> displayName,
  Value<String> scopes,
  Value<bool> syncEnabled,
  Value<DateTime> connectedAt,
  Value<DateTime?> lastSyncAt,
});
typedef $$AccountTableUpdateCompanionBuilder = AccountCompanion Function({
  Value<int> id,
  Value<String> googleSub,
  Value<String> email,
  Value<String?> displayName,
  Value<String> scopes,
  Value<bool> syncEnabled,
  Value<DateTime> connectedAt,
  Value<DateTime?> lastSyncAt,
});

class $$AccountTableFilterComposer
    extends Composer<_$AppDatabase, $AccountTable> {
  $$AccountTableFilterComposer({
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

  ColumnFilters<String> get googleSub => $composableBuilder(
    column: $table.googleSub,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scopes => $composableBuilder(
    column: $table.scopes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncEnabled => $composableBuilder(
    column: $table.syncEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get connectedAt => $composableBuilder(
    column: $table.connectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountTable> {
  $$AccountTableOrderingComposer({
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

  ColumnOrderings<String> get googleSub => $composableBuilder(
    column: $table.googleSub,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scopes => $composableBuilder(
    column: $table.scopes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncEnabled => $composableBuilder(
    column: $table.syncEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get connectedAt => $composableBuilder(
    column: $table.connectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountTable> {
  $$AccountTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get googleSub =>
      $composableBuilder(column: $table.googleSub, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scopes =>
      $composableBuilder(column: $table.scopes, builder: (column) => column);

  GeneratedColumn<bool> get syncEnabled => $composableBuilder(
    column: $table.syncEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get connectedAt => $composableBuilder(
    column: $table.connectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );
}

class $$AccountTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountTable,
          AccountRow,
          $$AccountTableFilterComposer,
          $$AccountTableOrderingComposer,
          $$AccountTableAnnotationComposer,
          $$AccountTableCreateCompanionBuilder,
          $$AccountTableUpdateCompanionBuilder,
          (
            AccountRow,
            BaseReferences<_$AppDatabase, $AccountTable, AccountRow>,
          ),
          AccountRow,
          PrefetchHooks Function()
        > {
  $$AccountTableTableManager(_$AppDatabase db, $AccountTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> googleSub = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> scopes = const Value.absent(),
                Value<bool> syncEnabled = const Value.absent(),
                Value<DateTime> connectedAt = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
              }) => AccountCompanion(
                id: id,
                googleSub: googleSub,
                email: email,
                displayName: displayName,
                scopes: scopes,
                syncEnabled: syncEnabled,
                connectedAt: connectedAt,
                lastSyncAt: lastSyncAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String googleSub,
                required String email,
                Value<String?> displayName = const Value.absent(),
                Value<String> scopes = const Value.absent(),
                Value<bool> syncEnabled = const Value.absent(),
                Value<DateTime> connectedAt = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
              }) => AccountCompanion.insert(
                id: id,
                googleSub: googleSub,
                email: email,
                displayName: displayName,
                scopes: scopes,
                syncEnabled: syncEnabled,
                connectedAt: connectedAt,
                lastSyncAt: lastSyncAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountTable, AccountRow>(table),
                  BaseReferences<_$AppDatabase, $AccountTable, AccountRow>(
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

typedef $$AccountTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountTable,
      AccountRow,
      $$AccountTableFilterComposer,
      $$AccountTableOrderingComposer,
      $$AccountTableAnnotationComposer,
      $$AccountTableCreateCompanionBuilder,
      $$AccountTableUpdateCompanionBuilder,
      (AccountRow, BaseReferences<_$AppDatabase, $AccountTable, AccountRow>),
      AccountRow,
      PrefetchHooks Function()
    >;
typedef $$DriveLinksTableCreateCompanionBuilder = DriveLinksCompanion Function({
  Value<int> comicId,
  required String driveFileId,
  Value<String?> md5Checksum,
  Value<DateTime?> modifiedTime,
});
typedef $$DriveLinksTableUpdateCompanionBuilder = DriveLinksCompanion Function({
  Value<int> comicId,
  Value<String> driveFileId,
  Value<String?> md5Checksum,
  Value<DateTime?> modifiedTime,
});

final class $$DriveLinksTableReferences
    extends BaseReferences<_$AppDatabase, $DriveLinksTable, DriveLinkRow> {
  $$DriveLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComicsTable _comicIdTable(_$AppDatabase db) =>
      db.comics.createAlias('drive_links__comic_id__comics__id');

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<int>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DriveLinksTableFilterComposer
    extends Composer<_$AppDatabase, $DriveLinksTable> {
  $$DriveLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get md5Checksum => $composableBuilder(
    column: $table.md5Checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedTime => $composableBuilder(
    column: $table.modifiedTime,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DriveLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $DriveLinksTable> {
  $$DriveLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get md5Checksum => $composableBuilder(
    column: $table.md5Checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedTime => $composableBuilder(
    column: $table.modifiedTime,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DriveLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DriveLinksTable> {
  $$DriveLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get driveFileId => $composableBuilder(
    column: $table.driveFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get md5Checksum => $composableBuilder(
    column: $table.md5Checksum,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get modifiedTime => $composableBuilder(
    column: $table.modifiedTime,
    builder: (column) => column,
  );

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DriveLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DriveLinksTable,
          DriveLinkRow,
          $$DriveLinksTableFilterComposer,
          $$DriveLinksTableOrderingComposer,
          $$DriveLinksTableAnnotationComposer,
          $$DriveLinksTableCreateCompanionBuilder,
          $$DriveLinksTableUpdateCompanionBuilder,
          (DriveLinkRow, $$DriveLinksTableReferences),
          DriveLinkRow,
          PrefetchHooks Function({bool comicId})
        > {
  $$DriveLinksTableTableManager(_$AppDatabase db, $DriveLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DriveLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DriveLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DriveLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> comicId = const Value.absent(),
                Value<String> driveFileId = const Value.absent(),
                Value<String?> md5Checksum = const Value.absent(),
                Value<DateTime?> modifiedTime = const Value.absent(),
              }) => DriveLinksCompanion(
                comicId: comicId,
                driveFileId: driveFileId,
                md5Checksum: md5Checksum,
                modifiedTime: modifiedTime,
              ),
          createCompanionCallback:
              ({
                Value<int> comicId = const Value.absent(),
                required String driveFileId,
                Value<String?> md5Checksum = const Value.absent(),
                Value<DateTime?> modifiedTime = const Value.absent(),
              }) => DriveLinksCompanion.insert(
                comicId: comicId,
                driveFileId: driveFileId,
                md5Checksum: md5Checksum,
                modifiedTime: modifiedTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DriveLinksTable, DriveLinkRow>(table),
                  $$DriveLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false}) {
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
                    if (comicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comicId,
                        referencedTable: $$DriveLinksTableReferences
                            ._comicIdTable(db),
                        referencedColumn: $$DriveLinksTableReferences
                            ._comicIdTable(db)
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

typedef $$DriveLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DriveLinksTable,
      DriveLinkRow,
      $$DriveLinksTableFilterComposer,
      $$DriveLinksTableOrderingComposer,
      $$DriveLinksTableAnnotationComposer,
      $$DriveLinksTableCreateCompanionBuilder,
      $$DriveLinksTableUpdateCompanionBuilder,
      (DriveLinkRow, $$DriveLinksTableReferences),
      DriveLinkRow,
      PrefetchHooks Function({bool comicId})
    >;
typedef $$SyncTombstonesTableCreateCompanionBuilder =
    SyncTombstonesCompanion Function({
      required String syncId,
      required String kind,
      required DateTime deletedAt,
      Value<int> rowid,
    });
typedef $$SyncTombstonesTableUpdateCompanionBuilder =
    SyncTombstonesCompanion Function({
      Value<String> syncId,
      Value<String> kind,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });

class $$SyncTombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncTombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncTombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$SyncTombstonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncTombstonesTable,
          SyncTombstoneRow,
          $$SyncTombstonesTableFilterComposer,
          $$SyncTombstonesTableOrderingComposer,
          $$SyncTombstonesTableAnnotationComposer,
          $$SyncTombstonesTableCreateCompanionBuilder,
          $$SyncTombstonesTableUpdateCompanionBuilder,
          (
            SyncTombstoneRow,
            BaseReferences<
              _$AppDatabase,
              $SyncTombstonesTable,
              SyncTombstoneRow
            >,
          ),
          SyncTombstoneRow,
          PrefetchHooks Function()
        > {
  $$SyncTombstonesTableTableManager(
    _$AppDatabase db,
    $SyncTombstonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncTombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncTombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncTombstonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> syncId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion(
                syncId: syncId,
                kind: kind,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                required String kind,
                required DateTime deletedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion.insert(
                syncId: syncId,
                kind: kind,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncTombstonesTable, SyncTombstoneRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncTombstonesTable,
                    SyncTombstoneRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncTombstonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncTombstonesTable,
      SyncTombstoneRow,
      $$SyncTombstonesTableFilterComposer,
      $$SyncTombstonesTableOrderingComposer,
      $$SyncTombstonesTableAnnotationComposer,
      $$SyncTombstonesTableCreateCompanionBuilder,
      $$SyncTombstonesTableUpdateCompanionBuilder,
      (
        SyncTombstoneRow,
        BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstoneRow>,
      ),
      SyncTombstoneRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LibraryFoldersTableTableManager get libraryFolders =>
      $$LibraryFoldersTableTableManager(_db, _db.libraryFolders);
  $$SeriesTableTableTableManager get seriesTable =>
      $$SeriesTableTableTableManager(_db, _db.seriesTable);
  $$ComicsTableTableManager get comics =>
      $$ComicsTableTableManager(_db, _db.comics);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$CollectionComicsTableTableManager get collectionComics =>
      $$CollectionComicsTableTableManager(_db, _db.collectionComics);
  $$ReadingProgressTableTableTableManager get readingProgressTable =>
      $$ReadingProgressTableTableTableManager(_db, _db.readingProgressTable);
  $$ReadingStateHistoryTableTableManager get readingStateHistory =>
      $$ReadingStateHistoryTableTableManager(_db, _db.readingStateHistory);
  $$PageViewStatesTableTableManager get pageViewStates =>
      $$PageViewStatesTableTableManager(_db, _db.pageViewStates);
  $$ReadingHistoryTableTableManager get readingHistory =>
      $$ReadingHistoryTableTableManager(_db, _db.readingHistory);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$CropsTableTableManager get crops =>
      $$CropsTableTableManager(_db, _db.crops);
  $$ReaderSettingsTableTableTableManager get readerSettingsTable =>
      $$ReaderSettingsTableTableTableManager(_db, _db.readerSettingsTable);
  $$BubbleZoomCategoriesTableTableManager get bubbleZoomCategories =>
      $$BubbleZoomCategoriesTableTableManager(_db, _db.bubbleZoomCategories);
  $$ScanHistoryTableTableManager get scanHistory =>
      $$ScanHistoryTableTableManager(_db, _db.scanHistory);
  $$BackupHistoryTableTableManager get backupHistory =>
      $$BackupHistoryTableTableManager(_db, _db.backupHistory);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$AccountTableTableManager get account =>
      $$AccountTableTableManager(_db, _db.account);
  $$DriveLinksTableTableManager get driveLinks =>
      $$DriveLinksTableTableManager(_db, _db.driveLinks);
  $$SyncTombstonesTableTableManager get syncTombstones =>
      $$SyncTombstonesTableTableManager(_db, _db.syncTombstones);
}
