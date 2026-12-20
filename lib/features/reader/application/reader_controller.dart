import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/entities/reader_settings.dart';
import '../../../domain/enums/enums.dart';
import '../../../domain/reader/reader_models.dart';
import '../../../domain/reader/spreads.dart';
import '../../../domain/repositories/progress_tracker.dart';
import '../../../core/vision/classic_bubble_detector.dart' show BubbleBox;
import 'balloon_navigation.dart';
import 'bubble_tuning.dart';
import 'balloon_service.dart';
import 'view_math.dart';

/// Estado do leitor compartilhado (RF-006 a RF-011).
///
/// Não conhece a origem das páginas nem onde o progresso é salvo: recebe um
/// [ReaderDocument] e um [ProgressTracker].
class ReaderController extends ChangeNotifier {
  ReaderController({
    required this.document,
    required this.tracker,
    required ReaderSettings settings,
    required int startPage,
    this.balloons,
    this.sizesOf,
    this.filePathOf,
    this.tuning,
  }) : _settings = settings {
    _spreads = buildSpreads(document.pageCount, settings.pageMode);
    _spreadIndex = spreadIndexOf(_spreads, startPage);
    pageController = PageController(initialPage: _spreadIndex);
  }

  final ReaderDocument document;
  final ProgressTracker tracker;
  late final PageController pageController;

  /// Bubble Zoom (RF-013 a RF-015). Opcionais: sem eles o leitor funciona
  /// como antes.
  final BalloonService? balloons;
  final Future<List<Size>> Function(List<int> pages)? sizesOf;
  final String? Function(int page)? filePathOf;

  /// Ajustes do Bubble Zoom (margem, avanço automático, recursos avançados).
  final BubbleTuning Function()? tuning;
  BubbleTuning get _t => tuning?.call() ?? const BubbleTuning();

  ReaderSettings _settings;
  late List<List<int>> _spreads;
  late int _spreadIndex;
  bool _controlsVisible = false;
  bool _disposed = false;

  /// Índice do balão em foco no spread atual; -1 = página inteira.
  int _balaoAtual = -1;

  /// Ordem incerta (RF-017): enquanto houver [candidatos], a sequência está
  /// pausada e o leitor escolhe o próximo balão. Rects no espaço do conteúdo.
  List<Rect> _quadros = const [];
  List<({String arquivo, BubbleBox caixa})> _origens = const [];
  int? _quadrosSpread;
  Set<int> _incertas = const {};
  final _resolvidas = <int>{};
  List<int> _candidatos = const [];

  List<({int numero, Rect caixa})> get candidatos => [
    for (var k = 0; k < _candidatos.length; k++)
      (numero: k + 1, caixa: _quadros[_candidatos[k]]),
  ];

  /// Escolhe o candidato [numero] (1-based) e segue a sequência dali.
  void escolherCandidato(int numero) {
    if (numero < 1 || numero > _candidatos.length) return;
    final indice = _candidatos[numero - 1];
    _resolvidas.addAll(_candidatos);
    _candidatos = const [];
    _focarBalao(indice, _quadros);
  }

  final _transforms = <int, ValueNotifier<PageTransform>>{};
  final _geometries = <int, SpreadGeometry>{};
  Timer? _progressTimer;
  Timer? _transformTimer;
  int? _pendingTransformSpread;

  static const _progressDelay = Duration(milliseconds: 400);
  static const _transformDelay = Duration(milliseconds: 600);
  static const _pageAnimation = Duration(milliseconds: 260);

  ReaderSettings get settings => _settings;
  List<List<int>> get spreads => _spreads;
  int get spreadIndex => _spreadIndex;
  List<int> get visiblePages => _spreads[_spreadIndex];
  int get pageCount => document.pageCount;
  bool get isFirst => _spreadIndex == 0;
  bool get isLast => _spreadIndex == _spreads.length - 1;
  bool get isRtl => _settings.readingDirection == ReadingDirection.rtl;

  /// Controles ocultos ao entrar e ao retomar; sem ocultação por tempo (RF-006).
  bool get controlsVisible => _controlsVisible;

  // ---------------------------------------------------------------- navegação

