import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/router.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/user_message.dart';
import '../../../data/providers.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import '../../../domain/usecases/comic_importer.dart';
import '../../organize/application/auto_organize.dart';
import '../../../domain/usecases/scan_planner.dart';

/// Adiciona um CBZ/CBR pelo seletor de arquivos do Android, que mostra o Google
/// Drive e outros provedores. O Drive não é alterado: o arquivo é copiado para
/// a pasta do app e a obra passa a existir offline.
Future<void> addComicFromFiles(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  // O seletor do Android deixa marcar vários arquivos: no Drive, abra a pasta
  // e marque todos os CBZ/CBR de uma vez.
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['cbz', 'cbr', 'zip', 'rar'],
  );
  if (picked.isEmpty) return;

  final dir = Directory(
    p.join((await getApplicationSupportDirectory()).path, 'imported'),
  )..createSync(recursive: true);
  final importer = ref.read(comicImporterProvider);
  var added = 0, existing = 0;
  final problems = <String>[];
  int? lastId;
  for (final (i, f) in picked.indexed) {
    final src = f.path;
    final type = src == null ? null : archiveTypeOf(src);
    if (src == null || type == null) {
      problems.add('${f.name}: não é CBZ nem CBR');
      continue;
    }
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Adicionando ${i + 1} de ${picked.length}: ${f.name}'),
          duration: const Duration(seconds: 30),
        ),
      );
    try {
      final dest = File(p.join(dir.path, p.basename(src)));
      await File(src).copy(dest.path);
      final result = await importer.import(
        ScanCandidate(type: type, path: dest.path),
      );
      lastId = result.comicId;
      if (result.outcome == ImportOutcome.added) {
        added++;
      } else {
        existing++;
        await dest.delete();
      }
    } on Failure catch (e) {
      problems.add('${f.name}: ${userMessage(e)}');
    } catch (_) {
      problems.add('${f.name}: não foi possível copiar');
    }
  }
  await autoOrganizeImported(ref);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Text(
          [
            if (added > 0) '$added adicionada${added == 1 ? '' : 's'}',
            if (existing > 0)
              '$existing já estava${existing == 1 ? '' : 'm'} na biblioteca',
            if (problems.isNotEmpty)
              '${problems.length} com problema (${problems.first})',
          ].join(' · '),
        ),
      ),
    );
  if (picked.length == 1 && lastId != null) {
    await router.push(Routes.comic(lastId));
  }
}
