import 'package:flutter/material.dart';

import '../../../app/theme/colors.dart';
import '../application/reader_controller.dart';
import '../../../shared/icons/komi_icon.dart';

/// Rótulo da posição atual: "12" ou "12–13", de N.
String pageLabel(ReaderController c) {
  final pages = c.visiblePages;
  final first = pages.first + 1;
  final range = pages.length > 1 ? '$first–${pages.last + 1}' : '$first';
  return '$range / ${c.pageCount}';
}

/// Barras superior e inferior do leitor. Visíveis somente quando o usuário
/// pede (toque no centro) e até que ele as oculte (RF-006).
class ReaderControls extends StatelessWidget {
  const ReaderControls({
    super.key,
    required this.controller,
    required this.title,
    required this.isCompleted,
    required this.onBack,
    required this.onThumbnails,
    required this.onSettings,
    required this.onToggleCompleted,
    required this.onUseAsCover,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onBookmarks,
    required this.onCrop,
    required this.bubbleZoomOn,
    required this.onToggleBubbleZoom,
  });

  final ReaderController controller;
  final String title;
  final bool isCompleted;
  final VoidCallback onBack;
  final VoidCallback onThumbnails;
  final VoidCallback onSettings;
  final VoidCallback onToggleCompleted;
  final VoidCallback? onUseAsCover;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onBookmarks;
  final VoidCallback? onCrop;
  final bool bubbleZoomOn;
  final VoidCallback onToggleBubbleZoom;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    const fg = KomiColors.readerOnOverlay;
    final iconTheme = IconButton.styleFrom(foregroundColor: fg);
    final last = c.spreads.length - 1;

    return Column(
      children: [
        Material(
          color: KomiColors.readerOverlay,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    style: iconTheme,
                    tooltip: 'Voltar',
                    icon: const KomiIcon(Icons.arrow_back),
                    onPressed: onBack,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: fg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Página ${pageLabel(c)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Ação principal da leitura: Bubble Zoom a um toque (Fitts).
                  IconButton.filledTonal(
                    tooltip: bubbleZoomOn
                        ? 'Desligar Bubble Zoom'
                        : 'Ligar Bubble Zoom',
                    isSelected: bubbleZoomOn,
                    icon: const KomiIcon(Icons.chat_bubble_outline),
                    selectedIcon: const KomiIcon(Icons.chat_bubble),
                    onPressed: onToggleBubbleZoom,
                  ),
                  IconButton(
                    style: iconTheme,
                    tooltip: isBookmarked
                        ? 'Remover marcador'
                        : 'Adicionar marcador',
                    icon: KomiIcon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    onPressed: onToggleBookmark,
                  ),
                  PopupMenuButton<String>(
                    iconColor: fg,
                    onSelected: (v) => switch (v) {
                      'thumbs' => onThumbnails(),
                      'settings' => onSettings(),
                      'cover' => onUseAsCover?.call(),
                      'completed' => onToggleCompleted(),
                      'bookmarks' => onBookmarks(),
                      'crop' => onCrop?.call(),
                      _ => null,
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'thumbs',
                        child: Text('Miniaturas'),
                      ),
                      const PopupMenuItem(
                        value: 'settings',
                        child: Text('Preferências de leitura'),
                      ),
                      const PopupMenuItem(
                        value: 'bookmarks',
                        child: Text('Marcadores'),
                      ),
                      if (onCrop != null)
                        const PopupMenuItem(
                          value: 'crop',
                          child: Text('Recortar página'),
                        ),
                      PopupMenuItem(
                        value: 'completed',
                        child: Text(
                          isCompleted
                              ? 'Marcar como não concluída'
                              : 'Marcar como concluída',
                        ),
                      ),
                      if (onUseAsCover != null)
                        const PopupMenuItem(
                          value: 'cover',
                          child: Text('Usar esta página como capa'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        Material(
          color: KomiColors.readerOverlay,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
              child: Row(
                children: [
                  // Botão da esquerda: em RTL, avança.
                  IconButton(
                    style: iconTheme,
                    tooltip: c.isRtl ? 'Próxima' : 'Anterior',
                    icon: const KomiIcon(Icons.chevron_left),
                    onPressed: c.isRtl
                        ? (c.isLast ? null : c.next)
                        : (c.isFirst ? null : c.previous),
                  ),
                  Expanded(
                    child: last == 0
                        ? Center(
                            child: Text(
                              pageLabel(c),
                              style: const TextStyle(color: fg),
                            ),
                          )
                        : Directionality(
                            // O controle deslizante segue a direção de leitura.
                            textDirection: c.isRtl
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            child: Slider(
                              value: c.spreadIndex.toDouble(),
                              max: last.toDouble(),
                              divisions: last <= 50
                                  ? last
                                  : null, // sem marcas em obras longas
                              label: pageLabel(c),
                              onChanged: (v) =>
                                  c.goToSpread(v.round(), animate: false),
                            ),
                          ),
                  ),
                  IconButton(
                    style: iconTheme,
                    tooltip: c.isRtl ? 'Anterior' : 'Próxima',
                    icon: const KomiIcon(Icons.chevron_right),
                    onPressed: c.isRtl
                        ? (c.isFirst ? null : c.previous)
                        : (c.isLast ? null : c.next),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
