import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/errors/user_message.dart';
import '../../../core/services/saf_service.dart';
import '../../../data/providers.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import '../../../domain/usecases/scan_planner.dart';
import '../../organize/application/auto_organize.dart';
import '../application/drive_folder_import.dart';

String _mb(int? b) =>
    b == null ? '' : '${(b / 1024 / 1024).toStringAsFixed(0)} MB';

/// Adiciona uma **pasta inteira** do Google Drive (ou de outro app do seletor
/// do Android): lê a pasta, mostra os quadrinhos achados, e copia os
/// escolhidos para o app. Sem permissão ampla e sem escopo restrito do Google.
Future<void> addFolderFromDrive(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final tree = await FilePicker.pickDirectory(
    dialogTitle: 'Escolha a pasta (Drive ou outro app)',
  );
  if (tree == null || !context.mounted) return;
  if (tree.scheme != 'content') {
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Essa é uma pasta do aparelho. Use "Uma pasta inteira" para ela.',
        ),
      ),
    );
    return;
  }
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      const SnackBar(
        content: Text('Lendo a pasta…'),
        duration: Duration(seconds: 20),
      ),
    );
  final List<SafFile> files;
  try {
    files = await ref.read(safServiceProvider).list(tree.toString());
  } catch (e) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Não consegui ler a pasta. ${userMessage(e)}')),
      );
    return;
  }
  messenger.clearSnackBars();
  if (files.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Não achei CBZ, CBR, ZIP ou RAR nessa pasta.'),
      ),
    );
    return;
  }
  if (!context.mounted) return;
  final escolhidos = await showModalBottomSheet<List<SafFile>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _Escolha(files: files),
  );
  if (escolhidos == null || escolhidos.isEmpty || !context.mounted) return;

  final dir = Directory(
    p.join((await getApplicationSupportDirectory()).path, 'imported'),
  );
  final importer = ref.read(comicImporterProvider);
  var cancelar = false;
  final progresso = ValueNotifier<(int, int, String)>((
    0,
    escolhidos.length,
    '',
  ));
  // ignore: unawaited_futures
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ValueListenableBuilder(
      valueListenable: progresso,
      builder: (context, v, _) => AlertDialog(
        title: const Text('Importando do Drive'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: v.$2 == 0 ? null : v.$1 / v.$2),
            const SizedBox(height: 12),
            Text('${v.$1} de ${v.$2}${v.$3.isEmpty ? '' : '\n${v.$3}'}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => cancelar = true,
            child: const Text('Cancelar'),
          ),
        ],
      ),
    ),
  );
  final resumo =
      await DriveFolderImport(
        saf: ref.read(safServiceProvider),
        destDir: dir,
        importFile: (path) async {
          final type = archiveTypeOf(path)!;
          return (await importer.import(ScanCandidate(type: type, path: path)))
              .outcome;
        },
      ).run(
        escolhidos,
        onProgress: (d, t, n) => progresso.value = (d, t, n),
        isCancelled: () => cancelar,
      );
  await autoOrganizeImported(ref);
  if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 8),
      content: Text(
        [
          if (resumo.added > 0)
            '${resumo.added} adicionada${resumo.added == 1 ? '' : 's'}',
          if (resumo.existing > 0)
            '${resumo.existing} já estava${resumo.existing == 1 ? '' : 'm'} na biblioteca',
          if (resumo.problems.isNotEmpty)
            '${resumo.problems.length} com problema (${resumo.problems.first})',
          if (resumo.cancelled) 'cancelado',
        ].join(' · '),
      ),
    ),
  );
}

class _Escolha extends StatefulWidget {
  const _Escolha({required this.files});
  final List<SafFile> files;

  @override
  State<_Escolha> createState() => _EscolhaState();
}

class _EscolhaState extends State<_Escolha> {
  late final Set<String> _marcados = {for (final f in widget.files) f.uri};

  @override
  Widget build(BuildContext context) {
    final sel = [
      for (final f in widget.files)
        if (_marcados.contains(f.uri)) f,
    ];
    final total = sel.fold<int>(0, (s, f) => s + (f.size ?? 0));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'Achei ${widget.files.length} quadrinho${widget.files.length == 1 ? '' : 's'} na pasta',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'O Komi copia os escolhidos para o aparelho (o Drive não é alterado). Arquivos grandes podem demorar; use Wi-Fi.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final f in widget.files)
                CheckboxListTile(
                  value: _marcados.contains(f.uri),
                  title: Text(
                    f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_mb(f.size)),
                  onChanged: (v) => setState(
                    () => v == true
                        ? _marcados.add(f.uri)
                        : _marcados.remove(f.uri),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: sel.isEmpty
                    ? null
                    : () => Navigator.pop(context, sel),
                child: Text('Importar ${sel.length} (${_mb(total)})'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
