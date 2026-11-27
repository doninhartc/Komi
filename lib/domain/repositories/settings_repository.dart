import '../entities/reader_settings.dart';

/// Contrato das preferências do leitor (RF-039, RF-040).
abstract interface class SettingsRepository {
  Stream<ReaderSettings> watch();
  Future<ReaderSettings> get();
  Future<void> save(ReaderSettings settings);
}
