import 'package:drift/drift.dart';

import '../../core/google/google_auth.dart';
import '../database/app_database.dart';

/// Conta conectada (linha única). Sem conta, o app funciona 100% local.
class DriftAccountRepository {
  DriftAccountRepository(this._db);
  final AppDatabase _db;

  Stream<AccountRow?> watch() => (_db.select(
    _db.account,
  )..where((a) => a.id.equals(1))).watchSingleOrNull();

  Future<void> connect(GoogleUser u) => _db
      .into(_db.account)
      .insertOnConflictUpdate(
        AccountCompanion.insert(
          id: const Value(1),
          googleSub: u.sub,
          email: u.email,
          displayName: Value(u.name),
          scopes: const Value(kDriveAppDataScope),
        ),
      );

  /// Sair mantém todos os dados locais.
  Future<void> disconnect() => _db.delete(_db.account).go();

  Future<void> setSyncEnabled(bool on) =>
      (_db.update(_db.account)..where((a) => a.id.equals(1))).write(
        AccountCompanion(syncEnabled: Value(on)),
      );
}
