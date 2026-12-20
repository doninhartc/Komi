# Komi

Leitor de mangás, manhwas e quadrinhos para Android, local-first.
A especificação completa está em [`Requisitos.md`](Requisitos.md).

## Estado

| Fase | Conteúdo | Situação |
|---|---|---|
| 1 — Fundação | Estrutura, tema, navegação, banco SQLite, entidades e repositórios | ✅ Concluída |
| 2 — Biblioteca local | Pastas, permissões, escaneamento, CBZ/CBR, capas, metadados | ✅ Concluída (validação do usuário pendente) |
| 3 — Leitor compartilhado | Navegação Local/Online, leitor, LTR/RTL, página dupla, zoom, progresso, teclas de volume | ✅ Concluída |
| 4 — Organização | Favoritos, ler depois, histórico, coleções, séries, marcadores, recortes | ✅ Concluída (validação do usuário pendente) |
| 5 — Bubble Zoom | Detector de balões (ONNX Runtime) e Bubble Zoom no leitor; modelo baixado no primeiro uso (D-BZ-2) | 🚧 Em ajuste fino (branch `poc/fase5-onnx`): Bubble Zoom funcionando no aparelho; falta acertar a ordem em páginas difíceis (ver `docs/fase5_viabilidade_bubble_zoom.md`, seção 12) |
| 6 — Drive e armazenamento | Conta Google, sincronização opcional pela pasta do app no Drive e seletor de arquivos do Android (ver `docs/conta_google_banco_de_dados.md`); backup/exportação pendentes | 🚧 Código pronto; login e sincronização ainda sem teste em aparelho |
| 7 — ONLINE: fontes e catálogo | Sistema de fontes, OPDS, pesquisa com prioridade pt-BR | — |
| 8 — ONLINE: leitura e integração | Leitor online, progresso online, adicionar à biblioteca | — |
| 9 — ONLINE: downloads | Downloads autorizados, leitura offline | — |
| 10 — Refinamento | Desempenho, memória, 16 KB, testes em dispositivos, distribuição | — |

**Biblioteca automática:** as pastas cadastradas são escaneadas ao abrir o app (só se o acesso aos arquivos já foi concedido), sem copiar arquivos e ignorando repetidos por hash (RN-002, versão 2.1).

Detalhes, status por requisito e decisões pendentes: [`Requisitos.md`](Requisitos.md) (versão 2.0).

## Stack

- Flutter 3.47 / Dart 3.13, `minSdk 24`, `applicationId dev.komi.komi`
- Estado: `flutter_riverpod` (providers manuais, sem codegen)
- Banco: `drift` + `drift_flutter` (SQLite empacotado via build hooks do `sqlite3` 3.x)
- CBR/RAR: `libarchive-android` 1.1.7 via canal nativo `dev.komi/archive` (exige `compileSdk 37`)
- Navegação: `go_router` — Local (Início, Biblioteca, Ler depois, Coleções, Histórico, Recortes) | Online | Ajustes, cada área e subaba com estado próprio

## Arquitetura

```
lib/
├── app/          tema, rotas, widget raiz
├── core/         constantes, erros, extensões e utilitários puros
├── domain/       entidades, enums, contratos de repositório (sem Flutter/Drift)
├── data/         Drift (tabelas, migrações), implementações dos repositórios,
│                 mapeadores e providers
├── features/     uma pasta por funcionalidade: application/ (providers,
│                 controllers) e ui/ (telas)
└── shared/       widgets reutilizáveis
```

A UI só conversa com providers; providers dependem dos contratos em
`domain/repositories`; as implementações Drift ficam em `data/repositories`.

## Banco de dados

Esquema **v2**: as 12 entidades da especificação 1.0, mais (detalhes na seção 15 do `Requisitos.md`):

| Acréscimo | Motivo |
|---|---|
| `library_folders` | diretórios autorizados e opção de busca recursiva (RF-003) |
| `page_view_states` | zoom e posição persistidos **por página** (RF-008) |
| `reading_history` | histórico de aberturas (RF-025) |
| `comics.fingerprint` | revincular obra que mudou de lugar (RF-005) |
| `comics.series_number`, `comics.library_folder_id` | ordem dentro da série; seção "Minhas pastas" (RF-002) |
| categoria `narrativeText` | "Textos narrativos" listados no RF-013 |
| `app_preferences` (v2) | preferências gerais chave-valor (RF-040) |

Convenções: páginas são índices a partir de 0 (a UI exibe `+1`); enums são
gravados como texto (`ltr`, `rtl`, `single`…); `PRAGMA foreign_keys = ON` em
toda abertura; preferências padrão semeadas de forma idempotente.

### Alterando o esquema

1. Edite as tabelas em `lib/data/database/tables/` e incremente `schemaVersion`.
2. `dart run build_runner build`
3. `dart run drift_dev make-migrations` — salva o snapshot em `drift_schemas/`
   e gera testes de migração em `test/unit/database/`.
4. Implemente o passo em `lib/data/database/migrations/migration_strategy.dart`.

## Comandos

```bash
flutter pub get
dart run build_runner build      # após alterar tabelas Drift
flutter analyze
flutter test
flutter run                      # com emulador ou aparelho conectado
flutter build apk --debug       # gera app-app-debug.apk (flavor padrão "app")
```

### Testes no aparelho

Sempre com o flavor **`itest`**: ele instala um app separado
(`dev.komi.komi.itest`, “Komi (testes)”). O `flutter test` desinstala o app
antes de instalar — no flavor padrão isso apagaria a biblioteca do usuário.

```bash
flutter test integration_test --flavor itest -d <id-do-aparelho>
```

> Aparelho Samsung com Pasta Segura: se o pacote de teste não estiver
> instalado, o `adb uninstall` falha e o `flutter test` aborta. Instale-o uma
> vez antes: `flutter build apk --debug --flavor itest && adb install -r --user 0
> build/app/outputs/flutter-apk/app-itest-debug.apk`.

Os arquivos `*.g.dart` são versionados para que o projeto compile sem rodar o
gerador.
