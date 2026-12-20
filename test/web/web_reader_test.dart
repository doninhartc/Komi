import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/web/web_app.dart';
import 'package:komi/web/web_comic.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _cbz(List<String> names) {
  final a = Archive();
  for (final n in names) {
    final png = img.encodePng(img.Image(width: 20, height: 30));
    a.addFile(ArchiveFile(n, png.length, png));
  }
  a.addFile(ArchiveFile('notas.txt', 1, [65]));
  return Uint8List.fromList(ZipEncoder().encode(a));
}

void main() {
  test('CBZ: só imagens, em ordem natural; inválido e vazio falham', () {
    final c = WebComic.fromBytes(
      'Akira 01.cbz',
      _cbz(['p10.png', 'p2.png', 'p1.png']),
    );
    expect(c.pageCount, 3);
    expect(c.title, 'Akira 01');
    expect(
      () => WebComic.fromBytes('x.cbz', Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
    expect(() => WebComic.fromBytes('x.cbz', _cbz([])), throwsFormatException);
  });

  testWidgets('leitor avança com a seta e lembra a página', (t) async {
    SharedPreferences.setMockInitialValues({});
    final c = WebComic.fromBytes('A.cbz', _cbz(['1.png', '2.png', '3.png']));
    final prefs = SharedPreferences.getInstance();
    await t.pumpWidget(
      MaterialApp(
        home: WebReader(comic: c, prefs: prefs),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect((await prefs).getInt('progress:${c.key}'), 1);

    // Reabrir retoma na página 2.
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(
      MaterialApp(
        home: WebReader(comic: c, prefs: prefs),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });
}
