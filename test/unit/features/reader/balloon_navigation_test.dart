import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/vision/classic_bubble_detector.dart';
import 'package:komi/features/reader/application/balloon_navigation.dart';
import 'package:komi/features/reader/application/view_math.dart';

void main() {
  _proximidadeTests();
  _saltoTests();
  _incertezaTests();
  _pontoTests();
  group('ordenarLeitura', () {
    final a = const Rect.fromLTWH(100, 0, 80, 40); // linha 1, à esquerda
    final b = const Rect.fromLTWH(300, 0, 80, 40); // linha 1, à direita
    final c = const Rect.fromLTWH(200, 500, 80, 40); // linha 2

    test('LTR: linha por linha, da esquerda para a direita', () {
      expect(ordenarLeitura([c, b, a], rtl: false), [a, b, c]);
    });

    test('RTL: linha por linha, da direita para a esquerda', () {
      expect(ordenarLeitura([c, a, b], rtl: true), [b, a, c]);
    });

    test('lista vazia', () {
      expect(ordenarLeitura(const [], rtl: false), isEmpty);
    });
  });

  group('caixaNoConteudo', () {
    test('página única: escala pela altura do conteúdo', () {
      final r = caixaNoConteudo(
        const BubbleBox(100, 200, 300, 400),
        paginaNoSpread: 0,
        tamanhosPaginas: const [Size(1000, 2000)],
        conteudo: const Size(500, 1000), // mesma proporção, metade
      );
      expect(r, const Rect.fromLTRB(50, 100, 150, 200));
    });

    test('segunda página do spread é deslocada pela largura da primeira', () {
      final r = caixaNoConteudo(
        const BubbleBox(0, 0, 100, 100),
        paginaNoSpread: 1,
        tamanhosPaginas: const [Size(1000, 2000), Size(1000, 2000)],
        conteudo: const Size(1000, 1000), // cada página: 500 de largura
      );
      expect(r.left, closeTo(500, 1e-6)); // desloca pela largura da 1ª
      expect(r.width, closeTo(50, 1e-6));
    });
  });

  group('transformaParaCaixa', () {
    test('centraliza a caixa na tela e a amplia para caber com folga', () {
      final g = SpreadGeometry(
        viewport: const Size(400, 800),
        content: const Size(1000, 1400),
      );
      final caixa = const Rect.fromLTWH(400, 650, 200, 100);
      final t = transformaParaCaixa(g, caixa);

      // caixa cabe com margem 0,9 na largura: 400 * 0,9 / 200 = 1,8
      expect(t.scale, closeTo(1.8, 1e-6));
      // centro da caixa na tela = centro da viewport
      final cxTela = t.dx + (g.baseRect.left + caixa.center.dx) * t.scale;
      final cyTela = t.dy + (g.baseRect.top + caixa.center.dy) * t.scale;
      expect(cxTela, closeTo(200, 1e-6));
      expect(cyTela, closeTo(400, 1e-6));
    });

    test('ampliação não passa do máximo do zoom', () {
      final g = SpreadGeometry(
        viewport: const Size(400, 800),
        content: const Size(1000, 1400),
      );
      final t = transformaParaCaixa(g, const Rect.fromLTWH(500, 700, 2, 2));
      expect(t.scale, SpreadGeometry.maxScale);
    });
  });
}

void _incertezaTests() {
  group('ordenarLeituraComIncerteza', () {
    test('linhas bem separadas: nada incerto', () {
      final r = ordenarLeituraComIncerteza([
        const Rect.fromLTWH(0, 0, 80, 40),
        const Rect.fromLTWH(300, 0, 80, 40),
        const Rect.fromLTWH(0, 500, 80, 40),
      ], rtl: false);
      expect(r.incertas, isEmpty);
    });

    test('desnível parcial entre vizinhos: ambos incertos', () {
      // dy = 20, altura média 40 → 50%, zona cinzenta
      final r = ordenarLeituraComIncerteza([
        const Rect.fromLTWH(0, 0, 80, 40),
        const Rect.fromLTWH(300, 20, 80, 40),
        const Rect.fromLTWH(0, 600, 80, 40),
      ], rtl: false);
      expect(r.incertas, {0, 1});
    });
  });

  group('transformaParaCaixa (RF-016)', () {
    test('elemento maior que a tela fica inteiro: zoom 1 (página inteira)', () {
      final g = SpreadGeometry(
        viewport: const Size(400, 800),
        content: const Size(400, 800),
      );
      final t = transformaParaCaixa(g, const Rect.fromLTWH(0, 0, 400, 700));
      expect(t.scale, SpreadGeometry.minScale);
    });
  });
}

void _pontoTests() {
  test('pontoNaPagina é o inverso de caixaNoConteudo', () {
    const tam = [Size(1000, 2000), Size(1000, 2000)];
    const cont = Size(1000, 1000);
    final r = caixaNoConteudo(
      const BubbleBox(100, 200, 300, 400),
      paginaNoSpread: 1,
      tamanhosPaginas: tam,
      conteudo: cont,
    );
    final p = pontoNaPagina(r.topLeft, tamanhosPaginas: tam, conteudo: cont)!;
    expect(p.pagina, 1);
    expect(p.ponto.dx, closeTo(100, 1e-6));
    expect(p.ponto.dy, closeTo(200, 1e-6));
    expect(
      pontoNaPagina(
        const Offset(5000, 0),
        tamanhosPaginas: tam,
        conteudo: cont,
      ),
      isNull,
    );
  });
}

