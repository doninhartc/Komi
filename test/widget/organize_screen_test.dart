import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/features/organize/ui/organize_screen.dart';

import '../unit/database/test_database.dart';

void main() {
  testWidgets(
    'tela Organizar mostra a série proposta com nome editável e botão de mover',
    (t) async {
      final db = createTestDatabase();
      final repo = DriftComicRepository(db);
      await repo.insert(sampleDraft('Flash Absoluto 01'));
      await repo.insert(sampleDraft('Flash Absoluto 07'));
      await t.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: OrganizeScreen()),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Nome da pasta'), findsOneWidget);
      expect(find.text('Mover 2 arquivos'), findsOneWidget);
      expect(find.textContaining('2 obras'), findsOneWidget);

      // Desmarcar tudo desativa o botão.
      await t.tap(find.byType(Checkbox));
      await t.pumpAndSettle();
      expect(find.text('Mover 0 arquivos'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(Duration.zero);
      await db.close();
    },
  );
}
