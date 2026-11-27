import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/scanner/ui/add_comic_sheet.dart';

import '../router.dart';
import 'area_badge.dart';

/// Área LOCAL — Minha biblioteca (seção 13.1). Cada subaba mantém seu
/// próprio estado. O Google Drive entra na Fase 6.
/// Subabas, na mesma ordem dos ramos em `router.dart`.
const localTabs = [
  'Início',
  'Biblioteca',
  'Ler depois',
  'Coleções',
  'Histórico',
  'Recortes',
];

class LocalShell extends StatefulWidget {
  const LocalShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<LocalShell> createState() => _LocalShellState();
}

class _LocalShellState extends State<LocalShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: localTabs.length,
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
          Consumer(
            builder: (context, ref, _) => IconButton(
              tooltip: 'Adicionar obra',
              icon: const Icon(Icons.add),
              onPressed: () => addComicManually(context, ref),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          onTap: (i) => widget.shell.goBranch(
            i,
            initialLocation: i == widget.shell.currentIndex,
          ),
          tabs: [for (final t in localTabs) Tab(text: t)],
        ),
      ),
      body: widget.shell,
    );
  }
}
