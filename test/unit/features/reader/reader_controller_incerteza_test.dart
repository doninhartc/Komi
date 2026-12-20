import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:komi/domain/enums/enums.dart';

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/vision/classic_bubble_detector.dart';
import 'package:komi/domain/entities/reader_settings.dart';
import 'package:komi/domain/reader/reader_models.dart';
import 'package:komi/domain/repositories/progress_tracker.dart';
import 'package:komi/features/reader/application/balloon_navigation.dart';
import 'package:komi/features/reader/application/balloon_service.dart';
import 'package:komi/features/reader/application/reader_controller.dart';
import 'package:komi/features/reader/application/reader_providers.dart';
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
  _voltarTests();
  _destaqueTests();
  _tuningTests();
  _corridaTests();
  _autoTests();
  _removerTests();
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
        tuning: () =>
            const BubbleTuning(avancado: true, avancoAutomatico: true),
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
        tuning: () =>
            const BubbleTuning(avancado: true, avancoAutomatico: true),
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

void _removerTests() {
  test('remover balão em foco o tira da sequência e persiste', () async {
    final arq = File('${Directory.systemTemp.createTempSync().path}/c.json');
    final servico = _ServicoReal(arq);
    final c = ReaderController(
      document: const ReaderDocument(
        title: 't',
        pages: [FilePageRef('a', label: 'a')],
      ),
      tracker: _Rastreador(),
      settings: const ReaderSettings(bubbleZoomEnabled: true),
      startPage: 0,
      tuning: () => const BubbleTuning(avancado: true, avancoAutomatico: true),
      balloons: servico,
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
    await c.next();
    expect(c.temBalaoEmFoco, isTrue);
    await c.removerBalaoEmFoco();
    expect(c.temBalaoEmFoco, isFalse);
    expect((await servico.balloonsOf('p0'))!.length, 1);
    expect(arq.existsSync(), isTrue);
    c.dispose();
  });
}

class _ServicoReal extends BalloonService {
  _ServicoReal(File f) : super(arquivoCorrecoes: () async => f);
  final _base = const [
    BubbleBox(100, 100, 300, 200),
    BubbleBox(100, 1500, 300, 1600),
  ];
  final _removidos = <String>{};
  @override
  Future<List<BubbleBox>?> balloonsOf(String caminhoArquivo) async => [
    for (final b in _base)
      if (!_removidos.contains('${b.y0}')) b,
  ];
  @override
  Future<void> removerBalao(String caminhoArquivo, BubbleBox caixa) async {
    _removidos.add('${caixa.y0}');
    await super.removerBalao(caminhoArquivo, caixa);
  }
}

void _autoTests() {
  test(
    'tempoDePermanencia: mais rápido = menos tempo; balão grande = mais',
    () {
      const k = Size(400, 800);
      const pequeno = Rect.fromLTWH(0, 0, 40, 40);
      const grande = Rect.fromLTWH(0, 0, 300, 400);
      expect(
        tempoDePermanencia(1, pequeno, k),
        lessThan(tempoDePermanencia(0, pequeno, k)),
      );
      expect(
        tempoDePermanencia(0.5, grande, k),
        greaterThan(tempoDePermanencia(0.5, pequeno, k)),
      );
    },
  );

  test('automático avança após o tempo e pausa/retoma por pressão', () {
    fakeAsync((async) {
      final c = ReaderController(
        document: const ReaderDocument(
          title: 't',
          pages: [FilePageRef('a', label: 'a')],
        ),
        tracker: _Rastreador(),
        settings: const ReaderSettings(
          bubbleZoomEnabled: true,
          bubbleZoomMode: BubbleZoomMode.auto,
          bubbleZoomSpeed: 1,
        ),
        startPage: 0,
        tuning: () =>
            const BubbleTuning(avancado: true, avancoAutomatico: true),
        balloons: _Servico(const [
          BubbleBox(100, 100, 300, 200),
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
      c.next();
      async.flushMicrotasks();
      final primeiro = c.currentTransform;
      c.pausarAuto();
      async.elapse(const Duration(seconds: 30));
      expect(c.currentTransform.dy, primeiro.dy); // pausado: não avançou
      c.retomarAuto();
      async.elapse(const Duration(seconds: 4)); // velocidade máxima: ~2–3,2 s
      async.flushMicrotasks();
      expect(c.currentTransform.dy, isNot(primeiro.dy)); // foi para o 2º balão
      c.dispose();
    });
  });
}

class _ServicoLento extends BalloonService {
  final liberacao = Completer<void>();
  @override
  Future<List<BubbleBox>?> balloonsOf(String caminho) async {
    if (caminho == 'p0') await liberacao.future;
    return caminho == 'p0'
        ? const [BubbleBox(100, 100, 300, 200)]
        : const [BubbleBox(100, 1500, 300, 1600)];
  }
}

void _corridaTests() {
  test('detecção lenta da página antiga não vale na página nova', () async {
    final s = _ServicoLento();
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
      tuning: () => const BubbleTuning(avancado: true, avancoAutomatico: true),
      balloons: s,
      sizesOf: (p) async => [for (final _ in p) const Size(1000, 2000)],
      filePathOf: (p) => 'p$p',
    );
    final g = SpreadGeometry(
      viewport: const Size(400, 800),
      content: const Size(400, 800),
    );
    c.registerGeometry(0, g);
    c.registerGeometry(1, g);
    final pendente = c.next(); // detecção da página 0 fica esperando
    await Future<void>.delayed(Duration.zero);
    c.onPageChanged(1);
    s.liberacao.complete();
    await pendente;
    expect(
      c.currentTransform.scale,
      1.0,
      reason: 'resultado antigo descartado',
    );
    await c.next(); // agora usa os balões da página 1 (embaixo: y ≈ 1550/2000)
    expect(c.currentTransform.scale, greaterThan(1));
    expect(c.currentTransform.dy, lessThan(-500)); // foco na parte de baixo
    c.dispose();
  });
}

void _tuningTests() {
  test(
    'BubbleTuning: limiar a partir da sensibilidade e leitura tolerante',
    () {
      expect(const BubbleTuning().limiarScore, closeTo(0.5, 1e-9));
      expect(
        const BubbleTuning(sensibilidade: 1).limiarScore,
        closeTo(0.2, 1e-9),
      );
      expect(BubbleTuning.decode('0.25,0.8').margem, 0.8);
      expect(BubbleTuning.decode('lixo').sensibilidade, 0.5);
      expect(BubbleTuning.decode('9,0.1').margem, 0.7); // limitado à faixa
    },
  );
}

void _destaqueTests() {
  test(
    'padrão: o balão salta sem mexer na página, sem pausa nem números',
    () async {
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
        // Dois balões em zona cinzenta de ordem: no modo avançado pausaria.
        balloons: _Servico(const [
          BubbleBox(40, 100, 160, 180),
          BubbleBox(220, 140, 340, 220),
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
      expect(c.balaoSaltando, isNull);
      await c.next();
      expect(c.candidatos, isEmpty);
      expect(c.currentTransform.scale, 1.0); // a página não amplia
      final primeiro = c.balaoSaltando;
      expect(primeiro, isNotNull);
      await c.next();
      expect(c.balaoSaltando, isNot(primeiro)); // o anterior volta ao normal
      await c.previous();
      expect(c.balaoSaltando, primeiro);
      expect(c.autoAtivo, isFalse);
      expect(
        await c.selecionarBalaoEm(const Offset(60, 60)),
        isFalse,
      ); // sem modo manual
      c.dispose();
    },
  );
}

void _voltarTests() {
  test('voltar de página chega no último balão dela', () async {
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
      startPage: 1,
      // Mesmos 2 balões nas duas páginas; ordem por proximidade: topo, depois baixo.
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
    c.registerGeometry(1, g);
    await c.previous(); // sem balão em foco: pede a página anterior
    c.onPageChanged(0);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final r = c.balaoSaltando;
    expect(r, isNotNull);
    expect(r!.top, greaterThan(500)); // o de baixo (último na ordem)
    c.dispose();
  });
}
