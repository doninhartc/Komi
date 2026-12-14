import 'package:flutter/material.dart';

import '../../../domain/reader/reader_models.dart';
import '../application/balloon_navigation.dart';
import '../application/reader_controller.dart';
import '../application/view_math.dart';
import 'page_images.dart';

/// Balão "saltando" da página: recorte do próprio spread, ampliado em torno do
/// centro do balão, com sombra e contorno. Reaproveita [row] (mesmas imagens,
/// já em cache), só desenhado maior e recortado.
class _BalaoSaltando extends StatelessWidget {
  const _BalaoSaltando({
    required this.original,
    required this.grande,
    required this.row,
  });
  final Rect original;
  final Rect grande;
  final Widget row;

  @override
  Widget build(BuildContext context) {
    final escala = grande.width / original.width;
    final tx = grande.width / 2 - original.center.dx * escala;
    final ty = grande.height / 2 - original.center.dy * escala;
    final raio = BorderRadius.circular(10);
    return Positioned.fromRect(
      rect: grande,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: raio,
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: raio,
          border: Border.all(color: Colors.amber, width: 2.5),
        ),
        child: ClipRRect(
          borderRadius: raio,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: 0,
            minHeight: 0,
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Transform(
              transform: Matrix4.translationValues(tx, ty, 0)
                ..scale(escala, escala, 1),
              child: row,
            ),
          ),
        ),
      ),
    );
  }
}

/// Um spread (uma ou duas páginas) com zoom e posição (RF-007, RF-008).
class SpreadView extends StatelessWidget {
  const SpreadView({
    super.key,
    required this.index,
    required this.controller,
    required this.images,
    required this.viewport,
  });

  final int index;
  final ReaderController controller;
  final PageImages images;
  final Size viewport;

  @override
  Widget build(BuildContext context) {
    final pages = controller.spreads[index];
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return FutureBuilder<List<Size>>(
      future: images.sizesOf(pages),
      builder: (context, snapshot) {
        final sizes = snapshot.data;
        if (sizes == null) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final content = fitContentSize(
          pageSizes: sizes,
          viewport: viewport,
          fit: controller.settings.fitMode,
          devicePixelRatio: dpr,
        );
        final geometry = SpreadGeometry(viewport: viewport, content: content);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (index < controller.spreads.length) {
            controller.registerGeometry(index, geometry);
          }
        });

        // Ordem visual: em RTL a primeira página do par fica à direita.
        final order = [for (var i = 0; i < pages.length; i++) i];
        final visual = controller.isRtl ? order.reversed.toList() : order;
        // Resolução de decodificação: até 2× a largura física da tela.
        final maxWidth = (viewport.width * dpr * 2 / pages.length)
            .round()
            .clamp(512, 4096);

        final row = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final i in visual)
              SizedBox(
                width: content.height * sizes[i].width / sizes[i].height,
                height: content.height,
                child: Image(
                  image: images.provider(pages[i], maxWidth: maxWidth),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const _BrokenPage(),
                ),
              ),
          ],
        );

        return ClipRect(
          child: ValueListenableBuilder<PageTransform>(
            valueListenable: controller.transformFor(index),
            builder: (context, t, child) => Transform(
              // translate(dx, dy) · scale(s), em ordem de colunas.
              transform: Matrix4(
                t.scale,
                0,
                0,
                0,
                0,
                t.scale,
                0,
                0,
                0,
                0,
                1,
                0,
                t.dx,
                t.dy,
                0,
                1,
              ),
              child: child,
            ),
            child: SizedBox.fromSize(
              size: viewport,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fromRect(rect: geometry.baseRect, child: row),
                  if (index == controller.spreadIndex)
                    Positioned.fromRect(
                      rect: geometry.baseRect,
                      child: IgnorePointer(
                        child: ListenableBuilder(
                          listenable: controller,
                          builder: (context, _) => controller.destaques.isEmpty
                              ? const SizedBox.shrink()
                              : _saltos(controller, content, row),
                        ),
                      ),
                    ),
                  if (index == controller.spreadIndex &&
                      controller.cantoAdicao != null)
                    Positioned(
                      left:
                          geometry.baseRect.left +
                          controller.cantoAdicao!.dx -
                          8,
                      top:
                          geometry.baseRect.top +
                          controller.cantoAdicao!.dy -
                          8,
                      child: const Icon(
                        Icons.add_circle,
                        color: Colors.amber,
                        size: 16,
                      ),
                    ),
                  if (index == controller.spreadIndex)
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final c in controller.candidatos)
                            Positioned.fromRect(
                              rect: c.caixa.shift(geometry.baseRect.topLeft),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    controller.escolherCandidato(c.numero),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.amber,
                                      width: 3,
                                    ),
                                  ),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 2,
                                      ),
                                      color: Colors.amber,
                                      child: Text(
                                        '${c.numero}',
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 28,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrokenPage extends StatelessWidget {
  const _BrokenPage();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFF1E1E1E),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
          SizedBox(height: 8),
          Text('Página ilegível', style: TextStyle(color: Colors.white54)),
        ],
      ),
    ),
  );
}

/// Página levemente escurecida com cada balão saltando dela (Bubble Zoom).
Widget _saltos(ReaderController controller, Size content, Widget row) {
  final rects = controller.destaques;
  final limite = Offset.zero & content;
  return Stack(
    key: const ValueKey('baloes-saltando'),
    clipBehavior: Clip.none,
    children: [
      const Positioned.fill(child: ColoredBox(color: Color(0x44000000))),
      for (final (i, r) in rects.indexed)
        _BalaoSaltando(
          original: r,
          grande: balaoSaltando(
            r,
            [
              for (final (j, o) in rects.indexed)
                if (j != i) o,
            ],
            controller.fatorSalto,
            limite,
          ),
          row: row,
        ),
    ],
  );
}