  void onPageChanged(int index) {
    if (index == _spreadIndex) return;
    _spreadIndex = index;
    _balaoAtual = -1;
    _candidatos = const [];
    _quadrosSpread = null;
    _pararAuto();
    unawaited(_prefetch().then((_) => _focarUltimoSePedido()));
    _scheduleProgressSave();
    notifyListeners();
  }

  /// Sistema pediu para remover animações: viradas de página sem transição.
  bool reduceMotion = false;

  Future<void> goToSpread(int index, {bool animate = true}) async {
    final target = index.clamp(0, _spreads.length - 1);
    if (!pageController.hasClients) return;
    if (animate && !reduceMotion) {
      await pageController.animateToPage(
        target,
        duration: _pageAnimation,
        curve: Curves.easeOut,
      );
    } else {
      pageController.jumpToPage(target);
    }
  }

  /// Avança um balão ou um spread. Nas extremidades não faz nada nem mostra
  /// erro (RF-012). Com o Bubble Zoom ativo, percorre os balões da página
  /// antes de virar a página (RF-015).
  Future<void> next() async {
    if (_candidatos.isNotEmpty)
      return escolherCandidato(1); // toque = ordem sugerida
    if (await _moverParaBalao(1)) return;
    if (!isLast) await goToSpread(_spreadIndex + 1);
  }

  /// Ao voltar de página com o Bubble Zoom, chega no último balão dela.
  bool _irParaUltimoBalao = false;

  Future<void> _focarUltimoSePedido() async {
    if (!_irParaUltimoBalao || _disposed) return;
    _irParaUltimoBalao = false;
    if (_quadrosSpread == _spreadIndex && _quadros.isNotEmpty) {
      _focarBalao(_quadros.length - 1, _quadros);
    }
  }

  Future<void> previous() async {
    if (_candidatos.isNotEmpty) {
      _candidatos = const [];
      notifyListeners();
    }
    if (await _moverParaBalao(-1)) return;
    if (!isFirst) {
      _irParaUltimoBalao = _settings.bubbleZoomEnabled && balloons != null;
      await goToSpread(_spreadIndex - 1);
    }
  }

  /// Move o foco para o próximo (+1) ou anterior (-1) balão do spread.
  /// Devolve `false` quando a navegação deve virar a página.
  Future<bool> _moverParaBalao(int direcao) async {
    if (!_settings.bubbleZoomEnabled || balloons == null) return false;
    final geometria = currentGeometry;
    if (geometria == null) return false;
    if (!await _garantirQuadros(geometria)) return false;
    final quadros = _quadros;
    if (quadros.isEmpty) return false;

    if (direcao > 0) {
      final proximo = _balaoAtual + 1;
      if (proximo >= quadros.length) {
        // Acabaram os balões: volta à página inteira antes de virar (RF-015).
        _balaoAtual = -1;
        _pararAuto();
        if (_t.avancado) setTransform(geometria.identity);
        notifyListeners();
        return false;
      }
      if (_t.avancado &&
          _incertas.contains(proximo) &&
          !_resolvidas.contains(proximo)) {
        _pausarPorIncerteza(proximo, geometria);
        return true;
      }
      return _focarBalao(proximo, quadros);
    }
    if (_balaoAtual < 0) return false;
    final anterior = _balaoAtual - 1;
    if (anterior < 0) {
      _balaoAtual = -1;
      _pararAuto();
      if (_t.avancado) setTransform(geometria.identity);
      notifyListeners();
      return true;
    }
    return _focarBalao(anterior, quadros);
  }

  /// Calcula (uma vez por spread) os balões. `false` se o controlador foi
  /// descartado no meio.
  Future<bool> _garantirQuadros(SpreadGeometry geometria) async {
    final spread = _spreadIndex;
    if (_quadrosSpread == spread) return true;
    _detectando = true;
    notifyListeners();
    final calculados = await _quadrosDoSpread(spread, geometria.content);
    _detectando = false;
    if (!_disposed) notifyListeners();
    // O leitor pode ter virado a página durante a detecção: descarta.
    if (_disposed || _spreadIndex != spread) return false;
    _quadros = calculados.quadros;
    _origens = calculados.origens;
    _incertas = calculados.incertas;
    _resolvidas.clear();
    _candidatos = const [];
    // Falha (ex.: modelo ainda não baixado) não fica memorizada: tenta de novo.
    _quadrosSpread = calculados.falhou ? null : spread;
    return true;
  }

