import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../domain/enums/source_type.dart';
import '../../../domain/repositories/scan_ports.dart';
import '../../../domain/usecases/comic_file_rules.dart';

/// Listagem somente-leitura do armazenamento local.
class LocalFileSystemGateway implements FileSystemGateway {
  const LocalFileSystemGateway();

  @override
  Future<FileListing> listFiles(String root, {required bool recursive}) async {
    final files = <String>[];
    final issues = <ScanIssue>[];
    final rootDir = Directory(root);
    if (!await rootDir.exists()) {
      return FileListing(files, [ScanIssue(root, 'Pasta não encontrada')]);
    }

    final pending = <Directory>[rootDir];
    while (pending.isNotEmpty) {
      final dir = pending.removeLast();
      try {
        await for (final entity in dir.list(followLinks: false)) {
          final rel = p.relative(entity.path, from: root);
          if (isIgnoredPath(rel)) continue;
          if (entity is File) {
            files.add(entity.path);
          } else if (entity is Directory &&
              recursive &&
              !_isRestricted(entity.path)) {
            pending.add(entity);
          }
        }
      } on FileSystemException catch (e) {
        // Pasta sem permissão de leitura: registra e segue (RNF-002).
        issues.add(ScanIssue(dir.path, e.osError?.message ?? e.message));
      }
    }
    return FileListing(files, issues);
  }

  /// `Android/data` e `Android/obb` pertencem a outros apps e são bloqueadas.
  bool _isRestricted(String path) {
    final name = p.basename(path).toLowerCase();
    final parent = p.basename(p.dirname(path)).toLowerCase();
    return parent == 'android' && (name == 'data' || name == 'obb');
  }

  @override
  Future<bool> exists(String path, {required SourceType type}) async {
    try {
      return type == SourceType.localFolder
          ? await Directory(path).exists()
          : await File(path).exists();
    } catch (_) {
      return false;
    }
  }
}
