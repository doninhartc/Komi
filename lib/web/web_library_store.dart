import 'dart:typed_data';

import 'package:idb_shim/idb.dart';

/// Guarda os CBZ no próprio navegador (IndexedDB), para a estante sobreviver
/// ao fechar a aba. Nada sai do computador. Cota do navegador: costuma ser
/// de vários GB; se estourar, `put` lança e a obra segue só nesta sessão.
class WebLibraryStore {
  WebLibraryStore._(this._db);
  final Database _db;
  static const _store = 'files';

  static Future<WebLibraryStore> open(IdbFactory factory) async =>
      WebLibraryStore._(
        await factory.open(
          'komi_library',
          version: 1,
          onUpgradeNeeded: (e) => e.database.createObjectStore(_store),
        ),
      );

  Future<void> put(String name, Uint8List bytes) async {
    final t = _db.transaction(_store, idbModeReadWrite);
    await t.objectStore(_store).put(bytes, name);
    await t.completed;
  }

  Future<Map<String, Uint8List>> all() async {
    final t = _db.transaction(_store, idbModeReadOnly);
    final s = t.objectStore(_store);
    final keys = await s.getAllKeys();
    final out = <String, Uint8List>{};
    for (final k in keys) {
      final v = await s.getObject(k);
      if (v is Uint8List) {
        out[k as String] = v;
      } else if (v is List) {
        out[k as String] = Uint8List.fromList(v.cast<int>());
      }
    }
    await t.completed;
    return out;
  }

  Future<void> delete(String name) async {
    final t = _db.transaction(_store, idbModeReadWrite);
    await t.objectStore(_store).delete(name);
    await t.completed;
  }
}
