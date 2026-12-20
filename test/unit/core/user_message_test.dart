import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/errors/failures.dart';
import 'package:komi/core/errors/user_message.dart';

void main() {
  test('erros viram texto em português, sem exceção crua', () {
    expect(
      userMessage(const FileAccessFailure('x', 'SqliteException(1)')),
      contains('arquivo'),
    );
    expect(
      userMessage(const CorruptedFileFailure('x')),
      contains('corrompido'),
    );
    expect(userMessage(const UnsupportedFormatFailure('x')), contains('CBZ'));
    final unknown = userMessage(Exception('boom: segredo técnico'));
    expect(unknown, isNot(contains('boom')));
    expect(unknown, contains('Tente de novo'));
  });
}
