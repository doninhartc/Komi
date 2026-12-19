import 'package:drift/drift.dart' show Value;

import '../../domain/repositories/preferences_repository.dart';
import '../../domain/sync/sync_merge.dart';
import '../database/app_database.dart';
import '../database/sync_id.dart';
import 'drive_app_data.dart';
import 'sync_store.dart';

/// Uma rodada de sincronização: baixa os arquivos dos outros aparelhos,
/// mescla no banco e envia o arquivo deste aparelho. Cada passo é idempotente.
class SyncService {
  SyncService(this._db, this._drive, this._prefs);
  final AppDatabase _db;
  final DriveAppData _drive;
  final PreferencesRepository _prefs;

  static const _prefix = 'komi-sync-';
  static const _deviceKey = 'sync.deviceId';

  Future<String> _deviceId() async {
    var id = await _prefs.get(_deviceKey);
    if (id == null) {
      id = newSyncId();
      await _prefs.set(_deviceKey, id);
    }
    return id;
  }

  /// Retorna quantos arquivos de outros aparelhos foram aplicados.
  Future<int> run() async {
    final me = await _deviceId();
    final mine = '$_prefix$me.json.gz';
    final files = await _drive.list();

    final remotes = <SyncSnapshot>[];
    for (final e in files.entries) {
      if (e.key == mine || !e.key.startsWith(_prefix)) continue;
      try {
        remotes.add(SyncSnapshot.decode(await _drive.download(e.value)));
      } on FormatException {
        // Arquivo de versão desconhecida ou corrompido: ignora, não derruba.
        continue;
      }
    }
    final store = SyncStore(_db);
    await store.apply(remotes);
    await _drive.put(
      mine,
      (await store.build(me)).encode(),
      existingId: files[mine],
    );
    await (_db.update(_db.account)..where((a) => a.id.equals(1))).write(
      AccountCompanion(lastSyncAt: Value(DateTime.now())),
    );
    return remotes.length;
  }

  /// Remove da nuvem os arquivos de sincronização (os dados locais ficam).
  Future<void> deleteCloudData() async {
    final files = await _drive.list();
    for (final e in files.entries) {
      if (e.key.startsWith(_prefix)) await _drive.delete(e.value);
    }
  }
}
