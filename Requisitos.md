# KOMI — Especificação Técnica do Projeto

**Documento:** Especificação funcional e técnica
**Projeto:** Komi — Leitor de Mangás, Manhwas, Manhuas e Quadrinhos
**Versão:** 2.1 — Módulos LOCAL e ONLINE (com adendo de fontes web)
**Plataforma inicial:** Android
**Linguagem:** Dart
**Framework:** Flutter
**Ambiente de desenvolvimento:** Visual Studio Code
**Sistema operacional de desenvolvimento:** Kali Linux
**Identificador técnico do projeto:** `komi` (Android: `dev.komi.komi`)

---

## Controle de versões

| Versão | Data | Alterações |
|---|---|---|
| 1.0 | 2026-11 | Especificação inicial (biblioteca local, leitor, Bubble Zoom, Drive, backup). |
| 2.0 | 2026-11-26 | Separação LOCAL × ONLINE; sistema de fontes online; leitura online; downloads autorizados; integração entre as áreas; Bubble Zoom nas duas modalidades; RF-054 a RF-073; RN-025 a RN-036; modelo de dados ampliado; registro de decisões D1–D5; estado real da implementação (Fases 1 e 2). |
| 2.1 | 2026-11-29 | Adendo técnico de fontes: adaptadores de portais web (parsing HTML), referência WeebCentral PT-BR, higienização de URLs e repasse de cabeçalhos HTTP; RF-074 a RF-076; RN-037 e RN-038; decisão D23; estado após a Fase 4. |

## Legenda de status

Cada requisito indica sua situação **no código do repositório**:

| Marca | Significado |
|---|---|
| ✅ Implementado | Existe no código e está coberto por testes. |
| 🟡 Parcial | Parte existe no código; o restante está planejado (detalhado no requisito). |
| ⏳ Planejado | Ainda não existe código. Indica a fase prevista. |
| 🔬 Pesquisa | Exige validação técnica antes da implementação. |

> As decisões pendentes (seção 23) **não** devem ser tratadas como funcionalidades implementadas.

---

# 1. Visão geral do projeto

O Komi é um aplicativo de leitura de mangás, manhwas, manhuas e quadrinhos, desenvolvido inicialmente para Android, com foco em experiência de leitura, organização de bibliotecas locais, integração com Google Drive, descoberta e leitura de obras em fontes online autorizadas e recursos avançados de visualização.

O aplicativo deverá priorizar uma experiência simples, fluida, personalizável e orientada ao leitor, oferecendo recursos que facilitem a leitura em dispositivos móveis.

Um dos principais diferenciais será o **Bubble Zoom**, recurso de ampliação inteligente dos balões e elementos textuais das páginas, permitindo acompanhar a leitura sem a necessidade de ampliar e reposicionar manualmente cada região. O Bubble Zoom deverá funcionar tanto nas obras locais quanto nas obras online, quando o processamento das imagens for tecnicamente possível e permitido.

## 1.1 Duas áreas: LOCAL e ONLINE

A partir da versão 2.0, o aplicativo é organizado em duas grandes áreas independentes, claramente separadas na navegação:

| Área | Propósito | Exige conta? | Exige internet? |
|---|---|---|---|
| **LOCAL — Minha biblioteca** | Obras no dispositivo (CBZ, CBR, pastas de imagens), obras adicionadas manualmente, Google Drive como origem externa, organização, progresso, marcadores, recortes, armazenamento. | Não (Drive exige autenticação apenas para o Drive). | Não (exceto Drive). |
| **ONLINE — Explorar e ler** | Catálogo de mangás, manhwas, manhuas e HQs em fontes online compatíveis e autorizadas; pesquisa; detalhes e capítulos; leitura online; fontes; downloads autorizados; histórico e favoritos online. | Depende da fonte. | Sim (exceto conteúdo baixado). |

As áreas compartilham o **mesmo leitor**, as mesmas preferências de leitura e o Bubble Zoom, e se integram por meio de referências (ver seção 13.6), sem misturar dados de progresso.

## 1.2 Objetivos principais

- Permitir leitura de arquivos locais sem necessidade de cadastro.
- Organizar automaticamente os arquivos compatíveis em uma biblioteca.
- Oferecer leitura confortável em telas de dispositivos móveis.
- Preservar o progresso individual de cada obra.
- Disponibilizar ferramentas de organização e personalização.
- Integrar o Google Drive para navegação e leitura de arquivos armazenados na nuvem.
- Implementar o Bubble Zoom com modos automático e manual.
- Disponibilizar mecanismos de backup e restauração dos dados.
- **(2.0)** Permitir descobrir, pesquisar e ler obras em fontes online compatíveis e autorizadas, priorizando o português brasileiro.
- **(2.0)** Permitir downloads autorizados para leitura offline.
- **(2.0)** Integrar o catálogo online à biblioteca local sem misturar origens nem progressos.

## 1.3 Princípios do aplicativo

1. Prioridade para funcionamento local e offline.
2. Preservação dos arquivos originais.
3. Controle do leitor sobre a experiência de leitura.
4. Interface limpa, intuitiva e personalizável.
5. Salvamento automático do progresso.
6. Separação entre arquivos originais e dados internos do aplicativo.
7. Não realizar alterações em arquivos externos sem autorização explícita.
8. **(2.0)** Respeito às políticas, permissões e direitos das fontes online: nenhum mecanismo para contornar paywalls, autenticações, DRM, restrições técnicas ou direitos autorais.
9. **(2.0)** Clareza de origem: o usuário sempre sabe se está na biblioteca local ou no catálogo online, e de onde vem cada conteúdo.
10. **(2.0)** Independência: a indisponibilidade da internet ou de uma fonte nunca compromete a biblioteca local.

---

# 2. Stack tecnológica

## 2.1 Tecnologias definidas e em uso

| Tecnologia | Finalidade | Status |
|---|---|---|
| Flutter 3.47 / Dart 3.13 | Framework e linguagem | ✅ |
| Visual Studio Code | Ambiente de desenvolvimento | ✅ |
| Android SDK (`compileSdk 37`, `minSdk 24`) | Compilação e execução Android | ✅ |
| Android Studio | Gerenciamento do SDK e JDK | ✅ |
| SQLite (via `sqlite3` 3.x, empacotado por build hooks) | Banco de dados local | ✅ |
| Drift (`drift`, `drift_flutter`, `drift_dev`, `build_runner`) | Persistência, migrações versionadas, consultas reativas | ✅ (confirmado) |
| Riverpod (`flutter_riverpod` 3, providers manuais, sem codegen) | Gerenciamento de estado | ✅ (confirmado) |
| `go_router` | Navegação declarativa (`StatefulShellRoute`) | ✅ |
| `flutter_localizations` | Interface em pt-BR | ✅ |
| `archive` | Leitura de CBZ/ZIP em Dart puro (em isolate) | ✅ |
| `xml` | Leitura de `ComicInfo.xml` | ✅ |
| `crypto` | Impressão digital de conteúdo (SHA-1) | ✅ |
| `image` + decodificador nativo (`dart:ui`) | Geração de miniaturas de capa (JPEG) | ✅ |
| `file_picker` | Seleção de diretórios | ✅ |
| `rxdart` | Combinação de streams reativos | ✅ |
| `path`, `path_provider`, `collection` | Utilitários | ✅ |
| Canal nativo `dev.komi/system` (Kotlin) | Versão do Android e permissão de armazenamento | ✅ |
| Canal nativo `dev.komi/archive` (Kotlin) + `libarchive-android` 1.1.7 (libarchive 3.8.8) | Leitura de CBR/RAR4/RAR5/sólido e 7z | ✅ (D12) |
| Google Drive API | Integração com armazenamento em nuvem | ⏳ Fase 6 |

**Removido na implementação:** `permission_handler` — exigia `compileSdk` `android-37`, inexistente no SDK instalado (apenas `android-37.0`). A permissão foi implementada diretamente no canal `dev.komi/system`, com menos dependências.

## 2.2 Tecnologias previstas

| Tecnologia | Aplicação | Status |
|---|---|---|
| Biblioteca nativa de RAR | Leitura de CBR (RAR4, RAR5, sólido) com bibliotecas alinhadas a 16 KB | ✅ Resolvido: libarchive-android 1.1.7 (D12) |
| Google Sign-In / OAuth 2.0 | Autenticação para o Drive (e fontes que exijam conta) | ⏳ |
| `flutter_secure_storage` | Tokens e credenciais (Drive, fontes) | ⏳ |
| Image cropper | Recorte de regiões das páginas | ⏳ |
| Share API (`share_plus`) | Compartilhamento | ⏳ |
| **(2.0)** Cliente HTTP `dio` | Comunicação com fontes online | ⏳ Fase 7 (D-ON-3 aprovada) |
| **(2.0)** Cache de imagens em disco (`flutter_cache_manager`) | Capas e páginas online | ⏳ Fase 7 (D-ON-3 aprovada) |
| **(2.0)** Parser OPDS (Atom/XML e JSON) | Fontes personalizadas por catálogo OPDS | ⏳ |
| Tecnologia de detecção de balões (OCR / visão computacional) | Bubble Zoom | 🔬 |

## 2.3 Formatos de arquivos

### Primeira versão

- `.cbz` ✅
- `.cbr` ✅ (RAR4, RAR5 e RAR5 sólido)
- `.jpg` ✅
- `.jpeg` ✅
- `.png` ✅
- `.webp` ✅

O formato real é detectado pela **assinatura do arquivo**, não pela extensão: é comum encontrar `.cbr` que são ZIP e vice-versa. ✅

### Versões futuras

- PDF.

O formato CBR utiliza arquivos RAR. Portanto, sua leitura exige uma biblioteca ou mecanismo que ofereça suporte efetivo à extração de RAR no Android.

Não considerar uma biblioteca compatível com CBR apenas por oferecer suporte a ZIP ou CBZ.

**(2.0)** A biblioteca escolhida também deverá ter bibliotecas nativas alinhadas a **16 KB** (exigência do Android 15+ e da Google Play), verificadas com `llvm-readelf` no APK final.

---

# 3. Arquitetura geral

O aplicativo deverá adotar uma arquitetura modular, separando interface, regras de negócio, persistência e acesso aos arquivos.

## 3.1 Camadas arquiteturais

### Apresentação

Responsável por:
- Telas.
- Componentes visuais.
- Navegação.
- Controles de leitura.
- Interações do usuário.

### Aplicação

Responsável por:
- Casos de uso.
- Coordenação das funcionalidades.
- Gerenciamento de estado.
- Orquestração dos processos.

### Domínio

Responsável por:
- Entidades.
- Regras de negócio.
- Validações.
- Contratos dos repositórios.

### Infraestrutura

Responsável por:
- SQLite.
- Acesso ao armazenamento.
- Extração de arquivos.
- Google Drive.
- **(2.0)** Comunicação HTTP com fontes online e adaptadores de fontes.
- Cache.
- Processamento de imagens.

**Como está implementado (✅):** a UI só lê *providers* do Riverpod; os providers dependem dos **contratos** em `lib/domain/repositories`; as implementações Drift e as fontes de dados ficam em `lib/data`. Regras de negócio puras (planejamento do escaneamento, títulos, consulta da biblioteca) ficam em `lib/domain/usecases`, sem dependência de Flutter, e são testadas isoladamente.

## 3.2 Módulos LOCAL e ONLINE (2.0)

```text
              ┌──────────────── Apresentação ────────────────┐
              │   LOCAL (biblioteca)    │   ONLINE (explorar)  │
              └────────────┬────────────┴───────────┬──────────┘
                           │                        │
                           ▼                        ▼
                 ┌──────────────────── Leitor compartilhado ───────────────────┐
                 │ ReaderDocument → PageProvider (imagens) + ProgressTracker    │
                 │ Zoom, LTR/RTL, página dupla, gestos, Bubble Zoom             │
                 └───────┬───────────────┬─────────────────┬───────────────────┘
                         │               │                 │
   PageProviders:  Arquivo/pasta     Drive (cache)    Capítulo online / baixado
   ProgressTrackers: ReadingProgress (local)    OnlineReadingProgress (online)
```

### Leitor compartilhado

Para cumprir “o leitor deverá ser compartilhado sempre que possível”, o leitor da Fase 3 será construído sobre duas abstrações:

- **`PageProvider`** — fornece a lista de páginas e a imagem de cada uma. Implementações: pasta de imagens, CBZ, CBR, arquivo do Drive (cache), capítulo online (rede + cache) e capítulo baixado.
- **`ProgressTracker`** — salva e recupera posição, zoom e progresso. Implementações: local (`reading_progress`) e online (`online_reading_progress`). O leitor nunca mistura os dois (RN-031).

### Sistema de fontes online

| Componente | Responsabilidade |
|---|---|
| `SourceAdapter` (contrato) | Interface que cada protocolo implementa: catálogo por categoria, pesquisa, detalhes, capítulos, páginas, capacidades (idiomas, download permitido, necessidade de autenticação) e verificação de funcionamento. |
| Adaptadores (`adapters/`) | Implementações compiladas no app para protocolos/APIs compatíveis e autorizados (ex.: OPDS; APIs públicas validadas — D-ON-1). Inclui adaptadores de **portais web** (`WebScraperSourceAdapter`, tipo `web_parser`) que extraem dados por análise de HTML ou JSON interno, usados apenas em fontes opcionais (RF-074). |
| `SourceRegistry` | Catálogo de tipos de adaptador disponíveis e das fontes pré-configuradas. |
| `SourceManager` | Adicionar, ativar/desativar, atualizar, remover e verificar fontes; registrar erros e disponibilidade. |
| Serviços (`services/`) | Cliente HTTP comum (tempo limite, limite de requisições por fonte, User-Agent genérico, sem dados pessoais), cache de imagens, agregador de pesquisa. |

**Uma URL qualquer não vira fonte automaticamente.** Uma fonte personalizada é sempre: *um tipo de adaptador existente no app* + *endereço/configuração* fornecidos pelo usuário (ver D-ON-2). O Komi não baixa nem executa código de terceiros como “extensão”.

## 3.3 Organização de pastas

