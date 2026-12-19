# Conta Google + banco de dados + Drive — documento de design

Status: **proposta** (nada implementado). Data: 2026-12-19. Relacionado: `Requisitos.md` §9 (Drive), §10 (Backup), RNF-003.

## 1. Objetivo

Ao entrar com a conta Google, o usuário fica **já conectado ao Drive** (sem segunda tela de login) e, se quiser, a biblioteca, o progresso e os ajustes acompanham a pessoa entre aparelhos. Restrições:

- **Só serviços gratuitos, sem cartão, sem servidor próprio.** Usa-se apenas o login Google, a Drive API (cota gratuita) e o SQLite do aparelho.
- **Local-first (RF-030):** o app inteiro continua funcionando sem conta. A conta só liga recursos de nuvem.
- Os arquivos dos quadrinhos **nunca** são copiados ou alterados no Drive (RF-032).

### Ponto de partida (verificado no repositório em 19/12)

- O banco já é **Drift/SQLite, esquema v2** (`lib/data/database/`), com 15 tabelas e migrações versionadas. Não é preciso trocar de tecnologia; o desenho abaixo é o **esquema v3**.
- **O login Google/Drive feito em 19/12 não está no GitHub**: nenhuma branch nem commit contém `google_sign_in`, `googleapis` ou código de Drive (49 commits conferidos, local e remoto). Se ele existe só no computador do Leonardo, precisa ser commitado antes da Etapa 1, ou refeito (é pequeno).
- O `SourceType.drive` e a fase 6 já estão previstos na especificação, mas sem código.

## 2. O que guardar e onde

Três camadas, cada uma com um dono claro:

| Dado | Onde fica | Vai para a nuvem? |
|---|---|---|
| Biblioteca (metadados, séries, coleções, favoritos, ler depois) | SQLite local (`comics`, `series`, `collections`…) | Sim, **só metadados** (sem caminhos) |
| Progresso de leitura (`reading_progress`, `highestPage`, histórico) | SQLite local | Sim |
| Marcadores e anotações | SQLite local | Sim |
| Ajustes do leitor e do Bubble Zoom (`reader_settings`, categorias, `app_preferences`) | SQLite local | Sim, exceto o que é do aparelho (ver abaixo) |
| Vínculos do Drive (qual obra veio de qual arquivo do Drive) | SQLite local (nova `drive_links`) | Sim (ID do arquivo + checksum) |
| Conta conectada (id, e-mail, nome, data, escopos) | SQLite local (nova `account`, 1 linha) | Não |
| **Tokens de acesso** | `flutter_secure_storage` / Play Services (nunca no banco) | Não |
| Páginas, capas, cache do Drive, recortes, modelo ONNX | Disco do aparelho | **Não** (recortes seguem fora do backup, RN-024) |
| Caminhos locais, pastas cadastradas (`library_folders`), `sourcePath` | SQLite local | **Não** (só fazem sentido no aparelho) |
| Preferências do aparelho (teclas de volume, tela) | SQLite local | Não |

**Princípio:** o SQLite é a única fonte de verdade que a interface lê. A nuvem é só um **espelho de sincronização**; se ela falhar, nada na leitura muda.

## 3. Sincronização opcional via Drive `appDataFolder`

`appDataFolder` é uma pasta oculta do Drive, exclusiva do app, invisível ao usuário no Drive e **não conta como escopo sensível**. Gratuita (usa a cota de 15 GB do próprio usuário; nosso volume é de KBs).

### Formato: um arquivo por aparelho

Cada aparelho grava só o **seu** arquivo `komi-sync-<deviceId>.json.gz` na `appDataFolder` e **lê** os dos outros aparelhos para mesclar. Assim não há dois aparelhos escrevendo o mesmo arquivo, e dispensa travas e resolução de conflito de gravação.

Conteúdo (esboço):

```json
{ "schema": 1, "deviceId": "…", "writtenAt": "2026-12-19T22:00:00Z",
  "comics":    [{ "syncId": "uuid", "fingerprint": "…", "title": "…", "isFavorite": true,
                  "updatedAt": "…", "deleted": false, … }],
  "progress":  [{ "comicSyncId": "uuid", "currentPage": 12, "highestPage": 30, "updatedAt": "…" }],
  "bookmarks": [ … ], "collections": [ … ], "settings": { "updatedAt": "…", … },
  "driveLinks":[{ "comicSyncId": "uuid", "driveFileId": "…", "md5": "…" }] }
```

