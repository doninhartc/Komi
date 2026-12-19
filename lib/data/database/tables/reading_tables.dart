import 'package:drift/drift.dart';

import '../sync_id.dart';
import 'library_tables.dart';

/// Progresso de leitura — único por obra (seções 14.2 e 15).
@DataClassName('ReadingProgressRow')
class ReadingProgressTable extends Table {
  @override
  String get tableName => 'reading_progress';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get comicId =>
      integer().unique().references(Comics, #id, onDelete: KeyAction.cascade)();
  IntColumn get currentPage => integer().withDefault(const Constant(0))();
  IntColumn get highestPage => integer().withDefault(const Constant(0))();
  RealColumn get progressPercent => real().withDefault(const Constant(0))();
  RealColumn get zoomScale => real().withDefault(const Constant(1))();
  RealColumn get panX => real().withDefault(const Constant(0))();
  RealColumn get panY => real().withDefault(const Constant(0))();
  DateTimeColumn get lastReadAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Estados anteriores para recuperação (seção 14.3).
@DataClassName('ReadingStateHistoryRow')
@TableIndex(name: 'state_history_comic_idx', columns: {#comicId, #savedAt})
class ReadingStateHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get comicId =>
      integer().references(Comics, #id, onDelete: KeyAction.cascade)();
  IntColumn get page => integer()();
  RealColumn get zoomScale => real().withDefault(const Constant(1))();
  RealColumn get panX => real().withDefault(const Constant(0))();
  RealColumn get panY => real().withDefault(const Constant(0))();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isValid => boolean().withDefault(const Constant(true))();
}

/// Acréscimo: zoom e posição por página (RF-008).
@DataClassName('PageViewStateRow')
class PageViewStates extends Table {
  IntColumn get comicId =>
      integer().references(Comics, #id, onDelete: KeyAction.cascade)();
  IntColumn get page => integer()();
  RealColumn get zoomScale => real().withDefault(const Constant(1))();
  RealColumn get panX => real().withDefault(const Constant(0))();
  RealColumn get panY => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {comicId, page};
}

/// Acréscimo: histórico de aberturas (RF-025).
@DataClassName('ReadingHistoryRow')
@TableIndex(name: 'reading_history_opened_idx', columns: {#openedAt})
class ReadingHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get comicId =>
      integer().references(Comics, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get openedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Marcadores e anotações (seção 14.7).
@DataClassName('BookmarkRow')
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get syncId => text().nullable().clientDefault(newSyncId)();
  IntColumn get comicId =>
      integer().references(Comics, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageNumber => integer()();
  TextColumn get title => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Recortes (seção 14.8).
@DataClassName('CropRow')
class Crops extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get comicId =>
      integer().references(Comics, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageNumber => integer()();
  TextColumn get imagePath => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
