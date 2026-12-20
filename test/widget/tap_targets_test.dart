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
    final labels = await labeledTapTargetGuideline.evaluate(t);
    handle.dispose();
    expect(result.passed, isTrue, reason: '[$screen] ${result.reason}');
    expect(
      labels.passed,
      isTrue,
      reason: '[$screen] sem rótulo: ${labels.reason}',
    );
  }

  Future<void> nav(WidgetTester t, String name) async {
    await t.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(name),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> chip(WidgetTester t, String name) async {
    await t.tap(
      find.descendant(of: find.byType(ChoiceChip), matching: find.text(name)),
    );
    await t.pumpAndSettle();
  }

  testWidgets('áreas de toque ≥ 48 dp em todas as telas', (t) async {
    await boot(t);
    await check(t, 'Início');

    await t.scrollUntilVisible(
      find.text('Ver tudo'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Ver tudo'));
    await t.pumpAndSettle();
    await check(t, 'Histórico');
    await t.tap(find.byTooltip('Voltar'));
    await t.pumpAndSettle();

    await nav(t, 'Biblioteca');
    await check(t, 'Biblioteca (grade)');
    await t.tap(find.byTooltip('Ver em lista'));
    await t.pumpAndSettle();
    await check(t, 'Biblioteca (lista)');

    await chip(t, 'Coleções');
    await check(t, 'Coleções');
    await t.tap(find.text('Favoritas'));
    await t.pumpAndSettle();
    await check(t, 'Coleção');
    await t.tap(find.byTooltip('Voltar'));
    await t.pumpAndSettle();

    await chip(t, 'Recortes');
    await check(t, 'Recortes');
    await chip(t, 'Tudo');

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

    await t.tap(find.text('Pastas'));
    await t.pumpAndSettle();
    await check(t, 'Pastas');
    await t.tap(find.byTooltip('Voltar'));
    await t.pumpAndSettle();

    await t.tap(find.text('Adicionar'));
    await t.pumpAndSettle();
    await check(t, 'Adicionar');
    Navigator.of(t.element(find.text('Uma pasta inteira'))).pop();
    await t.pumpAndSettle();

    await nav(t, 'Explorar');
    await check(t, 'Explorar');

    await nav(t, 'Ajustes');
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

  testWidgets(
    'texto grande (200%) não estoura o layout do Início e da Biblioteca',
    (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await boot(t);
      await nav(t, 'Biblioteca');
      await nav(t, 'Início');
      await nav(t, 'Ajustes');
      // Qualquer overflow vira exceção no teste; chegar aqui já é a verificação.
      expect(t.takeException(), isNull);
      await teardown(t);
    },
  );

  testWidgets('contraste de texto nas telas principais', (t) async {
    await boot(t);
    final handle = t.ensureSemantics();
    for (final (nome, destino) in [
      ('Início', null),
      ('Biblioteca', 'Biblioteca'),
      ('Ajustes', 'Ajustes'),
    ]) {
      if (destino != null) await nav(t, destino);
      final r = await textContrastGuideline.evaluate(t);
      expect(r.passed, isTrue, reason: '[$nome] ${r.reason}');
    }
    handle.dispose();
    await teardown(t);
  });
}