Estrutura base (seção da versão 1.0, preservada):

```text
Komi/
│
├── android/
│
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│
├── lib/
│   ├── main.dart
│   │
│   ├── app/
│   │   ├── app.dart
│   │   ├── router.dart
│   │   └── theme/
│   │       ├── app_theme.dart
│   │       ├── colors.dart
│   │       └── typography.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── extensions/
│   │   ├── utils/
│   │   ├── permissions/
│   │   └── services/
│   │
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── tables/
│   │   │   └── migrations/
│   │   │
│   │   ├── repositories/
│   │   ├── datasources/
│   │   │   ├── local/
│   │   │   ├── google_drive/
│   │   │   └── online/            ← (2.0) HTTP, cache, adaptadores de baixo nível
│   │   │
│   │   └── models/
│   │
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   ├── usecases/
│   │   └── enums/
│   │
│   ├── features/
│   │   ├── home/
│   │   ├── library/
│   │   ├── scanner/
│   │   ├── comic_details/         ← criado na Fase 2
│   │   ├── reader/                ← leitor compartilhado (LOCAL e ONLINE)
│   │   ├── bubble_zoom/
│   │   ├── bookmarks/
│   │   ├── collections/
│   │   ├── favorites/
│   │   ├── history/
│   │   ├── google_drive/
│   │   ├── backup/
│   │   ├── settings/
│   │   ├── storage/
│   │   │
│   │   ├── explore/               ← (2.0) ONLINE: explorar, categorias, pesquisa, detalhes
│   │   ├── online_sources/        ← (2.0) sistema de fontes
│   │   │   ├── models/
│   │   │   ├── adapters/
│   │   │   ├── source_registry/
│   │   │   ├── source_manager/
│   │   │   └── services/
│   │   ├── online_reader/         ← (2.0) integração do leitor com capítulos online
│   │   └── downloads/             ← (2.0) downloads autorizados
│   │       ├── models/
│   │       ├── services/
│   │       └── controllers/
│   │
│   └── shared/
│       ├── widgets/
│       ├── components/
│       └── helpers/
│
├── integration_test/              ← testes no aparelho (criado na Fase 2)
├── drift_schemas/                 ← snapshots versionados do esquema
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── pubspec.yaml
└── README.md
```

### Convenção interna de cada feature

O código existente usa `application/` (providers, controllers) e `ui/` (telas e widgets) dentro de cada feature. A estrutura sugerida na atualização 2.0 (`screens/`, `widgets/`, `controllers/`) é equivalente:

| Sugestão 2.0 | Convenção adotada |
|---|---|
| `controllers/` | `application/` |
| `screens/` + `widgets/` | `ui/` (subpastas quando crescer) |

A área **LOCAL** (`local_library` na sugestão) corresponde às features já existentes `home/`, `library/`, `scanner/` e `comic_details/`, que **não serão renomeadas** para evitar retrabalho; o agrupamento LOCAL é feito pela navegação (seção 13.1). Módulos de domínio do sistema de fontes (`models/`, `adapters/`, `source_registry/`, `source_manager/`, `services/`) seguem a sugestão literalmente. Ver D-ON-6.

A estrutura deverá ser criada progressivamente, conforme as funcionalidades forem implementadas.

---

# 4. Requisitos funcionais — Biblioteca LOCAL

## RF-001 — Biblioteca local

**Status:** ✅ Implementado (inclui agrupamento opcional de séries e ações rápidas por toque longo: ler, favorito, ler depois, coleções, detalhes).

O aplicativo deverá permitir que o usuário organize e visualize suas obras armazenadas no dispositivo.

Funcionalidades:

- Exibir obras em formato de grade por padrão.
- Disponibilizar visualização alternativa em lista.
- Apresentar capas das obras.
- Exibir título e informações disponíveis.
- Permitir pesquisa por título.
- Permitir filtros combinados.
- Permitir ordenação.
- Identificar obras favoritas.
- Identificar obras marcadas para leitura posterior.
- Organizar obras em coleções.
- Agrupar obras pertencentes a séries.

A pesquisa deverá ser executada conforme o usuário digita, sem exigir confirmação por botão.

Deverá ser possível limpar a pesquisa rapidamente.

A pesquisa deverá ignorar diferenças entre letras maiúsculas e minúsculas.

**Detalhes implementados:**
- Pesquisa também ignora acentos (`ação` = `acao`) e considera o título original.
- Filtros: *Favoritos, Ler depois, Indisponíveis* (combinados com “e”); *Concluídas / Não concluídas* (“ou” entre si); *CBZ, CBR, Pastas de imagens* (“ou” entre si); *Pasta da biblioteca*.
- Ordenação: título A–Z / Z–A (ordem natural), adicionados recentemente, lidos recentemente, progresso.
- Modo de exibição e ordenação são persistidos (RF-040).
- **(2.0)** A biblioteca também exibirá obras online adicionadas à biblioteca (RF-064), identificadas pela origem (RF-065). ⏳ Fase 8.

## RF-002 — Tela inicial (LOCAL)

**Status:** 🟡 Parcial — seções 1 a 4 ✅ (coleções têm aba própria na área LOCAL); Google Drive ⏳ Fase 6.

A tela inicial deverá apresentar seções organizadas:

1. Continuar lendo.
2. Adicionados recentemente.
3. Favoritos.
4. Minhas pastas e coleções.
5. Google Drive.

As seções sem conteúdo deverão permanecer ocultas.

Quando a biblioteca estiver vazia, o aplicativo deverá apresentar orientações para adicionar arquivos e iniciar uma leitura.

**(2.0)** Esta é a tela inicial da área LOCAL. A área ONLINE possui tela inicial própria (RF-056). A seção “Ler depois” e “Histórico” passam a ter acesso direto na área LOCAL (seção 13.1).

## RF-003 — Escaneamento de arquivos

**Status:** ✅ Implementado (validado por testes unitários e por teste de integração no aparelho). Fluxo de interface verificado no aparelho até a solicitação de permissão; validação com arquivos reais pendente pelo usuário.

O aplicativo deverá identificar arquivos compatíveis armazenados em diretórios autorizados pelo usuário.

Regras:

- **(2.1)** O escaneamento ocorre ao abrir o aplicativo (pastas já autorizadas) e também sob solicitação explícita. Nunca copia, move ou altera arquivos.
- A busca deverá ser recursiva por padrão.
- O usuário poderá desativar a busca em subpastas.
- Arquivos novos deverão ser adicionados à biblioteca.
- Obras já cadastradas não deverão ser duplicadas.
- Pastas vazias deverão ser ignoradas.
- Arquivos auxiliares e de sistema deverão ser desconsiderados.
- Arquivos corrompidos não poderão interromper todo o processo.
- O aplicativo deverá apresentar o andamento do escaneamento.
- Ao finalizar, deverá apresentar um resumo do resultado.

### Organização dos arquivos encontrados

- Uma pasta contendo imagens diretamente deverá ser considerada uma obra.
- Imagens diretamente na pasta principal deverão formar uma obra.
- Imagens encontradas em subpastas deverão formar obras separadas.
- Uma pasta contendo apenas uma imagem deverá ser considerada uma obra de uma página.
- A estrutura original dos diretórios deverá ser preservada.

### Preservação dos arquivos

O aplicativo não poderá:

- Renomear arquivos originais.
- Mover arquivos originais.
- Excluir arquivos originais.
- Modificar o conteúdo dos arquivos originais.

Qualquer operação que altere arquivos externos dependerá de autorização explícita do usuário.

**Detalhes implementados:**
- Diretórios autorizados ficam em `library_folders`, com opção “Incluir subpastas” por pasta.
- Ignorados: itens ocultos (`.`), `__MACOSX`, `.thumbnails`, `.trash`, `Thumbs.db`, `desktop.ini`, `.DS_Store`, `.nomedia`, e as pastas restritas `Android/data` e `Android/obb`.
- Pastas sem permissão de leitura são registradas como problema, sem interromper o processo.
- Etapas exibidas: verificação das obras cadastradas → listagem → processamento (n de N) → resumo (novas, já cadastradas, revinculadas, indisponíveis, disponíveis novamente, itens com problema, duração).
- Escaneamento cancelável; cada execução é registrada em `scan_history`.
- Executa fora da thread de interface (I/O assíncrono, ZIP e hash em isolates, decodificação nativa de imagens).

## RF-004 — Identificação e metadados

**Status:** ✅ Implementado — inclui escolher outra página como capa (menu do leitor ou toque longo na grade de miniaturas).

O aplicativo deverá utilizar o arquivo `ComicInfo.xml`, quando disponível e válido, para obter informações da obra.

Na ausência de metadados válidos:

- O título deverá ser obtido do nome do arquivo ou da pasta.
- A capa deverá ser identificada a partir das imagens disponíveis.
- O usuário poderá editar informações internas do aplicativo.
- O usuário poderá selecionar outra imagem como capa.

As alterações de metadados deverão ocorrer somente no banco de dados interno, sem modificar os arquivos originais.

**Detalhes implementados:** título = `Title` do ComicInfo; senão `Série #Número`; senão nome do arquivo/pasta (sem extensão, `_` vira espaço). Campos lidos: Title, Series, Number, Volume, Summary, Writer, Penciller/Artist, Publisher, Genre, PageCount. A série é criada automaticamente em `series`. Capas são miniaturas JPEG de até 360 px de largura em `<app support>/covers/`.

## RF-005 — Tratamento de arquivos indisponíveis

**Status:** ✅ Implementado.

Quando um arquivo cadastrado deixar de existir no local original:

- A obra deverá permanecer registrada.
- O progresso deverá ser preservado.
- Os metadados deverão ser preservados.
- A obra deverá ser identificada como indisponível.
- O usuário deverá ter a opção de localizar novamente o arquivo e vinculá-lo ao cadastro existente.

**Detalhes implementados:** a disponibilidade é verificada no início de cada escaneamento. Obras movidas são **revinculadas automaticamente** quando a impressão digital de conteúdo coincide com exatamente uma obra indisponível. O usuário também pode revincular manualmente (“Localizar arquivo”): o Komi lista as obras compatíveis na pasta escolhida, sugere primeiro a de mesmo conteúdo e pede confirmação quando o conteúdo difere.

## RF-073 — Adicionar obra manualmente (2.0)

**Status:** ✅ Implementado (botão + na área LOCAL: escolhe a pasta e a obra — imagens da pasta ou um CBZ/CBR —, com as mesmas regras do escaneamento via `ComicImporter`).

O usuário poderá adicionar à biblioteca um arquivo CBZ/CBR ou uma pasta de imagens individualmente, sem cadastrar um diretório para escaneamento. As mesmas regras de identificação, duplicidade e preservação do RF-003 a RF-005 se aplicam.

---

# 5. Requisitos do leitor (compartilhado entre LOCAL e ONLINE)

> **(2.0)** O leitor descrito nesta seção é único e atende às duas áreas (seção 3.2). Requisitos que dependem de arquivo local (ex.: teclas de volume) valem igualmente para capítulos online.

## RF-006 — Abertura e navegação

**Status:** ✅ Implementado. Zonas de toque: 30% | 40% | 30% da largura; o centro alterna os controles. Toque simples aguarda o tempo do toque duplo (~300 ms).

O leitor deverá:

- Abrir a obra na última página salva.
- Ocultar os controles automaticamente ao entrar ou retomar a leitura.
- Exibir os controles somente quando solicitado.
- Permitir alternar a visibilidade dos controles tocando no centro da página.
- Manter os controles visíveis até que o usuário os oculte manualmente.
- Permitir navegação por gestos.
- Permitir navegação por toques nas bordas.
- Respeitar a direção de leitura configurada.

Não deverá existir ocultação automática dos controles por temporizador.

## RF-007 — Modos de leitura

**Status:** ✅ Implementado (troca de modo durante a leitura preserva a página atual).

O aplicativo deverá oferecer:

- Página única, como padrão.
- Página dupla, opcional.
- Leitura da esquerda para a direita.
- Leitura da direita para a esquerda.

### Regra de páginas duplas

A primeira página deverá aparecer isoladamente.

A sequência será:

- Página 1.
- Páginas 2 e 3.
- Páginas 4 e 5.
- Páginas seguintes em pares.
- Última página isolada, quando necessário.

A ordem visual deverá respeitar a direção de leitura.

## RF-008 — Zoom e posicionamento

**Status:** ✅ Implementado. Zoom de 1× (ajuste escolhido) a 5×; ampliação adaptativa = preencher a tela no eixo que sobra (mínimo 2×), centrada no ponto tocado; com zoom ou com conteúdo maior que a tela, o arraste move a imagem e não troca de página; zoom/posição salvos por página (para spreads duplos, na primeira página do par).

O leitor deverá disponibilizar:

- Ajuste à página inteira.
- Ajuste à largura.
- Ajuste à altura.
- Tamanho original (1:1).
- Zoom por pinça.
- Zoom por toque duplo.
- Movimento panorâmico.
- Ampliação adaptativa.

O toque duplo deverá alternar entre o estado de visualização normal e o estado de ampliação adaptativa.

O zoom deverá respeitar limites mínimos e máximos adequados à visualização.

O aplicativo deverá priorizar o gesto de zoom e movimentação quando o usuário estiver interagindo com uma região ampliada, evitando conflitos com a navegação entre páginas.

O posicionamento e o zoom de cada página deverão ser persistidos.

## RF-009 — Miniaturas e navegação direta

**Status:** ✅ Implementado (grade de miniaturas numeradas e controle deslizante que segue a direção de leitura).

O aplicativo deverá oferecer:

- Grade de miniaturas.
- Identificação das páginas.
- Navegação direta para uma página específica.
- Seleção de página para abertura imediata.

## RF-010 — Progresso de leitura

**Status:** ✅ Implementado. Percentual = (página mais avançada + 1) / total. Conclusão só manual (menu do leitor e detalhes). Salvamento ~400 ms após cada troca de página e imediato ao sair ou ir para segundo plano.

O progresso deverá ser salvo automaticamente.

Regras:

