import 'package:drift/drift.dart';

import '../../../domain/enums/enums.dart';
import '../sync_id.dart';

/// Diretórios autorizados para escaneamento (acréscimo à seção 14 — RF-003).
@DataClassName('LibraryFolderRow')
class LibraryFolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  BoolColumn get recursive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastScannedAt => dateTime().nullable()();
}

/// Séries (seção 14.6).
@DataClassName('SeriesRow')
class SeriesTable extends Table {
  @override
  String get tableName => 'series';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get syncId => text().nullable().clientDefault(newSyncId)();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
}

/// Obras (seção 14.1).
@DataClassName('ComicRow')
@TableIndex(name: 'comics_title_idx', columns: {#title})
@TableIndex(name: 'comics_fingerprint_idx', columns: {#fingerprint})
@TableIndex(name: 'comics_created_at_idx', columns: {#createdAt})
class Comics extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Identificador estável entre aparelhos (sincronização opcional).
  TextColumn get syncId => text().nullable().clientDefault(newSyncId)();
  TextColumn get title => text()();
  TextColumn get originalTitle => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get coverPath => text().nullable()();
  TextColumn get sourceType => textEnum<SourceType>()();
  TextColumn get sourcePath => text()();

  /// Identificador estável para controle de duplicidade (seção 15).
  TextColumn get sourceIdentifier => text().unique()();

  /// Acréscimo: impressão digital do conteúdo para revinculação (RF-005).
  TextColumn get fingerprint => text().nullable()();

  IntColumn get seriesId => integer().nullable().references(
    SeriesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Acréscimo: posição da obra na série (ComicInfo `Number`).
  RealColumn get seriesNumber => real().nullable()();

  /// Acréscimo: pasta da biblioteca de origem.
  IntColumn get libraryFolderId => integer().nullable().references(
    LibraryFolders,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get author => text().nullable()();
  TextColumn get artist => text().nullable()();
  TextColumn get publisher => text().nullable()();
  TextColumn get genre => text().nullable()();
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isReadLater => boolean().withDefault(const Constant(false))();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Coleções (seção 14.4).
@DataClassName('CollectionRow')
class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get syncId => text().nullable().clientDefault(newSyncId)();

  /// Atualizada por gatilhos do banco (nome, descrição e obras da coleção).
  /// Nula = vale a data de criação.
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Relação N:N entre coleções e obras (seção 14.5).
@DataClassName('CollectionComicRow')
class CollectionComics extends Table {
  IntColumn get collectionId =>
      integer().references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get comicId =>
      integer().references(Comics, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {collectionId, comicId};
}