Estimativa: ~1 KB por obra com progresso; 2 000 obras ≈ 2 MB (≈ 300 KB comprimido). Sem problema de cota.

### Regras de mesclagem (previsíveis, RF-035)

- **Chave estável entre aparelhos:** novo `syncId` (UUID) por registro, mais o `fingerprint` (hash do conteúdo, já existente) para casar a mesma obra que cada aparelho adicionou separadamente. Os ids inteiros do SQLite **não** viajam.
- **Por registro, vence o `updatedAt` mais novo** (last-write-wins).
- **Progresso:** `highestPage` = o maior dos dois; `currentPage`/zoom = o do mais recente. Nunca "rebobina" a leitura.
- **Exclusões** viram *tombstone* (`deletedAt`) por 90 dias, para não "ressuscitar" depois.
- **Ajustes:** um bloco só, o mais novo vence.
- Obra que veio de outro aparelho e **não existe aqui** aparece como "indisponível" (já existe `isAvailable`) e se religa sozinha quando o escaneamento achar o mesmo `fingerprint` (RF-005), ou pelo vínculo do Drive.

### Quando sincroniza

Ao abrir o app, ao fechar o leitor (debounce de ~30 s) e por botão "Sincronizar agora". Sem serviço em segundo plano na v1 (economiza bateria e complexidade; WorkManager fica como evolução). Cada passo é idempotente e pode ser interrompido.

### Backup (§10) reaproveita o mesmo pacote

O backup manual = o mesmo JSON exportado para arquivo local ou para `appDataFolder`. Uma implementação serve às duas funções, e a especificação ganha consistência.

## 4. Fluxo de login — "entrou com Google, já está no Drive"

1. **Onde:** em *Ajustes → Conta* e num convite discreto na tela do Drive. Nunca bloqueia o app (RF-030).
2. Toque em **"Entrar com Google"** → seletor de contas do Android (Credential Manager, via pacote `google_sign_in` 7.x ou `credential_manager`).
3. Na **mesma ação** pedimos os escopos de autorização (ver §5). O Android pode mostrar uma segunda tela de consentimento; para o usuário continua um fluxo contínuo de duas telas, sem digitar nada. **A verificar na Etapa 1:** se o `google_sign_in` 7.x encadeia autenticação + autorização numa única interação em Android; se não, a segunda tela é aceitável.
4. Sucesso → grava a linha em `account` e marca `drive conectado = true`; a tela do Drive abre direto, sem novo login.
5. Primeira sincronização: baixa os arquivos dos outros aparelhos, mescla, grava o seu. Mostra um resumo ("12 obras e 40 progressos recebidos").
6. **Sair da conta:** apaga o token e a linha `account`; os dados locais **ficam**. Opção separada "apagar também meus dados na nuvem" (remove os arquivos da `appDataFolder`).
7. **Token expirado/revogado:** o app volta ao estado "desconectado" com aviso discreto e botão "Reconectar"; a leitura nunca é interrompida.

