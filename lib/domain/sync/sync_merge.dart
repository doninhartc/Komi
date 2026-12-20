import 'dart:convert';
import 'dart:io';

/// Registro sincronizável: dados livres + carimbo de tempo e marca de exclusão.
class SyncRecord {
  const SyncRecord(
    this.syncId,
    this.updatedAt,
    this.data, {
    this.deleted = false,
  });

  final String syncId;
  final DateTime updatedAt;
  final Map<String, Object?> data;
  final bool deleted;

  Map<String, Object?> toJson() => {
    'id': syncId,
    'at': updatedAt.toUtc().toIso8601String(),
    'del': deleted,
    'data': data,
  };

  factory SyncRecord.fromJson(Map<String, Object?> j) => SyncRecord(
    j['id']! as String,
    DateTime.parse(j['at']! as String),
    Map<String, Object?>.from(j['data']! as Map),
    deleted: j['del'] == true,
  );
}

/// Mescla duas listas por `syncId`: vence o `updatedAt` mais novo (empate: o
/// local). Registros com carimbo mais de 5 min no futuro são tratados como
/// "agora", por causa de relógios desalinhados.
List<SyncRecord> mergeRecords(
  List<SyncRecord> local,
  List<SyncRecord> remote, {
  DateTime? now,
}) {
  final limit = (now ?? DateTime.now()).add(const Duration(minutes: 5));
  DateTime at(SyncRecord r) => r.updatedAt.isAfter(limit) ? limit : r.updatedAt;
  final out = {for (final r in local) r.syncId: r};
  for (final r in remote) {
    final mine = out[r.syncId];
    if (mine == null || at(r).isAfter(at(mine))) out[r.syncId] = r;
  }
  return out.values.toList();
}

/// Progresso: `highestPage` é o maior dos dois; o resto vem do mais recente.
Map<String, Object?> mergeProgress(
  Map<String, Object?> a,
  DateTime aAt,
  Map<String, Object?> b,
  DateTime bAt,
) {
  final newer = bAt.isAfter(aAt) ? b : a;
  final hi = [
    (a['highestPage'] as int?) ?? 0,
    (b['highestPage'] as int?) ?? 0,
  ].reduce((x, y) => x > y ? x : y);
  return {...newer, 'highestPage': hi};
}

/// Arquivo de sincronização de um aparelho (JSON comprimido com gzip).
class SyncSnapshot {
  const SyncSnapshot(this.deviceId, this.writtenAt, this.tables);

  static const schema = 1;

  final String deviceId;
  final DateTime writtenAt;

  /// Nome da tabela (`comics`, `progress`, `bookmarks`...) → registros.
  final Map<String, List<SyncRecord>> tables;

  List<int> encode() => gzip.encode(
    utf8.encode(
      jsonEncode({
        'schema': schema,
        'deviceId': deviceId,
        'writtenAt': writtenAt.toUtc().toIso8601String(),
        'tables': {
          for (final e in tables.entries)
            e.key: [for (final r in e.value) r.toJson()],
        },
      }),
    ),
  );

  /// Lança [FormatException] se o arquivo for de uma versão desconhecida.
  factory SyncSnapshot.decode(List<int> bytes) {
    final j = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map;
    if (j['schema'] != schema) {
      throw const FormatException('Versão de sincronização desconhecida');
    }
    return SyncSnapshot(
      j['deviceId'] as String,
      DateTime.parse(j['writtenAt'] as String),
      {
        for (final e in (j['tables'] as Map).entries)
          e.key as String: [
            for (final r in e.value as List)
              SyncRecord.fromJson(Map<String, Object?>.from(r as Map)),
          ],
      },
    );
  }
}
