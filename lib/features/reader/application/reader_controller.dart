import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/entities/reader_settings.dart';
import '../../../domain/enums/enums.dart';
import '../../../domain/reader/reader_models.dart';
import '../../../domain/reader/spreads.dart';
import '../../../domain/repositories/progress_tracker.dart';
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
  }) : _settings = settings {
    _spreads = buildSpreads(document.pageCount, settings.pageMode);
    _spreadIndex = spreadIndexOf(_spreads, startPage);
    pageController = PageController(initialPage: _spreadIndex);
  }

  final ReaderDocument document;
  final ProgressTracker tracker;
  late final PageController pageController;

  ReaderSettings _settings;
  late List<List<int>> _spreads;
  late int _spreadIndex;
  bool _controlsVisible = false;
  bool _disposed = false;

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
    _scheduleProgressSave();
    notifyListeners();
  }

  Future<void> goToSpread(int index, {bool animate = true}) async {
    final target = index.clamp(0, _spreads.length - 1);
    if (!pageController.hasClients) return;
    if (animate) {
      await pageController.animateToPage(
        target,
        duration: _pageAnimation,
        curve: Curves.easeOut,
      );
    } else {
      pageController.jumpToPage(target);
    }
  }

  /// Avança um spread. Nas extremidades não faz nada nem mostra erro (RF-012).
  Future<void> next() => isLast ? Future.value() : goToSpread(_spreadIndex + 1);
  Future<void> previous() =>
      isFirst ? Future.value() : goToSpread(_spreadIndex - 1);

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
    _progressTimer?.cancel();
    _transformTimer?.cancel();
    pageController.dispose();
    for (final n in _transforms.values) {
      n.dispose();
    }
    super.dispose();
  }
}
