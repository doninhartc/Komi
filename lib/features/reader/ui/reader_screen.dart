import 'dart:async';
import 'dart:io';
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/colors.dart';
import '../../../core/errors/failures.dart';
import '../../../core/services/volume_keys.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/reader_settings.dart';
import '../../../domain/reader/reader_models.dart';
import '../../../domain/reader/tap_zones.dart';
import '../../../domain/repositories/preferences_repository.dart';
import '../../../domain/entities/organization.dart';
import '../../bookmarks/ui/bookmarks_sheet.dart';
import '../../comic_details/ui/relink_sheet.dart';
import '../../crops/ui/crop_screen.dart';
import '../../library/application/library_providers.dart';
import '../../settings/ui/reading_preferences_form.dart';
import '../../../core/vision/bubble_model_store.dart';
import '../application/balloon_service.dart';
import '../../../domain/enums/source_type.dart';
import '../../online/ui/web_browser_screen.dart';
import '../../../app/router.dart';
import '../application/reader_controller.dart';
import '../application/reader_providers.dart';
import 'page_images.dart';
import 'reader_controls.dart';
import 'spread_view.dart';
import 'thumbnails_sheet.dart';
import '../../../core/errors/user_message.dart';
import '../../../shared/icons/komi_icon.dart';

/// Leitor (RF-006 a RF-012). Abre na última página válida, com controles
/// ocultos e salvamento contínuo.
class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({super.key, required this.comicId, this.initialPage});
  final int comicId;

  /// Página a abrir (marcadores, recortes); senão, a última salva.
  final int? initialPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opened = ref.watch(openComicProvider(comicId));
    return Scaffold(
      backgroundColor: KomiColors.readerBackground,
      body: opened.when(
        loading: () =>
            const _ReaderMessage(icon: null, title: 'Preparando páginas…'),
        error: (e, _) =>
            ref.watch(comicByIdProvider(comicId)).value?.sourceType ==
                SourceType.web
            ? _WebRedirect(comicId: comicId)
            : _OpenError(comicId: comicId, error: e),
        data: (o) => _Reader(opened: o, initialPage: initialPage),
      ),
    );
  }
}

/// Atalho de site aberto pelo "Ler"/"Continuar" de outras telas: segue para a
/// WebView integrada, na última página lida.
class _WebRedirect extends ConsumerStatefulWidget {
  const _WebRedirect({required this.comicId});
  final int comicId;

  @override
  ConsumerState<_WebRedirect> createState() => _WebRedirectState();
}

