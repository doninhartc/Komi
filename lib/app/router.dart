import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/comic_details/ui/comic_details_screen.dart';
import '../features/explore/ui/explore_screen.dart';
import '../features/home/ui/home_screen.dart';
import '../features/library/ui/library_screen.dart';
import '../features/reader/ui/reader_screen.dart';
import '../features/scanner/ui/folders_screen.dart';
import '../features/settings/ui/reading_settings_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import 'shells/local_shell.dart';
import 'shells/main_shell.dart';

/// Caminhos das rotas do app.
abstract final class Routes {
  // Área LOCAL
  static const home = '/';
  static const library = '/library';
  // Área ONLINE
  static const explore = '/explore';
  // Ajustes
  static const settings = '/settings';
  static const readingSettings = '/settings/reading';
  // Telas em tela cheia (fora das áreas)
  static const folders = '/folders';
  static String comic(int id) => '/comic/$id';
  static String reader(int id) => '/reader/$id';
}

GoRouter buildRouter() => GoRouter(
  initialLocation: Routes.home,
  routes: [
    GoRoute(path: Routes.folders, builder: (_, _) => const FoldersScreen()),
    GoRoute(
      path: '/comic/:id',
      builder: (_, state) =>
          ComicDetailsScreen(comicId: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/reader/:id',
      builder: (_, state) =>
          ReaderScreen(comicId: int.parse(state.pathParameters['id']!)),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
      branches: [
        // LOCAL — subabas com estado próprio.
        StatefulShellBranch(
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) => LocalShell(shell: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: Routes.home,
                      pageBuilder: (_, _) =>
                          const NoTransitionPage(child: HomeScreen()),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: Routes.library,
                      pageBuilder: (_, _) =>
                          const NoTransitionPage(child: LibraryScreen()),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        // ONLINE
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.explore,
              pageBuilder: (_, _) =>
                  const NoTransitionPage(child: ExploreScreen()),
            ),
          ],
        ),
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
