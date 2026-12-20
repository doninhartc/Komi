import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/online/showcase.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/features/online/ui/explore_screen.dart';

import '../unit/database/test_database.dart';

Widget _app(
  http.Client client, {
  double teclado = 0,
  required AppDatabase db,
}) => ProviderScope(
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    showcaseProvider.overrideWithValue(AniListShowcase(client)),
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
    'Explorar: fontes salvas (vazio), Em cartaz da vitrine e detalhes com busca nas fontes',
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
        find.text('Obra em Cartaz'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Em cartaz'), findsOneWidget);

      await t.drag(find.byType(Scrollable).first, const Offset(0, -150));
      await t.pumpAndSettle();
      await t.tap(find.text('Obra em Cartaz'));
      await t.pumpAndSettle();
      expect(find.text('Sinopse da obra.'), findsOneWidget);
      expect(find.text('Buscar nas suas fontes'), findsOneWidget);
      expect(
        find.text('Adicionar fonte'),
        findsOneWidget,
      ); // nenhuma fonte cadastrada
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
}
