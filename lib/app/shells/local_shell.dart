import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router.dart';
import 'area_badge.dart';

/// Área LOCAL — Minha biblioteca (seção 13.1). Subabas Início e Biblioteca;
/// Ler depois, Coleções, Histórico e Drive entram nas Fases 4 e 6.
class LocalShell extends StatefulWidget {
  const LocalShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<LocalShell> createState() => _LocalShellState();
}

class _LocalShellState extends State<LocalShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.shell.currentIndex,
  );

  @override
  void didUpdateWidget(LocalShell old) {
    super.didUpdateWidget(old);
    if (_tabs.index != widget.shell.currentIndex) {
      _tabs.index = widget.shell.currentIndex;
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('Minha biblioteca'),
            SizedBox(width: 8),
            AreaBadge(KomiArea.local),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pastas e escaneamento',
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => context.push(Routes.folders),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          onTap: (i) => widget.shell.goBranch(
            i,
            initialLocation: i == widget.shell.currentIndex,
          ),
          tabs: const [
            Tab(text: 'Início'),
            Tab(text: 'Biblioteca'),
          ],
        ),
      ),
      body: widget.shell,
    );
  }
}
