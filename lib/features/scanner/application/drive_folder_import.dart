import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/services/saf_service.dart';
import '../../../domain/usecases/comic_importer.dart';

class DriveImportSummary {
  DriveImportSummary();
  int added = 0;
  int existing = 0;
  bool cancelled = false;
  final problems = <String>[];
}

/// Importa os arquivos escolhidos de uma pasta do Drive (ou de outro app):
/// copia cada um para a pasta do app e cadastra na biblioteca. Repetidos são
/// descartados (a cópia é apagada); o original nunca é alterado.
class DriveFolderImport {
  DriveFolderImport({
    required this.saf,
    required this.destDir,
    required this.importFile,
  });

  final SafService saf;
  final Directory destDir;

  /// Cadastra o arquivo copiado e diz o que houve.
  final Future<ImportOutcome> Function(String path) importFile;

  Future<DriveImportSummary> run(
    List<SafFile> files, {
    void Function(int done, int total, String name)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final s = DriveImportSummary();
    destDir.createSync(recursive: true);
    for (final (i, f) in files.indexed) {
      if (isCancelled?.call() ?? false) {
        s.cancelled = true;
        break;
      }
      onProgress?.call(i, files.length, f.name);
      final dest = File(p.join(destDir.path, _uniqueName(f.name)));
      try {
        await saf.copy(f.uri, dest.path);
        final outcome = await importFile(dest.path);
        if (outcome == ImportOutcome.added) {
          s.added++;
        } else {
          s.existing++;
          if (dest.existsSync()) dest.deleteSync();
        }
      } catch (_) {
        s.problems.add(f.name);
        if (dest.existsSync()) dest.deleteSync();
      }
    }
    onProgress?.call(files.length, files.length, '');
    return s;
  }

  String _uniqueName(String name) {
    var candidate = name;
    var n = 1;
    while (File(p.join(destDir.path, candidate)).existsSync()) {
      candidate =
          '${p.basenameWithoutExtension(name)} ($n)${p.extension(name)}';
      n++;
    }
    return candidate;
  }
}
