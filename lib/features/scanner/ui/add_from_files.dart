import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/router.dart';
import '../../../core/errors/failures.dart';
import '../../../data/providers.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import '../../../domain/usecases/comic_importer.dart';
import '../../../domain/usecases/scan_planner.dart';

/// Adiciona um CBZ/CBR pelo seletor de arquivos do Android, que mostra o Google
/// Drive e outros provedores. O Drive não é alterado: o arquivo é copiado para
/// a pasta do app e a obra passa a existir offline.
Future<void> addComicFromFiles(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['cbz', 'cbr', 'zip', 'rar'],
  );
  final src = picked.isEmpty ? null : picked.first.path;
  if (src == null) return;
  final type = archiveTypeOf(src);
  if (type == null) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Escolha um arquivo CBZ ou CBR.')),
    );
    return;
  }
  messenger.showSnackBar(
    const SnackBar(
      content: Text('Adicionando…'),
      duration: Duration(seconds: 1),
    ),
  );
  try {
    final dir = Directory(
      p.join((await getApplicationSupportDirectory()).path, 'imported'),
    )..createSync(recursive: true);
    final dest = File(p.join(dir.path, p.basename(src)));
    await File(src).copy(dest.path);
    final result = await ref
        .read(comicImporterProvider)
        .import(ScanCandidate(type: type, path: dest.path));
    if (result.outcome != ImportOutcome.added) await dest.delete();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.outcome == ImportOutcome.added
              ? 'Obra adicionada à biblioteca.'
              : 'Essa obra já estava na biblioteca.',
        ),
      ),
    );
    await router.push(Routes.comic(result.comicId));
  } on Failure catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Não foi possível adicionar: ${e.message}')),
    );
  }
}
