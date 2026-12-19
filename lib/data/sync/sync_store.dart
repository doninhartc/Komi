import 'package:drift/drift.dart';

import '../../domain/enums/enums.dart';

import '../../domain/sync/sync_merge.dart';
import '../database/app_database.dart';

/// Liga o banco ao arquivo de sincronização: [build] lê o banco local e
/// [apply] grava o que veio de outros aparelhos.
///
/// shortcut: exclusões não sincronizam (apagar marcador/obra num aparelho não
/// apaga no outro) e coleções ainda não entram; tombstones vêm numa próxima
/// etapa, quando os repositórios passarem a marcar exclusões.
class SyncStore {
  SyncStore(this._db);
  final AppDatabase _db;

  Future<SyncSnapshot> build(String deviceId, {DateTime? now}) async {
    final comics = await _db.select(_db.comics).get();
    final idToSync = {for (final c in comics) c.id: c.syncId!};
    final progress = await _db.select(_db.readingProgressTable).get();
    final marks = await _db.select(_db.bookmarks).get();
    final s = await (_db.select(
      _db.readerSettingsTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    return SyncSnapshot(deviceId, now ?? DateTime.now(), {
      'comics': [
        for (final c in comics)
          SyncRecord(c.syncId!, c.updatedAt, {
            'title': c.title,
            'originalTitle': c.originalTitle,
            'description': c.description,
            'author': c.author,
            'artist': c.artist,
            'publisher': c.publisher,
            'genre': c.genre,
            'fingerprint': c.fingerprint,
            'pageCount': c.pageCount,
            'isFavorite': c.isFavorite,
            'isReadLater': c.isReadLater,
            'isCompleted': c.isCompleted,
          }),
      ],
      'progress': [
        for (final p in progress)
          if (idToSync[p.comicId] != null)
            SyncRecord(idToSync[p.comicId]!, p.updatedAt, {
              'currentPage': p.currentPage,
              'highestPage': p.highestPage,
              'progressPercent': p.progressPercent,
              'lastReadAt': p.lastReadAt?.toUtc().toIso8601String(),
            }),
      ],
      'bookmarks': [
        for (final b in marks)
          if (idToSync[b.comicId] != null)
            SyncRecord(b.syncId!, b.updatedAt, {
              'comic': idToSync[b.comicId],
              'page': b.pageNumber,
              'title': b.title,
              'note': b.note,
            }),
      ],
      if (s != null)
        'settings': [
          SyncRecord('reader', s.updatedAt, {
            'readingDirection': s.readingDirection.name,
            'pageMode': s.pageMode.name,
            'fitMode': s.fitMode.name,
            'bubbleZoomEnabled': s.bubbleZoomEnabled,
            'bubbleZoomSpeed': s.bubbleZoomSpeed,
          }),
        ],
    });
  }

  /// Aplica os arquivos de outros aparelhos. Só grava o que for mais novo.
  Future<void> apply(List<SyncSnapshot> remotes) => _db.transaction(() async {
    // id do outro aparelho → id local, quando a mesma obra tem ids diferentes.
    final alias = <String, String>{};
    for (final snap in remotes) {
      await _applyComics(snap.tables['comics'] ?? const [], alias);
    }
    final comics = await _db.select(_db.comics).get();
    final bySync = {for (final c in comics) c.syncId!: c};
    for (final e in alias.entries) {
      final c = bySync[e.value];
      if (c != null) bySync.putIfAbsent(e.key, () => c);
    }
    for (final snap in remotes) {
      await _applyProgress(snap.tables['progress'] ?? const [], bySync);
      await _applyBookmarks(snap.tables['bookmarks'] ?? const [], bySync);
      await _applySettings(snap.tables['settings'] ?? const []);
    }
  });

  Future<void> _applyComics(
    List<SyncRecord> remote,
    Map<String, String> alias,
  ) async {
    for (final r in remote) {
      final d = r.data;
      final fp = d['fingerprint'] as String?;
      var local = await (_db.select(
        _db.comics,
      )..where((c) => c.syncId.equals(r.syncId))).getSingleOrNull();
      if (local == null && fp != null) {
        // Mesma obra adicionada separadamente: o menor id vence, para os
        // aparelhos convergirem sem trocar de id em loop.
        local = await (_db.select(
          _db.comics,
        )..where((c) => c.fingerprint.equals(fp))).getSingleOrNull();
        if (local != null) {
          if (r.syncId.compareTo(local.syncId!) < 0) {
            await (_db.update(_db.comics)..where((c) => c.id.equals(local!.id)))
                .write(ComicsCompanion(syncId: Value(r.syncId)));
          } else {
            alias[r.syncId] = local.syncId!; // o outro aparelho adota o nosso
          }
        }
      }
      final fields = ComicsCompanion(
        title: Value(d['title'] as String),
        originalTitle: Value(d['originalTitle'] as String?),
        description: Value(d['description'] as String?),
        author: Value(d['author'] as String?),
        artist: Value(d['artist'] as String?),
        publisher: Value(d['publisher'] as String?),
        genre: Value(d['genre'] as String?),
        pageCount: Value(d['pageCount'] as int),
        isFavorite: Value(d['isFavorite'] as bool),
        isReadLater: Value(d['isReadLater'] as bool),
        isCompleted: Value(d['isCompleted'] as bool),
        updatedAt: Value(r.updatedAt),
      );
      if (local == null) {
        // Obra de outro aparelho: entra como indisponível até o arquivo ser
        // achado aqui (religa por fingerprint no escaneamento).
        await _db
            .into(_db.comics)
            .insert(
              fields.copyWith(
                syncId: Value(r.syncId),
                fingerprint: Value(fp),
                sourceType: const Value(SourceType.localCbz),
                sourcePath: Value('sync:${r.syncId}'),
                sourceIdentifier: Value('sync:${r.syncId}'),
                isAvailable: const Value(false),
              ),
            );
      } else if (r.updatedAt.isAfter(local.updatedAt)) {
        await (_db.update(
          _db.comics,
        )..where((c) => c.id.equals(local!.id))).write(fields);
      }
    }
  }

  Future<void> _applyProgress(
    List<SyncRecord> remote,
    Map<String, ComicRow> bySync,
  ) async {
    for (final r in remote) {
      final comic = bySync[r.syncId];
      if (comic == null) continue;
      final cur = await (_db.select(
        _db.readingProgressTable,
      )..where((p) => p.comicId.equals(comic.id))).getSingleOrNull();
      final rd = r.data;
      final merged = cur == null
          ? rd
          : mergeProgress(
              {
                'currentPage': cur.currentPage,
                'highestPage': cur.highestPage,
                'progressPercent': cur.progressPercent,
                'lastReadAt': cur.lastReadAt?.toUtc().toIso8601String(),
              },
              cur.updatedAt,
              rd,
              r.updatedAt,
            );
      final last = merged['lastReadAt'] as String?;
      final c = ReadingProgressTableCompanion(
        comicId: Value(comic.id),
        currentPage: Value(merged['currentPage'] as int),
        highestPage: Value(merged['highestPage'] as int),
        progressPercent: Value((merged['progressPercent'] as num).toDouble()),
        lastReadAt: Value(last == null ? null : DateTime.parse(last)),
        updatedAt: Value(
          cur != null && cur.updatedAt.isAfter(r.updatedAt)
              ? cur.updatedAt
              : r.updatedAt,
        ),
      );
      if (cur == null) {
        await _db.into(_db.readingProgressTable).insert(c);
      } else {
        await (_db.update(
          _db.readingProgressTable,
        )..where((p) => p.id.equals(cur.id))).write(c);
      }
    }
  }

  Future<void> _applyBookmarks(
    List<SyncRecord> remote,
    Map<String, ComicRow> bySync,
  ) async {
    for (final r in remote) {
      final comic = bySync[r.data['comic']];
      if (comic == null) continue;
      final cur = await (_db.select(
        _db.bookmarks,
      )..where((b) => b.syncId.equals(r.syncId))).getSingleOrNull();
      if (cur != null && !r.updatedAt.isAfter(cur.updatedAt)) continue;
      final c = BookmarksCompanion(
        comicId: Value(comic.id),
        pageNumber: Value(r.data['page'] as int),
        title: Value(r.data['title'] as String?),
        note: Value(r.data['note'] as String?),
        updatedAt: Value(r.updatedAt),
      );
      if (cur == null) {
        await _db
            .into(_db.bookmarks)
            .insert(c.copyWith(syncId: Value(r.syncId)));
      } else {
        await (_db.update(
          _db.bookmarks,
        )..where((b) => b.id.equals(cur.id))).write(c);
      }
    }
  }

  Future<void> _applySettings(List<SyncRecord> remote) async {
    for (final r in remote) {
      final cur = await (_db.select(
        _db.readerSettingsTable,
      )..where((t) => t.id.equals(1))).getSingleOrNull();
      if (cur != null && !r.updatedAt.isAfter(cur.updatedAt)) continue;
      final d = r.data;
      await (_db.update(
        _db.readerSettingsTable,
      )..where((t) => t.id.equals(1))).write(
        ReaderSettingsTableCompanion(
          readingDirection: Value(
            ReadingDirection.values.byName(d['readingDirection'] as String),
          ),
          pageMode: Value(PageMode.values.byName(d['pageMode'] as String)),
          fitMode: Value(FitMode.values.byName(d['fitMode'] as String)),
          bubbleZoomEnabled: Value(d['bubbleZoomEnabled'] as bool),
          bubbleZoomSpeed: Value((d['bubbleZoomSpeed'] as num).toDouble()),
          updatedAt: Value(r.updatedAt),
        ),
      );
    }
  }
}
