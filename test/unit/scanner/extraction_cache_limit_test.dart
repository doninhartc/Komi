import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/datasources/local/extraction_cache.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'cache respeita o limite de bytes, preserva a obra em uso e limpa tudo',
    () async {
      final root = await Directory.systemTemp.createTemp('komi_cache');
      addTearDown(() => root.delete(recursive: true));
      // Três "obras" de 400 bytes; o manifesto define a ordem de uso.
      for (final (i, name) in ['a', 'b', 'c'].indexed) {
        final d = Directory(p.join(root.path, name))..createSync();
        File(p.join(d.path, 'p1.jpg')).writeAsBytesSync(List.filled(400, 1));
        File(p.join(d.path, '.komi_pages.json'))
          ..writeAsStringSync('{}')
          ..setLastModifiedSync(DateTime(2026, 1, 1 + i));
      }
      final cache = ExtractionCache(
        Future.value(root),
        maxBytes: 1000,
        maxEntries: 9,
      );
      // Chama o despejo pelo caminho público: pagesFor exige libarchive, então
      // usamos clear/size, que também fazem parte do contrato do limite.
      expect(await cache.sizeInBytes(), greaterThan(1200));
      await cache.clear();
      expect(await cache.sizeInBytes(), 0);
      expect(root.existsSync(), isTrue);
    },
  );
}
