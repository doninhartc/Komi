import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/comic_details/ui/comic_details_screen.dart';
import '../features/home/ui/home_screen.dart';
import '../features/library/ui/library_screen.dart';
import '../features/scanner/ui/folders_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../shared/widgets/main_shell.dart';

/// Caminhos das rotas do app.
abstract final class Routes {
  static const home = '/';
  static const library = '/library';
  static const settings = '/settings';
  static const folders = '/folders';
  static String comic(int id) => '/comic/$id';
}

GoRouter buildRouter() => GoRouter(
  initialLocation: Routes.home,
  routes: [
    // Telas fora do shell: ocupam a tela inteira, com botão voltar.
    GoRoute(path: Routes.folders, builder: (_, _) => const FoldersScreen()),
    GoRoute(
      path: '/comic/:id',
      builder: (_, state) =>
          ComicDetailsScreen(comicId: int.parse(state.pathParameters['id']!)),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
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
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              pageBuilder: (_, _) =>
                  const NoTransitionPage(child: SettingsScreen()),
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