  /// Adicionar balão (RF-018): dois toques definem os cantos da caixa.
  bool _adicionando = false;
  Offset? _cantoA; // espaço do conteúdo
  bool get adicionando => _adicionando;
  Offset? get cantoAdicao => _cantoA;

  void iniciarAdicao() {
    _adicionando = true;
    _cantoA = null;
    notifyListeners();
  }

  void cancelarAdicao() {
    _adicionando = false;
    _cantoA = null;
    notifyListeners();
  }

  /// Consome o toque no modo de adição. `true` se tratou o toque.
  Future<bool> tocarParaAdicionar(Offset posicaoNaTela) async {
    if (!_adicionando) return false;
    final g = currentGeometry;
    if (g == null) return true;
    final t = currentTransform;
    final p = Offset(
      (posicaoNaTela.dx - t.dx) / t.scale - g.baseRect.left,
      (posicaoNaTela.dy - t.dy) / t.scale - g.baseRect.top,
    );
    final a = _cantoA;
    if (a == null) {
      _cantoA = p;
      notifyListeners();
      return true;
    }
    final servico = balloons;
    final tamanhos = sizesOf;
    final caminho = filePathOf;
    if (servico != null && tamanhos != null && caminho != null) {
      final paginas = _spreads[_spreadIndex];
      final tp = await tamanhos(paginas);
      final pa = pontoNaPagina(a, tamanhosPaginas: tp, conteudo: g.content);
      final pb = pontoNaPagina(p, tamanhosPaginas: tp, conteudo: g.content);
      final arquivo = pa == null ? null : caminho(paginas[pa.pagina]);
      // Os dois cantos precisam estar na mesma página e a caixa ter tamanho.
      if (pa != null &&
          pb != null &&
          pa.pagina == pb.pagina &&
          arquivo != null) {
        final r = Rect.fromPoints(pa.ponto, pb.ponto);
        if (r.width >= 10 && r.height >= 10) {
          await servico.adicionarBalao(
            arquivo,
            BubbleBox(
              r.left.round(),
              r.top.round(),
              r.right.round(),
              r.bottom.round(),
            ),
          );
          _quadrosSpread = null;
        }
      }
    }
    if (_disposed) return true;
    _adicionando = false;
    _cantoA = null;
    notifyListeners();
    return true;
  }

  /// Verdadeiro enquanto os balões do spread atual estão sendo procurados.
  bool _detectando = false;
  bool get detectando => _detectando;

  Future<void> _prefetch() async {
    if (!_settings.bubbleZoomEnabled || balloons == null) return;
    final g = currentGeometry;
    if (g != null) await _garantirQuadros(g);
  }

  /// A sensibilidade mudou: descarta os balões calculados e procura de novo.
  void recarregarBaloes() {
    _quadrosSpread = null;
    _balaoAtual = -1;
    _candidatos = const [];
    unawaited(_prefetch());
  }

  /// Balão em foco do spread atual (espaço do conteúdo), que salta da página.
  /// `null` se nenhum está em foco ou o modo avançado (zoom na página) está ligado.
  Rect? get balaoSaltando =>
      !_t.avancado &&
          _settings.bubbleZoomEnabled &&
          _quadrosSpread == _spreadIndex &&
          _balaoAtual >= 0 &&
          _balaoAtual < _quadros.length
      ? _quadros[_balaoAtual]
      : null;

  /// Quanto cada balão cresce ao saltar da página (1,3 = 30%).
  double get fatorSalto => _t.fatorSalto;

  /// Procura os balões do spread atual sem esperar o primeiro toque.
  Future<void> precarregar() => _prefetch();

  bool get temBalaoEmFoco => _balaoAtual >= 0 && _balaoAtual < _origens.length;

