import 'dart:convert';

import 'package:xml/xml.dart';

import '../../../domain/entities/comic_metadata.dart';

/// Lê `ComicInfo.xml` (formato ComicRack/Anansi). Retorna `null` se o XML for
/// inválido ou não tiver nenhum campo útil — nesse caso o título vem do nome do
/// arquivo (RF-004).
ComicMetadata? parseComicInfo(List<int> bytes) {
  try {
    final text = utf8.decode(bytes, allowMalformed: true).replaceFirst('﻿', '');
    final doc = XmlDocument.parse(text);
    final root = doc.rootElement;
    if (root.name.local.toLowerCase() != 'comicinfo') return null;

    String? field(String name) {
      for (final el in root.childElements) {
        if (el.name.local.toLowerCase() == name.toLowerCase()) {
          final v = el.innerText.trim();
          return v.isEmpty ? null : v;
        }
      }
      return null;
    }

    final meta = ComicMetadata(
      title: field('Title'),
      series: field('Series'),
      number: field('Number'),
      volume: int.tryParse(field('Volume') ?? ''),
      summary: field('Summary'),
      writer: field('Writer'),
      penciller: field('Penciller') ?? field('Artist'),
      publisher: field('Publisher'),
      genre: field('Genre'),
      pageCount: int.tryParse(field('PageCount') ?? ''),
    );
    return meta.isEmpty ? null : meta;
  } catch (_) {
    return null;
  }
}
