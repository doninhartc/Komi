import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/update/update_service.dart' show kUpdateRepo;
import '../../../domain/web/feedback.dart';

const _faq = <(String, String)>[
  (
    'Como adiciono meus quadrinhos?',
    'Em Biblioteca, toque em Adicionar → "Uma pasta inteira" e escolha a pasta: o Komi já escaneia sozinho. '
        'Também dá para adicionar uma obra só ("Uma obra de uma pasta").',
  ),
  (
    'Meus quadrinhos estão no Google Drive. Como leio?',
    'Em Adicionar → "Pasta do Google Drive": escolha a pasta no seletor do Android, o Komi lista os quadrinhos dela e '
        'você marca quais importar. Para poucos arquivos, use "Obras do Drive ou de arquivos". O Komi copia para o aparelho '
        '(o Drive não é alterado) e você lê offline. Pelo seletor, o Komi só enxerga o que você escolhe: não precisa de '
        'permissão ampla nem de login para isso.',
  ),
  (
    'Como organizo por série?',
    'Em Biblioteca, toque no ícone de pastas no topo ("Organizar por série"). O Komi propõe uma pasta por série, '
        'você edita o nome, confere a prévia e confirma. Os arquivos só são movidos (nunca apagados) e dá para desfazer.',
  ),
  (
    'Para que serve a conta Google?',
    'É opcional. Com ela, o Komi sincroniza progresso, favoritos, marcadores e ajustes numa pasta oculta do seu Drive. '
        'Seus quadrinhos não são enviados. Em Ajustes → Conta Google você liga a sincronização e pode apagar tudo da nuvem.',
  ),
  (
    'O que é o Bubble Zoom?',
    'Ao ligar o botão de balão na barra do leitor, o Komi aproxima um balão de fala de cada vez, na ordem de leitura. '
        'Na primeira vez ele baixa um modelo de 44 MB (pergunta antes). O aumento do balão vai até 400% em Ajustes → Leitura.',
  ),
  (
    'O que são as "fontes"?',
    'São sites que você mesmo adiciona no Explorar. É só colar o link: o Komi descobre a busca do site. '
        'Ao tocar numa obra em cartaz, "Buscar nas suas fontes" abre a busca dentro do app. O Komi não traz nenhuma fonte pronta.',
  ),
  (
    'Posso baixar obras do Explorar?',
    'Só quando a fonte permite: o app avisa se ela não oferece download. O Komi nunca extrai imagens de páginas de terceiros.',
  ),
  (
    'Como atualizo o Komi?',
    'Em Ajustes → "Buscar atualização". Se houver versão nova, o Komi baixa e abre o instalador do Android. Seus dados ficam.',
  ),
  (
    'O app travou ou algo está estranho.',
    'Feche e abra de novo. Se continuar, use "Enviar problema ou ideia" abaixo: ele já leva a versão do app e o modelo do aparelho.',
  ),
];

/// Ajustes → Ajuda e feedback: perguntas frequentes e envio de problema/ideia.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda e feedback')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          FilledButton.icon(
            onPressed: () => showFeedbackSheet(context),
            icon: const Icon(Icons.feedback_outlined),
            label: const Text('Enviar problema ou ideia'),
          ),
          const SizedBox(height: 16),
          Text(
            'Perguntas frequentes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          for (final (p, r) in _faq)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(p),
              childrenPadding: const EdgeInsets.only(bottom: 12),
              expandedAlignment: Alignment.centerLeft,
              children: [Text(r)],
            ),
        ],
      ),
    );
  }
}

Future<String> _deviceInfo() async {
  try {
    final i = await DeviceInfoPlugin().androidInfo;
    return '${i.manufacturer} ${i.model} (Android ${i.version.release}, API ${i.version.sdkInt})';
  } catch (_) {
    return Platform.operatingSystem;
  }
}

Future<String> _appVersion() async {
  try {
    final p = await PackageInfo.fromPlatform();
    return '${p.version} (${p.buildNumber})';
  } catch (_) {
    return 'desconhecida';
  }
}

Future<void> showFeedbackSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _FeedbackSheet(),
  );
}

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet();

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  FeedbackKind _kind = FeedbackKind.problema;
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    FocusManager.instance.primaryFocus?.unfocus();
    _text.dispose();
    super.dispose();
  }

  Future<({String title, String body})?> _build() async {
    if (_text.text.trim().length < 5) {
      setState(
        () =>
            _error = 'Conte em poucas palavras o que aconteceu ou a sua ideia.',
      );
      return null;
    }
    setState(() => _error = null);
    return buildFeedback(
      kind: _kind,
      message: _text.text,
      appVersion: await _appVersion(),
      device: await _deviceInfo(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enviar problema ou ideia',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SegmentedButton<FeedbackKind>(
              segments: [
                for (final k in FeedbackKind.values)
                  ButtonSegment(value: k, label: Text(k.label)),
              ],
              selected: {_kind},
              onSelectionChanged: (v) => setState(() => _kind = v.single),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: _kind == FeedbackKind.problema
                    ? 'O que aconteceu?'
                    : 'Qual é a sua ideia?',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'O que será enviado: o texto acima, a versão do Komi e o modelo do aparelho (ex.: marca, modelo e versão do Android). '
              'Nenhum dado pessoal. "Abrir no GitHub" abre o formulário no navegador e precisa de uma conta do GitHub (grátis); '
              'se preferir, copie ou compartilhe o texto.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final f = await _build();
                if (f == null) return;
                final ok = await launchUrl(
                  feedbackUrl(
                    kUpdateRepo,
                    kind: _kind,
                    title: f.title,
                    body: f.body,
                  ),
                  mode: LaunchMode.externalApplication,
                );
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Não consegui abrir o navegador. Use "Copiar texto".',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Abrir no GitHub'),
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () async {
                      final f = await _build();
                      if (f == null) return;
                      await Clipboard.setData(
                        ClipboardData(text: '${f.title}\n\n${f.body}'),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Texto copiado.')),
                        );
                      }
                    },
                    child: const Text('Copiar texto'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () async {
                      final f = await _build();
                      if (f == null) return;
                      await SharePlus.instance.share(
                        ShareParams(text: '${f.title}\n\n${f.body}'),
                      );
                    },
                    child: const Text('Compartilhar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
