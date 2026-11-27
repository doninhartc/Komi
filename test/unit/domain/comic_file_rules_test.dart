import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/datasources/local/comicinfo_parser.dart';
import 'package:komi/domain/entities/comic_metadata.dart';
import 'package:komi/domain/usecases/comic_file_rules.dart';

import 'dart:convert';

void main() {
  group('selectPageEntries', () {
    test('filtra imagens e ordena naturalmente', () {
      expect(
        selectPageEntries([
          'ComicInfo.xml',
          'img/10.jpg',
          'img/2.jpg',
          'img/1.PNG',
          '__MACOSX/img/._1.png',
          'img/',
        ]),
        ['img/1.PNG', 'img/2.jpg', 'img/10.jpg'],
      );
    });
  });

  test('findComicInfoEntry prefere a raiz e ignora maiúsculas', () {
    expect(
      findComicInfoEntry(['a/ComicInfo.xml', 'comicinfo.XML']),
      'comicinfo.XML',
    );
    expect(findComicInfoEntry(['a/ComicInfo.xml']), 'a/ComicInfo.xml');
    expect(findComicInfoEntry(['a.jpg']), isNull);
  });

  group('resolveTitle', () {
    test('usa Title do ComicInfo', () {
      expect(
        resolveTitle(
          const ComicMetadata(title: 'Akira'),
          '/x/a.cbz',
          isFolder: false,
        ),
        'Akira',
      );
    });
    test('sem Title, usa Série #Número', () {
      expect(
        resolveTitle(
          const ComicMetadata(series: 'Akira', number: '3'),
          '/x/a.cbz',
          isFolder: false,
        ),
        'Akira #3',
      );
    });
    test('sem metadados, usa o nome do arquivo sem extensão', () {
      expect(
        resolveTitle(null, '/x/One_Piece_v01.cbz', isFolder: false),
        'One Piece v01',
      );
    });
    test('pasta usa o nome da pasta', () {
      expect(
        resolveTitle(null, '/x/Vagabond Vol.2', isFolder: true),
        'Vagabond Vol.2',
      );
    });
  });

  group('parseComicInfo', () {
    List<int> xml(String s) => utf8.encode(s);

    test('lê campos e ignora caixa das tags', () {
      final m = parseComicInfo(
        xml(
          '﻿<?xml version="1.0"?><ComicInfo>'
          '<Title> Volume 1 </Title><series>Berserk</series><Number>1.5</Number>'
          '<Writer>Miura</Writer><Penciller>Miura</Penciller><Summary></Summary>'
          '</ComicInfo>',
        ),
      )!;
      expect(m.title, 'Volume 1');
      expect(m.series, 'Berserk');
      expect(m.numericNumber, 1.5);
      expect(m.writer, 'Miura');
      expect(m.summary, isNull);
    });

    test('XML inválido ou vazio retorna null (usa nome do arquivo)', () {
      expect(parseComicInfo(xml('<ComicInfo><Title>')), isNull);
      expect(parseComicInfo(xml('<ComicInfo></ComicInfo>')), isNull);
      expect(parseComicInfo(xml('<Outro><Title>x</Title></Outro>')), isNull);
    });
  });
}
