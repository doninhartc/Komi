import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/vision/classic_bubble_detector.dart';
import 'package:komi/domain/entities/reader_settings.dart';
import 'package:komi/domain/reader/reader_models.dart';
import 'package:komi/domain/repositories/progress_tracker.dart';
import 'package:komi/features/reader/application/balloon_service.dart';
import 'package:komi/features/reader/application/reader_controller.dart';
import 'package:komi/features/reader/application/view_math.dart';

class _Servico extends BalloonService {
  _Servico(this.caixas);
  final List<BubbleBox> caixas;
  @override
  Future<List<BubbleBox>?> balloonsOf(String caminhoArquivo) async => caixas;
}

class _Rastreador implements ProgressTracker {
  @override
  Future<int> startPage(int pageCount) async => 0;
  @override
  Future<void> markOpened() async {}
  @override
  Future<void> save({
    required List<int> visiblePages,
    required int pageCount,
    required PageTransform transform,
  }) async {}
  @override
  Future<PageTransform?> pageTransform(int page) async => null;
  @override
  Future<void> savePageTransform(int page, PageTransform transform) async {}
}

void main() {
  test(
    'ordem incerta pausa a sequência; escolher candidato continua dali',
    () async {
      // Página 1000x2000: dois balões com desnível parcial (zona cinzenta) e um claro abaixo.
      final c = ReaderController(
        document: const ReaderDocument(
          title: 't',
          pages: [
            FilePageRef('a', label: 'a'),
            FilePageRef('b', label: 'b'),
          ],
        ),
        tracker: _Rastreador(),
        settings: const ReaderSettings(bubbleZoomEnabled: true),
        startPage: 0,
        balloons: _Servico(const [
          BubbleBox(100, 100, 300, 200),
          BubbleBox(
            600,
            160,
            800,
            260,
          ), // dy = 60 de altura média 100 → incerto
          BubbleBox(100, 1500, 300, 1600),
        ]),
        sizesOf: (p) async => [for (final _ in p) const Size(1000, 2000)],
        filePathOf: (p) => 'p$p',
      );
      c.registerGeometry(
        0,
        SpreadGeometry(
          viewport: const Size(400, 800),
          content: const Size(400, 800),
        ),
      );

      await c.next(); // balão 0 (índice 0 está incerto → pausa primeiro)
      expect(c.candidatos.map((e) => e.numero), [1, 2]);

      c.escolherCandidato(2);
      expect(c.candidatos, isEmpty);
      await c.next(); // segue para o balão claro abaixo, sem nova pausa
      expect(c.candidatos, isEmpty);
      c.dispose();
    },
  );

  test(
    'modo manual: toque num balão o seleciona; no balão em foco, não',
    () async {
      final c = ReaderController(
        document: const ReaderDocument(
          title: 't',
          pages: [FilePageRef('a', label: 'a')],
        ),
        tracker: _Rastreador(),
        settings: const ReaderSettings(bubbleZoomEnabled: true),
        startPage: 0,
        balloons: _Servico(const [
          BubbleBox(100, 100, 300, 200),
          BubbleBox(100, 1500, 300, 1600),
        ]),
        sizesOf: (p) async => [for (final _ in p) const Size(1000, 2000)],
        filePathOf: (p) => 'p$p',
      );
      final g = SpreadGeometry(
        viewport: const Size(400, 800),
        content: const Size(400, 800),
      );
      c.registerGeometry(0, g);
      // Segundo balão: página 1000x2000 → conteúdo 400x800 (escala 0,4): centro ≈ (80, 620)
      expect(await c.selecionarBalaoEm(const Offset(80, 620)), isTrue);
      expect(c.currentTransform.scale, greaterThan(1));
      expect(
        await c.selecionarBalaoEm(const Offset(200, 400)),
        isFalse,
      ); // fora de balões
      c.dispose();
    },
  );
}
