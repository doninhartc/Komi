import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/online/mangadex_client.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/features/online/ui/explore_screen.dart';

Widget _app(http.Client client, {double teclado = 0}) => ProviderScope(
  overrides: [
    mangaDexClientProvider.overrideWithValue(
      MangaDexClient(client, minInterval: Duration.zero),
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
  testWidgets('mostra as obras em cartaz ao abrir, antes de qualquer busca', (
    t,
  ) async {
    final client = MockClient((r) async {
      expect(r.url.query, contains('order%5BlatestUploadedChapter%5D=desc'));
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 'a',
              'attributes': {
                'title': {'en': 'Obra em Cartaz'},
                'availableTranslatedLanguages': ['en'],
              },
              'relationships': [],
            },
          ],
        }),
        200,
      );
    });
    await t.pumpWidget(_app(client));
    await t.pumpAndSettle();
    expect(find.text('Em cartaz'), findsOneWidget);
    expect(find.text('Obra em Cartaz'), findsOneWidget);
  });

  testWidgets('com teclado aberto e erro de rede, a tela rola e não estoura', (
    t,
  ) async {
    await t.pumpWidget(
      _app(MockClient((r) async => throw Exception('offline')), teclado: 300),
    );
    await t.pumpAndSettle();
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