> Fontes consultadas em 19/12: [escopos da Drive API](https://developers.google.com/workspace/drive/api/guides/api-specific-auth), [verificação de escopo restrito](https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification), [autorização no Android](https://developer.android.com/identity/authorization) (login via Credential Manager e autorização via `AuthorizationClient` são etapas separadas; a documentação trata o `drive.file` como não sensível, e o `drive.appdata` ainda precisa ser conferido na mesma página).

## 5. Privacidade e escopos mínimos

| Escopo | Para quê | Sensibilidade |
|---|---|---|
| `openid`, `email`, `profile` | identificar a conta e mostrar nome/foto | Básico, sem revisão |
| `drive.appdata` | sincronizar na pasta oculta do app | Não sensível, sem revisão |
| **Leitura de quadrinhos existentes no Drive** (ver abaixo) | navegar e abrir CBZ/CBR do Drive (RF-031) | Depende da opção |

**Leitura de arquivos do Drive — três opções (decisão do Leonardo, §9):**

- **A. `drive.readonly`**: navega por todo o Drive. É escopo **restrito**: para publicar para qualquer pessoa exige verificação do Google (e avaliação de segurança, que costuma ser paga). O Google prevê exceção para **uso pessoal**/teste: o app fica em modo "Teste" (até 100 usuários de teste, sem custo). Relatos de terceiros dizem que o consentimento expira a cada 7 dias nesse modo (não confirmei na documentação oficial; verificar na Etapa 1).
- **B. Seletor de arquivos do Android (SAF)**: o usuário escolhe o CBZ pelo "Arquivos → Drive". **Sem escopo nenhum**, sem verificação, sem custo. Perde a navegação interna do app e o vínculo por ID, mas é o mais simples e privado.
- **C. `drive.file`** (só arquivos criados/abertos pelo app): não vale sozinho, pois não vê os quadrinhos que o usuário já tem.

Recomendação: **começar com sincronização (`drive.appdata`) + opção B**; a opção A só se o Leonardo quiser navegar pelo Drive dentro do app e aceitar o modo "Teste".

Regras gerais:

- Pedir o escopo **só quando o recurso é usado** (escopo incremental), não tudo no primeiro login.
- Nenhum dado de leitura vai para terceiros. Só Google (a conta do próprio usuário) recebe os arquivos de sincronização; nada de analytics, nada de servidor nosso.
- Tokens nunca entram no banco, nos logs nem no backup (RNF-003); o e-mail fica só no aparelho.
- A sincronização guarda **títulos e hábitos de leitura**, que são dados pessoais (LGPD): por isso é **opt-in** com texto claro, e há "apagar meus dados da nuvem" (§4.6). Política de privacidade curta em página gratuita (GitHub Pages) é exigida pela tela de consentimento do Google.
- Os arquivos dos quadrinhos não são enviados e o Drive do usuário não é modificado (RF-032).

## 6. Esquema v3 (mudanças no banco)

Migração aditiva, sem apagar dados, seguindo o fluxo do `README.md` (`make-migrations` + passo `from < 3`):

| Mudança | Detalhe |
|---|---|
| `comics`, `series`, `collections`, `bookmarks`: coluna `sync_id` (TEXT, único) | UUID gerado na migração para as linhas existentes |
| Mesmas tabelas + `reading_progress`: coluna `deleted_at` (nullable) | tombstone para exclusões sincronizáveis |
| Nova `account` (1 linha) | `google_sub`, `email`, `display_name`, `connected_at`, `scopes` |
| Nova `drive_links` | `comic_id`, `drive_file_id`, `md5_checksum`, `account_sub`, `modified_time` |
| Nova `sync_state` (ou chaves em `app_preferences`) | `device_id`, `last_sync_at`, `last_remote_versions` por aparelho |
| `backup_history` (já existe) | passa a registrar também as sincronizações manuais |

`SourceType.drive` já existe; ele passa a usar `drive_links` em vez de caminho. `updatedAt` precisa ser atualizado em **toda** escrita sincronizável (hoje `reading_progress` e `comics` já têm; revisar `bookmarks`, `collections` e `reader_settings`).

## 7. Migração da biblioteca atual

1. Migração v2→v3 só adiciona colunas e tabelas; **nenhuma obra, progresso ou marcador é tocado**. Teste de migração automático (o `drift_dev` já gera) mais um teste com um banco real de exemplo.
2. UUIDs gerados na migração (`hex(randomblob(16))` em SQL), preenchendo os existentes.
3. **Primeiro login com biblioteca já cheia:** assistente de uma pergunta — *"Enviar minha biblioteca para a nuvem?"*. Sim → primeiro envio. Não → só entra a conta (Drive disponível), sem sincronizar.
4. **Segundo aparelho** (biblioteca vazia ou diferente): metadados chegam, obras ficam "indisponíveis", religam por `fingerprint`; o usuário não perde nem duplica nada. Duplicados pelo mesmo `fingerprint` são unidos (RN-002).
5. **Reversível:** com o recurso desligado, o app é idêntico ao de hoje.

## 8. Riscos e mitigação

| Risco | Impacto | Mitigação |
|---|---|---|
| Modo "Teste" do OAuth expira o consentimento em 7 dias (só se usar escopo sensível/restrito) | Reconectar toda semana | Ficar em `appdata` + SAF (sem escopo sensível); ou aceitar o aviso |
| Verificação do Google para `drive.readonly` (restrito) | Pode envolver custo e prazo | Opção B; opção A só pessoal |
| SHA-1 da chave de assinatura não cadastrada no Google Cloud (debug ≠ release) | Login falha só no APK final | Cadastrar as duas chaves; checklist na Etapa 1 (grátis) |
| Aparelho sem Google Play Services | Sem login | O app segue 100% local; botão some |
| Dois aparelhos editando ao mesmo tempo | Conflito | Arquivo por aparelho + regras da §3; nunca apagar sem tombstone |
| Relógios dos aparelhos desalinhados | Vence o registro "errado" | Usar também `modifiedTime` do Drive como referência e ignorar `updatedAt` > agora+5 min |
| Usuário revoga o acesso no Google | Sincronização para | Tratar 401/403 como "desconectado" sem perder dados locais |
| Apagar a pasta do app no Drive | Perda do espelho | O SQLite local permanece; próxima sync recria |
| Cota/limites da Drive API | Erros 429 | Backoff exponencial; volume é minúsculo (poucas chamadas por sync) |
| Dados pessoais (LGPD) | Privacidade | Opt-in, "apagar da nuvem", sem terceiros, política publicada |
| Conflito com a especificação (RF-033 diz "sem sincronização de progresso na v1") | Incoerência | Atualizar `Requisitos.md` (RF-033 → opcional na Fase 6) |
| Código de login "perdido" fora do GitHub | Retrabalho | Commitar o que existe localmente antes de começar |

## 9. Decisões do Leonardo (confirmadas em 19/12)

1. **Drive:** ler os quadrinhos pelo **seletor de arquivos do Android** (opção B). Sem `drive.readonly`; o escopo da conta fica em `drive.appdata` + perfil. A navegação própria (opção A) fica fora por ora.
2. **Sincronização:** **opcional (opt-in)**, só liga se o usuário ativar.
3. **Escopo da sincronização:** tudo do §2, exceto recortes.
4. **Especificação:** atualizar o RF-033 para "sincronização opcional" (Etapa 6 do plano).

Perguntas originais, para referência:

1. **Como ler os quadrinhos que já estão no Drive?** A (navegar no app, `drive.readonly`, modo Teste) ou B (seletor do Android, sem escopo). *Recomendo B para começar.*
2. **Sincronizar por padrão ou só se a pessoa pedir?** *Recomendo opt-in* (privacidade e LGPD).
3. **O que sincronizar na primeira versão?** Só progresso + favoritos, ou também coleções, marcadores e ajustes? *Recomendo tudo da tabela do §2, exceto recortes.*
4. **Alterar a especificação** (RF-033: de "sem sincronização" para "sincronização opcional")? *Recomendo sim.*

## 10. Plano em etapas

Cada etapa entrega algo testável sozinho e é pequena.

1. **Conta (sem sincronização).** Projeto no Google Cloud (grátis), tela de consentimento em modo Teste, SHA-1 debug/release; tela *Ajustes → Conta*, entrar/sair, tabela `account`, tokens no armazenamento seguro. Aceite: entra, sai, reabre o app ainda conectado; sem conta tudo funciona.
2. **Esquema v3.** `sync_id`, tombstones, `account`, `drive_links`, `sync_state` + testes de migração. Aceite: banco v2 real migra sem perda.
3. **Exportar/importar pacote JSON (backup local).** Serializador/mesclador puro em Dart, com testes unitários (casos de conflito, progresso, tombstone). Entrega o backup do §10 sem nuvem.
4. **Sincronização via `appDataFolder`.** Arquivo por aparelho, gatilhos de abrir/fechar leitor/botão, assistente de primeira vez, "apagar da nuvem". Aceite: dois emuladores sincronizam progresso e favoritos.
5. **Drive como origem.** Seletor de arquivos do Android (decidido); `drive_links` guarda o ID do arquivo quando o provedor o expõe. Navegação no app (A) fica como evolução futura, só se for pedida.
6. **Acabamento.** Estados de erro/token expirado, política de privacidade, textos, atualizar `Requisitos.md`/`README.md`.

Etapas 2 e 3 podem andar em paralelo à 1 e não dependem da conta. Testes de todas as etapas rodam no PC (unitários e emulador), sem aparelho físico.

## 11. O que ficou de fora de propósito

Servidor próprio, login por e-mail/senha, sincronização em tempo real, sincronização de arquivos dos quadrinhos, serviço em segundo plano, rastreadores de leitura externos. Todos podem entrar depois sem mudar este desenho.