- Registrar a última página visualizada.
- Registrar a página mais avançada alcançada.
- Calcular o progresso percentual.
- Permitir alterar manualmente o estado de conclusão.
- Manter o progresso mesmo após interrupções.
- Salvar continuamente o estado de leitura.

O estado de conclusão deverá ser independente do percentual calculado.

### Recuperação de estado

Quando o último estado salvo for inválido:

1. Tentar recuperar o estado válido anterior.
2. Se não houver estado válido, abrir a primeira página.
3. Não exibir mensagens desnecessárias ao usuário.
4. Preservar os demais dados da obra.

**(2.0)** Para obras online, o progresso é registrado por capítulo em `online_reading_progress`, com as mesmas regras de salvamento contínuo e recuperação (RF-066, RF-069).

## RF-011 — Interrupções

**Status:** ✅ Implementado. Além de restaurar página, zoom e posição ao voltar, o Komi **reabre o leitor na mesma obra** se o Android encerrar o app em segundo plano.

Ao alternar entre aplicativos, receber interrupções ou retornar ao leitor:

- Restaurar a mesma página.
- Restaurar o zoom.
- Restaurar a posição da imagem.
- Restaurar a configuração de leitura.
- Manter os controles ocultos.

O salvamento deverá ocorrer de forma contínua, sem depender exclusivamente do fechamento do aplicativo.

## RF-012 — Teclas de volume

**Status:** ✅ Implementado (canal nativo `dev.komi/volume`; interceptação desligada fora do leitor, em segundo plano e com folhas/diálogos abertos; indicador discreto de página).

O controle pelas teclas físicas de volume deverá estar ativado por padrão.

Configuração global:

- Volume para cima: avançar.
- Volume para baixo: voltar.

Regras:

- Cada pressionamento deverá avançar ou retroceder uma página ou par de páginas.
- Não deverá existir repetição automática por tecla pressionada.
- A direção de leitura não deverá alterar a função das teclas.
- O recurso deverá funcionar somente quando o leitor estiver em primeiro plano.
- Não deverá interceptar teclas quando o teclado ou outro campo de entrada estiver ativo.
- Fora do leitor, o volume deverá funcionar normalmente.
- Nas páginas inicial e final, não deverá apresentar mensagens de erro.
- Um indicador discreto deverá informar a página atual.

---

# 6. Bubble Zoom — Funcionalidade diferencial

> **(2.0)** O Bubble Zoom atende às duas áreas. Em páginas online, só funciona quando o acesso às imagens e seu processamento forem tecnicamente possíveis e permitidos (RF-070, RN-036). O processamento ocorre **no próprio aparelho**; páginas não são enviadas a serviços externos (D-ON-12).

**Status geral:** 🔬 Pesquisa / ⏳ Planejado — Fase 5. Preferências (ativação, modo, velocidade, categorias) já persistidas ✅.

## RF-013 — Ampliação inteligente de balões

O Bubble Zoom será um dos recursos centrais do Komi.

Seu objetivo é identificar e ampliar regiões textuais das páginas, permitindo uma leitura mais confortável em telas pequenas.

O recurso deverá acompanhar o ritmo de leitura do usuário, mantendo o elemento ampliado enquanto ele realiza a leitura.

### Tipos de elementos identificáveis

O usuário poderá selecionar individualmente:

- Balões de fala.
- Balões de pensamento.
- Caixas de narração.
- Legendas.
- Textos narrativos.
- Onomatopeias, quando identificáveis.

A seleção deverá permitir múltiplas categorias simultaneamente.

As preferências deverão permanecer salvas.

## RF-014 — Ativação e configuração

O Bubble Zoom deverá:

- Ser ativado explicitamente nas configurações de leitura.
- Permanecer desativado até que o usuário escolha utilizá-lo.
- Oferecer modo automático.
- Oferecer modo manual.
- Permitir selecionar os tipos de elementos que serão ampliados.
- Permitir ajustar a velocidade de leitura.

A velocidade deverá ser controlada por um seletor contínuo, indo de lenta até rápida.

A configuração deverá permanecer salva para leituras futuras.

## RF-015 — Modo automático

No modo automático:

1. O aplicativo identifica os elementos textuais da página.
2. Determina uma sequência provável de leitura.
3. Amplia o primeiro elemento.
4. Mantém o elemento ampliado durante o tempo definido.
5. Transita suavemente para o próximo elemento.
6. Continua até o final da sequência ou até uma intervenção do usuário.

A transição deverá considerar:

- Ordem de leitura.
- Velocidade configurada.
- Tamanho do elemento.
- Distribuição espacial.
- Continuidade visual.

O zoom deverá ocorrer na própria página, sem abrir uma tela separada.

## RF-016 — Preservação do conteúdo ampliado

A ampliação deverá priorizar a visualização completa do balão ou elemento.

Quando o limite máximo de zoom provocar cortes no conteúdo, o aplicativo deverá reduzir a ampliação para manter o elemento inteiro visível.

A região ampliada deverá preservar contexto visual suficiente para o leitor compreender sua posição na página.

## RF-017 — Identificação de ordem incerta

Quando o aplicativo não conseguir determinar com segurança a ordem de leitura:

- Deverá pausar a sequência automática.
- Deverá destacar os elementos candidatos.
- Poderá numerar temporariamente as opções.
- O leitor deverá selecionar o elemento desejado.
- A sequência deverá continuar a partir da seleção.

As marcações deverão ser temporárias e não alterar a imagem original.

## RF-018 — Controle manual

O usuário deverá poder:

- Selecionar manualmente um balão.
- Selecionar outro elemento.
- Avançar para o próximo.
- Pular um elemento.
- Corrigir uma região identificada incorretamente.

## RF-019 — Tempo de leitura e permanência

O tempo de permanência deverá respeitar a velocidade configurada.

Se o temporizador terminar antes de o leitor concluir a leitura:

- O elemento atual deverá permanecer ampliado.
- A sequência automática deverá ficar pausada.
- O leitor deverá poder solicitar mais tempo.
- A sequência deverá continuar somente quando for retomada.

## RF-020 — Pausa por pressão prolongada

O modo automático deverá permitir pausa por pressão prolongada em qualquer região da página.

Comportamento:

1. O leitor mantém o dedo pressionado.
2. A sequência automática é pausada.
3. O elemento atual permanece ampliado.
4. Ao soltar o dedo, a sequência é retomada.
5. A velocidade configurada deverá ser respeitada.

Pequenos tremores do dedo deverão ser tolerados.

Movimentos superiores ao limite interno de tolerância deverão cancelar a intenção de pausa e ser interpretados como navegação ou movimentação da página.

Não haverá configuração de sensibilidade pelo usuário.

O modo manual continuará sob controle do leitor.

## RF-021 — Indicador de pausa

O indicador deverá apresentar:

- Ícone simples com duas barras.
- Posicionamento em um dos cantos superiores.
- Ausência de fundo.
- Aparência discreta.
- Não obstruir o conteúdo.
- Permanecer visível enquanto a leitura estiver pausada.
- Desaparecer quando a sequência for retomada.

A definição exata do canto poderá ser refinada durante a implementação visual.

## RF-022 — Requisitos técnicos do Bubble Zoom

O mecanismo deverá ser desenvolvido para:

- Identificação de regiões textuais.
- Detecção de balões e caixas.
- Análise de ordem de leitura.
- Cálculo de enquadramento.
- Controle de transições.
- Controle de tempo de permanência.
- Interação manual.
- Pausa e retomada.

A estratégia de reconhecimento automático ainda deverá ser definida e validada tecnicamente.

A especificação não determina que OCR, inteligência artificial ou outro mecanismo específico já esteja escolhido.

A identificação automática deverá ser testada com páginas de diferentes estilos, idiomas, orientações e composições.

**(2.0)** Quando não for possível processar uma página (restrição técnica, falha de carregamento ou processamento), o leitor deverá continuar funcionando normalmente, sem Bubble Zoom naquela página e sem mensagens de erro intrusivas.

---

# 7. Favoritos, histórico, coleções e marcadores (LOCAL)

## RF-023 — Favoritos

**Status:** ✅ Implementado (marcar/desmarcar nos detalhes da obra; filtro e seção na tela inicial).

O usuário poderá marcar e desmarcar obras como favoritas.

A biblioteca deverá permitir filtrar essas obras.

## RF-024 — Ler depois

**Status:** ✅ Implementado (marcação, filtro e aba “Ler depois” na área LOCAL).

O usuário poderá marcar obras para leitura posterior.

O estado deverá ser independente dos favoritos.

## RF-025 — Histórico

**Status:** ✅ Implementado (aba “Histórico”: uma entrada por obra, agrupada por dia; remover item por deslize; “Limpar histórico” preserva progresso e marcadores).

O aplicativo deverá manter histórico de leitura e permitir acesso às obras abertas recentemente.

## RF-026 — Coleções

**Status:** ✅ Implementado (criar, renomear, excluir, adicionar/remover obras, reordenar por arraste; excluir coleção não exclui obras).

O usuário poderá criar coleções personalizadas e adicionar ou remover obras.

## RF-027 — Séries

**Status:** ✅ Implementado (série/número do ComicInfo; ajuste manual na edição de informações com sugestões; tela da série em ordem de número; renomear; séries vazias removidas automaticamente).

O aplicativo deverá permitir agrupar obras pertencentes a uma mesma série.

O agrupamento poderá ser baseado nos metadados ou ser ajustado manualmente.

## RF-028 — Marcadores e anotações

**Status:** ✅ Implementado (botão de marcador no leitor para a página atual, anotação, lista no leitor e nos detalhes, abrir na página, editar, excluir).

O usuário poderá:

- Criar marcadores em páginas específicas.
- Adicionar anotações.
- Editar anotações.
- Excluir marcadores.
- Consultar os marcadores da obra.

Os marcadores deverão permanecer vinculados à obra e à página correspondente.

**(2.0)** Marcadores em capítulos online, “quando aplicáveis”, dependem de D-ON-14.

---

# 8. Recortes e compartilhamento

## RF-029 — Recorte de imagens

**Status:** ✅ Implementado (seleção com alças no leitor; PNG em resolução original no armazenamento interno; compartilhar via Android; “Salvar em Imagens/Komi” pelo MediaStore no Android 10+; aba “Recortes” e seção nos detalhes; remover a obra apaga seus recortes).

O usuário poderá selecionar regiões específicas das páginas.

O recorte deverá:

- Ser armazenado separadamente do arquivo original.
- Permitir exportação.
- Permitir compartilhamento.
- Não alterar a página original.

Os recortes não deverão ser incluídos no backup por padrão.

---

# 9. Integração com Google Drive (origem externa da área LOCAL)

**Status geral:** ⏳ Planejado — Fase 6.

> **(2.0)** O Google Drive permanece na área LOCAL como origem externa de arquivos, com regras próprias de autenticação, download e permissões. Ele **não** é uma “fonte online” do módulo ONLINE.

## RF-030 — Autenticação

O acesso ao Google Drive deverá exigir autenticação do usuário.

A autenticação será utilizada somente para os recursos que dependem da nuvem.

A biblioteca local deverá funcionar sem conta.

## RF-031 — Navegação no Drive

O usuário deverá poder:

- Navegar pelas pastas.
- Visualizar arquivos compatíveis.
- Selecionar obras.
- Baixar arquivos sob demanda.
- Abrir arquivos armazenados na nuvem.

## RF-032 — Leitura de arquivos do Drive

Os arquivos deverão ser baixados para cache temporário antes da leitura.

O aplicativo não deverá modificar arquivos armazenados no Drive.

A integração com Drive será independente do backup.

## RF-033 — Limitações da primeira versão

A sincronização de progresso, favoritos, marcadores e ajustes entre dispositivos é **opcional** (desligada por padrão) e usa a pasta oculta do app no Drive (`drive.appdata`), sem servidor próprio. Recortes não sincronizam. Ver `docs/conta_google_banco_de_dados.md`.

**(2.1)** Os quadrinhos do Drive são lidos pelo seletor de arquivos do Android (menu *Adicionar → Do Drive ou de arquivos*); o Drive nunca é alterado.

A integração deverá respeitar permissões concedidas pelo usuário.

---

# 10. Backup e restauração

**Status geral:** ⏳ Planejado — Fase 6.

## RF-034 — Backup

O aplicativo deverá permitir criar backups dos dados internos.

Os backups poderão ser armazenados localmente ou no Google Drive.

Deverão incluir, conforme a configuração definida:

- Biblioteca e metadados.
- Progresso de leitura.
- Favoritos.
- Lista de leitura posterior.
- Coleções.
- Séries.
- Marcadores.
- Anotações.
- Preferências do aplicativo.
- Configurações do Bubble Zoom.
- **(2.0)** Fontes online configuradas (sem credenciais), obras online na biblioteca, favoritos online, progresso e histórico online.

Os recortes de imagens ficarão excluídos por padrão.

Os arquivos originais dos quadrinhos não deverão ser copiados automaticamente para o backup.

**(2.0)** Downloads de conteúdo online não são incluídos no backup; após a restauração, eles aparecem como “não baixados” e podem ser baixados novamente, se a fonte permitir. Credenciais de fontes nunca entram no backup.

## RF-035 — Restauração

O aplicativo deverá permitir restaurar backups.

Regras:

- Validar a integridade do backup.
- Evitar duplicação de obras.
- Mesclar os dados restaurados com os dados existentes.
- Preservar dados válidos.
- Tratar conflitos de maneira previsível.

A restauração não deverá apagar indiscriminadamente a biblioteca atual.

## RF-036 — Exportação

O usuário poderá exportar:

- Coleções.
- Metadados básicos.
- Informações da biblioteca.

Os formatos previstos são CSV e texto simples.

## RF-037 — Compartilhamento

O aplicativo deverá utilizar os recursos nativos de compartilhamento do Android.

---

# 11. Armazenamento e cache

## RF-038 — Gerenciamento de cache

**Status:** ⏳ Planejado — Fase 6 (área LOCAL) e Fase 9 (downloads ONLINE).

O aplicativo deverá permitir:

- Consultar o espaço utilizado.
- Consultar o tamanho do cache.
- Limpar arquivos temporários.
- Identificar downloads offline protegidos.

A limpeza do cache não poderá apagar:

