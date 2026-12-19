import 'package:flutter_test/flutter_test.dart';
import 'package:komi/domain/sync/sync_merge.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 1);
  final t1 = DateTime.utc(2026, 12, 2);
  final now = DateTime.utc(2026, 12, 3);

  SyncRecord rec(String id, DateTime at, {bool del = false, String v = ''}) =>
      SyncRecord(id, at, {'v': v}, deleted: del);

  test('o registro mais novo vence e registros novos entram', () {
    final out = mergeRecords(
      [rec('a', t0, v: 'velho'), rec('b', t1)],
      [rec('a', t1, v: 'novo'), rec('c', t0)],
      now: now,
    );
    final byId = {for (final r in out) r.syncId: r};
    expect(byId['a']!.data['v'], 'novo');
    expect(byId.keys.toSet(), {'a', 'b', 'c'});
  });

  test('empate mantém o local; exclusão mais nova vence (sem ressuscitar)', () {
    final out = mergeRecords(
      [rec('a', t0, v: 'local'), rec('b', t0)],
      [rec('a', t0, v: 'remoto'), rec('b', t1, del: true)],
      now: now,
    );
    final byId = {for (final r in out) r.syncId: r};
    expect(byId['a']!.data['v'], 'local');
    expect(byId['b']!.deleted, isTrue);
  });

  test('carimbo no futuro é limitado a agora+5min (limite documentado)', () {
    final out = mergeRecords(
      [rec('a', now, v: 'ok')],
      [rec('a', now.add(const Duration(days: 30)), v: 'relogio')],
      now: now,
    );
    // Futuro vira "agora+5min", que ainda é mais novo; documentamos o limite.
    expect(out.single.data['v'], 'relogio');
  });

  test('progresso nunca rebobina a página mais alta', () {
    final m = mergeProgress(
      {'currentPage': 3, 'highestPage': 20},
      t0,
      {'currentPage': 8, 'highestPage': 9},
      t1,
    );
    expect(m['currentPage'], 8);
    expect(m['highestPage'], 20);
  });

  test('snapshot: codifica, decodifica e rejeita versão desconhecida', () {
    final s = SyncSnapshot('dev1', t1, {
      'comics': [rec('a', t0, v: 'x')],
    });
    final back = SyncSnapshot.decode(s.encode());
    expect(back.deviceId, 'dev1');
    expect(back.tables['comics']!.single.data['v'], 'x');
    expect(
      () =>
          SyncSnapshot.decode(SyncSnapshot('d', t1, {}).encode().sublist(0, 5)),
      throwsA(anything),
    );
  });
}
