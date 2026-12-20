import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/online/showcase.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/web/search_discovery.dart';
import 'package:komi/data/web/web_repository.dart';
import 'package:komi/features/online/ui/explore_screen.dart';
import 'package:komi/features/online/ui/genre_screen.dart';

import '../unit/database/test_database.dart';

Widget _app(
  http.Client client, {
  double teclado = 0,
  required AppDatabase db,
}) => ProviderScope(
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    showcaseProvider.overrideWithValue(AniListShowcase(client)),
    searchDiscoveryProvider.overrideWithValue(
      SearchDiscovery(
        MockClient(
          (r) async => http.Response(
            '<form action="/"><input type="search" name="busca"></form>',
            200,
          ),
        ),
      ),
    ),
    plainHttpProvider.overrideWithValue(
      MockClient((r) async => http.Response('ok', 200)),
    ),
  ],
  child: MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 640),
        viewInsets: EdgeInsets.only(bottom: teclado),
      ),
      child: const ExploreScreen(),
    ),
  ),
);

void main() {
  testWidgets(
    'Explorar: fontes salvas (vazio), fileiras da vitrine e detalhes com busca nas fontes',
    (t) async {
      final db = createTestDatabase();
      final client = MockClient(
        (r) async => http.Response(
          jsonEncode({
            'data': {
              'Page': {
                'media': [
                  {
                    'id': 1,
                    'title': {'romaji': 'X', 'english': 'Obra em Cartaz'},
                    'coverImage': null,
                    'description': 'Sinopse da obra.',
                    'siteUrl': null,
                  },
                ],
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      await t.pumpWidget(_app(client, db: db));
      await t.pumpAndSettle();
      expect(find.text('Fontes salvas'), findsOneWidget);
      expect(find.textContaining('ainda não adicionou fontes'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Em cartaz'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Obra em Cartaz'), findsWidgets);

      await t.drag(find.byType(Scrollable).first, const Offset(0, -150));
      await t.pumpAndSettle();
      await t.tap(find.text('Obra em Cartaz').first);
      await t.pumpAndSettle();
      expect(find.text('Sinopse da obra.'), findsOneWidget);
      expect(find.text('Buscar nas suas fontes'), findsOneWidget);
      expect(
        find.text('Adicionar fonte'),
        findsOneWidget,
      ); // nenhuma fonte cadastrada
      expect(
        find.text('Quer mais fontes?'),
        findsOneWidget,
      ); // sugestões oficiais
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await db.close();
    },
  );

  testWidgets('com teclado aberto e erro de rede, a tela rola e não estoura', (
    t,
  ) async {
    final db = createTestDatabase();
    await t.pumpWidget(
      _app(
        MockClient((r) async => throw Exception('offline')),
        teclado: 300,
        db: db,
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(Duration.zero);
    await db.close();
  });

  testWidgets(
    'adicionar fonte só com o link: acha a busca, salva, fecha a folha e mostra a fonte',
    (t) async {
      final db = createTestDatabase();
      await t.pumpWidget(
        _app(MockClient((r) async => throw Exception('offline')), db: db),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Adicionar'));
      await t.pumpAndSettle();
      expect(find.text('Adicionar fonte'), findsOneWidget);

      // Link vazio: avisa e não fecha.
      await t.tap(find.text('Salvar'));
      await t.pumpAndSettle();
      expect(find.textContaining('Digite o endereço'), findsOneWidget);

      final campo = find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          )
          .first;
      await t.enterText(campo, 'exemplo.com');
      await t.tap(find.text('Salvar'));
      await t.pumpAndSettle();
      expect(find.text('Adicionar fonte'), findsNothing); // folha fechada
      expect(find.text('Exemplo'), findsOneWidget); // nome pelo domínio
      expect(find.textContaining('PT-BR · exemplo.com'), findsOneWidget);
      expect(
        find.textContaining('Achei a busca do site sozinho'),
        findsOneWidget,
      );
      final fonte = (await WebRepository(
        DriftPreferencesRepository(db),
      ).sources()).single;
      expect(fonte.searchUrlTemplate, 'https://exemplo.com/?busca={query}');
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await db.close();
    },
  );

  testWidgets(
    'Descobrir fontes: pergunta "Adicionar?" e só salva se a pessoa aceitar',
    (t) async {
      final db = createTestDatabase();
      await t.pumpWidget(
        _app(MockClient((r) async => throw Exception('offline')), db: db),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Descobrir'));
      await t.pumpAndSettle();
      expect(find.text('Descobrir fontes'), findsOneWidget);
      await t.tap(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.text('Adicionar'),
            )
            .first,
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Adicionar MangaDex?'), findsOneWidget);
      await t.tap(find.text('Agora não'));
      await t.pumpAndSettle();
      expect(
        await WebRepository(DriftPreferencesRepository(db)).sources(),
        isEmpty,
      ); // não salvou

      await t.tap(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.text('Adicionar'),
            )
            .first,
      );
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Adicionar'));
      await t.pumpAndSettle();
      expect(
        (await WebRepository(
          DriftPreferencesRepository(db),
        ).sources()).map((e) => e.name),
        ['MangaDex'],
      );
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await db.close();
    },
  );

  testWidgets(
    'Gêneros: chips no Explorar e tela do gênero lista as obras do AniList',
    (t) async {
      // Tela alta: todas as fileiras aparecem sem precisar rolar.
      t.view.physicalSize = const Size(400, 4000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final db = createTestDatabase();
      final corpos = <String>[];
      final client = MockClient((r) async {
        corpos.add(r.body);
        return http.Response(
          jsonEncode({
            'data': {
              'Page': {
                'media': [
                  {
                    'id': 1,
                    'title': {'romaji': 'X', 'english': 'Obra de Ação'},
                    'coverImage': null,
                    'description': null,
                    'siteUrl': null,
                  },
                ],
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      await t.pumpWidget(_app(client, db: db));
      await t.pumpAndSettle();
      expect(find.widgetWithText(ActionChip, 'Romance'), findsOneWidget);

      // Tela do gênero, numa árvore nova (outros overrides).
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            showcaseProvider.overrideWithValue(AniListShowcase(client)),
          ],
          child: const MaterialApp(
            home: GenreScreen(label: 'Ação', genre: 'Action'),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Obra de Ação'), findsOneWidget);
      expect(corpos.last, contains('"genre":"Action"'));
      expect(corpos.last, contains('"n":40'));
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await db.close();
    },
  );
}
