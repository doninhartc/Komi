import 'package:flutter_test/flutter_test.dart';
import 'package:komi/domain/web/feedback.dart';

void main() {
  test(
    'texto da issue: título curto, versão e aparelho, sem dados pessoais',
    () {
      final f = buildFeedback(
        kind: FeedbackKind.problema,
        message: 'O leitor fecha sozinho ao abrir o Flash Absoluto 07\ne volta para a biblioteca',
        appVersion: '1.1.0 (2)',
        device: 'samsung SM-S731B (Android 16, API 36)',
      );
      expect(f.title, startsWith('[Problema] O leitor fecha sozinho'));
      expect(f.body, contains('**Versão do Komi:** 1.1.0 (2)'));
      expect(f.body, contains('SM-S731B'));
    },
  );

  test('endereço do formulário no GitHub, codificado', () {
    final u = feedbackUrl(
      'doninhartc/Komi',
      kind: FeedbackKind.ideia,
      title: 'a & b',
      body: 'linha 1\nlinha 2',
    );
    expect(u.host, 'github.com');
    expect(u.path, '/doninhartc/Komi/issues/new');
    expect(u.queryParameters['title'], 'a & b');
    expect(u.queryParameters['body'], 'linha 1\nlinha 2');
    expect(u.queryParameters['labels'], 'enhancement');
  });
}
