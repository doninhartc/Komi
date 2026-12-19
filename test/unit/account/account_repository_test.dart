import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/google/google_auth.dart';
import 'package:komi/data/repositories/drift_account_repository.dart';

import '../database/test_database.dart';

void main() {
  test('conectar, ligar a sincronização e sair', () async {
    final db = createTestDatabase();
    final repo = DriftAccountRepository(db);
    expect(await repo.watch().first, isNull);

    await repo.connect(const GoogleUser(sub: '1', email: 'a@b.c', name: 'A'));
    var a = (await repo.watch().first)!;
    expect(a.email, 'a@b.c');
    expect(a.syncEnabled, isFalse); // opt-in

    await repo.setSyncEnabled(true);
    a = (await repo.watch().first)!;
    expect(a.syncEnabled, isTrue);

    await repo.disconnect();
    expect(await repo.watch().first, isNull);
    await db.close();
  });
}
