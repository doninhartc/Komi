import 'package:path/path.dart' as p;

import '../../core/errors/failures.dart';
import '../entities/comic.dart';
import '../enums/source_type.dart';
import '../repositories/comic_repository.dart';
import '../repositories/scan_ports.dart';
import 'comic_file_rules.dart';
import 'scan_planner.dart';

/// Possível novo local de uma obra indisponível.
class RelinkOption {
  const RelinkOption(this.candidate, {required this.matches});
  final ScanCandidate candidate;

  /// Mesmo conteúdo da obra original (impressão digital igual).
  final bool matches;

  String get name => p.basename(candidate.path);
}

/// Revincula uma obra indisponível a um novo local, preservando progresso,
/// metadados e organização (RF-005).
class RelinkComic {
  RelinkComic({
    required this.comics,
    required this.fileSystem,
    required this.inspector,
  });

  final ComicRepository comics;
  final FileSystemGateway fileSystem;
  final ComicInspector inspector;

  /// Procura em [directory] (sem subpastas) obras do mesmo tipo de [comic].
  /// Opções com o mesmo conteúdo vêm primeiro.
  Future<List<RelinkOption>> optionsIn(Comic comic, String directory) async {
    final listing = await fileSystem.listFiles(directory, recursive: false);
    final candidates = planScanCandidates(directory, listing.files).where((c) {
      if (comic.sourceType == SourceType.localFolder) return c.isFolder;
      return !c.isFolder; // CBZ ↔ CBR é aceito: a extensão pode ter mudado.
    });

    final options = <RelinkOption>[];
    for (final c in candidates) {
      var matches = false;
      try {
        matches =
            comic.fingerprint != null &&
            await inspector.fingerprint(c) == comic.fingerprint;
      } catch (_) {}
      options.add(RelinkOption(c, matches: matches));
    }
    options.sort((a, b) => (b.matches ? 1 : 0) - (a.matches ? 1 : 0));
    return options;
  }

  /// Vincula [comic] a [candidate]. Lança [Failure] se o local já pertencer a
  /// outra obra ou se o conteúdo for ilegível.
  Future<void> apply(Comic comic, ScanCandidate candidate) async {
    final identifier = localSourceIdentifier(candidate.path);
    final owner = await comics.findBySourceIdentifier(identifier);
    if (owner != null && owner.id != comic.id) {
      throw ConflictFailure(
        'Esse arquivo já está cadastrado como "${owner.title}".',
      );
    }
    final info = await inspector.inspect(candidate);
    await comics.update(
      comic.copyWith(
        sourceType: candidate.type,
        sourcePath: candidate.path,
        sourceIdentifier: identifier,
        fingerprint: info.fingerprint,
        pageCount: info.pageCount,
        coverPath: comic.coverPath ?? info.coverPath,
        isAvailable: true,
      ),
    );
  }
}
