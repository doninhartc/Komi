import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/app/app.dart';
import 'package:komi/shared/icons/komi_icon.dart';
import 'package:komi/core/permissions/storage_permission.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/domain/entities/library_folder.dart';
import 'package:komi/features/scanner/application/scan_controller.dart';

import '../unit/database/test_database.dart';

void main() {
  autoScanTests();
  testWidgets(
    'primeiro uso: boas-vindas, login opcional e continuar sem conta',
    (tester) async {
      final db = createTestDatabase();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const KomiApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Continuar com Google'), findsOneWidget);
      expect(find.text('Continuar sem conta'), findsOneWidget);

      await tester.tap(find.text('Continuar sem conta'));
      await tester.pumpAndSettle();
      expect(find.text('Sua biblioteca está vazia'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);

      // Na próxima abertura, a boas-vindas não volta.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const KomiApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Continuar sem conta'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await db.close();
    },
  );

  testWidgets('abre na tela inicial com orientação de biblioteca vazia', (
    tester,
  ) async {
    final db = createTestDatabase();
    await markOnboardingDone(db);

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

    // Explorar (online) é um destino à parte (RF-054).
    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget); // busca do catálogo

    // Voltar para Biblioteca preserva o estado do destino (RF-072).
    await tester.tap(find.text('Biblioteca').last);
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma obra cadastrada'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is KomiIcon && w.icon == Icons.settings_outlined,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Leitura'), findsOneWidget);

    // Desmonta a árvore e esvazia o timer de fechamento dos streams do Drift.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  });
}

class _AcessoConcedido extends StoragePermissionService {
  const _AcessoConcedido(this.concedido);
  final bool concedido;
  @override
  Future<bool> hasAccess() async => concedido;
}

class _ScanEspiao extends ScanController {
  static int chamadas = 0;
  @override
  Future<void> start({List<LibraryFolder>? only}) async => chamadas++;
}

void autoScanTests() {
  for (final (concedido, esperado) in [(true, 1), (false, 0)]) {
    testWidgets('escaneia ao abrir só com acesso concedido ($concedido)', (
      t,
    ) async {
      _ScanEspiao.chamadas = 0;
      final db = createTestDatabase();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            storagePermissionProvider.overrideWithValue(
              _AcessoConcedido(concedido),
            ),
            scanControllerProvider.overrideWith(_ScanEspiao.new),
          ],
          child: const KomiApp(),
        ),
      );
      await t.pumpAndSettle();
      expect(_ScanEspiao.chamadas, esperado);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await db.close();
    });
  }
}