  /// Correção manual (RF-018): remove o balão em foco (falso positivo) e volta
  /// à página inteira. A correção fica salva para esta página.
  Future<void> removerBalaoEmFoco() async {
    final servico = balloons;
    if (servico == null || !temBalaoEmFoco) return;
    final origem = _origens[_balaoAtual];
    await servico.removerBalao(origem.arquivo, origem.caixa);
    if (_disposed) return;
    _quadrosSpread = null;
    _balaoAtual = -1;
    final g = currentGeometry;
    if (g != null) setTransform(g.identity);
    notifyListeners();
  }

  /// Modo manual (RF-018): foca o balão sob o toque em [posicaoNaTela].
  /// Devolve `false` se não há balão ali (o toque segue o fluxo normal).
  Future<bool> selecionarBalaoEm(Offset posicaoNaTela) async {
    if (!_settings.bubbleZoomEnabled || balloons == null || !_t.avancado) {
      return false;
    }
    final geometria = currentGeometry;
    if (geometria == null || !await _garantirQuadros(geometria)) return false;
    final t = currentTransform;
    final base = geometria.baseRect.topLeft;
    final p = Offset(
      (posicaoNaTela.dx - t.dx) / t.scale - base.dx,
      (posicaoNaTela.dy - t.dy) / t.scale - base.dy,
    );
    int? achado;
    for (var i = 0; i < _quadros.length; i++) {
      if (!_quadros[i].contains(p)) continue;
      if (achado == null ||
          _quadros[i].size.shortestSide < _quadros[achado].size.shortestSide)
        achado = i;
    }
    // Toque no balão já em foco segue o fluxo normal (avançar/voltar).
    if (achado == null || achado == _balaoAtual) return false;
    _resolvidas.addAll(_candidatos);
    _candidatos = const [];
    return _focarBalao(achado, _quadros);
  }

  /// Para a sequência e mostra, numerados, os balões incertos a partir de
  /// [inicio] (RF-017). A página volta inteira para que todos apareçam.
  void _pausarPorIncerteza(int inicio, SpreadGeometry geometria) {
    var fim = inicio;
    while (fim + 1 < _quadros.length &&
        _incertas.contains(fim + 1) &&
        !_resolvidas.contains(fim + 1)) {
      fim++;
    }
    _pararAuto();
    _candidatos = [for (var i = inicio; i <= fim; i++) i];
    setTransform(geometria.identity);
    notifyListeners();
  }

  bool _focarBalao(int indice, List<Rect> quadros) {
    final geometria = currentGeometry;
    if (geometria == null) return false;
    _balaoAtual = indice;
    // Padrão: a página não se mexe e o balão "salta" por cima dela (ver
    // [balaoSaltando]). Com o modo avançado, amplia a página no balão.
    if (_t.avancado) {
      setTransform(
        transformaParaCaixa(geometria, quadros[indice], margem: _t.margem),
      );
    }
    _agendarAvancoAuto(quadros[indice], geometria.content);
    notifyListeners();
    return true;
  }

  // ------------------------------------------------------- modo automático

  Timer? _autoTimer;
  bool _autoPausado = false;
  Rect? _autoCaixa;
  Size? _autoConteudo;

  bool get autoAtivo =>
      _settings.bubbleZoomEnabled && _t.avancado && _t.avancoAutomatico;

  /// Verdadeiro enquanto a sequência automática está pausada (RF-019/020).
  bool get autoPausado => _autoPausado;

  /// Depois do tempo de permanência, passa ao próximo balão (RF-015, RF-019).
  /// Não vira a página: ao fim dos balões a sequência para na página inteira.
  void _agendarAvancoAuto(Rect caixa, Size conteudo) {
    _autoTimer?.cancel();
    _autoCaixa = caixa;
    _autoConteudo = conteudo;
    if (!autoAtivo || _autoPausado) return;
    _autoTimer = Timer(
      tempoDePermanencia(_settings.bubbleZoomSpeed, caixa, conteudo),
      () async {
        if (_disposed || !autoAtivo || _autoPausado) return;
        await _moverParaBalao(1);
      },
    );
  }

  void _pararAuto() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  /// Pressão longa (RF-020): congela o balão atual até soltar.
  void pausarAuto() {
    if (!autoAtivo) return;
    _autoPausado = true;
    _pararAuto();
    notifyListeners();
  }

