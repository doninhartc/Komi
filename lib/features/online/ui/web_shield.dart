/// Proteção genérica da WebView contra rastreadores e propaganda invasiva.
///
/// O `webview_flutter` não deixa filtrar cada requisição de imagem/script, então
/// a proteção tem duas partes: (1) navegações (links e quadros) para estes
/// domínios são barradas; (2) na abertura de cada página, um script bloqueia
/// pop-ups (`window.open`), `sendBeacon` e pedidos `fetch`/XHR para estes
/// domínios e remove `<script>`, `<iframe>` e `<img>` que apontem para eles.
/// É por domínio, igual para qualquer site: não esconde nada de site específico.
const kBlockedTrackerDomains = <String>[
  'doubleclick.net',
  'googlesyndication.com',
  'googleadservices.com',
  'google-analytics.com',
  'googletagmanager.com',
  'googletagservices.com',
  'adservice.google.com',
  'facebook.net',
  'scorecardresearch.com',
  'taboola.com',
  'outbrain.com',
  'hotjar.com',
  'criteo.com',
  'adnxs.com',
  'adsrvr.org',
  'amazon-adsystem.com',
  'popads.net',
  'popcash.net',
  'propellerads.com',
  'exoclick.com',
  'juicyads.com',
  'trafficjunky.com',
  'mgid.com',
  'revcontent.com',
  'adsterra.com',
  'clickadu.com',
  'onclickads.net',
  'quantserve.com',
  'mixpanel.com',
  'fullstory.com',
  'fingerprint.com',
];

/// Verdadeiro se [host] é (ou é subdomínio de) um domínio da lista.
bool isBlockedTracker(String host) {
  final h = host.toLowerCase();
  return kBlockedTrackerDomains.any((d) => h == d || h.endsWith('.$d'));
}

/// Script de defesa executado quando a página começa a carregar.
String shieldScript() {
  final lista = kBlockedTrackerDomains.map((d) => "'$d'").join(',');
  return '''
(function(){
  if (window.__komiShield) return; window.__komiShield = true;
  var B=[$lista];
  function bad(u){ try{ var h=new URL(u, location.href).hostname.toLowerCase();
    return B.some(function(d){return h===d||h.endsWith('.'+d);}); }catch(e){return false;} }
  window.open=function(){return null;};
  if(navigator.sendBeacon){var sb=navigator.sendBeacon.bind(navigator);
    navigator.sendBeacon=function(u,d){return bad(u)?false:sb(u,d);};}
  if(window.fetch){var f=window.fetch.bind(window);
    window.fetch=function(i,o){var u=(i&&i.url)||i;
      return bad(u)?Promise.reject(new TypeError('bloqueado')):f(i,o);};}
  var xo=XMLHttpRequest.prototype.open;
  XMLHttpRequest.prototype.open=function(m,u){ if(bad(u)) throw new Error('bloqueado');
    return xo.apply(this,arguments); };
  function limpa(n){ if(n.nodeType!==1) return;
    var t=n.tagName; if((t==='SCRIPT'||t==='IFRAME'||t==='IMG'||t==='LINK') && bad(n.src||n.href)) n.remove();
    if(n.querySelectorAll) n.querySelectorAll('script[src],iframe[src],img[src]').forEach(function(e){ if(bad(e.src)) e.remove(); }); }
  new MutationObserver(function(ms){ ms.forEach(function(m){ m.addedNodes.forEach(limpa); }); })
    .observe(document.documentElement,{childList:true,subtree:true});
})();
''';
}