class _WebRedirectState extends ConsumerState<_WebRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final c = await ref.read(comicRepositoryProvider).getById(widget.comicId);
      if (c == null || !mounted) return;
      final u = await ref.read(webShortcutsProvider).lastRead(c);
      if (mounted) {
        context.pushReplacement(
          Routes.web,
          extra: WebOpenArgs(u ?? c.sourcePath, title: c.title, comicId: c.id),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      const _ReaderMessage(icon: null, title: 'Abrindo o site…');
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({required this.opened, this.initialPage});
  final OpenedComic opened;
  final int? initialPage;

  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader>
    with SingleTickerProviderStateMixin {
  late final ReaderController _c;
  late final PageImages _images;
  late final BalloonService _balloons;
  late final AppLifecycleListener _lifecycle;
  late final VolumeKeyService _volume;
  late final PreferencesRepository _prefs;
  ScaffoldMessengerState? _messenger;
  late final AnimationController _zoomAnim;
  bool _volumeOn = false;
  bool _modalOpen = false;

  // Gestos.
  PageTransform? _gestureStart;
  Offset _gestureFocal = Offset.zero;
  int _gesturePointers = 0;
  _GestureMode _mode = _GestureMode.undecided;
  Drag? _pageDrag;
  Offset _doubleTapAt = Offset.zero;

  // Indicador discreto de página (RF-012).
  bool _indicator = false;
  bool _tapHint = false;
  Timer? _hintTimer;
  Timer? _indicatorTimer;

  @override
  void initState() {
    super.initState();
    final o = widget.opened;
    _images = PageImages(o.document);
    _balloons = ref.read(balloonServiceProvider);
    _balloons.limiarScore = () => _tuning.limiarScore;
    _balloons.usarFatias = () => _tuning.avancado;
    _c = ReaderController(
      document: o.document,
      tracker: o.tracker,
      settings: o.settings,
      startPage:
          (widget.initialPage != null &&
              widget.initialPage! >= 0 &&
              widget.initialPage! < o.document.pageCount)
          ? widget.initialPage!
          : o.startPage,
      balloons: _balloons,
      sizesOf: _images.sizesOf,
      filePathOf: _images.filePath,
      tuning: () => _tuning,
    )..addListener(_onControllerChanged);
    _volume = ref.read(volumeKeyServiceProvider);
    _prefs = ref.read(preferencesRepositoryProvider);
    _zoomAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _lifecycle = AppLifecycleListener(
      onInactive: () => _c.flush(),
      onHide: () => _setVolume(false),
      onResume: () {
        _c.hideControls(); // RF-011: retomar com controles ocultos.
        _syncVolume();
      },
    );

    _prefs.set(openReaderPrefKey, '${o.comic.id}');
    _applySystemUi();
    _syncVolume();
    // Primeiro salvamento: registra a obra em "Continuar lendo".
    _c.touch();
    WidgetsBinding.instance.addPostFrameCallback((_) => _oferecerModelo());
    _showTapHintOnce();
  }

  /// Na primeira leitura, mostra por alguns segundos o que cada zona de toque faz.
  Future<void> _showTapHintOnce() async {
    if (await _prefs.get('reader.tapHintShown') != null || !mounted) return;
    await _prefs.set('reader.tapHintShown', '1');
    if (!mounted) return;
    setState(() => _tapHint = true);
    _hintTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _tapHint = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    // Avisos com ação (ex.: "Anotar") não podem sobreviver ao leitor.
    _messenger?.hideCurrentSnackBar();
    _indicatorTimer?.cancel();
    _hintTimer?.cancel();
    _lifecycle.dispose();
    _zoomAnim.dispose();
    _setVolume(false);
    _prefs.set(openReaderPrefKey, '');
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    final c = _c..removeListener(_onControllerChanged);
    c.flush().whenComplete(c.dispose);
    _balloons.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ estado

  int _lastSpread = -1;
  bool _lastControls = false;

  void _onControllerChanged() {
    if (_c.controlsVisible != _lastControls) {
      _lastControls = _c.controlsVisible;
      _applySystemUi();
    }
    if (_c.spreadIndex != _lastSpread) {
      if (_lastSpread != -1 && !_c.controlsVisible) _flashIndicator();
      _lastSpread = _c.spreadIndex;
    }
    setState(() {});
  }

  void _applySystemUi() {
    SystemChrome.setEnabledSystemUIMode(
      _c.controlsVisible
          ? SystemUiMode.edgeToEdge
          : SystemUiMode.immersiveSticky,
    );
  }

  void _flashIndicator() {
    _indicatorTimer?.cancel();
    setState(() => _indicator = true);
    _indicatorTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _indicator = false);
    });
  }

  // ------------------------------------------------------- teclas de volume

  void _syncVolume() =>
      _setVolume(_c.settings.volumeKeysEnabled && !_modalOpen);

  Future<void> _setVolume(bool on) async {
    if (on == _volumeOn) return;
    _volumeOn = on;
    try {
      on ? await _volume.enable(_onVolumeKey) : await _volume.disable();
    } on MissingPluginException {
      // Testes de widget: não há plataforma nativa.
    }
  }

  /// Volume + avança e − volta, independentemente da direção (RN-015).
  void _onVolumeKey(VolumeKey key) {
    if (!mounted || _modalOpen) return;
    key == VolumeKey.up ? _c.next() : _c.previous();
    _flashIndicator();
  }

  Future<T?> _modal<T>(Future<T?> Function() open) async {
    // Avisos do leitor (ex.: "Anotar" após criar marcador) não podem ficar
    // por cima da próxima tela, onde cobririam botões dela.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _modalOpen = true;
    _syncVolume();
    try {
      return await open();
    } finally {
      _modalOpen = false;
      if (mounted) _syncVolume();
    }
  }

  // ------------------------------------------------------------------ modelo

  BubbleTuning _tuning = const BubbleTuning();
  bool _perguntouModelo = false;

  /// Bubble Zoom ligado e sem o modelo no aparelho: pergunta antes de baixar
  /// (44 MB), avisa se a conexão é de dados móveis e mostra o progresso. O
  /// leitor continua usável durante e depois da pergunta (Bubble Zoom só
  /// passa a funcionar quando o modelo existe).
  Future<void> _oferecerModelo() async {
    if (_perguntouModelo || !mounted || !_c.settings.bubbleZoomEnabled) return;
    try {
      if (await modeloLocal() != null) return;
    } catch (_) {
      return; // sem acesso ao armazenamento: segue sem Bubble Zoom
    }
    if (!mounted) return;
    _perguntouModelo = true;
    final moveis = await emDadosMoveis();
    if (!mounted) return;
    final baixar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Baixar o modelo do Bubble Zoom?'),
        content: Text(
          'O Bubble Zoom usa um modelo de detecção de balões (cerca de 44 MB), '
          'baixado uma vez e guardado no aparelho.'
          '${moveis ? '\n\nVocê está em dados móveis: o download pode gastar seu plano.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Agora não'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Baixar'),
          ),
        ],
      ),
    );
    if (baixar != true || !mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    final download = baixarModelo();
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Baixando o modelo…'),
          content: ValueListenableBuilder<double?>(
            valueListenable: progressoModelo,
            builder: (_, p, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: p),
                const SizedBox(height: 8),
                Text(p == null ? 'Conectando…' : '${(p * 100).round()}%'),
              ],
            ),
          ),
        ),
      ),
    );
    try {
      await download;
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível baixar o modelo. Reabra o leitor para tentar de novo.',
          ),
        ),
      );
      _perguntouModelo = false; // permite nova tentativa ao reabrir/religar
    } finally {
      navigator.pop();
    }
  }

  // ------------------------------------------------------------------ gestos

  Future<void> _onTapUp(TapUpDetails d, double width) async {
    if (await _c.tocarParaAdicionar(d.localPosition)) return;
    if (await _c.selecionarBalaoEm(d.localPosition)) return;
    switch (tapActionFor(
      d.localPosition.dx,
      width,
      _c.settings.readingDirection,
    )) {
      case TapAction.toggleControls:
        _c.toggleControls();
      case TapAction.next:
        _c.next();
      case TapAction.previous:
        _c.previous();
    }
  }

  /// Pressão longa no balão em foco: oferece removê-lo (RF-018).
  Future<void> _onLongPress() async {
    if (!_c.temBalaoEmFoco) {
      if (!_c.settings.bubbleZoomEnabled) return;
      _c.iniciarAdicao();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicionar balão: toque em dois cantos opostos dele'),
        ),
      );
      return;
    }
    final remover = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover este balão?'),
        content: const Text(
          'Use quando a detecção marcou algo que não é um balão. Vale para esta página.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (remover == true) await _c.removerBalaoEmFoco();
  }

  /// Alterna entre o estado normal e a ampliação adaptativa (RF-008).
  void _onDoubleTap() {
    final g = _c.currentGeometry;
    if (g == null) return;
    final from = _c.currentTransform;
    final to = _c.isZoomed
        ? g.identity
        : g.zoomAround(from, g.adaptiveScale(), _doubleTapAt);
    final anim = CurvedAnimation(parent: _zoomAnim, curve: Curves.easeOutCubic);
    void tick() => _c.setTransform(
      PageTransform(
        scale: lerpDouble(from.scale, to.scale, anim.value)!,
        dx: lerpDouble(from.dx, to.dx, anim.value)!,
        dy: lerpDouble(from.dy, to.dy, anim.value)!,
      ),
    );
    _zoomAnim.addListener(tick);
    _zoomAnim.forward(from: 0).whenComplete(() {
      _zoomAnim.removeListener(tick);
      _c.commitTransform();
    });
  }

  void _onScaleStart(ScaleStartDetails d) {
    _zoomAnim.stop();
    _gestureStart = _c.currentTransform;
    _gestureFocal = d.localFocalPoint;
    _gesturePointers = d.pointerCount;
    _mode = _GestureMode.undecided;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final g = _c.currentGeometry;
    // Mudou o número de dedos: recomeça a partir do estado atual.
    if (d.pointerCount != _gesturePointers) {
      _gesturePointers = d.pointerCount;
      _gestureStart = _c.currentTransform;
      _gestureFocal = d.localFocalPoint;
      if (d.pointerCount >= 2) _endPageDrag(0);
      return;
    }
    final start = _gestureStart;
    if (start == null) return;

    if (d.pointerCount >= 2) {
      if (g == null) return;
      _mode = _GestureMode.zoom;
      final zoomed = g.zoomAround(start, start.scale * d.scale, _gestureFocal);
      final delta = d.localFocalPoint - _gestureFocal;
      _c.setTransform(
        PageTransform(
          scale: zoomed.scale,
          dx: zoomed.dx + delta.dx,
          dy: zoomed.dy + delta.dy,
        ),
      );
      return;
    }

    final delta = d.localFocalPoint - _gestureFocal;
    if (_mode == _GestureMode.undecided) {
      if (delta.distance < kTouchSlop) return;
      final horizontal = delta.dx.abs() > delta.dy.abs();
      final t = _c.currentTransform;
      // Região ampliada tem prioridade sobre a troca de página (RF-008).
      final canPan =
          g != null &&
          (_c.isZoomed || (horizontal ? g.overflowsX(t) : g.overflowsY(t)));
      if (canPan) {
        _mode = _GestureMode.pan;
      } else if (horizontal) {
        _mode = _GestureMode.page;
        _pageDrag = _c.pageController.position.drag(
          DragStartDetails(
            globalPosition: d.focalPoint,
            localPosition: d.localFocalPoint,
          ),
          () => _pageDrag = null,
        );
      } else {
        _mode = _GestureMode.ignored;
      }
    }

    switch (_mode) {
      case _GestureMode.pan:
        _c.setTransform(
          PageTransform(
            scale: start.scale,
            dx: start.dx + delta.dx,
            dy: start.dy + delta.dy,
          ),
        );
      case _GestureMode.page:
        _pageDrag?.update(
          DragUpdateDetails(
            globalPosition: d.focalPoint,
            localPosition: d.localFocalPoint,
            delta: Offset(d.focalPointDelta.dx, 0),
            primaryDelta: d.focalPointDelta.dx,
          ),
        );
      case _GestureMode.undecided || _GestureMode.zoom || _GestureMode.ignored:
        break;
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    switch (_mode) {
      case _GestureMode.page:
        _endPageDrag(d.velocity.pixelsPerSecond.dx);
      case _GestureMode.pan || _GestureMode.zoom:
        _c.commitTransform();
      case _GestureMode.undecided || _GestureMode.ignored:
        break;
    }
    _mode = _GestureMode.undecided;
    _gestureStart = null;
  }

  void _endPageDrag(double velocity) {
    _pageDrag?.end(
      DragEndDetails(
        velocity: Velocity(pixelsPerSecond: Offset(velocity, 0)),
        primaryVelocity: velocity,
      ),
    );
    _pageDrag = null;
  }

  // ------------------------------------------------------------------- ações

  /// Atalho do leitor: liga/desliga o Bubble Zoom sem passar pelos Ajustes.
  /// O ref.listen de settings aplica a mudança e oferece o modelo se faltar.
  void _toggleBubbleZoom() {
    final s = _c.settings;
    ref
        .read(settingsRepositoryProvider)
        .save(s.copyWith(bubbleZoomEnabled: !s.bubbleZoomEnabled));
  }

  Future<void> _openSettings() => _modal(
    () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 16),
          child: ReadingPreferencesForm(dense: true),
        ),
      ),
    ),
  );

  Future<void> _openThumbnails() => _modal(
    () => showThumbnailsSheet(
      context,
      images: _images,
      currentPages: _c.visiblePages,
      onSelect: _c.goToPage,
      onUseAsCover: _useAsCover,
    ),
  );

  /// Usa a página como capa (RF-004): grava só a miniatura interna.
  Future<void> _useAsCover([int? page]) async {
    final index = page ?? _c.visiblePages.first;
    final path = _images.filePath(index);
    if (path == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final comics = ref.read(comicRepositoryProvider);
      final comic = await comics.getById(widget.opened.comic.id);
      if (comic == null) return;
      final cover = await ref
          .read(coverStoreProvider)
          .save(comic.sourceIdentifier, await File(path).readAsBytes());
      await comics.update(comic.copyWith(coverPath: cover));
      messenger.showSnackBar(
        SnackBar(content: Text('Página ${index + 1} definida como capa.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível usar essa página.')),
      );
    }
  }

  /// Marca/desmarca a primeira página visível (RF-028).
  Future<void> _toggleBookmark(List<Bookmark> bookmarks) async {
    final page = _c.visiblePages.first;
    final repo = ref.read(bookmarkRepositoryProvider);
    final existing = bookmarks.where((b) => b.page == page).toList();
    final messenger = ScaffoldMessenger.of(context);
    if (existing.isNotEmpty) {
      for (final b in existing) {
        await repo.delete(b.id);
      }
      messenger.showSnackBar(
        SnackBar(content: Text('Marcador da página ${page + 1} removido.')),
      );
      return;
    }
    final id = await repo.add(widget.opened.comic.id, page);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Marcador na página ${page + 1}.'),
        action: SnackBarAction(
          label: 'Anotar',
          onPressed: () => !mounted
              ? null
              : _modal(() async {
                  final b =
                      (ref
                                  .read(
                                    bookmarksProvider(widget.opened.comic.id),
                                  )
                                  .value ??
                              const [])
                          .where((x) => x.id == id);
                  if (b.isNotEmpty && mounted) {
                    await showBookmarkEditor(context, ref, b.first);
                  }
                  return null;
                }),
        ),
      ),
    );
  }

  Future<void> _openBookmarks() => _modal(
    () => showBookmarksSheet(
      context,
      comicId: widget.opened.comic.id,
      onOpen: _c.goToPage,
    ),
  );

  Future<void> _crop() async {
    final page = _c.visiblePages.first;
    final path = _images.filePath(page);
    if (path == null) return;
    await _modal(
      () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CropScreen(
            comicId: widget.opened.comic.id,
            page: page,
            imagePath: path,
          ),
        ),
      ),
    );
  }

  Future<void> _toggleCompleted(bool current) => ref
      .read(comicRepositoryProvider)
      .setCompleted(widget.opened.comic.id, !current);

  // ------------------------------------------------------------------ layout

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<BubbleTuning>>(bubbleTuningProvider, (
      anterior,
      next,
    ) {
      final t = next.value;
      if (t == null) return;
      final mudouSensibilidade = _tuning.sensibilidade != t.sensibilidade;
      _tuning = t;
      if (mudouSensibilidade) _c.recarregarBaloes();
    });
    ref.listen<AsyncValue<ReaderSettings>>(readerSettingsProvider, (_, next) {
      final s = next.value;
      if (s == null) return;
      _c.applySettings(s);
      _oferecerModelo();
      _syncVolume();
    });
    final comic =
        ref.watch(comicByIdProvider(widget.opened.comic.id)).value ??
        widget.opened.comic;
    final bookmarks =
        ref.watch(bookmarksProvider(comic.id)).value ?? const <Bookmark>[];
    final bookmarked = bookmarks.any((b) => b.page == _c.visiblePages.first);

    final reduce = MediaQuery.disableAnimationsOf(context);
    _c.reduceMotion = reduce;
    _zoomAnim.duration = reduce
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _onTapUp(d, viewport.width),
                onDoubleTapDown: (d) => _doubleTapAt = d.localPosition,
                onDoubleTap: _onDoubleTap,
                onLongPressStart: (_) {
                  if (_c.autoAtivo) {
                    _c.pausarAuto();
                  } else if (_tuning.avancado) {
                    _onLongPress();
                  }
                },
                onLongPressEnd: (_) => _c.retomarAuto(),
                onLongPressCancel: _c.retomarAuto,
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onScaleEnd: _onScaleEnd,
                child: Semantics(
                  label: 'Página',
                  value: pageLabel(_c),
                  onIncrease: _c.next,
                  onDecrease: _c.previous,
                  increasedValue: 'Próxima página',
                  decreasedValue: 'Página anterior',
                  child: PageView.builder(
                    controller: _c.pageController,
                    reverse: _c.isRtl,
                    allowImplicitScrolling: true,
                    physics: const _ProgrammaticPagePhysics(),
                    onPageChanged: _c.onPageChanged,
                    itemCount: _c.spreads.length,
                    itemBuilder: (context, i) => SpreadView(
                      key: ValueKey('${_c.settings.pageMode.name}-$i'),
                      index: i,
                      controller: _c,
                      images: _images,
                      viewport: viewport,
                    ),
                  ),
                ),
              ),
            ),
            if (_c.detectando)
              Positioned(
                bottom: 32,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Procurando balões…',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_c.candidatos.isNotEmpty)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: IgnorePointer(
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Não tenho certeza da ordem. Toque no balão numerado que vem primeiro, ou na borda da tela para seguir a ordem sugerida (1).',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            if (_c.autoPausado)
              const Positioned(
                top: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: IgnorePointer(
                      child: KomiIcon(
                        Icons.pause,
                        color: Colors.white54,
                        size: 22,
                        semanticLabel: 'Leitura pausada',
                      ),
                    ),
                  ),
                ),
              ),
            if (_c.controlsVisible)
              Positioned.fill(
                child: ReaderControls(
                  controller: _c,
                  title: comic.title,
                  isCompleted: comic.isCompleted,
                  onBack: () => context.pop(),
                  onThumbnails: _openThumbnails,
                  onSettings: _openSettings,
                  bubbleZoomOn: _c.settings.bubbleZoomEnabled,
                  onToggleBubbleZoom: _toggleBubbleZoom,
                  onToggleCompleted: () => _toggleCompleted(comic.isCompleted),
                  onUseAsCover: _useAsCover,
                  isBookmarked: bookmarked,
                  onToggleBookmark: () => _toggleBookmark(bookmarks),
                  onBookmarks: _openBookmarks,
                  onCrop: _images.filePath(_c.visiblePages.first) == null
                      ? null
                      : _crop,
                ),
              ),
            if (_tapHint)
              Positioned.fill(
                child: IgnorePointer(
                  child: Row(
                    children: [
                      for (final (flex, label) in [
                        (3, _c.isRtl ? 'Avançar' : 'Voltar'),
                        (4, 'Menu'),
                        (3, _c.isRtl ? 'Voltar' : 'Avançar'),
                      ])
                        Expanded(
                          flex: flex,
                          child: ColoredBox(
                            color: Colors.black54,
                            child: Center(
                              child: Text(
                                label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (!_c.controlsVisible)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _indicator ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            pageLabel(_c),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

enum _GestureMode { undecided, zoom, pan, page, ignored }

/// Física de páginas que não aceita arraste próprio do `PageView`: os gestos
/// são decididos pelo leitor e repassados com `position.drag`, mantendo o
/// encaixe e a inércia nativos.
class _ProgrammaticPagePhysics extends PageScrollPhysics {
  const _ProgrammaticPagePhysics({super.parent});

  @override
  _ProgrammaticPagePhysics applyTo(ScrollPhysics? ancestor) =>
      _ProgrammaticPagePhysics(parent: buildParent(ancestor));

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => false;
}

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage({
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
  });
  final IconData? icon;
  final String title;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon == null)
                const CircularProgressIndicator()
              else
                KomiIcon(icon, color: Colors.white70, size: 56),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 24),
                Wrap(spacing: 12, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenError extends ConsumerWidget {
  const _OpenError({required this.comicId, required this.error});
  final int comicId;
  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unavailable = error is FileAccessFailure;
    final comic = ref.watch(comicByIdProvider(comicId)).value;
    return _ReaderMessage(
      icon: unavailable ? Icons.link_off : Icons.error_outline,
      title: unavailable
          ? 'Arquivo não encontrado'
          : 'Não foi possível abrir esta obra',
      message: unavailable
          ? 'O progresso e as informações foram preservados. Localize o arquivo para voltar a ler.'
          : userMessage(error),
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => context.pop(),
          child: const Text('Voltar'),
        ),
        if (unavailable && comic != null)
          FilledButton(
            onPressed: () async {
              await showRelinkSheet(context, comic);
              ref.invalidate(openComicProvider(comicId));
            },
            child: const Text('Localizar arquivo'),
          ),
      ],
    );
  }
}
