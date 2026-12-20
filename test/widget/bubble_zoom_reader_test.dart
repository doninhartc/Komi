// Valida o Bubble Zoom na tela do leitor, no PC: automático, ordem incerta,
// toque num balão, pausa e remover/adicionar balão (RF-015 a RF-021).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/shared/icons/komi_icon.dart';
import 'package:image/image.dart' as img;
import 'package:komi/core/vision/classic_bubble_detector.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/repositories/drift_settings_repository.dart';
import 'package:komi/domain/entities/reader_settings.dart';
import 'package:komi/domain/enums/enums.dart';
import 'package:komi/domain/reader/reader_models.dart';
import 'package:komi/domain/repositories/progress_tracker.dart';
import 'package:komi/features/reader/application/balloon_service.dart';
import 'package:komi/features/reader/application/reader_providers.dart';
import 'package:komi/features/reader/ui/reader_screen.dart';
import 'package:komi/features/reader/ui/spread_view.dart';

import '../unit/database/test_database.dart';

class _Tracker implements ProgressTracker {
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

class _Balloons extends BalloonService {
  _Balloons(this.base)
    : super(
        arquivoCorrecoes: () async =>
            File('${Directory.systemTemp.createTempSync().path}/c.json'),
      );
  final List<BubbleBox> base;
  final adicionados = <BubbleBox>[];
  final removidos = <BubbleBox>[];
  @override
  Future<List<BubbleBox>?> balloonsOf(String _) async => [
    for (final b in base)
      if (!removidos.contains(b)) b,
    ...adicionados,
  ];
  @override
  Future<void> removerBalao(String _, BubbleBox c) async => removidos.add(c);
  @override
  Future<void> adicionarBalao(String _, BubbleBox c) async =>
      adicionados.add(c);
}

void main() {
  // Leitura de arquivo e decodificação são E/S real: roda fora do relógio falso.
  Future<void> assentar(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  // Toque simples só é entregue após a janela de duplo toque (300 ms).
  Future<void> toque(WidgetTester t, Offset o) async {
    await t.tapAt(o);
    await assentar(t);
  }

  late AppDatabase db;
  late String pagina;

  setUpAll(() {
    final dir = Directory.systemTemp.createTempSync();
    pagina = '${dir.path}/p.png';
    File(pagina)
        .writeAsBytesSync(img.encodePng(img.Image(width: 400, height: 800)));
  });

  Future<(_Balloons, ReaderSettings)> abrir(
    WidgetTester t,
    List<BubbleBox> caixas, {
    BubbleZoomMode modo = BubbleZoomMode.auto,
    bool avancado = true,
  }) async {
    await t.binding.setSurfaceSize(const Size(400, 800));
    db = createTestDatabase();
    final id = await DriftComicRepository(db).insert(sampleDraft('Teste'));
    final comic = (await DriftComicRepository(db).getById(id))!;
    final settings = ReaderSettings(
      bubbleZoomEnabled: true,
      bubbleZoomMode: modo,
      bubbleZoomSpeed: 1,
    );
    // A tela relê as preferências do banco, então elas precisam estar lá.
    await DriftSettingsRepository(db).save(settings);
    // Recursos avançados ligados nos testes (o padrão só destaca os balões).
    await DriftPreferencesRepository(db).set(
      bubbleTuningPrefKey,
      BubbleTuning(
        avancado: avancado,
        avancoAutomatico: avancado && modo == BubbleZoomMode.auto,
      ).encode(),
    );
    final balloons = _Balloons(caixas);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          balloonServiceProvider.overrideWithValue(balloons),
          openComicProvider(id).overrideWith(
            (ref) async => OpenedComic(
              comic: comic,
              document: ReaderDocument(
                title: 't',
                pages: [FilePageRef(pagina, label: 'p')],
              ),
              startPage: 0,
              tracker: _Tracker(),
              settings: settings,
            ),
          ),
        ],
        child: MaterialApp(home: ReaderScreen(comicId: id)),
      ),
    );
    await assentar(t);
    return (balloons, settings);
  }

  Future<void> fechar(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(Duration.zero);
    await db.close();
    await t.binding.setSurfaceSize(null);
  }

  // Página 400x800 = tela: coordenadas da imagem = da tela.
  const topo = BubbleBox(40, 60, 200, 140);
  const meio = BubbleBox(40, 400, 200, 480);
  Offset centro(BubbleBox b) => Offset((b.x0 + b.x1) / 2, (b.y0 + b.y1) / 2);

  // O Transform do zoom é o de maior escala entre os do SpreadView.
  Matrix4 matriz(WidgetTester t) {
    final saltos = find
        .descendant(
          of: find.byKey(const ValueKey('baloes-saltando')),
          matching: find.byType(Transform),
        )
        .evaluate()
        .toSet();
    final todos = [
      for (final e
          in find
              .descendant(
                of: find.byType(SpreadView),
                matching: find.byType(Transform),
              )
              .evaluate())
        if (!saltos.contains(e)) (e.widget as Transform).transform,
    ];
    todos.sort(
      (a, b) => b.getMaxScaleOnAxis().compareTo(a.getMaxScaleOnAxis()),
    );
    return todos.first;
  }

  testWidgets(
    'toque avança ao 1º balão (zoom) e o automático segue sozinho para o 2º',
    (t) async {
      await abrir(t, const [topo, meio]);
      expect(matriz(t).getMaxScaleOnAxis(), 1.0);
      await toque(t, const Offset(380, 780));
      final primeiro = matriz(t).clone();
      expect(primeiro.getMaxScaleOnAxis(), greaterThan(1.5));
      // Velocidade máxima: ~2,1 s por balão; aos 3 s já está no 2º.
      await t.pump(const Duration(seconds: 3));
      await assentar(t);
      final segundo = matriz(t);
      expect(segundo.getMaxScaleOnAxis(), greaterThan(1.5));
      expect(segundo.getTranslation().y, isNot(primeiro.getTranslation().y));
      await fechar(t);
    },
  );

  testWidgets('pressão longa mostra o ícone de pausa e soltar o tira', (
    t,
  ) async {
    await abrir(t, const [topo, meio]);
    await toque(t, const Offset(380, 780));
    final g = await t.startGesture(const Offset(200, 600));
    await t.pump(const Duration(milliseconds: 700));
    expect(
      find.byWidgetPredicate((w) => w is KomiIcon && w.icon == Icons.pause),
      findsOneWidget,
    );
    final congelado = matriz(t).getTranslation().y;
    await t.pump(
      const Duration(seconds: 6),
    ); // muito além do tempo de permanência
    expect(
      matriz(t).getTranslation().y,
      congelado,
      reason: 'pausado não avança',
    );
    await g.up();
    await t.pump(const Duration(milliseconds: 100));
    expect(
      find.byWidgetPredicate((w) => w is KomiIcon && w.icon == Icons.pause),
      findsNothing,
    );
    await fechar(t);
  });

  testWidgets('ordem incerta mostra candidatos numerados e escolher continua', (
    t,
  ) async {
    // Desnível parcial: zona cinzenta → pausa e numera.
    await abrir(t, const [
      BubbleBox(40, 100, 160, 180),
      BubbleBox(220, 140, 340, 220),
    ], modo: BubbleZoomMode.manual);
    await toque(t, const Offset(380, 780));
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await t.tap(find.text('2'));
    await assentar(t);
    expect(find.text('1'), findsNothing);
    await fechar(t);
  });

  testWidgets(
    'manual: pressão longa fora de balão adiciona; em balão em foco remove',
    (t) async {
      final (b, _) = await abrir(t, const [
        topo,
        meio,
      ], modo: BubbleZoomMode.manual);
      // Adicionar: pressão longa fora de balão e dois toques nos cantos.
      final g = await t.startGesture(const Offset(300, 300));
      await t.pump(const Duration(milliseconds: 700));
      await g.up();
      await t.pump(const Duration(milliseconds: 300));
      await toque(t, const Offset(250, 250));
      await toque(t, const Offset(350, 330));
      expect(b.adicionados, hasLength(1));

      // Remover: foca o balão do topo por toque e pressão longa nele.
      await toque(t, centro(topo));
      final g2 = await t.startGesture(const Offset(200, 400));
      await t.pump(const Duration(milliseconds: 700));
      await g2.up();
      await assentar(t);
      expect(find.text('Remover este balão?'), findsOneWidget);
      await t.tap(find.text('Remover'));
      await assentar(t);
      expect(b.removidos, hasLength(1));
      await fechar(t);
    },
  );

  testWidgets('padrão: o balão salta por cima da página, que não se mexe', (
    t,
  ) async {
    await abrir(t, const [topo, meio], avancado: false);
    final saltos = find.byKey(const ValueKey('baloes-saltando'));
    expect(saltos, findsNothing);
    await toque(t, const Offset(380, 780));
    expect(saltos, findsOneWidget);
    expect(
      find.descendant(of: saltos, matching: find.byType(ClipRRect)),
      findsOneWidget,
    );
    expect(matriz(t).getMaxScaleOnAxis(), 1.0); // página sem zoom
    await toque(t, const Offset(380, 780)); // 2º balão
    expect(saltos, findsOneWidget);
    await t.pump(const Duration(seconds: 6)); // sem avanço por tempo
    expect(saltos, findsOneWidget);
    await fechar(t);
  });
}