- Progresso de leitura.
- Metadados.
- Favoritos.
- Coleções.
- Marcadores.
- Anotações.

Arquivos baixados para uso offline deverão ser protegidos contra exclusão acidental durante a limpeza comum do cache.

**(2.0)** O espaço é apresentado separadamente por categoria: capas da biblioteca local, cache do Drive, cache de imagens online e downloads online (protegidos e não protegidos). Ver RF-068 e RN-033.

---

# 12. Configurações gerais

## RF-039 — Preferências de leitura

**Status:** 🟡 Parcial — Ajustes → Leitura e folha de preferências dentro do leitor (direção, páginas, ajuste, teclas de volume) ✅, aplicadas na hora; opções do Bubble Zoom já persistidas, mas a interface entra na Fase 5.

O aplicativo deverá disponibilizar configurações para:

- Direção de leitura.
- Página única ou dupla.
- Ajuste de imagem.
- Controle pelas teclas de volume.
- Ativação do Bubble Zoom.
- Modo automático ou manual.
- Categorias de elementos reconhecidos.
- Velocidade do Bubble Zoom.

**Padrões implementados:** esquerda → direita (decisão provisória do usuário), página única, ajuste à página inteira, teclas de volume ativadas, Bubble Zoom desativado, modo automático, velocidade 0,5, todas as categorias ativas exceto onomatopeias.

**(2.0)** As preferências são compartilhadas entre LOCAL e ONLINE. Ver D-ON-15 sobre direção de leitura por obra/categoria (ex.: mangás RTL, manhwas em rolagem vertical).

## RF-040 — Preferências gerais

**Status:** 🟡 Parcial — armazenamento chave-valor (`app_preferences`) ✅, já usado para modo de exibição e ordenação da biblioteca; demais preferências conforme as fases.

As configurações deverão ser persistidas localmente e recuperadas na próxima abertura.

---

# 13. Módulo ONLINE e integração (2.0)

**Status geral do módulo:** ⏳ Planejado — Fases 7 a 9. Nenhum código do módulo ONLINE existe ainda.

> **Numeração:** a especificação 1.0 vai até RF-040. Os requisitos desta versão usam **RF-054 a RF-072**, conforme o documento de atualização, mais **RF-073** (seção 4). A faixa **RF-041 a RF-053 fica reservada** para requisitos futuros da área LOCAL, mantendo a rastreabilidade com o documento de atualização.

## 13.1 Navegação principal

### RF-054 — Separar a navegação principal em LOCAL e ONLINE

**Status:** 🟡 Parcial — barra inferior Local | Online | Ajustes, rótulos LOCAL/ONLINE e subabas Início/Biblioteca ✅ (Fase 3); conteúdo da área Online ⏳ Fase 7.

A navegação principal deverá apresentar duas seções independentes e claramente identificadas: **LOCAL — Minha biblioteca** e **ONLINE — Explorar e ler**.

Proposta (ver D-ON-6):

| Barra inferior | Conteúdo |
|---|---|
| **Local** | Início (continuar lendo, recentes, favoritos, pastas, coleções, Drive) · Biblioteca · Ler depois · Coleções · Histórico · Google Drive |
| **Online** | Explorar · Mangás · Manhwas · Manhuas · HQs · Pesquisar · Fontes · Downloads |
| **Ajustes** | Preferências gerais e de leitura, armazenamento, backup |

A interface deverá deixar evidente em qual área o usuário está (título da área, rótulo visível e identidade visual coerente com variação sutil de destaque).

### RF-072 — Preservar o estado de navegação ao alternar entre LOCAL e ONLINE

**Status:** ✅ Implementado (ramos independentes de `StatefulShellRoute`, inclusive as subabas da área LOCAL).

Cada área mantém sua própria pilha de navegação, posição de rolagem, pesquisa e filtros ao alternar entre elas (implementável com ramos independentes do `StatefulShellRoute`, já usado no app).

## 13.2 Catálogo, pesquisa e descoberta

### RF-055 — Manter biblioteca local e catálogo online independentes

Os dados da biblioteca local e do catálogo online ficam em entidades separadas (seção 15.3). O catálogo online não aparece na biblioteca local, exceto obras explicitamente adicionadas (RF-064).

### RF-056 — Catálogo de mangás, manhwas, manhuas e HQs online

A área ONLINE deverá disponibilizar:

- Tela inicial “Explorar” com destaques/novidades das fontes habilitadas (quando a fonte oferecer).
- Catálogos por categoria: mangás, manhwas, manhuas e HQs.
- Filtros por categoria.
- Filtros por gênero, quando disponíveis na fonte.
- Filtro por idioma.
- Identificação de obras disponíveis em português brasileiro.
- Visualização de capas.

A categoria vem da fonte quando informada; caso contrário, pode ser inferida a partir do idioma original (ex.: japonês → mangá, coreano → manhwa, chinês → manhua), sempre marcada como inferida (D-ON-16).

### RF-060 — Pesquisar obras em fontes habilitadas

O usuário deverá conseguir pesquisar uma obra pelo nome e consultar resultados de todas as fontes **habilitadas** (RN-027).

Os resultados deverão apresentar, quando disponíveis:

- Capa.
- Título.
- Título original.
- Categoria.
- Sinopse.
- Autor.
- Gênero.
- Idioma.
- Fonte de origem.
- Quantidade de capítulos.
- Disponibilidade de leitura.

Regras:

- Pesquisa nas fontes em paralelo, com tempo limite por fonte; uma fonte lenta ou fora do ar não bloqueia as demais e aparece com indicação de erro.
- Resultados agrupados ou identificados por fonte.

### RF-061 — Priorizar conteúdo em português brasileiro

- Resultados, capítulos e fontes em **pt-BR** aparecem primeiro.
- Quando não houver tradução em português, o Komi pode apresentar outros idiomas, identificando claramente a língua disponível.
- O Komi **nunca** apresenta como português uma tradução que não esteja disponível em português. A identificação de idioma usa o código informado pela fonte (ex.: `pt-br`, `pt`, `en`), nunca uma suposição.
- `pt` (Portugal) e `pt-BR` são identificados separadamente quando a fonte distinguir.

### RF-062 — Exibir informações e capítulos das obras

A tela de detalhes deverá apresentar os metadados disponíveis, a fonte de origem, o idioma e a lista de capítulos (título, número, volume, idioma, grupo/tradutor quando houver, data, estado lido/não lido, baixado/não baixado e disponibilidade de leitura no app).

## 13.3 Sistema de fontes

### RF-057 — Fontes online pré-configuradas e autorizadas

O aplicativo poderá vir com fontes pré-configuradas, **desde que**:

- Exista possibilidade técnica de integração.
- A utilização da API ou do conteúdo seja permitida.
- As condições de uso da plataforma sejam respeitadas.
- A leitura dentro do Komi seja autorizada.

As fontes deverão ser organizadas por idioma e categoria, com prioridade para o português brasileiro. A lista concreta depende da validação D-ON-1; enquanto não houver fonte validada, o app é distribuído sem fontes pré-configuradas.

### RF-058 — Adicionar fontes personalizadas compatíveis

O usuário poderá adicionar uma fonte informando um endereço ou importando um módulo compatível. Uma fonte personalizada é sempre a combinação de um **tipo de adaptador existente no Komi** (ex.: catálogo OPDS) com o endereço e a configuração fornecidos pelo usuário.

Regras:

- Não considerar que qualquer URL de site possa ser transformada automaticamente em uma fonte funcional.
- Ao adicionar, o Komi valida o endereço com o adaptador escolhido (ou detectado) e informa claramente quando não é compatível.
- “Módulo compatível” é uma definição declarativa (ex.: arquivo JSON com tipo de adaptador, endereço e parâmetros), **nunca código executável** baixado da internet (D-ON-2).
- Credenciais, quando exigidas pela própria fonte do usuário (ex.: servidor pessoal), ficam em armazenamento seguro (RNF-003), nunca no banco nem no backup.

### RF-059 — Gerenciar fontes

O usuário deverá poder:

- Ativar e desativar fontes.
- Atualizar fontes (definição/versão e dados de catálogo).
- Remover fontes (ver D-ON-11 sobre obras da biblioteca vinculadas).
- Consultar informações da fonte (nome, tipo, endereço, idiomas, categorias, versão, se permite download).
- Identificar o idioma disponibilizado.
- Visualizar erros de conexão ou indisponibilidade, com data da última verificação.

### RF-071 — Verificar disponibilidade e funcionamento das fontes

Verificação sob demanda (botão “Testar”) e verificação leve ao abrir a área ONLINE. O resultado (disponível, indisponível, erro de autenticação, incompatível) é registrado na fonte.

### RF-074 — Adaptadores de portais web com parsing HTML

O sistema de fontes deverá suportar, além de APIs REST oficiais, adaptadores baseados em **análise de HTML ou de JSON interno** de portais web externos (`WebScraperSourceAdapter`, tipo `web_parser`), configurados pelo usuário ou habilitados por ele como fontes opcionais.

Todo adaptador, seja de API ou de parsing, implementa o mesmo contrato (seção 3.2): `search(query, {language, page})`, `getComicDetails(sourceIdentifier)`, `getChapters(sourceIdentifier)`, `getPageSources(sourceChapterId)` e `healthCheck()`. Cada página retornada por `getPageSources` traz `imageUrl` e `headers` (`Map<String, String>`), obrigatórios para contornar proteção contra hotlink (ex.: `Referer` e `User-Agent`).

> **Nomenclatura:** o adendo usa `OnlineSourceAdapter` para o contrato; esta especificação usa `SourceAdapter` (seção 3.2). São o mesmo conceito; a implementação adota `SourceAdapter`.

### RF-075 — Higienização de URLs de fontes

Ao cadastrar ou consultar uma fonte web, o `SourceManager` deverá higienizar a URL base antes de salvar, removendo fragmentos (`#...`) de rastreamento ou anúncios intersticiais (ex.: `#google_vignette`) e parâmetros de anúncio.

### RF-076 — Repasse de cabeçalhos HTTP da fonte

As requisições de capa, leitura online, download offline e pré-processamento do Bubble Zoom deverão repassar os `headers` fornecidos pelo adaptador ao cliente HTTP (`Dio`) e ao carregador de imagens (`CachedNetworkImage`), evitando falhas `403 Forbidden`. Vale também para o pipeline de decodificação do Bubble Zoom (RF-070) e para o gerenciador de Downloads (RF-067).

Resiliência: se o portal alterar a estrutura HTML ou aplicar bloqueio temporário (ex.: desafio anti-bot ou Cloudflare), o adaptador captura a exceção sem travar o app, marca a fonte como `is_available = false` no banco e registra mensagem diagnóstica exibida na tela **Fontes** (RF-059, RF-071).

### Adaptador de referência: WeebCentral (PT-BR)

| Item | Valor |
|---|---|
| Identificador interno | `weebcentral_pt` |
| URL base higienizada | `https://www.weebcentral.online/pt` |
| Idioma primário | Português brasileiro (`pt-BR`) |
| `source_type` | `web_parser`, fonte externa **opcional e configurável** |

Mapeamento de extração:

1. **Catálogo e pesquisa:** GET com parsing do DOM (pacote `html`) para extrair título, URL da obra (`source_identifier`), URL da capa e tags de idioma/categoria.
2. **Detalhes e capítulos:** lista de capítulos ordenada por número, com data de publicação e idioma.
3. **Páginas do capítulo:** URLs sequenciais das imagens, com `Referer: https://www.weebcentral.online/` injetado nos metadados de cada página.

**Pré-condição:** antes de integrar o WeebCentral, registrar a verificação dos termos de uso do portal (diretriz 11 da seção 21, RNF-007) e confirmar que a leitura dentro do Komi é permitida (RF-057, RN-028). A referência não autoriza contornar restrições do site (RN-038).

## 13.4 Leitura online

### RF-063 — Leitura online dentro do Komi quando autorizada

Fluxo:

1. Acessar ONLINE.
2. Escolher uma categoria.
3. Pesquisar uma obra.
4. Abrir os detalhes.
5. Consultar os capítulos.
6. Selecionar um capítulo.
7. Abrir o leitor.
8. Ler utilizando os recursos disponíveis no Komi.

O leitor online é o **mesmo leitor** da área LOCAL (seção 3.2) e preserva, quando compatíveis:

- Navegação por páginas.
- Direção LTR e RTL.
- Zoom.
- Ajuste de imagem.
- Navegação por gestos.
- Progresso de leitura.
- Marcadores, quando aplicáveis.
- Bubble Zoom, quando as imagens puderem ser processadas.

Regras adicionais:

- O leitor não modifica conteúdos disponibilizados pelas fontes.
- Capítulos que a fonte só disponibiliza externamente (ex.: no site de um publicador oficial) são identificados como “leitura externa” e abertos no navegador, nunca extraídos.
- Navegação para o capítulo seguinte/anterior a partir do fim/início do capítulo.
- Pré-carregamento limitado das próximas páginas, respeitando os limites de requisição da fonte.

### RF-070 — Bubble Zoom nas páginas online quando tecnicamente possível

Ver seção 6 e RN-036. Em caso de impossibilidade, a página é exibida normalmente sem Bubble Zoom.

## 13.5 Progresso, histórico e favoritos online

### RF-066 — Manter progresso online independente do local

- Progresso local (`reading_progress`) separado do progresso online (`online_reading_progress`).
- Histórico independente por origem.
- Identificação da última página e do último capítulo lido.
- Identificação da última posição válida, com salvamento automático e recuperação (mesmas regras do RF-010).
- Continuação da leitura de onde o usuário parou.

Quando uma obra estiver disponível nas duas modalidades, o aplicativo **não mistura** os progressos sem uma correspondência confiável entre capítulos e páginas (RN-031).

### RF-069 — Preservar histórico e progresso das obras online

Histórico de leitura online e favoritos online são preservados mesmo se a fonte ficar indisponível ou a obra deixar de existir na fonte (identificada como indisponível na origem, análogo ao RF-005).

## 13.6 Integração LOCAL ↔ ONLINE

### RF-064 — Adicionar obras online à biblioteca local