void _saltoTests() {
  group('balaoSaltando', () {
    const limite = Rect.fromLTWH(0, 0, 400, 800);
    test('cresce 30% em torno do centro', () {
      final g = balaoSaltando(
        const Rect.fromLTWH(100, 100, 100, 50),
        const [],
        1.3,
        limite,
      );
      expect(g.width, closeTo(130, 1e-6));
      expect(g.center, const Offset(150, 125));
    });
    test('encosta na borda da página em vez de sair', () {
      final g = balaoSaltando(
        const Rect.fromLTWH(0, 0, 100, 50),
        const [],
        1.3,
        limite,
      );
      expect(g.left, 0);
      expect(g.top, 0);
    });
    test('não cobre o balão vizinho: cresce menos ou nada', () {
      const vizinho = Rect.fromLTWH(105, 100, 100, 50); // quase encostado
      final g = balaoSaltando(
        const Rect.fromLTWH(0, 100, 100, 50),
        const [vizinho],
        1.3,
        limite,
      );
      expect(g.overlaps(vizinho.inflate(2)), isFalse);
    });
  });
}

void _quadrosTests() {
  const pagina = Rect.fromLTWH(0, 0, 400, 800);
  test('termina o quadro antes de descer ao seguinte', () {
    // Quadro de cima: 3 balões em L. Quadro de baixo: 2 balões. Há 200 px de vazio entre eles.
    const a1 = Rect.fromLTWH(20, 20, 80, 40);
    const a2 = Rect.fromLTWH(250, 30, 80, 40);
    const a3 = Rect.fromLTWH(30, 80, 80, 40);
    const b1 = Rect.fromLTWH(40, 400, 80, 40);
    const b2 = Rect.fromLTWH(260, 410, 80, 40);
    final ordem = ordenarPorQuadros(
      [b2, a2, b1, a3, a1],
      rtl: false,
      pagina: pagina,
    );
    // Os 3 do quadro de cima primeiro (a1, a3 e a2 por proximidade), depois os de baixo.
    expect(ordem.sublist(0, 3).toSet(), {a1, a2, a3});
    expect(ordem.sublist(3).toSet(), {b1, b2});
    expect(ordem.first, a1);
  });

  test('quadros lado a lado na mesma faixa: direção de leitura', () {
    const esq = Rect.fromLTWH(10, 10, 80, 40);
    const dir = Rect.fromLTWH(300, 15, 80, 40);
    expect(ordenarPorQuadros([dir, esq], rtl: false, pagina: pagina), [
      esq,
      dir,
    ]);
    expect(ordenarPorQuadros([dir, esq], rtl: true, pagina: pagina), [
      dir,
      esq,
    ]);
  });
}

void _proximidadeTests() {
  _quadrosTests();
  test('nenhum balão é pulado nem repetido, em qualquer disposição', () {
    final rnd = math.Random(7);
    for (var t = 0; t < 200; t++) {
      final n = 1 + rnd.nextInt(40);
      final caixas = [
        for (var i = 0; i < n; i++)
          Rect.fromLTWH(
            rnd.nextDouble() * 340,
            rnd.nextDouble() * 740,
            20 + rnd.nextDouble() * 60,
            15 + rnd.nextDouble() * 40,
          ),
      ];
      for (final rtl in [false, true]) {
        final ordem = ordenarPorFaixas(
          caixas,
          rtl: rtl,
          pagina: const Rect.fromLTWH(0, 0, 400, 800),
        );
        expect(ordem.length, n);
        expect({...ordem}.length, caixas.toSet().length); // todos, sem repetir
        expect(ordem.toSet(), caixas.toSet());
      }
    }
  });

  const pagina = Rect.fromLTWH(0, 0, 400, 800);
  test('lê um quadro inteiro antes do vizinho, não a linha toda', () {
    // Coluna da esquerda desce e só depois vai para a direita (jeito de quadrinho).
    const a = Rect.fromLTWH(10, 10, 60, 40); // topo esquerda
    const b = Rect.fromLTWH(300, 20, 60, 40); // topo direita (mesma linha de a)
    const c = Rect.fromLTWH(10, 70, 60, 40); // logo abaixo de a (mesmo quadro)
    const d = Rect.fromLTWH(300, 80, 60, 40); // logo abaixo de b
    // Dois quadros lado a lado (esquerdo: a, c; direito: b, d): lê um inteiro
    // e depois o outro, não a linha a–b e depois c–d.
    expect(ordenarPorQuadros([b, d, c, a], rtl: false, pagina: pagina), [
      a,
      c,
      b,
      d,
    ]);
    // Em livro (por linha) seria a, b, c, d.
    expect(ordenarLeitura([a, b, c, d], rtl: false), [a, b, c, d]);
  });
  test('RTL começa pelo canto superior direito', () {
    const a = Rect.fromLTWH(10, 10, 60, 40);
    const b = Rect.fromLTWH(300, 20, 60, 40);
    expect(ordenarPorQuadros([a, b], rtl: true, pagina: pagina).first, b);
  });
}
