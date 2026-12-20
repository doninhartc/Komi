import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/collections/ui/collection_screen.dart';
import '../features/comic_details/ui/comic_details_screen.dart';
import '../data/online/mangadex_client.dart';
import '../features/online/ui/explore_screen.dart';
import '../features/online/ui/genre_screen.dart';
import '../features/online/ui/mangadex_browse_screen.dart';
import '../features/online/ui/online_manga_screen.dart';
import '../features/online/ui/online_reader_screen.dart';
import '../features/online/ui/web_browser_screen.dart';
import '../features/history/ui/history_tab.dart';
import '../features/home/ui/home_screen.dart';
import '../features/library/ui/library_screen.dart';
import '../features/library/ui/read_later_tab.dart';
import '../features/reader/ui/reader_screen.dart';
import '../features/account/ui/account_screen.dart';
import '../features/onboarding/ui/welcome_screen.dart';
import '../features/organize/ui/organize_screen.dart';
import '../features/settings/ui/help_screen.dart';
import '../features/settings/ui/storage_screen.dart';
import '../features/scanner/ui/folders_screen.dart';
import '../features/series/ui/series_screen.dart';
import '../features/settings/ui/reading_settings_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import 'shells/main_shell.dart';

/// Caminhos das rotas do app.
abstract final class Routes {
  // Destinos principais e telas de apoio
  static const home = '/';
  static const library = '/library';
  static const readLater = '/read-later';
  static const collections = '/collections';
  static const history = '/history';
  static const crops = '/crops';
  // Área ONLINE
  static const explore = '/explore';
  // Ajustes
  static const settings = '/settings';
  static const readingSettings = '/settings/reading';
  static const account = '/settings/account';
  static const storage = '/settings/storage';
  static const help = '/settings/help';
  static const organize = '/organize';
  static const onlineManga = '/online/manga';
  static const onlineRead = '/online/read';
  static const web = '/web';
  static const genre = '/online/genre';
  static const mangadexBrowse = '/online/mangadex';
  // Telas em tela cheia (fora das áreas)
  static const folders = '/folders';
  static const welcome = '/welcome';
  static String comic(int id) => '/comic/$id';
  static String reader(int id, {int? page}) =>
      page == null ? '/reader/$id' : '/reader/$id?page=$page';
  static String series(int id) => '/series/$id';
  static String collection(int id) => '/collection/$id';
}

int _id(GoRouterState s) => int.parse(s.pathParameters['id']!);

StatefulShellBranch _tab(String path, Widget child) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (_, _) => NoTransitionPage(child: child),
    ),
  ],
);

GoRouter buildRouter() => GoRouter(
  initialLocation: Routes.home,
  routes: [
    GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
    GoRoute(path: Routes.folders, builder: (_, _) => const FoldersScreen()),
    GoRoute(
      path: Routes.readLater,
      builder: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Ler depois')),
        body: const ReadLaterTab(),
      ),
    ),
    GoRoute(
      path: Routes.history,
      builder: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Histórico')),
        body: const HistoryTab(),
      ),
    ),
    GoRoute(
      path: Routes.onlineManga,
      builder: (_, s) => OnlineMangaScreen(manga: s.extra! as OnlineManga),
    ),
    GoRoute(
      path: Routes.onlineRead,
      builder: (_, s) => OnlineReaderScreen(args: s.extra! as OnlineReadArgs),
    ),
    GoRoute(
      path: Routes.web,
      builder: (_, s) => WebBrowserScreen(args: s.extra! as WebOpenArgs),
    ),
    GoRoute(
      path: Routes.genre,
      builder: (_, s) {
        final g = s.extra! as ({String label, String genre});
        return GenreScreen(label: g.label, genre: g.genre);
      },
    ),
    GoRoute(
      path: Routes.mangadexBrowse,
      builder: (_, s) => MangaDexBrowseScreen(args: s.extra! as BrowseArgs),
    ),
    GoRoute(path: Routes.organize, builder: (_, _) => const OrganizeScreen()),
    GoRoute(path: Routes.help, builder: (_, _) => const HelpScreen()),
    GoRoute(path: Routes.storage, builder: (_, _) => const StorageScreen()),
    GoRoute(path: Routes.account, builder: (_, _) => const AccountScreen()),
    GoRoute(
      path: '/comic/:id',
      builder: (_, s) => ComicDetailsScreen(comicId: _id(s)),
    ),
    GoRoute(
      path: '/reader/:id',
      builder: (_, s) => ReaderScreen(
        comicId: _id(s),
        initialPage: int.tryParse(s.uri.queryParameters['page'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/series/:id',
      builder: (_, s) => SeriesScreen(seriesId: _id(s)),
    ),
    GoRoute(
      path: '/collection/:id',
      builder: (_, s) => CollectionScreen(collectionId: _id(s)),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
      branches: [
        _tab(Routes.home, const HomeScreen()),
        _tab(Routes.library, const LibraryScreen()),
        // Explorar (online)
        _tab(Routes.explore, const ExploreScreen()),
        // Ajustes
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              pageBuilder: (_, _) =>
                  const NoTransitionPage(child: SettingsScreen()),
              routes: [
                GoRoute(
                  path: 'reading',
                  builder: (_, _) => const ReadingSettingsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('Página não encontrada: ${state.uri}')),
  ),
);
