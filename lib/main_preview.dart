// Prévia visual para o navegador (só para olhar o design). Não lê arquivos,
// não faz login e não sincroniza. Dados de exemplo; o app real é `main.dart`.
import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/database/app_database.dart';
import 'data/providers.dart';
import 'data/repositories/drift_comic_repository.dart';
import 'domain/entities/comic.dart';
import 'domain/enums/enums.dart';

Future<void> _seed(AppDatabase db) async {
  if ((await db.select(db.comics).get()).isNotEmpty) return;
  final repo = DriftComicRepository(db);
  const titles = [
    'Akira',
    'Berserk',
    'Vagabond',
    'Monster',
    'Pluto',
    'Slam Dunk',
    'Vinland Saga',
    'Planetes',
    'Blame!',
    'Dorohedoro',
    'Kaiji',
    'Gantz',
  ];
  final ids = <int>[];
  for (var i = 0; i < titles.length; i++) {
    ids.add(
      await repo.insert(
        ComicDraft(
          title: titles[i],
          sourceType: SourceType.localCbz,
          sourcePath: '/demo/${titles[i]}.cbz',
          sourceIdentifier: 'demo:${titles[i]}',
          fingerprint: 'demo$i',
          pageCount: 120,
        ),
      ),
    );
  }
  await repo.setFavorite(ids[1], true);
  await repo.setFavorite(ids[4], true);
  // Leitura em andamento, histórico (alimenta o Top 10) e dois volumes de série.
  await db.customStatement(
    "INSERT INTO reading_progress (comic_id, current_page, highest_page, "
    "progress_percent, last_read_at) VALUES (${ids[0]}, 48, 48, 40, strftime('%s','now'))",
  );
  for (var i = 0; i < 6; i++) {
    for (var n = 0; n < 6 - i; n++) {
      await db.customStatement(
        "INSERT INTO reading_history (comic_id, opened_at) VALUES (${ids[i]}, strftime('%s','now'))",
      );
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await _start();
  } catch (e, st) {
    runApp(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: Text('$e\n$st'))),
      ),
    );
  }
}

Future<void> _start() async {
  // Em memória e na thread principal (sem workers): basta para olhar o design.
  final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  sqlite3.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
  final db = AppDatabase(WasmDatabase(sqlite3: sqlite3, path: '/preview.db'));
  await _seed(db);
  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const KomiApp(),
    ),
  );
}
