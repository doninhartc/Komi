import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../domain/usecases/comic_file_rules.dart';

/// Obra aberta no navegador: o CBZ inteiro fica em memória e as páginas são
/// decodificadas do zip só quando pedidas.
class WebComic {
  WebComic._(this.name, this.key, this._archive, this._entries);

  final String name;

  /// Chave do progresso salvo: nome + tamanho do arquivo.
  final String key;
  final Archive _archive;
  final List<String> _entries;

  int get pageCount => _entries.length;

  String get title =>
      name.replaceAll(RegExp(r'\.(cbz|zip)$', caseSensitive: false), '');

  Uint8List page(int i) =>
      _archive.findFile(_entries[i])!.readBytes() ?? Uint8List(0);

  /// Lança [FormatException] se não for um zip ou não tiver páginas.
  factory WebComic.fromBytes(String name, Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('Arquivo inválido: só CBZ/ZIP no navegador.');
    }
    final byNormalized = {
      for (final f in archive.files)
        if (f.isFile) f.name.replaceAll('\\', '/'): f.name,
    };
    final entries = selectPageEntries(byNormalized.keys);
    if (entries.isEmpty) {
      throw const FormatException('Nenhuma página encontrada no arquivo.');
    }
    return WebComic._(name, '$name:${bytes.length}', archive, [
      for (final e in entries) byNormalized[e]!,
    ]);
  }
}
