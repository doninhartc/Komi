import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ícones desenhados para o Komi (assets/icons/*.svg), no lugar dos ícones do
/// Material. Quem não tem desenho continua com o ícone do Material.
///
/// Os desenhos têm contorno preto (#111111) pensado para fundo claro; no tema
/// escuro o contorno vira branco-gelo, mantendo as cores (azul, amarelo,
/// vermelho, ciano) do desenho.
final _porIcone = <IconData, String>{
  Icons.account_circle_outlined: 'account_circle_outlined',
  Icons.add: 'add',
  Icons.add_circle: 'add_circle',
  Icons.archive_outlined: 'archive_outlined',
  Icons.arrow_back: 'arrow_back',
  Icons.arrow_forward: 'arrow_forward',
  Icons.auto_stories: 'auto_stories',
  Icons.auto_stories_outlined: 'auto_stories_outlined',
  Icons.bookmark: 'bookmark',
  Icons.bookmark_border: 'bookmark_border',
  Icons.broken_image_outlined: 'broken_image_outlined',
  Icons.cancel_outlined: 'cancel_outlined',
  Icons.chat_bubble: 'chat_bubble',
  Icons.chat_bubble_outline: 'chat_bubble_outline',
  Icons.check_circle_outline: 'check_circle_outline',
  Icons.chevron_left: 'chevron_left',
  Icons.chevron_right: 'chevron_right',
  Icons.chrome_reader_mode_outlined: 'chrome_reader_mode_outlined',
  Icons.close: 'close',
  Icons.cloud_download_outlined: 'cloud_download_outlined',
  Icons.collections_bookmark: 'collections_bookmark',
  Icons.collections_bookmark_outlined: 'collections_bookmark_outlined',
  Icons.create_new_folder_outlined: 'create_new_folder_outlined',
  Icons.crop: 'crop',
  Icons.crop_portrait: 'crop_portrait',
  Icons.delete_outline: 'delete_outline',
  Icons.delete_sweep_outlined: 'delete_sweep_outlined',
  Icons.download: 'download',
  Icons.drag_handle: 'drag_handle',
  Icons.drive_file_move_outline: 'drive_file_move_outline',
  Icons.east: 'east',
  Icons.edit_outlined: 'edit_outlined',
  Icons.error_outline: 'error_outline',
  Icons.favorite: 'favorite',
  Icons.favorite_border: 'favorite_border',
  Icons.filter_list: 'filter_list',
  Icons.folder: 'folder',
  Icons.folder_open: 'folder_open',
  Icons.folder_open_outlined: 'folder_open_outlined',
  Icons.folder_outlined: 'folder_outlined',
  Icons.folder_shared_outlined: 'folder_shared_outlined',
  Icons.grid_view_outlined: 'grid_view_outlined',
  Icons.help_outline: 'help_outline',
  Icons.history: 'history',
  Icons.home: 'home',
  Icons.home_outlined: 'home_outlined',
  Icons.info_outline: 'info_outline',
  Icons.layers_outlined: 'layers_outlined',
  Icons.library_add_outlined: 'library_add_outlined',
  Icons.link_off: 'link_off',
  Icons.login: 'login',
  Icons.menu_book: 'menu_book',
  Icons.menu_book_outlined: 'menu_book_outlined',
  Icons.more_vert: 'more_vert',
  Icons.pause: 'pause',
  Icons.person: 'person',
  Icons.photo_library_outlined: 'photo_library_outlined',
  Icons.play_arrow: 'play_arrow',
  Icons.radar: 'radar',
  Icons.radio_button_unchecked: 'radio_button_unchecked',
  Icons.remove_circle_outline: 'remove_circle_outline',
  Icons.search: 'search',
  Icons.search_off: 'search_off',
  Icons.settings: 'settings',
  Icons.settings_outlined: 'settings_outlined',
  Icons.share: 'share',
  Icons.sort: 'sort',
  Icons.storage_outlined: 'storage_outlined',
  Icons.sync: 'sync',
  Icons.task_alt: 'task_alt',
  Icons.travel_explore: 'travel_explore',
  Icons.travel_explore_outlined: 'travel_explore_outlined',
  Icons.undo: 'undo',
  Icons.verified: 'verified',
  Icons.view_list_outlined: 'view_list_outlined',
  Icons.warning_amber_outlined: 'warning_amber_outlined',
  Icons.watch_later: 'watch_later',
  Icons.watch_later_outlined: 'watch_later_outlined',
  Icons.west: 'west',
};

class _ContornoNoEscuro extends ColorMapper {
  const _ContornoNoEscuro();

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => color == const Color(0xFF111111) ? const Color(0xFFF4F4F7) : color;
}

/// Use no lugar de `Icon(...)`: mesma assinatura, mas desenha o SVG do Komi
/// quando existir.
class KomiIcon extends StatelessWidget {
  const KomiIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  /// Nome do SVG para [icon], ou nulo se o ícone não tem desenho próprio.
  static String? assetNameOf(IconData? icon) =>
      icon == null ? null : _porIcone[icon];

  @override
  Widget build(BuildContext context) {
    final nome = assetNameOf(icon);
    if (nome == null)
      return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final svg = SvgPicture.asset(
      'assets/icons/$nome.svg',
      width: s,
      height: s,
      semanticsLabel: semanticLabel,
      colorMapper: const _ContornoNoEscuro(),
    );
    // Respeita o "esmaecido" de botões desativados.
    final alpha = (color ?? theme.color)?.a;
    return alpha != null && alpha < 1
        ? Opacity(opacity: alpha.clamp(0.3, 1), child: svg)
        : svg;
  }
}