O usuário pode adicionar uma obra encontrada no ONLINE à sua biblioteca LOCAL. A inclusão **não** significa download do conteúdo (RN-030). O Komi mantém a referência à fonte original e identifica se o conteúdo continua disponível online.

### RF-065 — Identificar a origem de cada obra

O aplicativo deverá distinguir, com rótulos e ícones consistentes:

| Origem | Como é determinada |
|---|---|
| Importada de arquivo local | `comics.source_type` ∈ {pasta, CBZ, CBR} |
| Proveniente do Google Drive | `comics.source_type` = Drive |
| Disponível somente online | `online_comics` sem `in_library` |
| Online e adicionada à biblioteca | `online_comics.in_library` = verdadeiro |
| Baixada para leitura offline | existe `download` concluído de algum capítulo |

Uma obra local pode ainda ser **vinculada** manualmente à sua correspondente online (`comic_source_links`), por exemplo para indicar “também disponível online”, sem fundir progressos.

## 13.7 Downloads e leitura offline

### RF-067 — Downloads autorizados para leitura offline

Quando a fonte autorizar:

- Download de capítulos (ou de todos os capítulos permitidos de uma obra).
- Fila com pausa, retomada, cancelamento e nova tentativa em caso de falha.
- Armazenamento organizado no espaço interno do app, separado dos arquivos locais importados.
- Identificação do conteúdo baixado na lista de capítulos e na biblioteca.
- Leitura sem conexão quando houver cópia local autorizada.
- Preservação do progresso ao baixar ou excluir downloads.

Fontes que não permitem download não exibem a opção (RN-032).

### RF-068 — Gerenciar downloads e espaço ocupado

- Consulta do espaço usado por obra, por fonte e no total.
- Exclusão de downloads pelo usuário (por capítulo, obra ou fonte).
- Marcação “manter offline” (protegido): downloads protegidos não são removidos pela limpeza comum de cache (RN-033).
- Downloads online são diferenciados dos arquivos locais importados.

---

# 14. Regras de negócio

| Código | Regra | Status |
|---|---|---|
| RN-001 | A biblioteca local não exige cadastro. | ✅ |
| RN-002 | **(2.1)** As pastas cadastradas são escaneadas automaticamente ao abrir o app, sem copiar arquivos e ignorando repetidos (hash). Sem acesso concedido aos arquivos, não escaneia nem pede permissão sozinho. O escaneamento manual continua disponível. (Antes: só mediante solicitação.) | ✅ |
| RN-003 | O escaneamento é recursivo por padrão. | ✅ |
| RN-004 | Pastas vazias não geram obras. | ✅ |
| RN-005 | Imagens em diretórios diferentes formam obras independentes. | ✅ |
| RN-006 | Uma pasta com uma imagem pode representar uma obra válida. | ✅ |
| RN-007 | Arquivos originais nunca são alterados automaticamente. | ✅ (verificado por teste) |
| RN-008 | Obras duplicadas não devem ser cadastradas novamente. | ✅ |
| RN-009 | Metadados locais devem ser preservados quando a origem ficar indisponível. | ✅ |
| RN-010 | O leitor abre na última página válida. | ✅ |
| RN-011 | O progresso é salvo automaticamente. | ✅ |
| RN-012 | Conclusão da obra é independente do percentual de leitura. | ✅ (modelo e UI) |
| RN-013 | A primeira página aparece isoladamente no modo de páginas duplas. | ✅ |
| RN-014 | As teclas de volume só controlam a leitura quando o leitor está ativo. | ✅ |
| RN-015 | A direção de leitura não modifica a função das teclas de volume. | ✅ |
| RN-016 | O Bubble Zoom permanece desativado até ativação explícita. | ✅ (padrão persistido) |
| RN-017 | As preferências do Bubble Zoom são persistidas. | ✅ |
| RN-018 | O elemento ampliado permanece visível enquanto a sequência estiver pausada. | ⏳ Fase 5 |
| RN-019 | A ordem incerta de leitura exige intervenção do usuário. | ⏳ Fase 5 |
| RN-020 | Os recortes são armazenados separadamente dos originais. | ✅ (verificado por teste) |
| RN-021 | O Drive não é modificado durante a leitura. | ⏳ Fase 6 |
| RN-022 | A limpeza do cache não exclui dados de leitura. | ⏳ Fase 6 |
| RN-023 | A restauração não deve gerar duplicações. | ⏳ Fase 6 |
| RN-024 | Os recortes não entram no backup por padrão. | ⏳ Fase 6 |
| **RN-025** | LOCAL e ONLINE funcionam como áreas independentes. | ⏳ |
| **RN-026** | A biblioteca local continua funcionando sem internet. | ✅ (hoje o app é 100% offline) |
| **RN-027** | A pesquisa online utiliza apenas fontes habilitadas. | ⏳ |
| **RN-028** | As fontes devem respeitar suas políticas e permissões; o Komi não contorna paywalls, autenticação, DRM ou restrições técnicas. | ⏳ |
| **RN-029** | O usuário pode adicionar fontes compatíveis (adaptador existente + configuração declarativa). | ⏳ |
| **RN-030** | Adicionar uma obra online à biblioteca não implica download automático. | ⏳ |
| **RN-031** | O progresso local e o online são independentes; nunca são fundidos automaticamente. | ⏳ |
| **RN-032** | Downloads respeitam as permissões da fonte. | ⏳ |
| **RN-033** | Downloads protegidos para uso offline não são removidos pela limpeza comum de cache. | ⏳ |
| **RN-034** | O aplicativo identifica claramente a origem do conteúdo. | ⏳ |
| **RN-035** | A indisponibilidade de uma fonte não compromete a biblioteca local. | ⏳ |
| **RN-036** | O Bubble Zoom só funciona quando houver acesso tecnicamente permitido às imagens; o processamento é local ao aparelho. | ⏳ |
| **RN-037** | Fontes de portais web de terceiros são adaptadores modulares desacoplados do núcleo do leitor; falhas de parsing ou indisponibilidade não podem comprometer outras fontes nem a biblioteca local. | ⏳ |
| **RN-038** | Nenhum adaptador implementa quebra de DRM, bypass de login pago ou contorno de paywall. | ⏳ |

---

# 15. Modelo de dados

O banco de dados local utiliza **SQLite via Drift** ✅, com migrações versionadas, snapshots de esquema em `drift_schemas/` e testes de migração gerados por `drift_dev make-migrations` ✅.

**Convenções implementadas:**
- Nomes de tabelas e colunas em `snake_case`.
- Enums gravados como texto com o nome do valor em `camelCase` (ex.: `ltr`, `localCbz`). Os valores em MAIÚSCULAS da versão 1.0 (`LTR`, `SINGLE`…) correspondem a esses nomes.
- Páginas são índices iniciados em **0**; a interface exibe `página + 1`.
- `PRAGMA foreign_keys = ON` em toda abertura; preferências padrão semeadas de forma idempotente.

**Versões do esquema:**

| Versão | Conteúdo | Status |
|---|---|---|
| v1 | 12 entidades da especificação 1.0 + `library_folders`, `page_view_states`, `reading_history`, colunas `fingerprint`, `series_number`, `library_folder_id`. | ✅ |
| v2 | `app_preferences` (chave-valor). | ✅ (migração v1→v2 testada com preservação de dados) |
| v3 | Entidades do módulo ONLINE (15.3). | ⏳ Fase 7 |
| v4+ | Coleções/marcadores para obras online, `comics.category` (se aprovados — D-ON-14, D-ON-16). | ⏳ |

## 15.1 Entidades da área LOCAL (versão 1.0, preservadas)

### Comic (`comics`) ✅

Representa uma obra cadastrada a partir de arquivo local ou do Drive.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| title | TEXT | Título |
| original_title | TEXT | Título original, se disponível |
| description | TEXT | Descrição |
| cover_path | TEXT | Caminho da miniatura de capa (armazenamento interno) |
| source_type | TEXT | `localFolder`, `localCbz`, `localCbr` ou `drive` (detalha o LOCAL/DRIVE da 1.0) |
| source_path | TEXT | Caminho ou identificador da origem |
| source_identifier | TEXT | Identificador único da origem (UNIQUE) |
| fingerprint | TEXT | *(acréscimo v1)* Impressão digital do conteúdo (RF-005) |
| series_id | INTEGER | Série associada (FK, `SET NULL`) |
| series_number | REAL | *(acréscimo v1)* Posição na série |
| library_folder_id | INTEGER | *(acréscimo v1)* Pasta de origem (FK, `SET NULL`) |
| author | TEXT | Autor |
| artist | TEXT | Artista |
| publisher | TEXT | Editora |
| genre | TEXT | Gênero |
| page_count | INTEGER | Quantidade de páginas |
| is_favorite | BOOLEAN | Favorito |
| is_read_later | BOOLEAN | Ler depois |
| is_available | BOOLEAN | Disponibilidade da origem |
| is_completed | BOOLEAN | Conclusão manual |
| created_at | DATETIME | Data de cadastro |
| updated_at | DATETIME | Última atualização |

Índices: `title`, `fingerprint`, `created_at`.

### ReadingProgress (`reading_progress`) ✅

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra associada (UNIQUE, FK `CASCADE`) |
| current_page | INTEGER | Última página |
| highest_page | INTEGER | Página mais avançada |
| progress_percent | REAL | Percentual |
| zoom_scale | REAL | Zoom atual |
| pan_x | REAL | Posição horizontal |
| pan_y | REAL | Posição vertical |
| last_read_at | DATETIME | Última leitura |
| updated_at | DATETIME | Atualização |

O estado deverá permitir recuperação de posições inválidas por meio de um registro anterior válido.

### ReadingStateHistory (`reading_state_history`) ✅

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra |
| page | INTEGER | Página |
| zoom_scale | REAL | Escala |
| pan_x | REAL | Posição horizontal |
| pan_y | REAL | Posição vertical |
| saved_at | DATETIME | Data de salvamento |
| is_valid | BOOLEAN | Estado validado |

Limitado aos 20 estados mais recentes por obra.

### Collection (`collections`) ✅ tabela · ⏳ funcionalidade

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| name | TEXT | Nome |
| description | TEXT | Descrição |
| created_at | DATETIME | Criação |

### CollectionComic (`collection_comics`) ✅ tabela · ⏳ funcionalidade

| Campo | Tipo | Descrição |
|---|---|---|
| collection_id | INTEGER | Coleção |
| comic_id | INTEGER | Obra |
| position | INTEGER | Ordem |

Relacionamento N:N, chave primária composta.

### Series (`series`) ✅

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| name | TEXT | Nome (UNIQUE) |
| description | TEXT | Descrição |

### Bookmark (`bookmarks`) ✅ tabela · ⏳ funcionalidade

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra |
| page_number | INTEGER | Página |
| title | TEXT | Título |
| note | TEXT | Anotação |
| created_at | DATETIME | Criação |
| updated_at | DATETIME | Atualização |

### Crop (`crops`) ✅ tabela · ⏳ funcionalidade

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra |
| page_number | INTEGER | Página |
| image_path | TEXT | Caminho do recorte |
| created_at | DATETIME | Criação |

### ReaderSettings (`reader_settings`) ✅

Linha única (`id = 1`). **Compartilhada entre LOCAL e ONLINE.**

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| reading_direction | TEXT | `ltr` ou `rtl` |
| page_mode | TEXT | `single` ou `double` |
| fit_mode | TEXT | `page`, `width`, `height` ou `original` |
| volume_keys_enabled | BOOLEAN | Teclas de volume |
| bubble_zoom_enabled | BOOLEAN | Bubble Zoom |
| bubble_zoom_mode | TEXT | `auto` ou `manual` |
| bubble_zoom_speed | REAL | Velocidade (0 a 1) |
| updated_at | DATETIME | Atualização |

### BubbleZoomCategory (`bubble_zoom_categories`) ✅

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| settings_id | INTEGER | Configuração (FK) |
| category | TEXT | Tipo de elemento |
| is_enabled | BOOLEAN | Ativado |

UNIQUE (`settings_id`, `category`). Categorias: `speech`, `thought`, `narration`, `caption`, `narrativeText` *(acréscimo: “Textos narrativos” do RF-013)*, `onomatopoeia`.

### ScanHistory (`scan_history`) ✅

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| root_path | TEXT | Diretório escaneado |
| started_at | DATETIME | Início |
| finished_at | DATETIME | Finalização |
| files_found | INTEGER | Obras candidatas encontradas |
| comics_added | INTEGER | Obras adicionadas |
| errors_count | INTEGER | Erros |
| status | TEXT | `running`, `completed`, `completedWithErrors`, `failed`, `cancelled` |

### BackupHistory (`backup_history`) ✅ tabela · ⏳ funcionalidade

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| operation | TEXT | `backup` ou `restore` |
| destination | TEXT | Destino |
| file_path | TEXT | Local do arquivo |
| status | TEXT | Resultado |
| created_at | DATETIME | Data |

## 15.2 Acréscimos da implementação (versões 1 e 2) ✅

| Entidade | Campos | Motivo |
|---|---|---|
| LibraryFolder (`library_folders`) | id, path (UNIQUE), recursive, created_at, last_scanned_at | Diretórios autorizados e opção de subpastas (RF-003). |
| PageViewState (`page_view_states`) | comic_id, page (PK composta), zoom_scale, pan_x, pan_y, updated_at | Zoom e posição **por página** (RF-008). |
| ReadingHistory (`reading_history`) | id, comic_id, opened_at | Histórico de aberturas (RF-025). |
| AppPreference (`app_preferences`) | key (PK), value | Preferências gerais (RF-040). |

## 15.3 Entidades do módulo ONLINE (2.0) ⏳ esquema v3

Princípio: **separar** catálogo online e biblioteca local, **reaproveitar** o que é comum (preferências do leitor, Bubble Zoom, séries não se aplicam) e **referenciar** entre as áreas por tabelas de vínculo. Catálogo online **não** é espelhado no banco: só são persistidas obras com as quais o usuário interagiu (favoritou, adicionou à biblioteca, leu, baixou ou vinculou). Resultados de pesquisa e listagens ficam em memória/cache HTTP (D-ON-4).