  /// Soltou o dedo: retoma com o tempo cheio de permanência.
  void retomarAuto() {
    if (!_autoPausado) return;
    _autoPausado = false;
    final c = _autoCaixa, k = _autoConteudo;
    if (c != null && k != null && _balaoAtual >= 0) _agendarAvancoAuto(c, k);
    notifyListeners();
  }

  /// Caixas de balão do spread, no espaço do conteúdo, em ordem de leitura.
  Future<
    ({
      List<Rect> quadros,
      List<({String arquivo, BubbleBox caixa})> origens,
      Set<int> incertas,
      bool falhou,
    })
  >
  _quadrosDoSpread(int spread, Size conteudo) async {
    final servico = balloons;
    final tamanhos = sizesOf;
    final caminho = filePathOf;
    if (servico == null || tamanhos == null || caminho == null)
      return (
        quadros: <Rect>[],
        origens: <({String arquivo, BubbleBox caixa})>[],
        incertas: <int>{},
        falhou: false,
      );
    final paginas = _spreads[spread];
    final tamanhosPaginas = await tamanhos(paginas);
    final rtl = _settings.readingDirection == ReadingDirection.rtl;
    final quadros = <Rect>[];
    final origens = <({String arquivo, BubbleBox caixa})>[];
    final incertas = <int>{};
    var falhou = false;
    for (var i = 0; i < paginas.length; i++) {
      final arquivo = caminho(paginas[i]);
      if (arquivo == null) continue;
      final caixas = await servico.balloonsOf(arquivo);
      if (caixas == null) {
        falhou = true;
        continue;
      }
      final porRect = {
        for (final c in caixas)
          caixaNoConteudo(
            c,
            paginaNoSpread: i,
            tamanhosPaginas: tamanhosPaginas,
            conteudo: conteudo,
          ): c,
      };
      final naPagina = porRect.keys.toList();
      // Padrão: vizinho mais próximo. O modo avançado mantém linha a linha, que
      // permite detectar a ordem incerta.
      var esquerda = 0.0;
      for (var j = 0; j < i; j++) {
        esquerda +=
            tamanhosPaginas[j].width /
            tamanhosPaginas[j].height *
            conteudo.height;
      }
      final larguraPagina =
          tamanhosPaginas[i].width /
          tamanhosPaginas[i].height *
          conteudo.height;
      final areaPagina = Rect.fromLTWH(
        esquerda,
        0,
        larguraPagina,
        conteudo.height,
      );
      // Quadros reais da página (calhas), no espaço do conteúdo.
      final escala = conteudo.height / tamanhosPaginas[i].height;
      final painel = (await servico.paineisOf(arquivo))?.mapear(
        (r) => Rect.fromLTRB(
          esquerda + r.left * escala,
          r.top * escala,
          esquerda + r.right * escala,
          r.bottom * escala,
        ),
      );
      final ordem = _t.avancado
          ? ordenarLeituraComIncerteza(naPagina, rtl: rtl)
          : OrdemLeitura(
              painel != null
                  ? ordenarPorPaineis(
                      naPagina,
                      rtl: rtl,
                      pagina: areaPagina,
                      painel: painel,
                    )
                  : ordenarPorQuadros(naPagina, rtl: rtl, pagina: areaPagina),
              const {},
            );
      incertas.addAll([for (final k in ordem.incertas) quadros.length + k]);
      quadros.addAll(ordem.ordem);
      origens.addAll([
        for (final r in ordem.ordem) (arquivo: arquivo, caixa: porRect[r]!),
      ]);
    }
    return (
      quadros: quadros,
      origens: origens,
      incertas: incertas,
      falhou: falhou,
    );
  }

  Future<void> goToPage(int page) =>
      goToSpread(spreadIndexOf(_spreads, page), animate: false);

  void toggleControls() {
    _controlsVisible = !_controlsVisible;
    notifyListeners();
  }

  void hideControls() {
    if (!_controlsVisible) return;
    _controlsVisible = false;
    notifyListeners();
  }

  // ------------------------------------------------------------ preferências

