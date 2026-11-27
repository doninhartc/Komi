// Leitor no aparelho (RF-006 a RF-012), navegando pela interface real.
// Usa banco em memória e arquivos no diretório temporário do app.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:komi/app/app.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_settings_repository.dart';
import 'package:komi/domain/entities/comic.dart';
import 'package:komi/domain/enums/enums.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'archive_fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late DriftComicRepository comics;
  late int folderComicId;

  setUpAll(() async {
    root = await Directory(
      p.join((await getTemporaryDirectory()).path, 'reader_e2e'),
    ).create(recursive: true);
    final folder = await Directory(p.join(root.path, 'Capitulo 1')).create();
    for (var i = 1; i <= 5; i++) {
      final page = img.Image(width: 800, height: 1200)
        ..clear(img.ColorRgb8(40 * i, 60, 120));
      await File(p.join(folder.path, '$i.jpg'))
          .writeAsBytes(img.encodeJpg(page));
    }
    final cbz = File(p.join(root.path, 'normal.cbz'));
    await cbz.writeAsBytes(base64Decode(archiveFixtures['normal.cbz']!));

    db = AppDatabase(NativeDatabase.memory());
    comics = DriftComicRepository(db);
    folderComicId = await comics.insert(
      ComicDraft(
        title: 'Capitulo 1',
        sourceType: SourceType.localFolder,
        sourcePath: folder.path,
        sourceIdentifier: 'local:${folder.path}',
        pageCount: 5,
      ),
    );
    await comics.insert(
      ComicDraft(
        title: 'Arquivo CBZ',
        sourceType: SourceType.localCbz,
        sourcePath: cbz.path,
        sourceIdentifier: 'local:${cbz.path}',
        pageCount: 4,
      ),
    );
  });

  tearDownAll(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  /// Espera toques atrasados pelo toque duplo (300 ms), animações e o
  /// salvamento com atraso (400–600 ms), em tempo real.
  Future<void> settle(WidgetTester t, [int ms = 700]) async {
    for (var i = 0; i < 3; i++) {
      await t.pumpAndSettle();
      await t.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: ms ~/ 2 + 200)),
      );
    }
    await t.pumpAndSettle();
  }

  Future<int?> savedPage() async {
    final rows = await (db.select(
      db.readingProgressTable,
    )..where((r) => r.comicId.equals(folderComicId))).get();
    return rows.isEmpty ? null : rows.single.currentPage;
  }

  Future<void> openFromLibrary(WidgetTester t, String title) async {
    await t.tap(find.text('Biblioteca'));
    await settle(t, 200);
    await t.tap(find.text(title).first);
    await settle(t, 200);
    await t.tap(find.textContaining(RegExp(r'^(Ler|Continuar)$')));
    await settle(t, 1200);
  }

  Offset at(WidgetTester t, double fx, double fy) {
    final size = t.getSize(find.byType(PageView));
    return Offset(size.width * fx, size.height * fy);
  }

  Future<void> sendVolume(String key) async {
    const codec = StandardMethodCodec();
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          'dev.komi/volume',
          codec.encodeMethodCall(MethodCall('key', key)),
          (_) {},
        );
  }

  testWidgets('fluxo completo do leitor', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const KomiApp(),
      ),
    );
    await settle(t);

    await openFromLibrary(t, 'Capitulo 1');

    // Abre com controles ocultos (RF-006) na primeira página.
    expect(find.byTooltip('Miniaturas'), findsNothing);
    expect(await savedPage(), 0);

    // Toque na borda direita avança (LTR).
    await t.tapAt(at(t, 0.9, 0.5));
    await settle(t);
    expect(await savedPage(), 1);

    // Arraste horizontal troca de página.
    await t.flingFrom(at(t, 0.8, 0.5), const Offset(-200, 0), 1000);
    await settle(t);
    expect(await savedPage(), 2);

    // Teclas de volume: + avança, − volta (RF-012).
    await sendVolume('up');
    await settle(t);
    expect(await savedPage(), 3);
    await sendVolume('down');
    await settle(t);
    expect(await savedPage(), 2);

    // Toque no centro alterna os controles, sem temporizador.
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t, 1500);
    expect(find.byTooltip('Miniaturas'), findsOneWidget);
    expect(find.text('Página 3 / 5'), findsOneWidget);
    // Controles do leitor com área de toque ≥ 48 dp (RNF-004).
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t);
    expect(find.byTooltip('Miniaturas'), findsNothing);

    // Toque duplo: ampliação adaptativa, salva por página (RF-008).
    await t.tapAt(at(t, 0.5, 0.4));
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(at(t, 0.5, 0.4));
    await settle(t, 1000);
    final state =
        await (db.select(
              db.pageViewStates,
            )..where((s) => s.comicId.equals(folderComicId) & s.page.equals(2)))
            .getSingleOrNull();
    expect(state?.zoomScale, greaterThan(1.5));

    // Com zoom, arrastar move a imagem em vez de trocar a página.
    await t.dragFrom(at(t, 0.6, 0.5), const Offset(-150, 0));
    await settle(t);
    expect(await savedPage(), 2);

    // Página dupla: 1 | 2–3 | 4–5 (RN-013).
    final settings = DriftSettingsRepository(db);
    await settings.save(
      (await settings.get()).copyWith(pageMode: PageMode.double),
    );
    await settle(t);
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t);
    expect(find.text('Página 2–3 / 5'), findsOneWidget);
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t);

    // RTL: a borda esquerda avança.
    await settings.save(
      (await settings.get()).copyWith(readingDirection: ReadingDirection.rtl),
    );
    await settle(t);
    await t.tapAt(at(t, 0.1, 0.5));
    await settle(t);
    expect(await savedPage(), 3);

    // Sair e voltar: reabre na página salva.
    await settings.save(
      (await settings.get()).copyWith(
        pageMode: PageMode.single,
        readingDirection: ReadingDirection.ltr,
      ),
    );
    await settle(t);
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t);
    await t.tap(find.byTooltip('Voltar'));
    await settle(t);
    await t.tap(find.textContaining(RegExp(r'^(Ler|Continuar)$')));
    await settle(t, 1200);
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t);
    expect(find.text('Página 4 / 5'), findsOneWidget);

    // Histórico de leitura registrado (RF-025).
    expect(await db.select(db.readingHistory).get(), hasLength(2));
  });

  testWidgets('CBZ é extraído e lido no leitor', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const KomiApp(),
      ),
    );
    await settle(t);
    await openFromLibrary(t, 'Arquivo CBZ');
    await t.tapAt(at(t, 0.5, 0.5));
    await settle(t);
    expect(find.text('Página 1 / 4'), findsOneWidget);
    await t.tap(find.byTooltip('Miniaturas'));
    await settle(t);
    expect(find.text('4'), findsWidgets);
  });
}
