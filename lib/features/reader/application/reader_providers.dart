import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../data/providers.dart';
import '../../../data/repositories/local_progress_tracker.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/entities/reader_settings.dart';
import '../../../domain/reader/reader_models.dart';
import '../../../domain/repositories/progress_tracker.dart';
import 'balloon_service.dart';

/// Preferências de leitura, reativas (compartilhadas LOCAL/ONLINE).
final readerSettingsProvider = StreamProvider<ReaderSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Chave de preferência com a obra aberta no leitor, para reabri-la se o
/// sistema encerrar o app em segundo plano (RF-011).
const openReaderPrefKey = 'reader.openComicId';

/// Tudo que o leitor precisa para começar.
class OpenedComic {
  const OpenedComic({
    required this.comic,
    required this.document,
    required this.startPage,
    required this.tracker,
    required this.settings,
  });

  final Comic comic;
  final ReaderDocument document;
  final int startPage;
  final ProgressTracker tracker;
  final ReaderSettings settings;
}

/// Abre uma obra local: valida a origem, atualiza disponibilidade e número
/// de páginas, recupera a página inicial (RF-010) e registra no histórico.
final openComicProvider = FutureProvider.autoDispose.family<OpenedComic, int>((
  ref,
  comicId,
) async {
  final comics = ref.read(comicRepositoryProvider);
  final comic = await comics.getById(comicId);
  if (comic == null) throw const NotFoundFailure('Obra não encontrada.');

  final ReaderDocument document;
  try {
    document = await ref.read(documentLoaderProvider).load(comic);
  } on FileAccessFailure {
    if (comic.isAvailable) await comics.setAvailable(comic.id, false);
    rethrow;
  }

  var current = comic;
  if (!comic.isAvailable || comic.pageCount != document.pageCount) {
    current = comic.copyWith(isAvailable: true, pageCount: document.pageCount);
    await comics.update(current);
  }

  final tracker = LocalProgressTracker(
    comic.id,
    ref.read(readingProgressRepositoryProvider),
  );
  final startPage = await tracker.startPage(document.pageCount);
  await tracker.markOpened();

  return OpenedComic(
    comic: current,
    document: document,
    startPage: startPage,
    tracker: tracker,
    settings: await ref.read(settingsRepositoryProvider).get(),
  );
});

/// Detector de balões do leitor (substituível nos testes).
final balloonServiceProvider = Provider<BalloonService>(
  (ref) => BalloonService(),
);

/// Ajustes finos do Bubble Zoom, guardados nas preferências (valem para todas
/// as obras). [sensibilidade] 0–1: mais alta acha mais balões (aceita scores
/// menores); [margem] 0,7–1,0: folga ao redor do balão ampliado.
class BubbleTuning {
  const BubbleTuning({this.sensibilidade = 0.5, this.margem = 0.9});
  final double sensibilidade;
  final double margem;

  /// Score mínimo do modelo: sensibilidade 0,5 = 0,5; 1 = 0,2; 0 = 0,8.
  double get limiarScore => 0.8 - 0.6 * sensibilidade;

  String encode() => '$sensibilidade,$margem';

  static BubbleTuning decode(String? s) {
    final p = s?.split(',');
    if (p == null || p.length != 2) return const BubbleTuning();
    return BubbleTuning(
      sensibilidade: (double.tryParse(p[0]) ?? 0.5).clamp(0.0, 1.0),
      margem: (double.tryParse(p[1]) ?? 0.9).clamp(0.7, 1.0),
    );
  }
}

const bubbleTuningPrefKey = 'bubble.tuning';

final bubbleTuningProvider = StreamProvider<BubbleTuning>(
  (ref) => ref
      .watch(preferencesRepositoryProvider)
      .watch(bubbleTuningPrefKey)
      .map(BubbleTuning.decode),
);
