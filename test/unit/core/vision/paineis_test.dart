import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/core/vision/paineis.dart';
import 'package:komi/features/reader/application/balloon_navigation.dart';

/// Página branca com quadros pintados com ruído (arte), como num quadrinho.
img.Image pagina(int w, int h, List<Rect> quadros) {
  final im = img.Image(width: w, height: h)
    ..clear(img.ColorRgb8(255, 255, 255));
  for (final q in quadros) {
    for (var y = q.top.toInt(); y < q.bottom.toInt(); y++) {
      for (var x = q.left.toInt(); x < q.right.toInt(); x++) {
        final v = 40 + ((x * 7 + y * 13) % 120);
        im.setPixelRgb(x, y, v, v ~/ 2, 100);
      }
    }
  }
  return im;
}

void main() {
  _pagina8Real();
  _semVolta();
  test('acha quadros pelas calhas: faixa larga em cima e três embaixo', () {
    const topo = Rect.fromLTWH(20, 20, 560, 300);
    final baixo = [
      for (var i = 0; i < 3; i++) Rect.fromLTWH(20.0 + i * 190, 350, 180, 200),
    ];
    final p = segmentarPaineis(pagina(600, 900, [topo, ...baixo]))!;
    final folhas = p.folhasEmOrdem(rtl: false);
    expect(folhas.length, 4);
    expect(folhas.first.area.top, lessThan(40)); // topo primeiro
    expect(folhas[1].area.left, lessThan(folhas[2].area.left)); // LTR
    final rtl = p.folhasEmOrdem(rtl: true);
    expect(
      rtl[1].area.left,
      greaterThan(rtl[2].area.left),
    ); // RTL: direita primeiro
  });

  test('layout em L: quadro alto à esquerda e dois empilhados à direita', () {
    final p = segmentarPaineis(
      pagina(600, 900, [
        const Rect.fromLTWH(20, 20, 250, 860),
        const Rect.fromLTWH(300, 20, 280, 400),
        const Rect.fromLTWH(300, 450, 280, 430),
      ]),
    )!;
    final f = p.folhasEmOrdem(rtl: false);
    expect(f.length, 3);
    expect(f[0].area.left, lessThan(100)); // alto à esquerda
    expect(
      f[1].area.top,
      lessThan(f[2].area.top),
    ); // depois cima-direita, baixo-direita
  });

  test('arte sangrada sem calhas: um quadro só (null)', () {
    expect(
      segmentarPaineis(pagina(600, 900, [const Rect.fromLTWH(0, 0, 600, 900)])),
      isNull,
    );
  });

  test('todos os balões entram na ordem por quadros, e o 3º balão do quadro largo vem antes dos quadros de baixo', () {
    const larga = Rect.fromLTWH(0, 0, 585, 230);
    final p = segmentarPaineis(
      pagina(600, 900, [
        const Rect.fromLTWH(0, 0, 600, 300),
        for (var i = 0; i < 3; i++)
          Rect.fromLTWH(20.0 + i * 190, 340, 180, 200),
      ]),
    )!;
    // Balões do quadro largo: dois no alto à esquerda/centro e o terceiro embaixo à direita.
    const a1 = Rect.fromLTWH(60, 20, 120, 50);
    const a2 = Rect.fromLTWH(300, 40, 100, 50);
    const a3 = Rect.fromLTWH(440, 230, 130, 50);
    const b1 = Rect.fromLTWH(30, 400, 100, 40);
    const b2 = Rect.fromLTWH(230, 400, 100, 40);
    const b3 = Rect.fromLTWH(420, 400, 100, 40);
    final ordem = ordenarPorPaineis(
      [b3, a3, b1, a1, b2, a2],
      rtl: false,
      pagina: const Rect.fromLTWH(0, 0, 600, 900),
      painel: p,
    );
    expect(ordem, [a1, a2, a3, b1, b2, b3]);
    expect(larga.width, 585); // (referência do layout real, página 8)
  });
}

void _pagina8Real() {
  test('página 8 real (caso do Leonardo): os 3 balões do quadro largo vêm primeiro', () {
    final d = jsonDecode(
      File('test/fixtures/hq_pagina8.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Rect r(List<dynamic> b) => Rect.fromLTRB(
      (b[0] as int).toDouble(),
      (b[1] as int).toDouble(),
      (b[2] as int).toDouble(),
      (b[3] as int).toDouble(),
    );
    final baloes = [for (final b in d['baloes'] as List) r(b as List)];
    final quadros = [for (final q in d['quadros'] as List) r(q as List)];
    final painel = Painel(
      Rect.fromLTWH(
        0,
        0,
        (d['w'] as int).toDouble(),
        (d['h'] as int).toDouble(),
      ),
      filhos: [for (final q in quadros) Painel(q)],
    );
    final pagina = painel.area;
    final ordem = ordenarPorPaineis(
      baloes,
      rtl: false,
      pagina: pagina,
      painel: painel,
    );
    expect(ordem.length, baloes.length); // nenhum fica de fora
    expect(ordem.toSet(), baloes.toSet());
    final largo = quadros.first; // quadro largo do topo
    final nele = baloes.where((b) => largo.contains(b.center)).length;
    expect(nele, 3);
    for (final b in ordem.take(3)) {
      expect(
        largo.contains(b.center),
        isTrue,
        reason: '$b deveria estar entre os 3 primeiros',
      );
    }
  });
}

void _semVolta() {
  test('página 8 real: dentro do quadro, nunca volta para cima (sem "pula e volta")', () {
    final d = jsonDecode(
      File('test/fixtures/hq_pagina8.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Rect r(List<dynamic> b) => Rect.fromLTRB(
      (b[0] as int).toDouble(),
      (b[1] as int).toDouble(),
      (b[2] as int).toDouble(),
      (b[3] as int).toDouble(),
    );
    final baloes = [for (final b in d['baloes'] as List) r(b as List)];
    final quadros = [for (final q in d['quadros'] as List) r(q as List)];
    final painel = Painel(
      Rect.fromLTWH(
        0,
        0,
        (d['w'] as int).toDouble(),
        (d['h'] as int).toDouble(),
      ),
      filhos: [for (final q in quadros) Painel(q)],
    );
    final ordem = ordenarPorPaineis(
      baloes,
      rtl: false,
      pagina: painel.area,
      painel: painel,
    );
    final indices = [for (final b in ordem) baloes.indexOf(b)];
    // Quadro largo, 3 quadros do meio e quadro grande de baixo, linha a linha.
    expect(indices, [1, 2, 6, 13, 8, 10, 5, 11, 4, 0, 3, 7, 12, 9]);
    // Propriedade: um balão nunca vem depois de outro bem mais abaixo dele
    // (mais que a altura do balão) dentro do mesmo quadro.
    for (final q in quadros) {
      final nele = [
        for (final b in ordem)
          if (q.contains(b.center)) b,
      ];
      for (var i = 0; i + 1 < nele.length; i++) {
        expect(
          nele[i + 1].center.dy,
          greaterThanOrEqualTo(nele[i].center.dy - nele[i].height),
          reason: 'voltou para cima no quadro $q',
        );
      }
    }
  });
}
