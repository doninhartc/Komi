import 'app_database.dart';

/// Chave em `app_preferences` que liga durante a aplicação de dados vindos de
/// outro aparelho: os gatilhos ficam quietos para não reescrever datas.
const syncApplyingKey = 'sync.applying';

const _quiet =
    "(SELECT 1 FROM app_preferences WHERE key = '$syncApplyingKey') IS NULL";
const _now = "CAST(strftime('%s','now') AS INTEGER)";

/// Gatilhos que mantêm o que a sincronização precisa sem mexer nos
/// repositórios: tombstones de exclusão e `updated_at` das coleções.
/// Idempotente (IF NOT EXISTS).
Future<void> createSyncTriggers(AppDatabase db) async {
  for (final t in ['bookmarks', 'collections']) {
    await db.customStatement(
      'CREATE TRIGGER IF NOT EXISTS tomb_$t AFTER DELETE ON $t '
      'WHEN OLD.sync_id IS NOT NULL AND $_quiet BEGIN '
      "INSERT OR REPLACE INTO sync_tombstones (sync_id, kind, deleted_at) "
      "VALUES (OLD.sync_id, '$t', $_now); END",
    );
  }
  await db.customStatement(
    'CREATE TRIGGER IF NOT EXISTS touch_collection AFTER UPDATE OF name, '
    'description ON collections WHEN $_quiet BEGIN '
    'UPDATE collections SET updated_at = $_now WHERE id = NEW.id; END',
  );
  for (final (name, ev, ref) in [
    ('ins', 'INSERT', 'NEW'),
    ('del', 'DELETE', 'OLD'),
    ('upd', 'UPDATE', 'NEW'),
  ]) {
    await db.customStatement(
      'CREATE TRIGGER IF NOT EXISTS touch_cc_$name AFTER $ev ON '
      'collection_comics WHEN $_quiet BEGIN UPDATE collections SET '
      'updated_at = $_now WHERE id = $ref.collection_id; END',
    );
  }
}
