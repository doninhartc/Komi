import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:idb_shim/idb_client_memory.dart';
import 'package:komi/web/web_library_store.dart';

void main() {
  test('guarda, lista e remove arquivos da estante', () async {
    final factory = newIdbFactoryMemory();
    final store = await WebLibraryStore.open(factory);
    await store.put('A.cbz', Uint8List.fromList([1, 2, 3]));
    await store.put('B.cbz', Uint8List.fromList([4]));

    // Reabrir (como ao voltar ao site) mantém os arquivos.
    final again = await WebLibraryStore.open(factory);
    final all = await again.all();
    expect(all.keys.toSet(), {'A.cbz', 'B.cbz'});
    expect(all['A.cbz'], [1, 2, 3]);

    await again.delete('A.cbz');
    expect((await again.all()).keys, ['B.cbz']);
  });
}
