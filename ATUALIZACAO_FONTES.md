## ADENDO TÉCNICO — ADAPTADORES WEB E SUPORTE A FONTES EXTERNAS (EX: WEEBCENTRAL)

### 1. Arquitetura de Adaptadores Web (`WebScraperSourceAdapter`)
Além de fontes baseadas em APIs REST oficiais (como MangaDex), o sistema modular de fontes (`lib/features/online_sources/adapters/`) deverá suportar **adaptadores baseados em análise de HTML/JSON interno (Web Parsing)** para portais web externos adicionados ou habilitados pelo usuário.

#### 1.1. Contrato da Interface `OnlineSourceAdapter`
Todo adaptador (API ou Web Parser) deverá implementar uma interface única:
- `search(String query, {String? language, int page})` → Retorna lista paginada de `OnlineComic`.
- `getComicDetails(String sourceIdentifier)` → Retorna metadados completos (sinopse, autor, gêneros, capa, status).
- `getChapters(String sourceIdentifier)` → Retorna lista ordenada de `OnlineChapter` com idioma identificado.
- `getPageSources(String sourceChapterId)` → Retorna lista ordenada de `OnlinePageSource`, contendo:
  - `imageUrl` (String)
  - `headers` (`Map<String, String>`) — obrigatório para suportar *hotlink protection* (ex.: `Referer` e `User-Agent`).
- `healthCheck()` → Verifica disponibilidade HTTP da fonte e validade dos seletores/endpoints.

#### 1.2. Higienização de URLs e Tratamento de Rede
- Ao cadastrar ou consultar uma fonte web, o `SourceManager` deverá higienizar a URL base, removendo fragmentos de rastreamento ou anúncios intersticiais (ex.: `#google_vignette`).
- As requisições de capa, leitura online, download offline e pré-processamento do **Bubble Zoom** deverão repassar obrigatoriamente os `headers` fornecidos pelo adaptador (`Referer` e `User-Agent`) ao cliente HTTP (`Dio`) e ao carregador de imagens (`CachedNetworkImage`), evitando falhas `403 Forbidden`.

---

### 2. Especificação do Adaptador de Referência: WeebCentral (PT-BR)
- **Identificador interno:** `weebcentral_pt`
- **URL Base Higienizada:** `https://www.weebcentral.online/pt`
- **Idioma Primário:** Português Brasileiro (`pt-BR`)
- **Tipo de Fonte (`source_type`):** `web_parser` (Fonte externa opcional configurável)
- **Mapeamento de Extração:**
  1. **Catálogo e Pesquisa:** Requisição HTTP GET com parsing DOM (pacote `html`) para extrair título, URL da obra (`source_identifier`), URL da capa e tags de idioma/categoria.
  2. **Detalhes e Capítulos:** Extração da lista de capítulos ordenados por número, identificando data de publicação e idioma.
  3. **Páginas do Capítulo:** Extração sequencial das URLs das imagens das páginas com injeção automática de `Referer: https://www.weebcentral.online/` nos metadados da página.
- **Resiliência:** Caso o portal altere sua estrutura HTML ou aplique bloqueio temporário (ex.: desafio anti-bot/Cloudflare), o adaptador deverá capturar a exceção sem travar o app e marcar `is_available = false` no banco SQLite com mensagem diagnóstica na tela **Fontes**.

---

### 3. Requisitos Funcionais e Regras de Negócio Complementares
- **RF-073:** Suportar adaptadores de fonte baseados em parsing HTML/DOM com injeção customizada de cabeçalhos HTTP (`User-Agent` e `Referer`) por página e capa.
- **RF-074:** Higienizar automaticamente URLs de fontes cadastradas, removendo fragmentos de URL (`#...`) e parâmetros de anúncio antes de salvar no registro.
- **RF-075:** Repassar os cabeçalhos HTTP da fonte ao pipeline de decodificação de imagem do **Bubble Zoom** e ao gerenciador de **Downloads**, garantindo compatibilidade com servidores que exigem `Referer`.
- **RN-037:** Fontes baseadas em portais web de terceiros (como `weebcentral.online`) devem ser tratadas como adaptadores modulares externos desacoplados do núcleo do leitor; falhas de parsing ou indisponibilidade do site não podem comprometer outras fontes nem a biblioteca local.
- **RN-038:** Nenhum adaptador deverá implementar mecanismos de quebra de DRM, bypass de login pago ou contorno de paywalls.
