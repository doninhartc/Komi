import '../entities/comic_metadata.dart';
import '../enums/enums.dart';
import '../usecases/scan_planner.dart';

/// Problema encontrado em um arquivo ou pasta durante o escaneamento.
class ScanIssue {
  const ScanIssue(this.path, this.message);
  final String path;
  final String message;
}

/// Resultado da listagem de um diretório.
class FileListing {
  const FileListing(this.files, this.issues);
  final List<String> files;
  final List<ScanIssue> issues;
}

/// Acesso somente-leitura ao sistema de arquivos.
abstract interface class FileSystemGateway {
  /// Lista arquivos sob [root]; pastas ilegíveis viram [ScanIssue] sem
  /// interromper a listagem (RNF-002).
  Future<FileListing> listFiles(String root, {required bool recursive});

  /// Verifica se a origem de uma obra ainda existe.
  Future<bool> exists(String path, {required SourceType type});
}

/// Dados extraídos de uma obra candidata.
class ComicInspection {
  const ComicInspection({
    required this.pageCount,
    required this.fingerprint,
    this.metadata,
    this.coverPath,
  });

  final int pageCount;
  final String fingerprint;
  final ComicMetadata? metadata;
  final String? coverPath;
}

/// Lê uma obra candidata: páginas, ComicInfo, impressão digital e capa.
abstract interface class ComicInspector {
  /// Lança [Failure] se a obra estiver corrompida ou sem páginas.
  Future<ComicInspection> inspect(ScanCandidate candidate);

  /// Apenas a impressão digital (barato), para comparar com obras existentes.
  Future<String> fingerprint(ScanCandidate candidate);
}

abstract interface class SeriesRepository {
  /// Retorna o id da série com esse nome, criando-a se necessário.
  Future<int> ensure(String name);
}

abstract interface class ScanHistoryRepository {
  Future<int> start(String rootPath);
  Future<void> finish(
    int id, {
    required int filesFound,
    required int comicsAdded,
    required int errorsCount,
    required ProcessStatus status,
  });
}
