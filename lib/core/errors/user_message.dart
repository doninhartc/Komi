import 'failures.dart';

/// Texto em português, sem jargão, para mostrar ao usuário no lugar da
/// exceção crua. A causa técnica continua em [Failure.cause] para depuração.
String userMessage(Object error) => switch (error) {
  FileAccessFailure() => 'Não consegui acessar o arquivo ou a pasta. Confira se ainda existem e se o Komi tem permissão.',
  CorruptedFileFailure() =>
    'Este arquivo parece estar corrompido e não pôde ser lido.',
  UnsupportedFormatFailure() =>
    'Este formato não é suportado. Use CBZ, CBR ou uma pasta de imagens.',
  NotFoundFailure() => 'Não encontrei este item. Ele pode ter sido removido.',
  OnlineFailure(:final message) => message,
  ConflictFailure(:final message) => message,
  DatabaseFailure() =>
    'Algo deu errado ao ler ou salvar seus dados. Tente de novo.',
  _ => 'Algo deu errado. Tente de novo.',
};
