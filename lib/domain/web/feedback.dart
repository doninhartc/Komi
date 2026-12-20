/// Tipo de mensagem enviada pelo "Enviar problema ou ideia".
enum FeedbackKind {
  problema('Problema', 'bug'),
  ideia('Ideia', 'enhancement');

  const FeedbackKind(this.label, this.githubLabel);
  final String label;
  final String githubLabel;
}

/// Texto pronto para abrir uma nova issue no GitHub. Só leva o que a pessoa
/// escreveu e dados técnicos do app e do aparelho: nenhum dado pessoal.
({String title, String body}) buildFeedback({
  required FeedbackKind kind,
  required String message,
  required String appVersion,
  required String device,
}) {
  final resumo = message.trim().split('\n').first;
  final curto = resumo.length > 60 ? '${resumo.substring(0, 57)}...' : resumo;
  return (
    title: '[${kind.label}] ${curto.isEmpty ? 'Sem título' : curto}',
    body:
        '${message.trim()}\n\n---\n'
        '**Tipo:** ${kind.label}\n'
        '**Versão do Komi:** $appVersion\n'
        '**Aparelho:** $device\n',
  );
}

/// Endereço do formulário de nova issue, já preenchido.
Uri feedbackUrl(
  String repo, {
  required FeedbackKind kind,
  required String title,
  required String body,
}) => Uri.https('github.com', '/$repo/issues/new', {
  'title': title,
  'body': body,
  'labels': kind.githubLabel,
});
