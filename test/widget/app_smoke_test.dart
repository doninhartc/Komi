import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/app/app.dart';
import 'package:komi/data/providers.dart';

import '../unit/database/test_database.dart';

void main() {
  testWidgets('abre na tela inicial com orientação de biblioteca vazia', (
    tester,
  ) async {
    final db = createTestDatabase();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const KomiApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sua biblioteca está vazia'), findsOneWidget);
    expect(find.text('Início'), findsOneWidget);

    await tester.tap(find.text('Adicionar pasta'));
    await tester.pumpAndSettle();
    expect(find.text('Pastas da biblioteca'), findsOneWidget);
    expect(find.text('Nenhuma pasta adicionada'), findsOneWidget);

    // App em pt-BR: o tooltip do botão voltar é "Voltar" (pageBack procura "Back").
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biblioteca'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma obra cadastrada'), findsOneWidget);

    // Área ONLINE separada da LOCAL (RF-054).
    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(find.text('ONLINE'), findsOneWidget);
    expect(find.text('Catálogo online em breve'), findsOneWidget);

    // Voltar para LOCAL preserva a subaba Biblioteca (RF-072).
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    expect(find.text('LOCAL'), findsOneWidget);
    expect(find.text('Nenhuma obra cadastrada'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Leitura'), findsOneWidget);

    // Desmonta a árvore e esvazia o timer de fechamento dos streams do Drift.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  });
}
