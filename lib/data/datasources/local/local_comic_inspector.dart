import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/errors/failures.dart';
import '../../../domain/entities/comic_metadata.dart';
import '../../../domain/repositories/scan_ports.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import '../../../domain/usecases/scan_planner.dart';
import 'archive_reader.dart';
import 'comicinfo_parser.dart';
import 'cover_store.dart';
import 'fingerprint.dart';

/// Inspeciona CBZ, CBR e pastas de imagens no armazenamento local.
class LocalComicInspector implements ComicInspector {
  LocalComicInspector({
    required this.covers,
    this.archives = const ArchiveReaderResolver(),
  });

  final CoverStore covers;
  final ArchiveReaderResolver archives;

  @override
  Future<ComicInspection> inspect(ScanCandidate c) =>
      c.isFolder ? _inspectFolder(c) : _inspectArchive(c);

  @override
  Future<String> fingerprint(ScanCandidate c) =>
      c.isFolder ? folderFingerprint(c.imagePaths) : fileFingerprint(c.path);

  Future<ComicInspection> _inspectArchive(ScanCandidate c) async {
    final reader = await archives.forFile(c.path);
    final names = (await reader.list(c.path)).map((e) => e.name).toList();
    final pages = selectPageEntries(names);
    if (pages.isEmpty) {
      throw const CorruptedFileFailure('Nenhuma página de imagem encontrada');
    }

    ComicMetadata? meta;
    final infoEntry = findComicInfoEntry(names);
    if (infoEntry != null) {
      try {
        meta = parseComicInfo(await reader.read(c.path, infoEntry));
      } catch (_) {
        // ComicInfo ilegível: segue com o nome do arquivo (RF-004).
      }
    }

    return ComicInspection(
      pageCount: pages.length,
      fingerprint: await fileFingerprint(c.path),
      metadata: meta,
      coverPath: await _cover(c.path, () => reader.read(c.path, pages.first)),
    );
  }

  Future<ComicInspection> _inspectFolder(ScanCandidate c) async {
    if (c.imagePaths.isEmpty) {
      throw const CorruptedFileFailure('Pasta sem imagens');
    }
    ComicMetadata? meta;
    final info = File(p.join(c.path, 'ComicInfo.xml'));
    if (await info.exists()) meta = parseComicInfo(await info.readAsBytes());

    return ComicInspection(
      pageCount: c.imagePaths.length,
      fingerprint: await folderFingerprint(c.imagePaths),
      metadata: meta,
      coverPath: await _cover(
        c.path,
        () => File(c.imagePaths.first).readAsBytes(),
      ),
    );
  }

  /// Gera a capa; uma falha aqui não impede o cadastro da obra.
  Future<String?> _cover(
    String path,
    Future<Uint8List> Function() bytes,
  ) async {
    try {
      return await covers.save(localSourceIdentifier(path), await bytes());
    } catch (_) {
      return null;
    }
  }
}
