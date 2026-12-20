import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/web/link_preview.dart';
import 'package:komi/data/web/web_shortcuts.dart';
import 'package:komi/domain/enums/source_type.dart';

import '../database/test_database.dart';

void main() {
  final url = Uri.parse('https://exemplo.com/obra/123');

  test('prévia: Open Graph, com título e descrição de reserva e capa relativa resolvida', () {
    final og = parsePreview(
      '<head><meta property="og:title" content="Minha Obra"><meta property="og:description" content="Sinopse."><meta property="og:image" content="/capas/1.jpg"></head>',
      url,
    );
    expect(
      (og.title, og.description, og.imageUrl),
      ('Minha Obra', 'Sinopse.', 'https://exemplo.com/capas/1.jpg'),
    );

    final reserva = parsePreview(
      '<title> Só o título </title><meta name="description" content="Desc normal">',
      url,
    );
    expect(
      (reserva.title, reserva.description, reserva.imageUrl),
      ('Só o título', 'Desc normal', null),
    );

    expect(
      parsePreview(
        '<meta property="og:image" content="http://inseguro.com/x.jpg"><title>T</title>',
        url,
      ).imageUrl,
      isNull,
    );
    expect(parsePreview('<html></html>', url).isEmpty, isTrue);
  });

  test(
    'serviço: lê a prévia, recusa http e erro; baixa só imagem pequena',
    () async {
      final s = LinkPreviewService(
        MockClient((r) async {
          if (r.url.path.endsWith('.jpg')) {
            return http.Response.bytes(
              [1, 2, 3],
              200,
              headers: {'content-type': 'image/jpeg'},
            );
          }
          if (r.url.path.endsWith('.html'))
            return http.Response(
              'pagina',
              200,
              headers: {'content-type': 'text/html'},
            );
          if (r.url.path == '/bloqueado') return http.Response('', 403);
          return http.Response(
            '<meta property="og:title" content="Obra">',
            200,
          );
        }),
      );
      expect((await s.fetch(url))!.title, 'Obra');
      expect(
        await s.fetch(Uri.parse('https://exemplo.com/bloqueado')),
        isNull,
      ); // sem contornar bloqueio
      expect(await s.fetch(Uri.parse('http://exemplo.com/')), isNull);
      final dir = await Directory.systemTemp.createTemp('komi_capa');
      addTearDown(() => dir.delete(recursive: true));
      final c = await s.saveCover('https://exemplo.com/c.jpg', dir);
      expect(File(c!).readAsBytesSync(), [1, 2, 3]);
      expect(
        await s.saveCover('https://exemplo.com/p.html', dir),
        isNull,
      ); // não é imagem
    },
  );

  test(
    'atalho: salva só os metadados, evita duplicado e lembra a última página',
    () async {
      final db = createTestDatabase();
      final repo = DriftComicRepository(db);
      final prefs = DriftPreferencesRepository(db);
      final sc = WebShortcuts(repo, prefs);
      final r = await sc.save(
        url: Uri.parse('https://exemplo.com/obra/123#topo'),
        title: 'Minha Obra',
        description: 'Sinopse.',
      );
      expect(r.created, isTrue);
      final c = (await repo.getById(r.id))!;
      expect(
        (c.sourceType, c.title, c.sourcePath),
        (SourceType.web, 'Minha Obra', 'https://exemplo.com/obra/123#topo'),
      );

      final de_novo = await sc.save(
        url: Uri.parse('https://exemplo.com/obra/123#outro'),
        title: 'x',
      );
      expect(
        (de_novo.created, de_novo.id),
        (false, r.id),
      ); // mesma obra (sem o #)

      expect(await sc.lastRead(c), 'https://exemplo.com/obra/123#topo');
      await sc.setLastRead(r.id, 'https://exemplo.com/obra/123/cap-9');
      expect(await sc.lastRead(c), 'https://exemplo.com/obra/123/cap-9');
      // Não entra na verificação de arquivos locais.
      expect(await repo.getLocal(), isEmpty);
      await db.close();
    },
  );
}
