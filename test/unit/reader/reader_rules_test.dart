import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/domain/entities/reading_progress.dart';
import 'package:komi/domain/enums/enums.dart';
import 'package:komi/domain/reader/progress_rules.dart';
import 'package:komi/domain/reader/reader_models.dart';
import 'package:komi/domain/reader/spreads.dart';
import 'package:komi/domain/reader/tap_zones.dart';
import 'package:komi/features/reader/application/view_math.dart';

void main() {
  group('buildSpreads (RF-007, RN-013)', () {
    test('página única', () {
      expect(buildSpreads(3, PageMode.single), [
        [0],
        [1],
        [2],
      ]);
    });
    test('dupla: primeira isolada e pares em seguida', () {
      expect(buildSpreads(5, PageMode.double), [
        [0],
        [1, 2],
        [3, 4],
      ]);
    });
    test('dupla: última isolada quando sobra', () {
      expect(buildSpreads(6, PageMode.double), [
        [0],
        [1, 2],
        [3, 4],
        [5],
      ]);
    });
    test('casos-limite', () {
      expect(buildSpreads(0, PageMode.double), isEmpty);
      expect(buildSpreads(1, PageMode.double), [
        [0],
      ]);
    });
    test('spreadIndexOf localiza a página', () {
      final s = buildSpreads(6, PageMode.double);
      expect(spreadIndexOf(s, 0), 0);
      expect(spreadIndexOf(s, 2), 1);
      expect(spreadIndexOf(s, 5), 3);
      expect(spreadIndexOf(s, 99), 3);
    });
  });

  group('tapActionFor (RF-006)', () {
    test('centro alterna controles', () {
      expect(
        tapActionFor(50, 100, ReadingDirection.ltr),
        TapAction.toggleControls,
      );
    });
    test('LTR: direita avança, esquerda volta', () {
      expect(tapActionFor(90, 100, ReadingDirection.ltr), TapAction.next);
      expect(tapActionFor(10, 100, ReadingDirection.ltr), TapAction.previous);
    });
    test('RTL: esquerda avança, direita volta', () {
      expect(tapActionFor(10, 100, ReadingDirection.rtl), TapAction.next);
      expect(tapActionFor(90, 100, ReadingDirection.rtl), TapAction.previous);
    });
  });

  group('progresso (RF-010)', () {
    final now = DateTime(2026, 11, 27);
    test('percentual pela página mais avançada', () {
      expect(progressPercent(0, 10), 10);
      expect(progressPercent(9, 10), 100);
      expect(progressPercent(0, 0), 0);
    });
    test('voltar páginas não reduz a mais avançada', () {
      final p1 = advanceProgress(
        comicId: 1,
        previous: null,
        visiblePages: [7],
        pageCount: 10,
        now: now,
      );
      final p2 = advanceProgress(
        comicId: 1,
        previous: p1,
        visiblePages: [2],
        pageCount: 10,
        now: now,
      );
      expect(p2.currentPage, 2);
      expect(p2.highestPage, 7);
      expect(p2.progressPercent, 80);
      expect(p2.lastReadAt, now);
    });
    test(
      'spread duplo: atual é a primeira, mais avançada é a última visível',
      () {
        final p = advanceProgress(
          comicId: 1,
          previous: null,
          visiblePages: [3, 4],
          pageCount: 5,
          now: now,
        );
        expect(p.currentPage, 3);
        expect(p.highestPage, 4);
        expect(p.progressPercent, 100);
      },
    );
  });

  group('resolveStartPage (recuperação)', () {
    ReadingProgress at(int page) => ReadingProgress(
      comicId: 1,
      currentPage: page,
      highestPage: page,
      progressPercent: 0,
      updatedAt: DateTime(2026),
    );
    ReadingStateSnapshot snap(int id, int page, {bool valid = true}) =>
        ReadingStateSnapshot(
          id: id,
          comicId: 1,
          page: page,
          zoomScale: 1,
          panX: 0,
          panY: 0,
          savedAt: DateTime(2026),
          isValid: valid,
        );

    test('sem progresso abre na primeira página', () {
      expect(
        resolveStartPage(progress: null, history: [], pageCount: 5).page,
        0,
      );
    });
    test('progresso válido é usado', () {
      expect(
        resolveStartPage(progress: at(3), history: [], pageCount: 5).page,
        3,
      );
    });
    test('progresso inválido recorre ao estado válido anterior', () {
      final r = resolveStartPage(
        progress: at(40),
        history: [snap(9, 40), snap(8, 39, valid: false), snap(7, 2)],
        pageCount: 5,
      );
      expect(r.page, 2);
      expect(r.recovered, isTrue);
      expect(r.invalidSnapshotIds, [9]);
    });
    test('sem estado válido abre na primeira página', () {
      final r = resolveStartPage(
        progress: at(40),
        history: [snap(1, 30)],
        pageCount: 5,
      );
      expect(r.page, 0);
      expect(r.invalidSnapshotIds, [1]);
    });
  });

  group('SpreadGeometry (RF-008)', () {
    final g = SpreadGeometry(
      viewport: const Size(400, 800),
      content: const Size(400, 600),
    );

    test('conteúdo menor que a tela fica centralizado', () {
      final t = g.identity;
      expect(t.scale, 1);
      expect(g.baseRect.top, 100);
      expect(t.dy, 0);
    });
    test('zoom limitado entre 1× e 5×', () {
      expect(g.clamp(const PageTransform(scale: 0.2, dx: 0, dy: 0)).scale, 1);
      expect(g.clamp(const PageTransform(scale: 9, dx: 0, dy: 0)).scale, 5);
    });
    test('deslocamento não passa das bordas', () {
      final t = g.clamp(const PageTransform(scale: 2, dx: 500, dy: -5000));
      expect(t.dx, 0); // borda esquerda encostada
      expect(t.dy, 800 - (100 * 2 + 600 * 2)); // borda inferior encostada
    });
    test('zoom mantém o ponto focal', () {
      final t = g.zoomAround(g.identity, 2, const Offset(200, 400));
      expect(t.dx, -200);
      expect(t.dy, -400);
    });
    test('ampliação adaptativa', () {
      expect(g.adaptiveScale(), 2.0);
      final narrow = SpreadGeometry(
        viewport: const Size(400, 800),
        content: const Size(200, 800),
      );
      expect(narrow.adaptiveScale(), 2.0);
      final small = SpreadGeometry(
        viewport: const Size(400, 800),
        content: const Size(100, 200),
      );
      expect(small.adaptiveScale(), 4.0);
    });
  });

  group('fitContentSize', () {
    const vp = Size(400, 800);
    const page = Size(1000, 1500);
    test('página inteira', () {
      expect(
        fitContentSize(
          pageSizes: [page],
          viewport: vp,
          fit: FitMode.page,
          devicePixelRatio: 2,
        ),
        const Size(400, 600),
      );
    });
    test('largura e altura', () {
      expect(
        fitContentSize(
          pageSizes: [page],
          viewport: vp,
          fit: FitMode.width,
          devicePixelRatio: 2,
        ),
        const Size(400, 600),
      );
      final h = fitContentSize(
        pageSizes: [page],
        viewport: vp,
        fit: FitMode.height,
        devicePixelRatio: 2,
      );
      expect(h.height, 800);
      expect(h.width, closeTo(533.3, 0.1));
    });
    test('original 1:1 em pixels físicos', () {
      expect(
        fitContentSize(
          pageSizes: [page],
          viewport: vp,
          fit: FitMode.original,
          devicePixelRatio: 2,
        ),
        const Size(500, 750),
      );
    });
    test('spread duplo soma as proporções', () {
      expect(
        fitContentSize(
          pageSizes: [page, page],
          viewport: vp,
          fit: FitMode.width,
          devicePixelRatio: 2,
        ),
        const Size(400, 300),
      );
    });
  });
}