  /// Aplica novas preferências preservando a página atual.
  void applySettings(ReaderSettings next) {
    final previous = _settings;
    _settings = next;
    if (previous.pageMode != next.pageMode) {
      final page = visiblePages.first;
      _spreads = buildSpreads(document.pageCount, next.pageMode);
      _spreadIndex = spreadIndexOf(_spreads, page);
      _resetTransforms();
      if (pageController.hasClients) pageController.jumpToPage(_spreadIndex);
    } else if (previous.fitMode != next.fitMode) {
      _resetTransforms();
    }
    notifyListeners();
  }

  void _resetTransforms() {
    for (final n in _transforms.values) {
      n.dispose();
    }
    _transforms.clear();
    _geometries.clear();
    _balaoAtual = -1;
    _candidatos = const [];
    _quadrosSpread = null;
    _pararAuto();
  }

  // --------------------------------------------------------- zoom e posição

  ValueNotifier<PageTransform> transformFor(int spread) =>
      _transforms.putIfAbsent(
        spread,
        () => ValueNotifier(const PageTransform(scale: 1, dx: 0, dy: 0)),
      );

  SpreadGeometry? geometryFor(int spread) => _geometries[spread];

  PageTransform get currentTransform => transformFor(_spreadIndex).value;
  SpreadGeometry? get currentGeometry => _geometries[_spreadIndex];

  bool get isZoomed => currentTransform.scale > 1.01;

  /// Chamado pelo spread quando seu tamanho na tela é conhecido. Na primeira
  /// vez restaura o zoom salvo daquela página (RF-008, RF-011).
  void registerGeometry(int spread, SpreadGeometry geometry) {
    final known = _geometries[spread];
    _geometries[spread] = geometry;
    final notifier = transformFor(spread);
    if (known == null) {
      notifier.value = geometry.clamp(notifier.value);
      _restoreTransform(spread);
      if (spread == _spreadIndex) unawaited(_prefetch());
    } else if (known.viewport != geometry.viewport ||
        known.content != geometry.content) {
      notifier.value = geometry.clamp(notifier.value);
    }
  }

  Future<void> _restoreTransform(int spread) async {
    if (spread >= _spreads.length) return;
    final saved = await tracker.pageTransform(_spreads[spread].first);
    final geometry = _geometries[spread];
    if (_disposed || saved == null || geometry == null) return;
    transformFor(spread).value = geometry.clamp(saved);
  }

  void setTransform(PageTransform t) {
    final g = currentGeometry;
    transformFor(_spreadIndex).value = g == null ? t : g.clamp(t);
  }

  /// Persiste o zoom/posição do spread atual após o fim de um gesto.
  void commitTransform() {
    _pendingTransformSpread = _spreadIndex;
    _transformTimer?.cancel();
    _transformTimer = Timer(_transformDelay, _saveTransform);
    _scheduleProgressSave();
  }

  Future<void> _saveTransform() async {
    final spread = _pendingTransformSpread;
    _pendingTransformSpread = null;
    if (spread == null || spread >= _spreads.length) return;
    await tracker.savePageTransform(
      _spreads[spread].first,
      transformFor(spread).value,
    );
  }

  // ------------------------------------------------------------ persistência

  /// Agenda o salvamento do progresso da posição atual (ex.: ao abrir, para
  /// registrar a obra em "Continuar lendo").
  void touch() => _scheduleProgressSave();

  void _scheduleProgressSave() {
    _progressTimer?.cancel();
    _progressTimer = Timer(_progressDelay, _saveProgress);
  }

  Future<void> _saveProgress() => tracker.save(
    visiblePages: visiblePages,
    pageCount: pageCount,
    transform: currentTransform,
  );

  /// Grava imediatamente o que estiver pendente (ao sair ou ir para segundo
  /// plano — RF-011).
  Future<void> flush() async {
    _progressTimer?.cancel();
    _transformTimer?.cancel();
    await _saveTransform();
    await _saveProgress();
  }

  @override
  void dispose() {
    _disposed = true;
    _autoTimer?.cancel();
    _progressTimer?.cancel();
    _transformTimer?.cancel();
    pageController.dispose();
    for (final n in _transforms.values) {
      n.dispose();
    }
    super.dispose();
  }
}
