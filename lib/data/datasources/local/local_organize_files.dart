import 'dart:io';

import '../../../domain/usecases/organize_library.dart';

/// Operações reais de arquivo da organização. Só renomeia (mover dentro do
/// mesmo armazenamento): nunca copia nem apaga o arquivo original.
class LocalOrganizeFiles implements OrganizeFiles {
  const LocalOrganizeFiles();

  @override
  Future<bool> exists(String path) =>
      FileSystemEntity.type(path)
          .then((t) => t != FileSystemEntityType.notFound);

  @override
  Future<void> createDir(String path) =>
      Directory(path).create(recursive: true);

  @override
  Future<void> move(String from, String to) async {
    await File(from).rename(to);
  }
}