### OnlineSource (`online_sources`)

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| adapter_type | TEXT | Tipo de adaptador (ex.: `opds`, ou o identificador de uma API validada). Corresponde ao `source_type` proposto; renomeado para não confundir com `comics.source_type`. |
| name | TEXT | Nome exibido |
| base_url | TEXT | Endereço base |
| languages | TEXT | Idiomas oferecidos (lista de códigos BCP 47, ex.: `pt-BR,en`). Substitui `language` singular: fontes podem ser multilíngues. |
| categories | TEXT | Categorias oferecidas (`manga,manhwa,manhua,comic`) |
| is_builtin | BOOLEAN | Pré-configurada pelo Komi |
| is_enabled | BOOLEAN | Habilitada pelo usuário |
| is_available | BOOLEAN | Resultado da última verificação |
| allows_download | BOOLEAN | Download autorizado pela fonte |
| last_checked_at | DATETIME | Última verificação |
| last_error | TEXT | Último erro de conexão/compatibilidade |
| version | TEXT | Versão da definição da fonte |
| config | TEXT | Configuração não sensível (JSON). Credenciais ficam no armazenamento seguro, nunca aqui. |
| created_at | DATETIME | Criação |
| updated_at | DATETIME | Atualização |

Restrições: UNIQUE (`adapter_type`, `base_url`).

### OnlineComic (`online_comics`)

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| source_id | INTEGER | Fonte (FK, `RESTRICT` — ver D-ON-11) |
| source_identifier | TEXT | Identificador da obra na fonte |
| title | TEXT | Título |
| original_title | TEXT | Título original |
| description | TEXT | Sinopse |
| cover_url | TEXT | URL da capa |
| language | TEXT | Idioma do conteúdo selecionado (código da fonte) |
| original_language | TEXT | Idioma original (apoio à categoria) |
| category | TEXT | `manga`, `manhwa`, `manhua`, `comic`, `other` |
| category_inferred | BOOLEAN | Categoria inferida, não informada pela fonte |
| author | TEXT | Autor |
| artist | TEXT | Artista |
| genres | TEXT | Gêneros (lista) |
| publication_status | TEXT | Em andamento, concluída… (quando disponível) |
| content_rating | TEXT | Classificação de conteúdo informada pela fonte (D-ON-8) |
| chapter_count | INTEGER | Quantidade de capítulos conhecida |
| is_favorite | BOOLEAN | Favorito online |
| in_library | BOOLEAN | Adicionada à biblioteca LOCAL (RF-064) |
| added_to_library_at | DATETIME | Data da inclusão |
| is_available_at_source | BOOLEAN | Continua existindo na fonte |
| last_synced_at | DATETIME | Última atualização a partir da fonte |
| created_at | DATETIME | Criação |
| updated_at | DATETIME | Atualização |

Restrições: UNIQUE (`source_id`, `source_identifier`). Índices: `in_library`, `is_favorite`, `title`.

### OnlineChapter (`online_chapters`)

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| online_comic_id | INTEGER | Obra (FK `CASCADE`) |
| source_chapter_id | TEXT | Identificador do capítulo na fonte |
| title | TEXT | Título |
| chapter_number | REAL | Número (permite 10.5) |
| volume | TEXT | Volume, se houver |
| language | TEXT | Idioma do capítulo |
| scanlator | TEXT | Grupo/tradutor, quando informado |
| page_count | INTEGER | Páginas, quando conhecido |
| is_readable_in_app | BOOLEAN | Falso para capítulos de leitura externa |
| external_url | TEXT | Endereço para leitura externa |
| published_at | DATETIME | Publicação |
| created_at | DATETIME | Criação |
| updated_at | DATETIME | Atualização |

Restrições: UNIQUE (`online_comic_id`, `source_chapter_id`). Índice: (`online_comic_id`, `chapter_number`).

### OnlineReadingProgress (`online_reading_progress`)

**Uma linha por capítulo** (a proposta previa uma por obra). Motivo: a lista de capítulos precisa do estado lido/parcial de cada capítulo; o “último capítulo lido” da obra é o de `last_read_at` mais recente, e o **histórico online** é derivado desta tabela, sem tabela extra.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| online_comic_id | INTEGER | Obra (FK `CASCADE`) |
| chapter_id | INTEGER | Capítulo (FK `CASCADE`, UNIQUE) |
| current_page | INTEGER | Última página |
| highest_page | INTEGER | Página mais avançada |
| progress_percent | REAL | Percentual do capítulo |
| is_completed | BOOLEAN | Capítulo lido (manual ou automático) |
| last_read_at | DATETIME | Última leitura |
| updated_at | DATETIME | Atualização |

Índice: (`online_comic_id`, `last_read_at`). A recuperação de estado inválido segue o RF-010 (validação contra `page_count`; na falta, primeira página).

### Download (`downloads`)

Os campos `source_id` e `online_comic_id` da proposta **não são armazenados** porque são deriváveis de `chapter_id` (capítulo → obra → fonte), evitando dados redundantes e inconsistências.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| chapter_id | INTEGER | Capítulo (FK `CASCADE`, UNIQUE) |
| local_path | TEXT | Pasta no armazenamento interno do app |
| file_size | INTEGER | Bytes ocupados |
| page_count | INTEGER | Páginas esperadas |
| downloaded_pages | INTEGER | Páginas concluídas (retomada) |
| download_status | TEXT | `queued`, `downloading`, `paused`, `completed`, `failed` |
| keep_offline | BOOLEAN | Protegido contra limpeza (RN-033). Corresponde ao `is_available_offline` proposto; a disponibilidade em si é `download_status = completed`. |
| error_message | TEXT | Último erro |
| created_at | DATETIME | Criação |
| updated_at | DATETIME | Atualização |

### ComicSourceLink (`comic_source_links`)

Vínculo, confirmado pelo usuário, entre uma obra **local** (arquivo/Drive) e sua correspondente **online**. Não funde progressos (RN-031). `source_id` não é armazenado (derivável de `online_comic_id`).

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| local_comic_id | INTEGER | Obra local (FK `CASCADE`) |
| online_comic_id | INTEGER | Obra online (FK `CASCADE`) |
| created_at | DATETIME | Criação |

Restrições: UNIQUE (`local_comic_id`, `online_comic_id`).

### Avaliação de reaproveitamento (sem duplicar tabelas locais)

| Necessidade online | Decisão |
|---|---|
| Preferências de leitura e Bubble Zoom | Reaproveita `reader_settings` e `bubble_zoom_categories`. |
| Favoritos / biblioteca | Flags em `online_comics` (`is_favorite`, `in_library`); não cria linhas em `comics`. |
| Histórico online | Derivado de `online_reading_progress`; não cria tabela. |
| Zoom por página online | Não persistido na primeira entrega online (páginas remotas mudam com mais frequência). Reavaliar depois. |
| Coleções com obras online | Planejado (v4): `collection_comics.online_comic_id` anulável + CHECK “exatamente uma obra”. D-ON-14. |
| Marcadores em capítulos online | Planejado (v4): `bookmarks.online_chapter_id` anulável + CHECK. D-ON-14. |
| Imagens online (capas e páginas) | Cache em disco gerenciado, fora do banco (D-ON-3). |

## 15.4 Relacionamentos

```text
LOCAL
Series 1:N Comic
LibraryFolder 1:N Comic
Comic 1:1 ReadingProgress
Comic 1:N ReadingStateHistory
Comic 1:N PageViewState
Comic 1:N ReadingHistory
Comic 1:N Bookmark
Comic 1:N Crop
Comic N:N Collection  (via CollectionComic)
ReaderSettings 1:N BubbleZoomCategory

ONLINE (2.0)
OnlineSource 1:N OnlineComic
OnlineComic 1:N OnlineChapter
OnlineChapter 1:1 OnlineReadingProgress
OnlineChapter 1:1 Download

INTEGRAÇÃO
Comic N:N OnlineComic  (via ComicSourceLink)

COMPARTILHADO
ReaderSettings / BubbleZoomCategory → leitor LOCAL e ONLINE
AppPreference → preferências gerais
```

Observações:

- A relação entre Comic e Collection será implementada por tabela intermediária. ✅
- ReadingProgress deverá possuir restrição de unicidade por obra. ✅
- O cadastro de uma obra deverá possuir identificador estável para controle de duplicidade. ✅
- Os caminhos dos arquivos deverão ser tratados de forma segura. ✅ (inclui proteção contra *zip slip* na extração)
- O banco deverá utilizar chaves estrangeiras e migrações versionadas. ✅
- Os registros de progresso deverão ser preservados quando a origem da obra ficar indisponível. ✅
- **(2.0)** Remover uma fonte não pode apagar silenciosamente obras na biblioteca, favoritos ou downloads protegidos (D-ON-11).

---

# 16. Requisitos não funcionais

## RNF-001 — Desempenho

- A biblioteca deverá carregar de maneira eficiente.
- O leitor deverá apresentar transições suaves.
- O carregamento de imagens deverá evitar travamentos.
- O escaneamento deverá ocorrer sem bloquear a interface. ✅
- O processamento de imagens deverá considerar o consumo de memória. ✅ (capas decodificadas já reduzidas)
- **(2.0)** Pesquisa online em paralelo com tempo limite por fonte; pré-carregamento limitado de páginas.

## RNF-002 — Confiabilidade

- Falhas em um arquivo não deverão interromper o processamento de outros arquivos. ✅
- O progresso deverá ser salvo continuamente.
- O aplicativo deverá recuperar estados inválidos.
- As migrações do banco deverão preservar os dados existentes. ✅ (teste v1→v2)
- **(2.0)** Falhas de rede ou de fonte não afetam a área LOCAL (RN-035); downloads retomáveis.

## RNF-003 — Segurança e privacidade

- O aplicativo deverá respeitar permissões de armazenamento do Android. ✅
- A autenticação do Google deverá utilizar OAuth 2.0.
- Tokens deverão ser armazenados com proteção adequada.
- O acesso ao Drive deverá respeitar as permissões concedidas.
- **(2.0)** Credenciais de fontes em armazenamento seguro; nunca no banco, em logs ou no backup.
- **(2.0)** Nenhum dado pessoal do usuário é enviado às fontes (User-Agent genérico do Komi, sem e-mail ou identificadores).
- **(2.0)** Conexões apenas por HTTPS, exceto fontes personalizadas em rede local explicitamente aceitas pelo usuário (ex.: servidor OPDS doméstico).
- **(2.0)** Nenhum código de terceiros é baixado e executado.

## RNF-004 — Usabilidade

- Interface limpa e intuitiva.
- Controles acessíveis.
- Navegação simples.
- Configurações persistentes.
- Feedback visual discreto.
- Prioridade para a experiência de leitura.
- **(2.0)** Separação visual inequívoca entre LOCAL e ONLINE; identificação de idioma e origem sempre visível.

## RNF-005 — Compatibilidade

- Desenvolvimento inicial voltado para Android (`minSdk 24`, Android 7.0). ✅
- Compatibilidade com diferentes resoluções.
- Suporte às versões Android definidas na configuração final do projeto.
- Tratamento de diferentes proporções de tela.
- **(2.0)** Bibliotecas nativas alinhadas a 16 KB (Android 15+ e Google Play). ✅ Verificado com `llvm-readelf`: todas as bibliotecas de 64 bits do APK com alinhamento ≥ 16 KB.

## RNF-006 — Manutenibilidade

- Código organizado por funcionalidades. ✅
- Separação de responsabilidades. ✅
- Reutilização de componentes. ✅
- Testes unitários e de integração. ✅
- Documentação técnica atualizada. ✅
- **(2.0)** Adaptadores de fonte isolados por contrato; adicionar um adaptador não altera o leitor nem a área LOCAL.

## RNF-007 — Conformidade de conteúdo (2.0)

- Cada fonte pré-configurada deve ter registro da verificação de termos de uso (data, link dos termos, o que é permitido: leitura no app, download, atribuição exigida).
- Atribuições exigidas pelas fontes (ex.: crédito à fonte e ao grupo de tradução) são exibidas.
- Classificação de conteúdo respeitada conforme D-ON-8.

---

# 17. Funcionalidades fora do escopo inicial

Não fazem parte da primeira versão:

- Sistema de contas obrigatório.
- Bloqueio interno do aplicativo.
- Notificações de lembrete.
- Rede social.
- Rankings de leitores.
- Sincronização de progresso entre dispositivos.
- Leitura de PDF na primeira entrega.
- **(2.0)** Extensões/plugins com código executável de terceiros.
- **(2.0)** Qualquer mecanismo para contornar paywall, autenticação, DRM ou restrições técnicas.
- **(2.0)** Extração genérica de conteúdo de sites arbitrários (*scraping* de URLs quaisquer).
- **(2.0)** Sincronização de progresso com serviços externos (rastreadores de leitura).
- **(2.0)** Notificações de novos capítulos (pode ser avaliado depois).
- **(2.0)** Mesclagem automática de progresso entre LOCAL e ONLINE.

Esses recursos poderão ser avaliados futuramente, sem comprometer a arquitetura inicial.

---

# 18. Estratégia de testes

## 18.1 Testes unitários

Deverão contemplar:

- Cálculo de progresso. ✅
- Ordenação natural de páginas. ✅
- Identificação de duplicidade. ✅
- Regras de escaneamento. ✅
- Cálculo de enquadramento. ✅ (ajuste, limites, zoom focal e adaptativo)
- Regras de páginas duplas. ✅
- Persistência de configurações. ✅
- Regras de recuperação do progresso. ✅
- Zonas de toque por direção de leitura. ✅
- Pesquisa, filtros e ordenação da biblioteca. ✅
- Revinculação de obras. ✅
- Coleções, séries, marcadores, recortes e histórico (repositórios). ✅
- Seleção de recorte (alças, limites, pixels) e geração do PNG. ✅
- Agrupamento de séries. ✅
- Migrações do banco com preservação de dados. ✅
- **(2.0)** Adaptadores de fonte com respostas gravadas (*fixtures*), sem rede real.
- **(2.0)** Priorização pt-BR e identificação de idioma (nunca rotular como português o que não é).
- **(2.0)** Agregador de pesquisa: tempo limite e falha isolada por fonte.
- **(2.0)** Independência dos progressos local e online.

