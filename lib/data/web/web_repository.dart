import '../../domain/repositories/preferences_repository.dart';
import '../../domain/web/web_models.dart';

/// Fontes salvas e histórico da WebView, guardados no próprio aparelho (em
/// `app_preferences`, como JSON). O app não traz nenhuma fonte pré-cadastrada.
class WebRepository {
  WebRepository(this._prefs);
  final PreferencesRepository _prefs;

  static const _sourcesKey = 'web.sources';
  static const _historyKey = 'web.history';
  static const maxHistory = 30;

  Future<List<WebSource>> sources() async => [
    for (final j in decodeList(await _prefs.get(_sourcesKey)))
      WebSource.fromJson(j),
  ];

  Future<void> _saveSources(List<WebSource> l) =>
      _prefs.set(_sourcesKey, encodeList([for (final s in l) s.toJson()]));

  /// Cria ou atualiza (pelo `id`).
  Future<void> saveSource(WebSource s) async {
    final l = await sources();
    final i = l.indexWhere((x) => x.id == s.id);
    i < 0 ? l.add(s) : l[i] = s;
    await _saveSources(l);
  }

  Future<void> removeSource(String id) async => _saveSources([
    for (final s in await sources())
      if (s.id != id) s,
  ]);

  /// Últimos acessos, do mais recente para o mais antigo.
  Future<List<WebReadingHistory>> history() async {
    final l = [
      for (final j in decodeList(await _prefs.get(_historyKey)))
        WebReadingHistory.fromJson(j),
    ];
    return l..sort((a, b) => b.lastAccess.compareTo(a.lastAccess));
  }

  /// Registra o acesso: uma entrada por domínio de fonte guarda o ponto onde a
  /// pessoa parou (a página mais recente); páginas salvas (estrela) ficam à
  /// parte e não são substituídas.
  Future<void> record(WebReadingHistory h) async {
    final l = await history();
    l.removeWhere((x) => x.currentUrl == h.currentUrl);
    l.removeWhere((x) => !x.saved && !h.saved && x.domain == h.domain);
    l.add(h);
    l.sort((a, b) => b.lastAccess.compareTo(a.lastAccess));
    await _saveHistory(l.take(maxHistory).toList());
  }

  Future<void> setSaved(String url, bool saved) async {
    final l = await history();
    await _saveHistory([
      for (final h in l) h.currentUrl == url ? h.copyWith(saved: saved) : h,
    ]);
  }

  Future<void> removeHistory(String url) async => _saveHistory([
    for (final h in await history())
      if (h.currentUrl != url) h,
  ]);

  Future<void> _saveHistory(List<WebReadingHistory> l) =>
      _prefs.set(_historyKey, encodeList([for (final h in l) h.toJson()]));
}
