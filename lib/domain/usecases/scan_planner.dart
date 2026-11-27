import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import '../../core/utils/natural_sort.dart';
import '../enums/source_type.dart';
import 'comic_file_rules.dart';

/// Obra candidata encontrada no escaneamento.
class ScanCandidate {
  const ScanCandidate({
    required this.type,
    required this.path,
    this.imagePaths = const [],
  });

  final SourceType type;

  /// Caminho do arquivo (CBZ/CBR) ou da pasta de imagens.
  final String path;

  /// Para pastas: imagens em ordem natural. Vazio para arquivos compactados.
  final List<String> imagePaths;

  bool get isFolder => type == SourceType.localFolder;

  @override
  String toString() =>
      'ScanCandidate(${type.name}, $path, ${imagePaths.length})';
}

/// Transforma a lista de arquivos de um diretório em obras candidatas
/// (RF-003, RN-004 a RN-006):
///
/// - cada CBZ/CBR é uma obra;
/// - cada pasta com imagens *diretamente* nela é uma obra (inclusive a raiz);
/// - imagens em subpastas formam obras separadas;
/// - uma única imagem também forma uma obra;
/// - ocultos e arquivos de sistema são ignorados; pastas vazias não geram obras.
List<ScanCandidate> planScanCandidates(String root, Iterable<String> files) {
  final archives = <ScanCandidate>[];
  final imagesByDir = <String, List<String>>{};

  for (final file in files) {
    final rel = p.relative(file, from: root);
    if (rel.startsWith('..') || isIgnoredPath(rel)) continue;

    final archiveType = archiveTypeOf(file);
    if (archiveType != null) {
      archives.add(ScanCandidate(type: archiveType, path: file));
    } else if (isImageFile(file)) {
      imagesByDir.putIfAbsent(p.dirname(file), () => []).add(file);
    }
  }

  final folders = imagesByDir.entries.map(
    (e) => ScanCandidate(
      type: SourceType.localFolder,
      path: e.key,
      imagePaths: e.value..sortNatural(),
    ),
  );

  return [
    ...archives,
    ...folders,
  ].sorted((a, b) => naturalPathCompare(a.path, b.path));
}
