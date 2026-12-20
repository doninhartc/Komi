import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../data/providers.dart';
import '../../../domain/web/web_models.dart';
import 'web_providers.dart';
import '../../../shared/icons/komi_icon.dart';

class WebOpenArgs {
  const WebOpenArgs(this.url, {this.language = WebLanguage.ptBr, this.title});
  final String url;
  final WebLanguage language;
  final String? title;
}

/// WebView integrada do Komi: abre as páginas das fontes do usuário, guarda
/// automaticamente onde a pessoa parou e barra pop-ups e redirecionamentos
/// para outros sites.
class WebBrowserScreen extends ConsumerStatefulWidget {
  const WebBrowserScreen({super.key, required this.args});
  final WebOpenArgs args;

  @override
  ConsumerState<WebBrowserScreen> createState() => _WebBrowserScreenState();
}

class _WebBrowserScreenState extends ConsumerState<WebBrowserScreen> {
  late final WebViewController _web;
  late final String _siteHost = Uri.parse(widget.args.url).host;

  /// Sites liberados: o da fonte e os que a pessoa abriu de propósito (assim o
  /// botão voltar também funciona entre eles).
  late final Set<String> _liberados = {_siteHost};
  int _progress = 0;
  String _title = '';
  String _url = '';
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _title = widget.args.title ?? _siteHost;
    _url = widget.args.url;
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => mounted ? setState(() => _progress = p) : null,
          onNavigationRequest: _guard,
          onPageFinished: _onFinished,
        ),
      )
      ..loadRequest(Uri.parse(widget.args.url));
  }

  /// Só deixa passar navegação para o mesmo site da fonte; outro domínio e
  /// esquemas estranhos (intent://, market://) são barrados. Quadros
  /// internos (anúncios) só são limitados quanto ao esquema.
  NavigationDecision _guard(NavigationRequest r) {
    final d = _liberados
        .map((h) => decideNavigation(r.url, siteHost: h))
        .firstWhere(
          (x) => x == NavDecision.allow,
          orElse: () => decideNavigation(r.url, siteHost: _siteHost),
        );
    if (!r.isMainFrame) {
      return d == NavDecision.blockScheme
          ? NavigationDecision.prevent
          : NavigationDecision.navigate;
    }
    if (d == NavDecision.allow) return NavigationDecision.navigate;
    final host = Uri.tryParse(r.url)?.host ?? '';
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            d == NavDecision.blockScheme
                ? 'Bloqueei um link que tentou abrir outro aplicativo.'
                : 'Bloqueei um link para outro site ($host).',
          ),
          action: d == NavDecision.blockExternal
              ? SnackBarAction(
                  label: 'Abrir mesmo assim',
                  onPressed: () {
                    _liberados.add(host);
                    _web.loadRequest(Uri.parse(r.url));
                  },
                )
              : null,
        ),
      );
    return NavigationDecision.prevent;
  }

  Future<void> _onFinished(String url) async {
    final title = (await _web.getTitle())?.trim();
    final atual = (await _web.currentUrl()) ?? url;
    if (!mounted) return;
    final repo = ref.read(webRepositoryProvider);
    final anterior = (await repo.history()).where((h) => h.currentUrl == atual);
    setState(() {
      _title = (title == null || title.isEmpty) ? _siteHost : title;
      _url = atual;
      _saved = anterior.isNotEmpty && anterior.first.saved;
    });
    // Guarda o ponto exato (URL e título) para "Continuar na Web".
    await repo.record(
      WebReadingHistory(
        title: _title,
        currentUrl: atual,
        domain: Uri.tryParse(atual)?.host ?? _siteHost,
        language: widget.args.language,
        lastAccess: DateTime.now(),
        saved: _saved,
      ),
    );
    ref.invalidate(webHistoryProvider);
  }

  Future<void> _toggleSaved() async {
    final novo = !_saved;
    await ref.read(webRepositoryProvider).setSaved(_url, novo);
    ref.invalidate(webHistoryProvider);
    if (mounted) setState(() => _saved = novo);
  }

  /// Voltar: primeiro no histórico da página; sem histórico, fecha a WebView.
  /// Fecha com `Navigator.pop` direto: `maybePop` voltaria ao [PopScope] (que
  /// bloqueia o voltar) e a tela nunca sairia.
  Future<void> _back() async {
    if (decideBack(canGoBack: await _web.canGoBack()) ==
        BackAction.pageHistory) {
      await _web.goBack();
    } else {
      _close();
    }
  }

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _back();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 52,
          leading: IconButton(
            tooltip: 'Voltar',
            icon: const KomiIcon(Icons.arrow_back),
            onPressed: _back,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                Uri.tryParse(_url)?.host ?? _siteHost,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Recarregar',
              icon: const KomiIcon(Icons.refresh),
              onPressed: _web.reload,
            ),
            IconButton(
              tooltip: 'Fechar',
              icon: const KomiIcon(Icons.close),
              onPressed: _close,
            ),
            IconButton(
              tooltip: _saved ? 'Remover dos salvos' : 'Salvar esta página',
              icon: KomiIcon(
                _saved ? Icons.star : Icons.star_border,
                color: _saved ? Theme.of(context).colorScheme.tertiary : null,
              ),
              onPressed: _toggleSaved,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: _progress < 100
                ? LinearProgressIndicator(value: _progress / 100, minHeight: 2)
                : const SizedBox(height: 2),
          ),
        ),
        body: WebViewWidget(controller: _web),
      ),
    );
  }
}
