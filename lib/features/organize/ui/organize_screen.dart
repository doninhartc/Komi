import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../data/providers.dart';
import '../../../domain/usecases/organize_library.dart';
import '../../library/application/library_providers.dart';
import '../../scanner/ui/storage_access.dart';
import '../../../shared/icons/komi_icon.dart';

const _lastMovesKey = 'organize.lastMoves';

/// Organiza a biblioteca em pastas por série. O Komi propõe, a pessoa edita os
/// nomes, vê a prévia e confirma; os arquivos só são movidos (nunca apagados)
/// e dá para desfazer.
class OrganizeScreen extends ConsumerStatefulWidget {
  const OrganizeScreen({super.key});

  @override
  ConsumerState<OrganizeScreen> createState() => _OrganizeScreenState();
}

class _OrganizeScreenState extends ConsumerState<OrganizeScreen> {
  List<OrganizeGroup>? _groups;
  final _controllers = <OrganizeGroup, TextEditingController>{};
  bool _running = false;
  int _done = 0, _total = 0;
  OrganizeResult? _result;
  List<MoveRecord> _lastMoves = [];

  @override
  void initState() {
    super.initState();
    _loadLast();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLast() async {
    final raw = await ref
        .read(preferencesRepositoryProvider)
        .get(_lastMovesKey);
    if (raw == null || raw.isEmpty || !mounted) return;
    setState(
      () => _lastMoves = [
        for (final j in jsonDecode(raw) as List)
          MoveRecord.fromJson(Map<String, Object?>.from(j as Map)),
      ],
    );
  }

  Future<void> _saveLast(List<MoveRecord> moves) async {
    await ref
        .read(preferencesRepositoryProvider)
        .set(_lastMovesKey, jsonEncode([for (final m in moves) m.toJson()]));
    setState(() => _lastMoves = moves);
  }

  List<PlannedMove> get _selected => [
    for (final g in _groups ?? const <OrganizeGroup>[])
      if (g.selecionado && g.nome.trim().isNotEmpty) ...g.movimentos,
  ];

  Future<void> _run() async {
    final plan = _selected;
    if (plan.isEmpty) return;
    if (!await ensureStorageAccess(context, ref) || !mounted) return;
    final pastas = {for (final m in plan) p.basename(p.dirname(m.to))};
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mover os arquivos?'),
        content: Text(
          'O Komi vai criar ${pastas.length} pasta${pastas.length == 1 ? '' : 's'} '
          'e mover ${plan.length} arquivo${plan.length == 1 ? '' : 's'} para dentro '
          '(${pastas.take(3).join(', ')}${pastas.length > 3 ? '…' : ''}).\n\n'
          'Nada é copiado nem apagado, e seu progresso e favoritos continuam. '
          'Você poderá desfazer depois.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Mover'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _running = true;
      _done = 0;
      _total = plan.length;
    });
    final r = await ref
        .read(organizeLibraryProvider)
        .run(
          plan,
          progresso: (f, t) {
            if (mounted) setState(() => _done = f);
          },
        );
    if (r.moved.isNotEmpty) await _saveLast(r.moved);
    if (mounted) {
      setState(() {
        _running = false;
        _result = r;
        _groups = null; // recalcula a proposta com os novos caminhos
      });
    }
  }

  Future<void> _undo() async {
    setState(() => _running = true);
    final n = await ref.read(organizeLibraryProvider).undo(_lastMoves);
    await ref.read(preferencesRepositoryProvider).set(_lastMovesKey, '');
    if (!mounted) return;
    setState(() {
      _running = false;
      _lastMoves = [];
      _result = null;
      _groups = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$n arquivo${n == 1 ? '' : 's'} de volta ao lugar de antes.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comics = ref.watch(allComicsProvider).value;
    if (_groups == null && comics != null && !_running) {
      _groups = planOrganization(comics);
      _controllers
        ..forEach((_, c) => c.dispose())
        ..clear();
    }
    final groups = _groups ?? const <OrganizeGroup>[];
    final selecionados = _selected.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Organizar por série')),
      body: _running
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: _total == 0 ? null : _done / _total,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _total == 0
                          ? 'Desfazendo…'
                          : 'Movendo $_done de $_total…',
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                if (_result != null) _ResultCard(result: _result!),
                if (_lastMoves.isNotEmpty)
                  Card(
                    child: ListTile(
                      leading: const KomiIcon(Icons.undo),
                      title: Text(
                        'Última organização: ${_lastMoves.length} arquivos',
                      ),
                      subtitle: const Text('Voltar tudo para onde estava'),
                      trailing: TextButton(
                        onPressed: _undo,
                        child: const Text('Desfazer'),
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'O Komi achou séries com vários volumes soltos. Escolha quais '
                    'organizar e ajuste o nome da pasta. Os arquivos só são movidos, '
                    'nunca apagados.',
                  ),
                ),
                if (comics == null)
                  const Center(child: CircularProgressIndicator())
                else if (groups.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Nada para organizar: suas séries já estão em pastas ou há só um volume de cada.',
                      ),
                    ),
                  ),
                for (final g in groups) _groupCard(g),
              ],
            ),
      bottomNavigationBar: groups.isEmpty || _running
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: selecionados == 0 ? null : _run,
                  icon: const KomiIcon(Icons.drive_file_move_outline),
                  label: Text(
                    'Mover $selecionados arquivo${selecionados == 1 ? '' : 's'}',
                  ),
                ),
              ),
            ),
    );
  }

  Widget _groupCard(OrganizeGroup g) {
    final ctrl = _controllers.putIfAbsent(
      g,
      () => TextEditingController(text: g.nome),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Checkbox(
          value: g.selecionado,
          onChanged: (v) => setState(() => g.selecionado = v ?? false),
        ),
        title: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Nome da pasta',
            isDense: true,
          ),
          onChanged: (t) => setState(() => g.nome = t),
        ),
        subtitle: Text('${g.comics.length} obras · em ${p.basename(g.base)}'),
        children: [
          for (final m in g.movimentos)
            ListTile(
              dense: true,
              title: Text(
                p.basename(m.from),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('→ ${p.basename(p.dirname(m.to))}/', maxLines: 1),
            ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});
  final OrganizeResult result;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${result.moved.length} arquivo${result.moved.length == 1 ? '' : 's'} movido${result.moved.length == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (result.skipped.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${result.skipped.length} não movido${result.skipped.length == 1 ? '' : 's'}:',
            ),
            for (final e in result.skipped.entries.take(8))
              Text('• ${e.key}: ${e.value}'),
          ],
        ],
      ),
    ),
  );
}