## 18.2 Testes de integração

Deverão contemplar:

- Importação de CBZ. ✅ (no aparelho)
- Importação de CBR. ✅ (no aparelho: RAR4 *stored*, RAR5, RAR5 sólido; RAR4 **comprimido** ainda sem amostra real)
- Leitura de pastas de imagens. ✅ (no aparelho)
- Acesso ao SQLite. ✅
- Recuperação de estado. ✅
- Leitor de ponta a ponta no aparelho (toques, arraste, volume, controles, zoom salvo, página dupla, RTL, retomada, CBZ extraído). ✅
- Organização de ponta a ponta no aparelho (séries, ler depois, coleções, marcador, recorte, histórico). ✅
- Integração com Google Drive. ⏳
- Backup e restauração. ⏳
- Permissões Android. ⏳ (fluxo implementado, sem teste automatizado)
- **(2.0)** Fluxo ONLINE completo contra servidor de teste local (ex.: OPDS servido no ambiente de testes).
- **(2.0)** Leitura offline de capítulo baixado sem rede.
- **(2.0)** Limpeza de cache preservando downloads protegidos.

**Infraestrutura existente:** `integration_test/` roda no aparelho com o flavor **`itest`** (`flutter test integration_test --flavor itest -d <aparelho>`), um app separado (`dev.komi.komi.itest`) para nunca apagar os dados do app do usuário (D15). Usa arquivos de teste gerados (RAR4 criado por script, RAR5, RAR5 sólido, ZIP com extensão `.cbr`, CBZ, CBZ corrompido) e uma biblioteca de exemplo criada no diretório temporário do app — nada fora dele é tocado.

## 18.3 Testes do Bubble Zoom

Deverão verificar:

- Detecção de balões.
- Detecção de caixas narrativas.
- Ordem de leitura.
- Ampliação sem cortes.
- Transições entre elementos.
- Velocidade configurada.
- Pausa por pressão prolongada.
- Retomada automática.
- Seleção manual.
- Correção de regiões.
- **(2.0)** Comportamento com páginas online não processáveis (leitor segue normal).

## 18.4 Testes de usabilidade

Deverão verificar:

- Facilidade de navegação.
- Leitura em telas pequenas.
- Conforto no uso do zoom.
- Comportamento das teclas de volume.
- Clareza dos controles.
- Áreas de toque ≥ 48 dp (`androidTapTargetGuideline`) em todas as telas, incluindo leitor, recorte e folhas. ✅ (automatizado)
- Facilidade de organização da biblioteca.
- **(2.0)** Clareza da separação LOCAL × ONLINE e da identificação de origem e idioma.

---

# 19. Ordem recomendada de desenvolvimento

A implementação deverá ocorrer em etapas, priorizando a construção de uma versão funcional antes de incorporar recursos avançados. Cada fase termina com `flutter analyze` limpo, testes passando, validação no aparelho e commit.

## Fase 1 — Fundação ✅ Concluída (commit `8eaa7cb`)

- Configuração Flutter. ✅
- Estrutura de pastas. ✅
- Tema visual. ✅
- Navegação. ✅
- Banco SQLite. ✅
- Entidades e repositórios. ✅

## Fase 2 — Biblioteca local ✅ Concluída (aguardando validação do usuário no aparelho)

- Seleção de diretórios. ✅
- Permissões Android. ✅
- Escaneamento. ✅
- Identificação de arquivos. ✅
- Cadastro de obras. ✅
- Capas e metadados. ✅
- Controle de duplicidade. ✅
- Biblioteca (grade/lista, pesquisa, filtros, ordenação), tela inicial, detalhes da obra, edição, revinculação. ✅ (antecipados por dependerem diretamente do cadastro)

**Validação pendente pelo usuário:** conceder acesso aos arquivos, adicionar uma pasta real e escanear. D-CBR resolvida (D12).

## Fase 3 — Leitor compartilhado ✅ Concluída (aguardando validação do usuário no aparelho)

- **(2.0)** Reorganizar a navegação em **Local | Online | Ajustes** (RF-054, RF-072); a área Online fica com uma tela informativa até a Fase 7.
- **(2.0)** Leitor sobre as abstrações `PageProvider` e `ProgressTracker` (seção 3.2), já preparado para capítulos online.
- Abertura de obras.
- Renderização de imagens.
- Navegação.
- Direção LTR/RTL.
- Página única e dupla.
- Zoom.
- Salvamento de progresso.
- Teclas de volume, miniaturas, preferências de leitura, escolha de capa (RF-004).

## Fase 4 — Organização (LOCAL) ✅ Concluída (aguardando validação do usuário no aparelho)

- Favoritos (✅ básico).
- Ler depois (✅ básico) e seção dedicada.
- Histórico.
- Coleções.
- Séries.
- Marcadores.
- Anotações.
- Recortes.
- **(2.0)** Adicionar obra manualmente (RF-073).

## Fase 5 — Bubble Zoom 🔬 Em andamento (pesquisa concluída; aguardando decisões D-BZ-1 a D-BZ-4)

- Pesquisa e validação da tecnologia de detecção: ✅ relatório em `docs/fase5_viabilidade_bubble_zoom.md` (recomendação: modelo ONNX Apache-2.0 + baseline clássico; benchmark pendente).
- Identificação de regiões.
- Enquadramento.
- Modo manual.
- Modo automático.
- Controle de velocidade.
- Pausa e retomada.
- Correção manual.

## Fase 6 — Drive, armazenamento e backup

- Google Drive.
- Download sob demanda.
- Cache.
- Gerenciamento de espaço.
- Backup.
- Restauração.
- Exportação.

## Fase 7 — ONLINE: fontes e catálogo (2.0)

- Esquema v3 (seção 15.3) com migração testada.
- Cliente HTTP comum, cache de imagens, limite de requisições.
- Contrato `SourceAdapter`, `SourceRegistry`, `SourceManager`.
- Primeiro adaptador: **OPDS** (fontes personalizadas do próprio usuário).
- Fontes pré-configuradas aprovadas em D-ON-1.
- Explorar, categorias, pesquisa agregada com prioridade pt-BR, detalhes e capítulos.
- Gerenciamento e verificação de fontes.

## Fase 8 — ONLINE: leitura e integração (2.0)

- Leitor online (`PageProvider` de rede).
- Progresso, histórico e favoritos online.
- Adicionar à biblioteca LOCAL, identificação de origem, vínculo local ↔ online.
- Bubble Zoom em páginas online (se a Fase 5 estiver concluída).

## Fase 9 — ONLINE: downloads offline (2.0)

- Fila de downloads, retomada, armazenamento organizado.
- Leitura offline.
- Gerenciamento de espaço e proteção “manter offline”.
- Integração com a limpeza de cache (RF-038).

## Fase 10 — Refinamento e distribuição

- Testes de desempenho.
- Testes em diferentes dispositivos.
- Correções.
- Otimização de memória.
- Ajustes de interface.
- Verificação de alinhamento 16 KB e políticas da Google Play (incluindo revisão das fontes online).
- Preparação para distribuição Android.

> A ordem das Fases 5 a 9 pode ser ajustada (ver D-ON-10): o módulo ONLINE não depende do Bubble Zoom nem do Drive.

---

# 20. Critérios de aceite

## 20.1 Primeira versão — área LOCAL

A primeira versão funcional será considerada apta para validação quando:

| # | Critério | Status |
|---|---|---|
| 1 | O aplicativo abrir normalmente no Android. | ✅ |
| 2 | O usuário conseguir adicionar diretórios locais. | ✅ (validado pelo usuário) |
| 3 | O escaneamento encontrar obras compatíveis. | ✅ (teste no aparelho) |
| 4 | CBZ, CBR e pastas de imagens puderem ser abertas. | ✅ |
| 5 | A biblioteca exibir as obras cadastradas. | ✅ (validado pelo usuário) |
| 6 | A pesquisa e a organização funcionarem. | ✅ |
| 7 | O leitor permitir navegação entre páginas. | ✅ |
| 8 | O zoom funcionar adequadamente. | ✅ (validação de conforto pelo usuário pendente) |
| 9 | O progresso for salvo e recuperado. | ✅ |
| 10 | As configurações de leitura forem persistidas. | ✅ |
| 11 | Arquivos originais permanecerem intactos. | ✅ (teste automatizado) |
| 12 | Obras indisponíveis preservarem seus metadados e progresso. | ✅ |
| 13 | **(2.0)** O APK não contiver bibliotecas nativas desalinhadas de 16 KB. | ✅ |

O Bubble Zoom deverá possuir critérios de aceite próprios, considerando a qualidade real da identificação automática e a validação com páginas variadas.

## 20.2 Módulo ONLINE (2.0)

O módulo ONLINE será considerado apto para validação quando:

1. A navegação exibir LOCAL e ONLINE como áreas distintas, preservando o estado de cada uma ao alternar.
2. A área LOCAL funcionar integralmente com o aparelho sem internet.
3. Pelo menos uma fonte compatível (pré-configurada aprovada ou OPDS do usuário) puder ser adicionada, testada, desativada, atualizada e removida.
4. Uma URL incompatível for recusada com mensagem clara.
5. A pesquisa consultar apenas fontes habilitadas, priorizar pt-BR e identificar corretamente o idioma de cada resultado.
6. Uma fonte fora do ar não impedir resultados das demais nem afetar a biblioteca local.
7. Detalhes e capítulos forem exibidos, e um capítulo puder ser lido no leitor compartilhado (zoom, LTR/RTL, gestos, progresso).
8. O progresso online for salvo por capítulo, recuperado e mantido separado do progresso local.
9. Uma obra online puder ser adicionada à biblioteca sem baixar conteúdo, com a origem identificada.
10. Em fonte que permita download, um capítulo puder ser baixado, lido sem conexão e excluído; downloads protegidos sobreviverem à limpeza de cache.
11. Em fonte que não permita download, a opção não for exibida.
12. Nenhuma credencial aparecer no banco, nos logs ou no backup.

---

# 21. Diretrizes de desenvolvimento

1. Implementar uma funcionalidade por vez.
2. Manter o projeto compilável durante as etapas.
3. Executar `flutter analyze` após alterações relevantes.
4. Criar testes para regras importantes.
5. Não modificar arquivos originais durante a leitura.
6. Não antecipar funcionalidades sem validar a etapa anterior.
7. Não substituir requisitos definidos sem justificativa técnica.
8. Documentar mudanças na arquitetura e no banco.
9. Utilizar migrações sempre que o modelo de dados for alterado.
10. Priorizar a estabilidade do leitor antes dos recursos avançados.
11. **(2.0)** Não integrar nenhuma fonte online sem registro da verificação de termos (RNF-007).
12. **(2.0)** Testar adaptadores com respostas gravadas; nunca depender de rede real nos testes unitários.
13. **(2.0)** Verificar o alinhamento de 16 KB do APK a cada nova dependência nativa.

---

# 22. Registro de decisões

| Código | Decisão | Data | Origem |
|---|---|---|---|
| D1 | Acesso ao armazenamento por **“acesso a todos os arquivos”** (`MANAGE_EXTERNAL_STORAGE`) no Android 11+ e `READ_EXTERNAL_STORAGE` no Android ≤ 10, com leitura via `dart:io`. Explicação ao usuário antes da solicitação. Implica justificativa na Google Play caso o app seja publicado lá. | 2026-11-26 | Aprovado pelo usuário |
| D2 | `minSdk 24` (Android 7.0). | 2026-11-26 | Aprovado |
| D3 | `applicationId` / namespace `dev.komi.komi`. | 2026-11-26 | Aprovado |
| D4 | Git, com commit ao fim de cada fase. | 2026-11-26 | Aprovado |
| D5 | Testes em aparelho físico via USB (Samsung SM-S731B, Android 17 / API 37, páginas de 4 KB). | 2026-11-26 | Aprovado |
| D6 | Direção de leitura padrão: esquerda → direita (provisória). | 2026-11-26 | Usuário |
| D7 | Drift e Riverpod confirmados como camada de persistência e de estado. | 2026-11-26 | Implementação |
| D8 | `permission_handler` substituído por canal nativo próprio (`dev.komi/system`). | 2026-11-26 | Implementação (incompatibilidade de compileSdk) |
| D9 | Formato real de arquivos compactados detectado pela assinatura, não pela extensão. | 2026-11-26 | Implementação |
| D10 | Revinculação automática de obras movidas quando a impressão digital coincide com exatamente uma obra indisponível. | 2026-11-26 | Implementação (RF-005) |
| D11 | Escaneamento verifica a disponibilidade de **todas** as obras locais antes de processar as pastas (permite revincular obras movidas entre pastas). | 2026-11-26 | Implementação |
| D12 | **D-CBR resolvida:** `libarchive-android` 1.1.7 (libarchive 3.8.8, Maven Central), bibliotecas alinhadas a 16 KB. Substitui o 7-Zip-JBinding-4Android (4 KB). Entradas vazias não têm os dados lidos (contorna falha do libarchive em RAR5 sólido) e uma entrada ilegível não interrompe a extração das demais. | 2026-11-26 | Aprovado pelo usuário + validação no aparelho |
| D13 | `compileSdk 37` (exigência do libarchive-android 1.1.7). `targetSdk` segue o padrão do Flutter. | 2026-11-26 | Implementação |
| D14 | Recomendações do módulo ONLINE **aprovadas**: D-ON-1 a D-ON-9, D-ON-11 a D-ON-14 e D-ON-16 conforme a seção 23.2; D-ON-10 mantém a ordem atual das fases; numeração RF-041–RF-053 reservada. D-ON-15 continua em aberto. | 2026-11-26 | Aprovado pelo usuário |
| D15 | Flavors Android `app` (padrão, `dev.komi.komi`) e `itest` (`dev.komi.komi.itest`). O `flutter test` em aparelho desinstala o app antes de instalar; rodar os testes no app do usuário apagou a biblioteca validada na Fase 2 (arquivos originais intactos). Testes de integração passam a usar sempre `--flavor itest`. | 2026-11-27 | Implementação (incidente) |
| D16 | Leitor de CBZ/CBR: o arquivo é **extraído uma vez** (libarchive, uma passada) para o cache temporário do app (`reader/`, até 5 obras, LRU) e as páginas são lidas como arquivos. Torna a navegação e as miniaturas rápidas, inclusive em RAR sólido. Páginas decodificadas reduzidas a até 2× a largura física da tela (RNF-001). | 2026-11-27 | Implementação |
| D17 | Gestos do leitor unificados em um único detector: pinça/arraste com zoom movem a imagem; sem zoom, o arraste horizontal é repassado ao `PageView` (`position.drag`), mantendo encaixe e inércia nativos sem disputa de gestos. | 2026-11-27 | Implementação |
| D18 | Navegação: barra inferior Local \| Online \| Ajustes; área LOCAL com subabas Início e Biblioteca e ação “Pastas”; leitor, detalhes e pastas em tela cheia, fora das áreas. | 2026-11-27 | Implementação (D-ON-6) |
| D19 | `ComicImporter` único para escaneamento e adição manual (RF-003, RF-073): mesmas regras de duplicidade, revinculação e série. | 2026-11-27 | Implementação |
| D20 | Recortes: PNG em resolução original em `<app support>/crops/`; seleção normalizada (0–1) convertida em pixels sobre a imagem já orientada; exportação por compartilhamento e, no Android 10+, por MediaStore para Imagens/Komi (sem permissão de escrita). | 2026-11-27 | Implementação |
| D21 | Área LOCAL com subabas Início · Biblioteca · Ler depois · Coleções · Histórico · Recortes (rolagem horizontal) e botão “+” para adicionar obra; séries agrupadas sob demanda na Biblioteca. | 2026-11-27 | Implementação (seção 13.1) |
| D22 | Acessibilidade verificada automaticamente: teste de widget percorre as telas aplicando `androidTapTargetGuideline` (≥ 48 dp) e detectando transbordamento; testes no aparelho aplicam a mesma verificação ao leitor e aos recortes. | 2026-11-27 | Pedido do usuário |
| D23 | Fontes de portais web (`web_parser`, parsing de HTML) são opcionais e desacopladas do núcleo, com cabeçalhos `Referer`/`User-Agent` por página e capa (RF-074 a RF-076, RN-037, RN-038). WeebCentral PT-BR é a referência, sujeita à verificação de termos antes da integração. | 2026-11-29 | Adendo técnico (`ATUALIZACAO_FONTES.md`) |

