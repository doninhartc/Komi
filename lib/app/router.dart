import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/collections/ui/collection_screen.dart';
import '../features/collections/ui/collections_tab.dart';
import '../features/comic_details/ui/comic_details_screen.dart';
import '../features/crops/ui/crops_tab.dart';
import '../features/explore/ui/explore_screen.dart';
import '../features/history/ui/history_tab.dart';
import '../features/home/ui/home_screen.dart';
import '../features/library/ui/library_screen.dart';
import '../features/library/ui/read_later_tab.dart';
import '../features/reader/ui/reader_screen.dart';
import '../features/account/ui/account_screen.dart';
import '../features/onboarding/ui/welcome_screen.dart';
import '../features/scanner/ui/folders_screen.dart';
import '../features/series/ui/series_screen.dart';
import '../features/settings/ui/reading_settings_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import 'shells/local_shell.dart';
import 'shells/main_shell.dart';

/// Caminhos das rotas do app.
abstract final class Routes {
  // Área LOCAL (subabas, na ordem de `localTabs`)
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
        // LOCAL — subabas com estado próprio (RF-072).
        StatefulShellBranch(
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) => LocalShell(shell: shell),
              branches: [
                _tab(Routes.home, const HomeScreen()),
                _tab(Routes.library, const LibraryScreen()),
                _tab(Routes.readLater, const ReadLaterTab()),
                _tab(Routes.collections, const CollectionsTab()),
                _tab(Routes.history, const HistoryTab()),
                _tab(Routes.crops, const CropsTab()),
              ],
            ),
          ],
        ),
        // ONLINE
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
