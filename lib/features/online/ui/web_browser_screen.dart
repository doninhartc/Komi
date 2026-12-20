import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../shared/icons/komi_icon.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../../data/providers.dart';
import '../../../domain/web/web_models.dart';
import 'web_providers.dart';
import 'web_shield.dart';

import 'package:url_launcher/url_launcher.dart';

class WebOpenArgs {
  const WebOpenArgs(
    this.url, {
    this.language = WebLanguage.ptBr,
    this.title,
    this.comicId,
  });
  final String url;
  final WebLanguage language;
  final String? title;

  /// Atalho da biblioteca que está sendo lido: a última página é atualizada.
  final int? comicId;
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
          onPageStarted: (_) => _web.runJavaScript(shieldScript()),
          onUrlChange: _onUrlChange,
          onPageFinished: _onFinished,
        ),
      )
      ..loadRequest(Uri.parse(widget.args.url));
    _hardenAndroid();
  }

  /// Travas de sandbox: sem acesso a arquivos locais nem a conteúdo de outros
  /// apps, sem localização, câmera ou microfone, sem conteúdo misto e sem
  /// pagamentos dentro da página.
  void _hardenAndroid() {
    final p = _web.platform;
    if (p is AndroidWebViewController) {
      p
        ..setAllowFileAccess(false)
        ..setAllowContentAccess(false)
        ..setGeolocationEnabled(false)
        ..setMixedContentMode(MixedContentMode.neverAllow)
        ..setMediaPlaybackRequiresUserGesture(true)
        ..setPaymentRequestEnabled(false)
        ..setOnPlatformPermissionRequest((r) => r.deny())
        ..setGeolocationPermissionsPromptCallbacks(
          onShowPrompt: (_) async =>
              const GeolocationPermissionsResponse(allow: false, retain: false),
        );
    }
  }

  /// Só deixa passar navegação para o mesmo site da fonte; outro domínio e
  /// esquemas estranhos (intent://, market://) são barrados. Quadros
  /// internos (anúncios) só são limitados quanto ao esquema.
  NavigationDecision _guard(NavigationRequest r) {
    final host = Uri.tryParse(r.url)?.host ?? '';
    // Rastreadores e propaganda conhecidos: nunca carregam (nem em quadros).
    if (host.isNotEmpty && isBlockedTracker(host))
      return NavigationDecision.prevent;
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
                  label: 'Abrir…',
                  onPressed: () => _askExternal(r.url, host),
                )
              : null,
        ),
      );
    return NavigationDecision.prevent;
  }

  /// Confirmação para um link de outro site: abrir no navegador, aqui, ou nada.
  Future<void> _askExternal(String url, String host) async {
    final escolha = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abrir outro site?'),
        content: Text(
          'Este link leva para $host, que não é o site que você abriu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'fora'),
            child: const Text('Abrir no navegador'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'aqui'),
            child: const Text('Abrir aqui'),
          ),
        ],
      ),
    );
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (escolha == 'fora') {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (escolha == 'aqui') {
      _liberados.add(host);
      await _web.loadRequest(uri);
    }
  }

  /// Guarda a última página do atalho a cada mudança de endereço (no mesmo site).
  void _onUrlChange(UrlChange c) {
    final id = widget.args.comicId;
    final u = c.url;
    if (id == null || u == null) return;
    if (decideNavigation(u, siteHost: _siteHost) != NavDecision.allow) return;
    ref.read(webShortcutsProvider).setLastRead(id, u);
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

  /// "Salvar na biblioteca": lê título, sinopse e capa da própria página que a
  /// pessoa está vendo (tags Open Graph) e guarda só isso, mais a capa.
  Future<void> _saveShortcut() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final raw = await _web.runJavaScriptReturningResult(r'''
(function(){function m(k){var e=document.querySelector('meta[property="'+k+'"],meta[name="'+k+'"]');return e?e.content:'';}
return JSON.stringify({t:m('og:title')||document.title,d:m('og:description')||m('description'),i:m('og:image')||m('twitter:image')});})()
''');
      var text = raw.toString();
      if (text.startsWith('"'))
        text = jsonDecode(text) as String; // Android devolve a string escapada
      final j = jsonDecode(text) as Map<String, dynamic>;
      final base = Uri.parse(_url);
      final img = (j['i'] as String).isEmpty
          ? null
          : base.resolve(j['i'] as String).toString();
      final cover = img == null
          ? null
          : await ref
                .read(linkPreviewProvider)
                .saveCover(
                  img,
                  Directory(
                    p.join(
                      (await getApplicationDocumentsDirectory()).path,
                      'web_covers',
                    ),
                  ),
                );
      final r = await ref
          .read(webShortcutsProvider)
          .save(
            url: base,
            title: (j['t'] as String).trim().isEmpty
                ? _title
                : (j['t'] as String),
            description: (j['d'] as String).isEmpty ? null : j['d'] as String,
            coverPath: cover,
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            r.created
                ? 'Salvo na biblioteca como atalho do site.'
                : 'Esse atalho já estava na biblioteca.',
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não consegui salvar este atalho.')),
      );
    }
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
            if (widget.args.comicId == null)
              IconButton(
                tooltip: 'Salvar na biblioteca',
                icon: const KomiIcon(Icons.library_add_outlined),
                onPressed: _saveShortcut,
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
