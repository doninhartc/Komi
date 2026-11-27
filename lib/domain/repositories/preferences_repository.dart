/// Preferências gerais chave-valor (RF-040).
abstract interface class PreferencesRepository {
  Future<String?> get(String key);
  Stream<String?> watch(String key);
  Future<void> set(String key, String value);
}
