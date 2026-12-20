import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/features/settings/ui/help_screen.dart';

void main() {
  testWidgets(
    'Ajuda: FAQ em português e o formulário avisa o que será enviado',
    (t) async {
      await t.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HelpScreen())),
      );
      await t.pumpAndSettle();
      expect(find.text('Perguntas frequentes'), findsOneWidget);
      await t.tap(
        find.text('Meus quadrinhos estão no Google Drive. Como leio?'),
      );
      await t.pumpAndSettle();
      expect(
        find.textContaining(
          'Pasta do Google Drive'.replaceFirst('marque', 'marque'),
        ),
        findsOneWidget,
      );

      await t.tap(find.text('Enviar problema ou ideia').first);
      await t.pumpAndSettle();
      expect(find.textContaining('Nenhum dado pessoal'), findsOneWidget);
      expect(
        find.textContaining('precisa de uma conta do GitHub'),
        findsOneWidget,
      );
      // Texto curto demais: pede para escrever antes de abrir o GitHub.
      await t.tap(find.text('Copiar texto'));
      await t.pumpAndSettle();
      expect(find.textContaining('Conte em poucas palavras'), findsOneWidget);
    },
  );
}