---

# 23. Decisões técnicas pendentes

As decisões pendentes não deverão ser tratadas como funcionalidades já implementadas.

## 23.1 Pendências da versão 1.0 (atualizadas)

| Item | Situação |
|---|---|
| Nome e identidade visual definitiva | Em aberto (paleta provisória em `colors.dart`) |
| D-CBR — Biblioteca de extração CBR/RAR | ✅ Resolvido: libarchive-android 1.1.7 (D12). Ver 23.3. |
| Biblioteca de leitura CBZ | ✅ Resolvido: `archive` (Dart puro, em isolate) |
| Drift como camada SQLite | ✅ Confirmado (D7) |
| Riverpod como gerenciamento de estado | ✅ Confirmado (D7) |
| Estratégia de detecção dos balões | 🔬 Em análise (Fase 5): recomendação no relatório `docs/fase5_viabilidade_bubble_zoom.md`; decisões D-BZ-1 a D-BZ-4 pendentes |
| Tecnologia de OCR e visão computacional | Em aberto (Fase 5); OCR fora da recomendação atual (Opção C) |
| Estratégia de processamento em segundo plano | 🟡 Parcial: isolates para ZIP/hash/JPEG, decodificação nativa; downloads em segundo plano a definir (Fase 9) |
| Versão mínima do Android | ✅ Resolvido: `minSdk 24` (D2) |
| Formato definitivo do backup | A definir (proposta: ZIP com JSON versionado) |
| Posicionamento adaptativo do indicador de pausa | A refinar |

## 23.2 Decisões do módulo ONLINE

> **Situação:** recomendações aprovadas em 2026-11-26 (D14), exceto **D-ON-15**, que continua em aberto. D-ON-10: manter a ordem atual das fases. D-ON-1 segue condicionada à leitura e ao registro dos termos de uso antes da Fase 7.

| Código | Decisão | Recomendação |
|---|---|---|
| **D-ON-1** | **Quais fontes pré-configuradas** são compatíveis e autorizadas. | Avaliar (1) a **API pública do MangaDex**, que oferece conteúdo em pt-BR, mas cujos termos vigentes precisam ser lidos e registrados (atribuição, limites de requisição, uso por aplicativos de terceiros, download); (2) **catálogos de domínio público** (verificar direitos por item). Enquanto nenhuma for validada, distribuir **sem fontes pré-configuradas** e oferecer apenas OPDS. |
| **D-ON-2** | Formato de “fonte personalizada” / “módulo compatível”. | Manifesto **declarativo** (JSON: tipo de adaptador + URL + parâmetros) mapeado para adaptadores compilados no app. **Nada de código executável baixado.** Primeiro adaptador: **OPDS 1.2/2.0 com OPDS-PSE** (streaming de páginas), compatível com servidores próprios como Komga, Kavita e Calibre-Web. |
| **D-ON-3** | Cliente HTTP e **política de cache de imagens**. | `dio` (interceptadores para limite de requisições, tentativas e tempo limite) + `flutter_cache_manager`. Caches separados: capas online (ex.: 100 MB) e páginas online (ex.: 300 MB), LRU, tamanhos configuráveis em Ajustes, expiração por tempo. Downloads ficam **fora** do cache, em diretório próprio. |
| **D-ON-4** | O que persistir do catálogo online. | Só obras com interação (favorito, biblioteca, progresso, download, vínculo). Pesquisas e listagens apenas em memória/cache HTTP. |
| **D-ON-5** | Semântica de “adicionar à biblioteca” (RF-064). | Flag `in_library` em `online_comics` + item unificado na tela da biblioteca (sem criar linha em `comics`). |
| **D-ON-6** | Navegação e organização de pastas. | Barra inferior **Local \| Online \| Ajustes**, com subnavegação em cada área; manter as features LOCAL existentes sem renomear (seção 3.3). |
| **D-ON-7** | Formato dos downloads. | Pasta de imagens por capítulo + `manifest.json` (permite retomada parcial). Exportar como CBZ pode ser opção futura. |
| **D-ON-8** | Classificação de conteúdo (adulto/sugestivo). | Respeitar a classificação informada pela fonte; conteúdo adulto **oculto por padrão**, exibível só por opção explícita em Ajustes. |
| **D-ON-9** | Rede para downloads. | Somente Wi-Fi por padrão (configurável); pausar automaticamente sem conexão. |
| **D-ON-10** | Ordem das fases. | Manter Leitor (3) → Organização (4) antes do ONLINE. Avaliar antecipar ONLINE (7–9) para antes do Bubble Zoom (5) e do Drive (6), já que não depende deles. |
| **D-ON-11** | Remover fonte com obras na biblioteca, favoritos ou downloads. | Pedir confirmação; manter obras na biblioteca e o progresso como “fonte removida/indisponível”; downloads protegidos só apagados com confirmação explícita. |
| **D-ON-12** | Bubble Zoom em páginas online. | Processamento **somente no aparelho**, sobre a imagem já carregada; nunca enviar páginas a serviços externos. |
| **D-ON-13** | Identificação perante as fontes. | User-Agent genérico (`Komi/<versão>`), sem e-mail ou dados do usuário; respeitar `Retry-After`/limites. |
| **D-ON-14** | Coleções e marcadores com obras/capítulos online. | Incluir no esquema v4 (colunas anuláveis + CHECK), depois da Fase 8. |
| **D-ON-15** | Direção/modo de leitura por categoria ou obra. | Avaliar padrão por categoria (mangá RTL, HQ LTR, manhwa/manhua em rolagem vertical). O modo **rolagem vertical contínua** não existe na especificação atual e seria um requisito novo. |
| **D-ON-16** | Categoria inferida (mangá/manhwa/manhua) quando a fonte não informa. | Inferir pelo idioma original, marcar como inferida e permitir correção. Avaliar `comics.category` também para a biblioteca LOCAL (o ComicInfo tem o campo `Manga`). |

## 23.3 D-CBR — situação detalhada

| Opção | RAR4 | RAR5 | RAR5 sólido (RAR 7) | 16 KB | Observação |
|---|---|---|---|---|---|
| 7-Zip-JBinding-4Android 16.02-2.02 (JitPack) | ✅ | ✅ | ✅ | ❌ (`lib7-Zip-JBinding.so` alinhada a 4 KB) | Passou em todos os testes no aparelho; incompatível com aparelhos de páginas de 16 KB e com a exigência da Google Play. |
| libarchive-android 1.1.6 (libarchive 3.8.1) | — | ✅ | ❌ | ✅ | Substituída pela 1.1.7. |
| **libarchive-android 1.1.7 (libarchive 3.8.8)** | ✅ (*stored*) | ✅ | ✅ | ✅ | **Adotada (D12).** Exige `compileSdk 37`. |
| Compilar 7-Zip/unrar com NDK atual | ✅ provável | ✅ | ✅ | ✅ | Maior esforço de build e manutenção. |

**Diagnóstico (reproduzido com o libarchive 3.8.7 do sistema):**
- A falha em RAR5 sólido ocorria **somente ao ler os dados de uma entrada de 0 byte**; as entradas seguintes eram lidas normalmente. O canal nativo não lê os dados de entradas vazias e isola falhas por entrada.
- A falha em RAR4 era do **arquivo de teste**: o script gravava as permissões Unix no formato do ZIP (deslocadas 16 bits), e o libarchive deriva o tipo de arquivo desse campo. Corrigido no gerador.

**Lacuna conhecida:** não há amostra de **RAR4 comprimido** (o RAR 7 não cria mais RAR4). Validar com um CBR antigo real quando disponível.

---

# 24. Estado atual do projeto

*Atualizado em 2026-11-27.*

## 24.1 Ambiente

- Flutter 3.47.8 / Dart 3.13.7 instalados; Android SDK (plataformas 34–37.0), NDK e Android Studio (JDK 21) configurados.
- Aparelho de testes: Samsung SM-S731B, Android 17 (API 37), conectado por USB (D5). Nenhum emulador configurado.

## 24.2 Repositório

| Commit | Conteúdo |
|---|---|
| `8eaa7cb` | Fase 1 — fundação. |
| `0189b46` | Fase 2 (parcial) — leitura de CBZ/CBR validada no aparelho (com 7-Zip-JBinding), permissão de armazenamento, regras puras de arquivos. |
| `35cb3fc` | Restante da Fase 2: escaneamento completo, revinculação, biblioteca, tela inicial, detalhes/edição, esquema v2, libarchive (D12), especificação 2.0, testes. |

## 24.3 Implementado (no código)

- **Fundação:** camadas `app/core/domain/data/features/shared`, tema Material 3 claro/escuro, interface em pt-BR, `go_router` com abas Início / Biblioteca / Ajustes e telas de detalhes/pastas fora do shell.
- **Banco:** esquema v2 completo da área LOCAL (seção 15.1 e 15.2), migração testada, repositórios de obras, progresso (com histórico de estados e estado por página), configurações, pastas, séries, histórico de escaneamento e preferências.
- **Biblioteca LOCAL:** RF-003 e RF-005 completos; RF-001, RF-002, RF-004 parciais; RF-023 e RF-024 (marcação e filtro).
- **Nativo:** canal `dev.komi/system` (versão do Android, permissão) e `dev.komi/archive` (libarchive: RAR4/RAR5/sólido, ZIP, 7z).
- **Leitor compartilhado (Fase 3):** `ReaderDocument`/`PageRef` + `ProgressTracker` (local), extração em cache, gestos unificados, página única/dupla, LTR/RTL, quatro ajustes, zoom por pinça e toque duplo, miniaturas, teclas de volume, salvamento contínuo, recuperação de estado, reabertura após encerramento do app, capa a partir de página.
- **Navegação 2.0:** Local | Online | Ajustes, com área Online informativa.
- **Organização (Fase 4):** coleções, séries (agrupamento e ajuste manual), ler depois, histórico, marcadores com anotações, recortes (compartilhar/exportar), adição manual de obra, ações rápidas.
- **Testes:** 98 testes unitários e de widget (incluindo áreas de toque ≥ 48 dp), mais 13 testes de integração no aparelho (arquivos, escaneamento, leitor e organização de ponta a ponta).
- **Observação do aparelho de testes:** com a Pasta Segura (usuário 150) ativa, `adb uninstall` de um pacote ausente falha (`DELETE_FAILED_INTERNAL_ERROR`) e o `flutter test` aborta. Contorno: instalar o APK (`adb install -r --user 0 …`) antes de rodar os testes de integração.

## 24.4 Não implementado

- Bubble Zoom (Fase 5).
- Google Drive, cache, backup, exportação (Fase 6).
- **Todo o módulo ONLINE** (Fases 7 a 9).

---

# 25. Considerações finais

O Komi deverá ser desenvolvido como um leitor local-first, com uma arquitetura preparada para expansão e com foco especial na experiência de leitura em dispositivos móveis.

Com a versão 2.0, o Komi passa a ter duas áreas: a biblioteca **LOCAL**, que continua funcionando sem conta nem internet, e o catálogo **ONLINE**, construído sobre fontes compatíveis e autorizadas, adaptadores isolados e o mesmo leitor da área local. As áreas se integram por referências explícitas, sem misturar origens nem progressos.

O Bubble Zoom representa seu principal diferencial funcional, mas sua implementação deverá ser precedida de validação técnica para garantir identificação adequada dos elementos e uma experiência confortável, tanto em páginas locais quanto online.

Este documento constitui a referência oficial de requisitos funcionais, regras de negócio, arquitetura, modelo de dados e planejamento de desenvolvimento do projeto Komi.

**Toda implementação deverá respeitar esta especificação, salvo alterações formalmente definidas durante a evolução do projeto.**
