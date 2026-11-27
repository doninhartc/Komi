import 'package:flutter_test/flutter_test.dart';
import 'package:komi/domain/enums/source_type.dart';
import 'package:komi/domain/usecases/scan_planner.dart';

void main() {
  const root = '/sdcard/Comics';
  List<ScanCandidate> plan(List<String> rel) =>
      planScanCandidates(root, rel.map((r) => '$root/$r'));

  test('cada CBZ/CBR é uma obra', () {
    final c = plan(['a.cbz', 'Sub/b.CBR']);
    expect(c.map((e) => e.type), [SourceType.localCbz, SourceType.localCbr]);
  });

  test('imagens na pasta principal formam uma obra', () {
    final c = plan(['p2.jpg', 'p1.png']);
    expect(c.single.type, SourceType.localFolder);
    expect(c.single.path, root);
    expect(c.single.imagePaths, ['$root/p1.png', '$root/p2.jpg']);
  });

  test('imagens em subpastas formam obras separadas (RN-005)', () {
    final c = plan([
      'Cap 1/01.jpg',
      'Cap 1/02.jpg',
      'Cap 10/01.jpg',
      'Cap 2/01.jpg',
    ]);
    expect(c.map((e) => e.path), [
      '$root/Cap 1',
      '$root/Cap 2',
      '$root/Cap 10',
    ]);
    expect(c.first.imagePaths, hasLength(2));
  });

  test('uma única imagem forma uma obra (RN-006)', () {
    expect(plan(['Solo/capa.webp']).single.imagePaths, hasLength(1));
  });

  test('ignora ocultos, sistema e arquivos não suportados', () {
    final c = plan([
      '.hidden/01.jpg',
      'Cap/.thumb.jpg',
      'Cap/Thumbs.db',
      '__MACOSX/Cap/01.jpg',
      'notas.txt',
      'livro.pdf',
    ]);
    expect(c, isEmpty);
  });

  test('pastas vazias não geram obras (RN-004)', () {
    expect(plan([]), isEmpty);
  });
}
