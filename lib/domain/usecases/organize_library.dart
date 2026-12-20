import 'package:path/path.dart' as p;

import '../entities/comic.dart';
import '../enums/source_type.dart';
import '../repositories/comic_repository.dart';
import 'comic_file_rules.dart';

/// Nome da série deduzido do título: "Flash Absoluto 07", "Flash Absoluto #7
/// (1)" e "Flash Absoluto Vol. 7" viram "Flash Absoluto".
String seriesNameFromTitle(String title) {
  var s = title.trim();
  final sufixos = [
    RegExp(r'\s*[\(\[][^\)\]]*[\)\]]\s*$'), // (1), [Digital]
    RegExp(
      r'[\s_\-–:]*(?:vol(?:ume)?|cap(?:[íi]tulo)?|ed(?:i[çc][ãa]o)?|n[ºo°]|issue|#)?\.?\s*\d+(?:[.,]\d+)?\s*$',
      caseSensitive: false,
    ),
  ];
  var mudou = true;
  while (mudou) {
    mudou = false;
    for (final r in sufixos) {
      final novo = s.replaceFirst(r, '');
      if (novo != s && novo.trim().isNotEmpty) {
        s = novo.trim();
        mudou = true;
      }
    }
  }
  s = s.replaceAll(RegExp(r'[\s_\-–:.]+$'), '').trim();
  return s.isEmpty ? title.trim() : s;
}

/// Nome seguro para pasta (sem caracteres que o Android não aceita).
String folderSafeName(String name) {
  final s = name
      .replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return s.isEmpty ? 'Sem nome' : s;
}

/// Uma obra e para onde ela iria.
class PlannedMove {
  const PlannedMove(this.comic, this.to);
  final Comic comic;
  final String to;
  String get from => comic.sourcePath;
}

/// Grupo proposto: uma pasta com [nome] e as obras que iriam para ela.
class OrganizeGroup {
  OrganizeGroup(this.nome, this.comics);
  String nome;
  final List<Comic> comics;
  bool selecionado = true;

  /// Pasta-base: onde está a maioria das obras do grupo.
  String get base {
    final contagem = <String, int>{};
    for (final c in comics) {
      contagem.update(p.dirname(c.sourcePath), (n) => n + 1, ifAbsent: () => 1);
    }
    return contagem.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  String get destino => p.join(base, folderSafeName(nome));

  List<PlannedMove> get movimentos => [
    for (final c in comics)
      PlannedMove(c, p.join(destino, p.basename(c.sourcePath))),
  ];
}

/// Propõe grupos para organizar: só arquivos CBZ/CBR disponíveis, séries com
/// 2 ou mais obras, e obras que ainda não estão numa pasta com o nome da série.
List<OrganizeGroup> planOrganization(List<Comic> comics) {
  final grupos = <String, OrganizeGroup>{};
  for (final c in comics) {
    final arquivo =
        c.sourceType == SourceType.localCbz ||
        c.sourceType == SourceType.localCbr;
    if (!arquivo || !c.isAvailable) continue;
    final nome = seriesNameFromTitle(c.title);
    final jaOrganizada =
        p.basename(p.dirname(c.sourcePath)).toLowerCase() ==
        folderSafeName(nome).toLowerCase();
    if (jaOrganizada) continue;
    grupos
        .putIfAbsent(nome.toLowerCase(), () => OrganizeGroup(nome, []))
        .comics
        .add(c);
  }
  return [
    for (final g in grupos.values)
      if (g.comics.length >= 2) g,
  ]..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
}

/// Operações de arquivo usadas pela organização (trocáveis nos testes).
abstract interface class OrganizeFiles {
  Future<bool> exists(String path);
  Future<void> createDir(String path);

