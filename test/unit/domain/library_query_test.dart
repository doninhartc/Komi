import 'package:flutter_test/flutter_test.dart';
import 'package:komi/domain/entities/comic.dart';
import 'package:komi/domain/entities/reading_progress.dart';
import 'package:komi/domain/enums/source_type.dart';
import 'package:komi/domain/usecases/library_query.dart';

Comic comic(
  int id,
  String title, {
  SourceType type = SourceType.localCbz,
  bool fav = false,
  bool later = false,
  bool done = false,
  bool available = true,
  int? folder,
  int addedDay = 1,
}) => Comic(
  id: id,
  title: title,
  sourceType: type,
  sourcePath: '/$id',
  sourceIdentifier: 'local:/$id',
  isFavorite: fav,
  isReadLater: later,
  isCompleted: done,
  isAvailable: available,
  libraryFolderId: folder,
  createdAt: DateTime(2026, 1, addedDay),
  updatedAt: DateTime(2026, 1, addedDay),
);

void main() {
  final comics = [
    comic(1, 'Ação Final', fav: true, addedDay: 3),
    comic(2, 'berserk 10', type: SourceType.localCbr, later: true, addedDay: 1),
    comic(
      3,
      'Berserk 2',
      fav: true,
      done: true,
      type: SourceType.localFolder,
      folder: 7,
    ),
    comic(4, 'Zetman', available: false, addedDay: 5),
  ];
  List<String> titles(
    LibraryQuery q, [
    Map<int, ReadingProgress> p = const {},
  ]) => applyLibraryQuery(comics, p, q).map((i) => i.comic.title).toList();

  test('ordem padrão: título em ordem natural', () {
    expect(titles(const LibraryQuery()), [
      'Ação Final',
      'Berserk 2',
      'berserk 10',
      'Zetman',
    ]);
  });

  test('busca ignora caixa e acentos (RF-001)', () {
    expect(titles(const LibraryQuery(search: 'BERSERK')), [
      'Berserk 2',
      'berserk 10',
    ]);
    expect(titles(const LibraryQuery(search: 'acao')), ['Ação Final']);
  });

  test('filtros de estado combinam com "e"', () {
    expect(
      titles(
        const LibraryQuery(
          filters: {LibraryFilter.favorites, LibraryFilter.completed},
        ),
      ),
      ['Berserk 2'],
    );
  });

  test('filtros de formato combinam com "ou"', () {
    expect(
      titles(
        const LibraryQuery(filters: {LibraryFilter.cbr, LibraryFilter.folder}),
      ),
      ['Berserk 2', 'berserk 10'],
    );
  });

  test('filtro de indisponíveis e de pasta', () {
    expect(titles(const LibraryQuery(filters: {LibraryFilter.unavailable})), [
      'Zetman',
    ]);
    expect(titles(const LibraryQuery(folderId: 7)), ['Berserk 2']);
  });

  test('ordenação por adicionados recentemente e por progresso', () {
    expect(
      titles(const LibraryQuery(sort: LibrarySort.recentlyAdded)).first,
      'Zetman',
    );
    final progress = {
      2: ReadingProgress(
        comicId: 2,
        currentPage: 5,
        highestPage: 5,
        progressPercent: 80,
        updatedAt: DateTime(2026),
      ),
    };
    expect(
      titles(const LibraryQuery(sort: LibrarySort.progress), progress).first,
      'berserk 10',
    );
  });
}
