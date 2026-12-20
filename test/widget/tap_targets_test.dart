// Acessibilidade: todo elemento tocável deve ter pelo menos 48×48 dp
// (diretriz de área de toque do Android, RNF-004).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/app/app.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/repositories/drift_organization_repositories.dart';

import '../unit/database/test_database.dart';

void main() {
  late AppDatabase db;

  Future<void> boot(WidgetTester t) async {
    db = createTestDatabase();
    await markOnboardingDone(db);
    final comics = DriftComicRepository(db);
    final a = await comics.insert(sampleDraft('Akira'));
    await comics.insert(sampleDraft('Berserk'));
    await comics.setFavorite(a, true);
    final series = await DriftSeriesRepository(db).ensure('Saga');
    await comics.update(
      (await comics.getById(a))!.copyWith(seriesId: series, seriesNumber: 1),
    );
    final col = await DriftCollectionRepository(db).create('Favoritas');
    await DriftCollectionRepository(db).addComics(col, [a]);
    await DriftBookmarkRepository(db).add(a, 2, note: 'nota');
    await db
        .into(db.libraryFolders)
        .insert(LibraryFoldersCompanion.insert(path: '/sdcard/Comics'));
    await db
        .into(db.readingHistory)
        .insert(ReadingHistoryCompanion.insert(comicId: a));

    await t.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const KomiApp(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> teardown(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(Duration.zero);
    await db.close();
  }

  Future<void> check(WidgetTester t, String screen) async {
    final handle = t.ensureSemantics();
    final result = await androidTapTargetGuideline.evaluate(t);
    handle.dispose();
    expect(result.passed, isTrue, reason: '[$screen] ${result.reason}');
  }

  Future<void> localTab(WidgetTester t, String name) async {
    final f = find.descendant(
      of: find.byType(TabBar),
      matching: find.text(name),
    );
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('áreas de toque ≥ 48 dp em todas as telas', (t) async {
    await boot(t);
    await check(t, 'Início');

    await localTab(t, 'Biblioteca');
    await check(t, 'Biblioteca (grade)');
    await t.tap(find.byTooltip('Ver em lista'));
    await t.pumpAndSettle();
    await check(t, 'Biblioteca (lista)');

    await localTab(t, 'Coleções');
    await check(t, 'Coleções');
    await t.tap(find.text('Favoritas'));
    await t.pumpAndSettle();
    await check(t, 'Coleção');
    await t.tap(find.byTooltip('Voltar'));
    await t.pumpAndSettle();

    await localTab(t, 'Histórico');
    await check(t, 'Histórico');

    await localTab(t, 'Biblioteca');
    // Ações rápidas (toque longo): sem transbordar e com alvos ≥ 48 dp.
    await t.longPress(find.text('Berserk').last);
    await t.pumpAndSettle();
    expect(find.text('Detalhes'), findsOneWidget);
    await check(t, 'Ações rápidas');
    Navigator.of(t.element(find.text('Detalhes'))).pop();
    await t.pumpAndSettle();

    await t.tap(find.text('Akira').last);
    await t.pumpAndSettle();
    await check(t, 'Detalhes da obra');
    await t.tap(find.byTooltip('Voltar'));
    await t.pumpAndSettle();

    await t.tap(find.byTooltip('Pastas e escaneamento'));
    await t.pumpAndSettle();
    await check(t, 'Pastas');
    await t.tap(find.byTooltip('Voltar'));
    await t.pumpAndSettle();

    await t.tap(find.text('Online'));
    await t.pumpAndSettle();
    await check(t, 'Online');

    await t.tap(find.text('Ajustes'));
    await t.pumpAndSettle();
    await check(t, 'Ajustes');
    await t.tap(find.text('Leitura'));
    await t.pumpAndSettle();
    await check(t, 'Ajustes > Leitura');

    await teardown(t);
  });

  testWidgets('boas-vindas: botões com área de toque ≥ 48 dp', (t) async {
    db = createTestDatabase();
    await t.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const KomiApp(),
      ),
    );
    await t.pumpAndSettle();
    await check(t, 'Boas-vindas');
    await teardown(t);
  });
}