  /// Move o arquivo (renomeia). Nunca copia nem apaga o original.
  Future<void> move(String from, String to);
}

/// Registro de um arquivo movido, para poder desfazer.
class MoveRecord {
  const MoveRecord(this.comicId, this.from, this.to);
  final int comicId;
  final String from;
  final String to;
  Map<String, Object?> toJson() => {'id': comicId, 'from': from, 'to': to};
  factory MoveRecord.fromJson(Map<String, Object?> j) =>
      MoveRecord(j['id']! as int, j['from']! as String, j['to']! as String);
}

class OrganizeResult {
  OrganizeResult(this.moved, this.skipped);
  final List<MoveRecord> moved;

  /// Título → motivo.
  final Map<String, String> skipped;
}

/// Move os arquivos e atualiza o caminho de cada obra, mantendo progresso,
/// marcadores e favoritos (o id da obra não muda).
class OrganizeLibrary {
  OrganizeLibrary(this.comics, this.files);
  final ComicRepository comics;
  final OrganizeFiles files;

  Future<OrganizeResult> run(
    List<PlannedMove> plano, {
    void Function(int feito, int total)? progresso,
  }) async {
    final moved = <MoveRecord>[];
    final skipped = <String, String>{};
    for (final (i, m) in plano.indexed) {
      progresso?.call(i, plano.length);
      try {
        if (!await files.exists(m.from)) {
          skipped[m.comic.title] = 'o arquivo não está mais no lugar';
        } else if (await files.exists(m.to)) {
          skipped[m.comic.title] =
              'já existe um arquivo com esse nome na pasta nova';
        } else {
          await files.createDir(p.dirname(m.to));
          await files.move(m.from, m.to);
          try {
            await comics.update(_comMovido(m.comic, m.to));
            moved.add(MoveRecord(m.comic.id, m.from, m.to));
          } catch (_) {
            // Banco falhou: devolve o arquivo para não ficar com caminho errado.
            await files.move(m.to, m.from);
            skipped[m.comic.title] = 'não consegui atualizar a biblioteca';
          }
        }
      } catch (_) {
        skipped[m.comic.title] =
            'não foi possível mover (sem permissão ou outro disco)';
      }
    }
    progresso?.call(plano.length, plano.length);
    return OrganizeResult(moved, skipped);
  }

  /// Desfaz: devolve cada arquivo ao lugar de origem e restaura o caminho.
  Future<int> undo(List<MoveRecord> registros) async {
    var desfeitos = 0;
    for (final r in registros.reversed) {
      try {
        final c = await comics.getById(r.comicId);
        if (c == null ||
            !await files.exists(r.to) ||
            await files.exists(r.from))
          continue;
        await files.move(r.to, r.from);
        await comics.update(_comMovido(c, r.from));
        desfeitos++;
      } catch (_) {}
    }
    return desfeitos;
  }

  Comic _comMovido(Comic c, String novoCaminho) => c.copyWith(
    sourcePath: novoCaminho,
    sourceIdentifier: localSourceIdentifier(novoCaminho),
  );
}

/// Organização automática das obras que o próprio Komi copiou para
/// [importedDir]: cada uma vai para `importedDir/<Série>/`, mesmo que seja a
/// única da série (o próximo capítulo cai na mesma pasta). Só mexe em arquivos
/// dentro de [importedDir], nunca nas pastas do usuário.
List<PlannedMove> planImportedOrganization(
  List<Comic> comics,
  String importedDir,
) {
  final plano = <PlannedMove>[];
  for (final c in comics) {
    final arquivo =
        c.sourceType == SourceType.localCbz ||
        c.sourceType == SourceType.localCbr;
    if (!arquivo || !c.isAvailable || !p.isWithin(importedDir, c.sourcePath)) {
      continue;
    }
    final pasta = folderSafeName(seriesNameFromTitle(c.title));
    final destino = p.join(importedDir, pasta);
    if (p.equals(p.dirname(c.sourcePath), destino)) continue;
    plano.add(PlannedMove(c, p.join(destino, p.basename(c.sourcePath))));
  }
  return plano;
}
