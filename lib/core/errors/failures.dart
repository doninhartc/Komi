/// Erros de domínio do Komi.
///
/// As camadas superiores tratam [Failure] sem conhecer os detalhes da
/// infraestrutura (SQLite, sistema de arquivos, Drive…).
sealed class Failure implements Exception {
  const Failure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType: $message${cause != null ? ' ($cause)' : ''}';
}

/// Falha ao ler ou gravar no banco de dados local.
final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, [super.cause]);
}

/// Arquivo ou pasta inexistente, sem permissão ou ilegível.
final class FileAccessFailure extends Failure {
  const FileAccessFailure(super.message, [super.cause]);
}

/// Arquivo existente, mas com conteúdo inválido ou corrompido.
final class CorruptedFileFailure extends Failure {
  const CorruptedFileFailure(super.message, [super.cause]);
}

/// Formato não suportado.
final class UnsupportedFormatFailure extends Failure {
  const UnsupportedFormatFailure(super.message, [super.cause]);
}

/// Registro esperado não encontrado.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, [super.cause]);
}

/// Operação conflita com dados existentes (ex.: local já vinculado a outra obra).
final class ConflictFailure extends Failure {
  const ConflictFailure(super.message, [super.cause]);
}

/// Falha ao falar com o catálogo online (rede, limite de pedidos, erro do site).
final class OnlineFailure extends Failure {
  const OnlineFailure(String message, {this.rateLimited = false, Object? cause})
    : super(message, cause);
  final bool rateLimited;
}
