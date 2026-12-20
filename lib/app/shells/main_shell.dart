import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/icons/komi_icon.dart';

/// Navegação principal: Início | Biblioteca | Explorar | Ajustes (RF-054). Cada área mantém
/// sua própria pilha e estado ao alternar (RF-072). O leitor e telas de
/// detalhe abrem fora deste shell, em tela cheia.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      // Barra flutuante arredondada, como nas referências (Fitts: ao alcance do polegar).
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: const [
              NavigationDestination(
                icon: KomiIcon(Icons.home_outlined),
                selectedIcon: KomiIcon(Icons.home),
                label: 'Início',
              ),
              NavigationDestination(
                icon: KomiIcon(Icons.collections_bookmark_outlined),
                selectedIcon: KomiIcon(Icons.collections_bookmark),
                label: 'Biblioteca',
              ),
              NavigationDestination(
                icon: KomiIcon(Icons.travel_explore_outlined),
                selectedIcon: KomiIcon(Icons.travel_explore),
                label: 'Explorar',
              ),
              NavigationDestination(
                icon: KomiIcon(Icons.settings_outlined),
                selectedIcon: KomiIcon(Icons.settings),
                label: 'Ajustes',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
