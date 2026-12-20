import 'dart:io';

import 'package:flutter/material.dart';

import 'komi_brand.dart';

import '../../app/theme/colors.dart';
import '../../domain/entities/comic.dart';
import '../../domain/enums/source_type.dart';
import '../icons/komi_icon.dart';

/// Capa de uma obra, com indicadores de favorito, indisponibilidade e
/// progresso. Proporção 2:3.
class ComicCover extends StatelessWidget {
  const ComicCover({
    super.key,
    required this.comic,
    this.progress,
    this.showBadges = true,
    this.borderRadius = 8,
    this.badge,
    this.showNewLabel = true,
  });

  final Comic comic;

  /// Percentual de 0 a 100, ou nulo para ocultar a barra.
  final double? progress;
  final bool showBadges;
  final double borderRadius;

  /// Selo de destaque (ex.: "Novo volume"); sem ele vale o "Novidade" automático.
  final String? badge;

  /// Falso quando a tela mostra o "Novidade" por conta própria (detalhes).
  final bool showNewLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    Widget image = comic.coverPath == null
        ? _Placeholder(title: comic.title)
        : Image.file(
            File(comic.coverPath!),
            fit: BoxFit.cover,
            cacheWidth: (180 * dpr).round(),
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => _Placeholder(title: comic.title),
          );

    if (!comic.isAvailable) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 0.55, 0,
        ]),
        child: image,
      );
    }

    return Semantics(
      image: true,
      label:
          'Capa de ${comic.title}${comic.isFavorite ? ', favorita' : ''}${comic.isAvailable ? '' : ', indisponível'}',
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: scheme.surfaceContainerHighest, child: image),
              if (showBadges && !comic.isAvailable)
                const _Badge(
                  alignment: Alignment.topLeft,
                  icon: Icons.link_off,
                  tooltip: 'Arquivo indisponível',
                ),
              if (showBadges && comic.isFavorite)
                const _Badge(
                  alignment: Alignment.topRight,
                  icon: Icons.favorite,
                  tooltip: 'Favorito',
                ),
              if (showBadges && comic.sourceType == SourceType.web)
                const Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.all(6),
                    child: KomiBadge(
                      asset: 'assets/icons/badge_online_bg.svg',
                      text: 'SITE',
                      width: 40,
                    ),
                  ),
                )
              else if (showBadges && badge != null)
                _NewLabel(badge!)
              else if (showBadges &&
                  comic.isAvailable &&
                  (progress ?? 0) == 0 &&
                  DateTime.now().difference(comic.createdAt).inDays < 7)
                const _NewLabel('Novidade'),
              if (progress != null && progress! > 0)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: LinearProgressIndicator(
                    value: (progress! / 100).clamp(0, 1),
                    minHeight: 3,
                    color: KomiColors.red,
                    backgroundColor: Colors.black38,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selo da capa. "Novidade" usa o desenho NOVO do Komi; outros textos (ex.:
/// "Novo volume") ficam como etiqueta.
class _NewLabel extends StatelessWidget {
  const _NewLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: text == 'Novidade'
            ? const KomiBadge(
                asset: 'assets/icons/badge_novo_bg.svg',
                text: 'NOVO',
                width: 38,
              )
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: scheme.onTertiary,
                  ),
                ),
              ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.alignment,
    required this.icon,
    required this.tooltip,
  });
  final Alignment alignment;
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Tooltip(
        message: tooltip,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.black54,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: KomiIcon(icon, size: 14, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.secondaryContainer,
      child: LayoutBuilder(
        builder: (context, box) {
          final icon = KomiIcon(
            Icons.menu_book,
            color: scheme.onSecondaryContainer,
          );
          // Miniaturas (listas): só o ícone, ajustado ao espaço.
          if (box.maxWidth < 72 || box.maxHeight < 96) {
            return Center(
              child: FittedBox(
                child: Padding(padding: const EdgeInsets.all(4), child: icon),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(height: 6),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: scheme.onSecondaryContainer),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
