# Komi

Leitor de mangás, manhwas e quadrinhos para Android, local-first.
A especificação completa está em [`Requisitos.md`](Requisitos.md).

## Estado

| Fase | Conteúdo | Situação |
|---|---|---|
| 1 — Fundação | Estrutura, tema, navegação, banco SQLite, entidades e repositórios | ✅ Concluída |
| 2 — Biblioteca local | Pastas, permissões, escaneamento, CBZ/CBR, capas, metadados | ⏳ Próxima |
| 3 — Leitor básico | Leitor, LTR/RTL, página dupla, zoom, progresso, teclas de volume | — |
| 4 — Organização | Favoritos, ler depois, histórico, coleções, séries, marcadores | — |
| 5 — Bubble Zoom | Protótipo de detecção → modos manual e automático | — |
| 6 — Drive e armazenamento | Google Drive, cache, backup, restauração, exportação | — |
| 7 — Refinamento | Desempenho, memória, testes em dispositivos | — |

## Stack

- Flutter 3.47 / Dart 3.13, `minSdk 24`, `applicationId dev.komi.komi`
- Estado: `flutter_riverpod` (providers manuais, sem codegen)
- Banco: `drift` + `drift_flutter` (SQLite empacotado via build hooks do `sqlite3` 3.x)
- Navegação: `go_router` (`StatefulShellRoute` com Início / Biblioteca / Ajustes)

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

Esquema v1 com as 12 entidades da seção 14 da especificação, mais:

| Acréscimo | Motivo |
|---|---|
| `library_folders` | diretórios autorizados e opção de busca recursiva (RF-003) |
| `page_view_states` | zoom e posição persistidos **por página** (RF-008) |
| `reading_history` | histórico de aberturas (RF-025) |
| `comics.fingerprint` | revincular obra que mudou de lugar (RF-005) |
| `comics.series_number`, `comics.library_folder_id` | ordem dentro da série; seção "Minhas pastas" (RF-002) |
| categoria `narrativeText` | "Textos narrativos" listados no RF-013 |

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
```

Os arquivos `*.g.dart` são versionados para que o projeto compile sem rodar o
gerador.
