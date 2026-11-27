import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/extensions/string_extensions.dart';

void main() {
  test('pesquisa ignora caixa e acentos', () {
    expect('One Piece'.matchesSearch('one'), isTrue);
    expect('Ação Total'.matchesSearch('acao'), isTrue);
    expect('BERSERK'.matchesSearch('Berserk'), isTrue);
  });

  test('pesquisa vazia corresponde a tudo', () {
    expect('Qualquer'.matchesSearch('   '), isTrue);
  });

  test('colapsa espaços', () {
    expect('  Vagabond   Vol  1 '.normalizedForSearch(), 'vagabond vol 1');
  });

  test('não corresponde a termos ausentes', () {
    expect('Monster'.matchesSearch('pluto'), isFalse);
  });
}
