import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/utils/natural_sort.dart';

void main() {
  group('naturalCompare', () {
    test('ordena números pelo valor, não pelo texto', () {
      final names = ['pag10.jpg', 'pag2.jpg', 'pag1.jpg', 'pag20.jpg'];
      names.sort(naturalCompare);
      expect(names, ['pag1.jpg', 'pag2.jpg', 'pag10.jpg', 'pag20.jpg']);
    });

    test('ignora maiúsculas e minúsculas', () {
      final names = ['b.png', 'A.png', 'c.png'];
      names.sort(naturalCompare);
      expect(names, ['A.png', 'b.png', 'c.png']);
    });

    test('trata zeros à esquerda', () {
      final names = ['010.jpg', '9.jpg', '001.jpg'];
      names.sort(naturalCompare);
      expect(names, ['001.jpg', '9.jpg', '010.jpg']);
    });
  });

  group('naturalPathCompare', () {
    test('compara segmento por segmento', () {
      final paths = ['vol10/01.jpg', 'vol2/02.jpg', 'vol2/01.jpg'];
      paths.sortNatural();
      expect(paths, ['vol2/01.jpg', 'vol2/02.jpg', 'vol10/01.jpg']);
    });

    test('arquivos da pasta-mãe antes do conteúdo das subpastas', () {
      final paths = ['a/b/1.jpg', 'a/1.jpg'];
      paths.sortNatural();
      expect(paths.first, 'a/1.jpg');
    });
  });
}
