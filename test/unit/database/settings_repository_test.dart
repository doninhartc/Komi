import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_library_folder_repository.dart';
import 'package:komi/data/repositories/drift_settings_repository.dart';
import 'package:komi/domain/enums/enums.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('SettingsRepository', () {
    test('padrões da especificação na primeira execução', () async {
      final s = await DriftSettingsRepository(db).get();
      expect(s.pageMode, PageMode.single); // RF-007
      expect(s.volumeKeysEnabled, isTrue); // RF-012
      expect(s.bubbleZoomEnabled, isFalse); // RN-016
      expect(s.enabledCategories, contains(BubbleCategory.speech));
      expect(s.enabledCategories, isNot(contains(BubbleCategory.onomatopoeia)));
    });

    test('persiste alterações, incluindo categorias (RN-017)', () async {
      final repo = DriftSettingsRepository(db);
      final s = await repo.get();
      await repo.save(
        s.copyWith(
          readingDirection: ReadingDirection.rtl,
          bubbleZoomEnabled: true,
          bubbleZoomSpeed: 0.8,
          enabledCategories: {
            BubbleCategory.thought,
            BubbleCategory.onomatopoeia,
          },
        ),
      );
      final saved = await repo.get();
      expect(saved.readingDirection, ReadingDirection.rtl);
      expect(saved.bubbleZoomEnabled, isTrue);
      expect(saved.bubbleZoomSpeed, closeTo(0.8, 1e-9));
      expect(saved.enabledCategories, {
        BubbleCategory.thought,
        BubbleCategory.onomatopoeia,
      });
    });

    test('velocidade é limitada entre 0 e 1', () async {
      final s = await DriftSettingsRepository(db).get();
      expect(s.copyWith(bubbleZoomSpeed: 4).bubbleZoomSpeed, 1);
      expect(s.copyWith(bubbleZoomSpeed: -1).bubbleZoomSpeed, 0);
    });
  });

  group('LibraryFolderRepository', () {
    test('adicionar a mesma pasta não duplica', () async {
      final repo = DriftLibraryFolderRepository(db);
      final a = await repo.add('/sdcard/Comics');
      final b = await repo.add('/sdcard/Comics');
      expect(a, b);
      expect(await repo.getAll(), hasLength(1));
    });

    test('busca recursiva é o padrão e pode ser desativada (RN-003)', () async {
      final repo = DriftLibraryFolderRepository(db);
      final id = await repo.add('/sdcard/Manga');
      expect((await repo.getAll()).single.recursive, isTrue);
      await repo.setRecursive(id, false);
      expect((await repo.getAll()).single.recursive, isFalse);
    });
  });
}
