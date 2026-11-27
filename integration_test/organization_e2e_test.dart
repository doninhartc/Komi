// Organização da área LOCAL no aparelho (RF-024 a RF-029), pela interface.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:komi/app/app.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/domain/entities/comic.dart';
import 'package:komi/domain/enums/enums.dart';
import 'package:komi/features/crops/ui/crops_tab.dart';
import 'package:komi/features/history/ui/history_tab.dart';
import 'package:komi/features/library/ui/library_screen.dart';
import 'package:komi/features/library/ui/read_later_tab.dart';
import 'package:komi/features/series/ui/series_grid_tile.dart';
import 'package:komi/features/series/ui/series_screen.dart';
import 'package:komi/shared/widgets/comic_tiles.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;

  Future<String> makeFolder(String name, int pages) async {
    final dir = await Directory(p.join(root.path, name))
        .create(recursive: true);
    for (var i = 1; i <= pages; i++) {
      final page = img.Image(width: 600, height: 900)
        ..clear(img.ColorRgb8(30 * i, 90, 150));
      await File(p.join(dir.path, '$i.jpg')).writeAsBytes(img.encodeJpg(page));
    }
    return dir.path;
  }

  setUpAll(() async {
    root = await Directory(
      p.join((await getTemporaryDirectory()).path, 'org_e2e'),
    ).create(recursive: true);
    db = AppDatabase(NativeDatabase.memory());
    final comics = DriftComicRepository(db);
    final series = await DriftSeriesRepository(db).ensure('Saga');
    for (final (name, number) in [('Saga vol 2', 2.0), ('Saga vol 1', 1.0)]) {
      final path = await makeFolder(name, 3);
      await comics.insert(
        ComicDraft(
          title: name,
          sourceType: SourceType.localFolder,
          sourcePath: path,
          sourceIdentifier: 'local:$path',
          pageCount: 3,
          seriesId: series,
          seriesNumber: number,
        ),
      );
    }
    final solo = await makeFolder('Avulsa', 3);
    await comics.insert(
      ComicDraft(
        title: 'Avulsa',
        sourceType: SourceType.localFolder,
        sourcePath: solo,
        sourceIdentifier: 'local:$solo',
        pageCount: 3,
      ),
    );
  });

  tearDownAll(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<void> settle(WidgetTester t, [int ms = 600]) async {
    for (var i = 0; i < 3; i++) {
      await t.pumpAndSettle();
      await t.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: ms ~/ 2 + 150)),
      );
    }
    await t.pumpAndSettle();
  }

  /// Busca só dentro da tela [T]: as abas inativas continuam montadas.
  Finder within<T>(String text) =>
      find.descendant(of: find.byType(T), matching: find.text(text));

  Future<void> tab(WidgetTester t, String name) async {
    final f = find.descendant(
      of: find.byType(TabBar),
      matching: find.text(name),
    );
    await t.ensureVisible(f);
    await t.tap(f);
    await settle(t, 200);
  }

  testWidgets(
    'séries, ler depois, coleções, marcadores, recortes e histórico',
    (t) async {
      await t.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const KomiApp(),
        ),
      );
      await settle(t);

      // Séries agrupadas na biblioteca (RF-027).
      await tab(t, 'Biblioteca');
      await t.tap(find.byTooltip('Ordenar e agrupar'));
      await settle(t, 200);
      await t.tap(find.text('Agrupar séries'));
      await settle(t);
      expect(within<LibraryScreen>('Saga'), findsOneWidget);
      // Capas provisórias mostram o título; por isso conta os itens.
      expect(
        find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.byType(ComicGridTile),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(LibraryScreen),
          matching: find.byType(SeriesGridTile),
        ),
        findsOneWidget,
      );
      await t.tap(within<LibraryScreen>('Saga').first);
      await settle(t);
      final vol1 = t.getTopLeft(within<SeriesScreen>('Saga vol 1').first);
      final vol2 = t.getTopLeft(within<SeriesScreen>('Saga vol 2').first);
      expect(
        vol1.dx < vol2.dx || vol1.dy < vol2.dy,
        isTrue,
        reason: 'ordem pelo número',
      );
      await t.tap(find.byTooltip('Voltar'));
      await settle(t, 200);

      // Ler depois pelas ações rápidas (RF-024).
      await t.longPress(within<LibraryScreen>('Avulsa').first);
      await settle(t, 200);
      await t.tap(find.widgetWithText(SwitchListTile, 'Ler depois'));
      await settle(t, 200);
      Navigator.of(t.element(find.text('Detalhes'))).pop(); // fecha a folha
      await settle(t, 200);
      await tab(t, 'Ler depois');
      expect(within<ReadLaterTab>('Avulsa'), findsWidgets);

      // Coleções (RF-026).
      await tab(t, 'Coleções');
      await t.tap(find.text('Nova coleção'));
      await settle(t, 200);
      await t.enterText(find.byType(TextField), 'Minha coleção');
      await t.tap(find.text('Salvar'));
      await settle(t);
      expect(find.text('Coleção vazia'), findsOneWidget);
      await t.tap(find.text('Adicionar obras'));
      await settle(t);
      await t.tap(find.text('Avulsa').first);
      await t.tap(find.text('Saga vol 1').first);
      await settle(t, 200);
      await t.tap(find.text('Adicionar (2)'));
      await settle(t);
      expect(find.text('Avulsa'), findsWidgets);
      expect(find.text('Saga vol 1'), findsWidgets);
      await t.tap(find.byTooltip('Remover da coleção').first);
      await settle(t);
      expect((await db.select(db.collectionComics).get()), hasLength(1));
      await t.tap(find.byTooltip('Voltar'));
      await settle(t, 200);
      expect(find.text('1 obra'), findsOneWidget);

      // Leitor: marcador e recorte (RF-028, RF-029).
      await tab(t, 'Ler depois');
      await t.tap(within<ReadLaterTab>('Avulsa').first);
      await settle(t);
      await t.tap(find.text('Ler'));
      await settle(t, 1000);
      final size = t.getSize(find.byType(PageView));
      await t.tapAt(Offset(size.width / 2, size.height / 2));
      await settle(t);
      await t.tap(find.byTooltip('Adicionar marcador'));
      await settle(t);
      expect(await db.select(db.bookmarks).get(), hasLength(1));
      expect(find.byTooltip('Remover marcador'), findsOneWidget);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));

      await t.tap(find.byIcon(Icons.more_vert));
      await settle(t, 200);
      await t.tap(find.text('Recortar página'));
      await settle(t, 1000);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await t.tap(find.text('Recortar'));
      await settle(t, 1500);
      expect(find.text('Recorte salvo'), findsOneWidget);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      final crops = await db.select(db.crops).get();
      expect(crops, hasLength(1));
      final png = img.decodePng(
        await File(crops.single.imagePath).readAsBytes(),
      )!;
      expect(png.width, 420); // 70% de 600 px, em resolução original
      await t.tap(find.byTooltip('Voltar'));
      await settle(t);

      // Voltar do leitor e conferir histórico e detalhes.
      await t.tap(find.byTooltip('Voltar'));
      await settle(t);
      expect(find.text('Marcadores'), findsOneWidget);
      expect(find.text('Recortes (1)'), findsOneWidget);
      await t.tap(find.byTooltip('Voltar'));
      await settle(t, 200);
      await tab(t, 'Histórico');
      expect(within<HistoryTab>('Avulsa'), findsWidgets);
      expect(within<HistoryTab>('Hoje'), findsOneWidget);
      await tab(t, 'Recortes');
      expect(
        find.descendant(
          of: find.byType(CropsTab),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
    },
  );
}
