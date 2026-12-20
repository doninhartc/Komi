import 'package:crypto/crypto.dart';

import 'dart:convert';

import '../../domain/entities/comic.dart';
import '../../domain/enums/source_type.dart';
import '../../domain/repositories/comic_repository.dart';
import '../../domain/repositories/preferences_repository.dart';

/// Chave estável do atalho (o endereço sem o "#...").
String shortcutIdentifier(Uri url) => 'web:${url.replace(fragment: '')}';

/// Atalhos de site na biblioteca: guarda só título, sinopse e capa no aparelho,
/// e a última página aberta (`lastReadUrl`) para continuar de onde parou.
class WebShortcuts {
  WebShortcuts(this._comics, this._prefs);
  final ComicRepository _comics;
  final PreferencesRepository _prefs;

  static String lastReadKey(int comicId) => 'web.lastRead.$comicId';

  /// Cadastra o atalho; devolve o id (o existente, se o endereço já estava).
  Future<({int id, bool created})> save({
    required Uri url,
    required String title,
    String? description,
    String? coverPath,
  }) async {
    final ident = shortcutIdentifier(url);
    final existing = await _comics.findBySourceIdentifier(ident);
    if (existing != null) return (id: existing.id, created: false);
    final id = await _comics.insert(
      ComicDraft(
        title: title.trim().isEmpty ? url.host : title.trim(),
        sourceType: SourceType.web,
        sourcePath: url.toString(),
        sourceIdentifier: ident,
        description: description,
        coverPath: coverPath,
        fingerprint: sha1.convert(utf8.encode(ident)).toString(),
      ),
    );
    await _prefs.set(lastReadKey(id), url.toString());
    return (id: id, created: true);
  }

  Future<String?> lastRead(Comic c) async {
    final v = await _prefs.get(lastReadKey(c.id));
    return (v == null || v.isEmpty) ? c.sourcePath : v;
  }

  Future<void> setLastRead(int comicId, String url) =>
      _prefs.set(lastReadKey(comicId), url);
}
