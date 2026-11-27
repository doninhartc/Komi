import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_reading_progress_repository.dart';
import 'package:komi/domain/entities/reading_progress.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DriftComicRepository repo;

  setUp(() {
    db = createTestDatabase();
    repo = DriftComicRepository(db);
  });
  tearDown(() => db.close());

  test('insere e recupera uma obra', () async {
    final id = await repo.insert(sampleDraft('Akira'));
    final comic = await repo.getById(id);
    expect(comic, isNotNull);
    expect(comic!.title, 'Akira');
    expect(comic.isAvailable, isTrue);
    expect(comic.isFavorite, isFalse);
    expect(comic.isCompleted, isFalse);
  });

  test('impede duplicidade pelo identificador da origem (RN-008)', () async {
    await repo.insert(sampleDraft('Akira'));
    expect(() => repo.insert(sampleDraft('Akira')), throwsA(anything));
    expect(await repo.count(), 1);
    expect(
      await repo.findBySourceIdentifier(sampleDraft('Akira').sourceIdentifier),
      isNotNull,
    );
  });

  test(
    'favorito, ler depois e conclusão são independentes (RF-024, RN-012)',
    () async {
      final id = await repo.insert(sampleDraft('Monster'));
      await repo.setFavorite(id, true);
      await repo.setCompleted(id, true);
      final c = (await repo.getById(id))!;
      expect(c.isFavorite, isTrue);
      expect(c.isReadLater, isFalse);
      expect(c.isCompleted, isTrue);
    },
  );

  test('obra indisponível preserva metadados e progresso (RN-009)', () async {
    final id = await repo.insert(sampleDraft('Pluto'));
    final progressRepo = DriftReadingProgressRepository(db);
    await progressRepo.save(
      ReadingProgress(
        comicId: id,
        currentPage: 4,
        highestPage: 6,
        progressPercent: 70,
        updatedAt: DateTime.now(),
      ),
    );

    await repo.setAvailable(id, false);

    final c = (await repo.getById(id))!;
    expect(c.isAvailable, isFalse);
    expect(c.title, 'Pluto');
    expect((await progressRepo.get(id))!.currentPage, 4);
  });

  test('busca por impressão digital para revincular (RF-005)', () async {
    await repo.insert(sampleDraft('Vagabond', fingerprint: 'abc123'));
    final found = await repo.findByFingerprint('abc123');
    expect(found.single.title, 'Vagabond');
  });

  test('watchFavorites reage a mudanças', () async {
    final id = await repo.insert(sampleDraft('Berserk'));
    final stream = repo.watchFavorites();
    expect(stream, emitsInOrder([isEmpty, hasLength(1)]));
    await Future<void>.delayed(Duration.zero);
    await repo.setFavorite(id, true);
  });

  test('excluir a obra remove o progresso em cascata', () async {
    final id = await repo.insert(sampleDraft('Dorohedoro'));
    final progressRepo = DriftReadingProgressRepository(db);
    await progressRepo.save(
      ReadingProgress(
        comicId: id,
        currentPage: 1,
        highestPage: 1,
        progressPercent: 10,
        updatedAt: DateTime.now(),
      ),
    );
    await repo.delete(id);
    expect(await progressRepo.get(id), isNull);
  });
}
