import 'package:drift/drift.dart';

import '../../../domain/enums/enums.dart';

/// Preferências do leitor — linha única com id = 1 (seção 14.9).
@DataClassName('ReaderSettingsRow')
class ReaderSettingsTable extends Table {
  @override
  String get tableName => 'reader_settings';

  IntColumn get id => integer()();
  TextColumn get readingDirection => textEnum<ReadingDirection>()();
  TextColumn get pageMode => textEnum<PageMode>()();
  TextColumn get fitMode => textEnum<FitMode>()();
  BoolColumn get volumeKeysEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get bubbleZoomEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get bubbleZoomMode => textEnum<BubbleZoomMode>()();
  RealColumn get bubbleZoomSpeed => real().withDefault(const Constant(0.5))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Categorias do Bubble Zoom (seção 14.10).
@DataClassName('BubbleZoomCategoryRow')
class BubbleZoomCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get settingsId => integer().references(
    ReaderSettingsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get category => textEnum<BubbleCategory>()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {settingsId, category},
  ];
}

/// Histórico de escaneamentos (seção 14.11).
@DataClassName('ScanHistoryRow')
class ScanHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rootPath => text()();
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  IntColumn get filesFound => integer().withDefault(const Constant(0))();
  IntColumn get comicsAdded => integer().withDefault(const Constant(0))();
  IntColumn get errorsCount => integer().withDefault(const Constant(0))();
  TextColumn get status => textEnum<ProcessStatus>()();
}

/// Histórico de backup e restauração (seção 14.12).
@DataClassName('BackupHistoryRow')
class BackupHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operation => textEnum<BackupOperation>()();
  TextColumn get destination => text()();
  TextColumn get filePath => text().nullable()();
  TextColumn get status => textEnum<ProcessStatus>()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Acréscimo (esquema v2): preferências gerais chave-valor do aplicativo
/// (RF-040), como modo de visualização e ordenação da biblioteca.
@DataClassName('AppPreferenceRow')
class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
