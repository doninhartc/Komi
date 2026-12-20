# Lista de ícones do Komi

Total: **79 ícones diferentes**, 134 usos em 37 telas.
Gerada em 20/12/2026 varrendo `lib/` (ícones do Material `Icons.*`). Cada linha é um uso do ícone. A coluna **Arquivo novo** é uma sugestão de nome para o seu design (SVG 24×24, traço de 2 px, para combinar com o ícone do app: azul `#2B6CB8`, amarelo `#FDD72E`, vermelho `#E63B2E`, ciano `#2BB5C8`, contorno preto e branco).

Estados: **normal**, **selecionado** (ex.: item ativo da barra inferior, favorito marcado) e **desativado**. Sugestão: um arquivo por estado quando houver, com sufixo `_on` / `_off`.

## Ícones fora do Material (identidade)

| Item | Onde aparece | Função | Tamanho | Arquivo novo |
|---|---|---|---|---|
| Ícone do launcher | Tela inicial do celular | Identidade do app | 48 a 192 px (legado) e 108 dp adaptativo | `launcher_icon.png` (1024×1024) + `launcher_foreground.png` (432×432, só a arte) |
| Logotipo "KOMI" | Boas-vindas e cabeçalho do Início | Marca do app | texto + ícone 22 dp (hoje `auto_stories`) | `logo_komi.svg` |
| Selo ONLINE | Capas de obras do catálogo online | Indica obra que não está no aparelho | selo 9 sp | `badge_online.svg` |
| Selo NOVO / Novo volume | Capas na grade e no Início | Obra recente ainda não lida | selo 9 sp | `badge_novo.svg` |
| Selo LOCAL | **não existe mais** (a navegação antiga LOCAL/ONLINE foi trocada por Início, Biblioteca, Explorar, Ajustes) | — | — | — |
| Ícone de notificação | **o app não usa notificações hoje** | Se for criar: versão do launcher só em branco e transparente | 24 dp | `notification_icon.svg` |

## Ícones por tela

### Adicionar obra

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `photo_library_outlined` | `features/scanner/ui/add_comic_sheet.dart:67` | — | 24 dp (padrão) | normal | `adicionar_obra_photo_library_outlined.svg` |
| `archive_outlined` | `features/scanner/ui/add_comic_sheet.dart:68` | — | 24 dp (padrão) | normal | `adicionar_obra_archive_outlined.svg` |

### Ajustes

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `account_circle_outlined` | `features/settings/ui/settings_screen.dart:19` | Ajustes | 24 dp (padrão) | normal | `ajustes_account_circle_outlined.svg` |
| `chrome_reader_mode_outlined` | `features/settings/ui/settings_screen.dart:25` | Conta Google | 24 dp (padrão) | normal | `ajustes_chrome_reader_mode_outlined.svg` |
| `folder_outlined` | `features/settings/ui/settings_screen.dart:31` | Leitura | 24 dp (padrão) | normal | `ajustes_folder_outlined.svg` |
| `storage_outlined` | `features/settings/ui/settings_screen.dart:37` | Pastas da biblioteca | 24 dp (padrão) | normal | `ajustes_storage_outlined.svg` |
| `info_outline` | `features/settings/ui/settings_screen.dart:59` | — | 24 dp (padrão) | normal | `ajustes_info_outline.svg` |

### Ajustes · Armazenamento

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `storage_outlined` | `features/settings/ui/storage_screen.dart:49` | Cache de leitura | 24 dp (padrão) | normal | `ajustes_armazenamento_storage_outlined.svg` |
| `delete_sweep_outlined` | `features/settings/ui/storage_screen.dart:65` | Limpar cache | 24 dp (padrão) | normal | `ajustes_armazenamento_delete_sweep_outlined.svg` |

### Ajustes · Leitura

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `arrow_forward` | `features/settings/ui/reading_preferences_form.dart:77` | Esq. → dir. | 24 dp (padrão) | normal | `ajustes_leitura_arrow_forward.svg` |
| `arrow_back` | `features/settings/ui/reading_preferences_form.dart:82` | Esq. → dir. | 24 dp (padrão) | normal | `ajustes_leitura_arrow_back.svg` |
| `crop_portrait` | `features/settings/ui/reading_preferences_form.dart:97` | Única | 24 dp (padrão) | normal | `ajustes_leitura_crop_portrait.svg` |
| `menu_book_outlined` | `features/settings/ui/reading_preferences_form.dart:102` | Única | 24 dp (padrão) | normal | `ajustes_leitura_menu_book_outlined.svg` |

### Biblioteca

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `drive_file_move_outline` | `features/library/ui/library_screen.dart:65` | Organizar por série | 24 dp (padrão) | normal | `biblioteca_drive_file_move_outline.svg` |
| `add` | `features/library/ui/library_screen.dart:76` | — | 24 dp (padrão) | normal | `biblioteca_add.svg` |
| `search` | `features/library/ui/library_screen.dart:143` | Limpar pesquisa | 24 dp (padrão) | normal | `biblioteca_search.svg` |
| `close` | `features/library/ui/library_screen.dart:148` | Limpar pesquisa | 24 dp (padrão) | normal | `biblioteca_close.svg` |
| `filter_list` | `features/library/ui/library_screen.dart:163` | Filtros | 24 dp (padrão) | normal | `biblioteca_filter_list.svg` |
| `sort` | `features/library/ui/library_screen.dart:169` | Ordenar e agrupar | 24 dp (padrão) | normal | `biblioteca_sort.svg` |
| `view_list_outlined` | `features/library/ui/library_screen.dart:194` | Ver em lista | 24 dp (padrão) | normal | `biblioteca_view_list_outlined.svg` |
| `grid_view_outlined` | `features/library/ui/library_screen.dart:195` | Ver em lista | 24 dp (padrão) | normal | `biblioteca_grid_view_outlined.svg` |
| `folder_open_outlined` | `features/library/ui/library_screen.dart:217` | — | 24 dp (padrão) | normal | `biblioteca_folder_open_outlined.svg` |
| `create_new_folder_outlined` | `features/library/ui/library_screen.dart:224` | Adicionar pasta | 24 dp (padrão) | normal | `biblioteca_create_new_folder_outlined.svg` |
| `search_off` | `features/library/ui/library_screen.dart:231` | Adicionar pasta | 24 dp (padrão) | normal | `biblioteca_search_off.svg` |
| `chevron_right` | `features/library/ui/library_screen.dart:329` | Série · ${s.items.length} obras | 24 dp (padrão) | normal | `biblioteca_chevron_right.svg` |
| `folder_outlined` | `features/library/ui/library_screen.dart:373` | — | 24 dp (padrão) | normal | `biblioteca_folder_outlined.svg` |
| `create_new_folder_outlined` | `features/library/ui/library_screen.dart:392` | Uma pasta inteira | 24 dp (padrão) | normal | `biblioteca_create_new_folder_outlined.svg` |
| `cloud_download_outlined` | `features/library/ui/library_screen.dart:401` | Obras do Drive ou de arquivos | 24 dp (padrão) | normal | `biblioteca_cloud_download_outlined.svg` |
| `folder_open_outlined` | `features/library/ui/library_screen.dart:410` | Uma obra de uma pasta | 24 dp (padrão) | normal | `biblioteca_folder_open_outlined.svg` |

### Biblioteca · ações da obra

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `chrome_reader_mode_outlined` | `features/library/ui/comic_actions_sheet.dart:54` | Ler | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_chrome_reader_mode_outlined.svg` |
| `favorite` | `features/library/ui/comic_actions_sheet.dart:63` | Favorito | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_favorite.svg` |
| `favorite_border` | `features/library/ui/comic_actions_sheet.dart:63` | Favorito | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_favorite_border.svg` |
| `watch_later` | `features/library/ui/comic_actions_sheet.dart:72` | Ler depois | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_watch_later.svg` |
| `watch_later_outlined` | `features/library/ui/comic_actions_sheet.dart:73` | Ler depois | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_watch_later_outlined.svg` |
| `collections_bookmark_outlined` | `features/library/ui/comic_actions_sheet.dart:80` | Ler depois | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_collections_bookmark_outlined.svg` |
| `info_outline` | `features/library/ui/comic_actions_sheet.dart:88` | Detalhes | 24 dp (padrão) | normal | `biblioteca_acoes_da_obra_info_outline.svg` |

### Boas-vindas

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `login` | `features/onboarding/ui/welcome_screen.dart:77` | Continuar com Google | 24 dp (padrão) | normal | `boas_vindas_login.svg` |

### Capa da obra (selos)

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `link_off` | `shared/widgets/comic_cover.dart:76` | Arquivo indisponível | 24 dp (padrão) | normal | `capa_da_obra_selos_link_off.svg` |
| `favorite` | `shared/widgets/comic_cover.dart:82` | Arquivo indisponível | 24 dp (padrão) | normal | `capa_da_obra_selos_favorite.svg` |
| `menu_book` | `shared/widgets/comic_cover.dart:181` | — | 24 dp (padrão) | normal | `capa_da_obra_selos_menu_book.svg` |

### Coleção

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `add` | `features/collections/ui/collection_screen.dart:107` | Adicionar obras | 24 dp (padrão) | normal | `colecao_add.svg` |
| `library_add_outlined` | `features/collections/ui/collection_screen.dart:112` | Adicionar obras | 24 dp (padrão) | normal | `colecao_library_add_outlined.svg` |
| `remove_circle_outline` | `features/collections/ui/collection_screen.dart:149` | Remover da coleção | 24 dp (padrão) | normal | `colecao_remove_circle_outline.svg` |
| `drag_handle` | `features/collections/ui/collection_screen.dart:156` | — | 24 dp (padrão) | normal | `colecao_drag_handle.svg` |

### Coleção · adicionar obra

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `add` | `features/collections/ui/add_to_collection_sheet.dart:63` | Nova coleção | 24 dp (padrão) | normal | `colecao_adicionar_obra_add.svg` |

### Coleção · escolher obras

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `search` | `features/collections/ui/comic_picker_sheet.dart:79` | — | 24 dp (padrão) | normal | `colecao_escolher_obras_search.svg` |

### Coleções

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `collections_bookmark_outlined` | `features/collections/ui/collections_tab.dart:30` | — | 24 dp (padrão) | normal | `colecoes_collections_bookmark_outlined.svg` |
| `collections_bookmark_outlined` | `features/collections/ui/collections_tab.dart:72` | — | 40 dp | normal | `colecoes_collections_bookmark_outlined.svg` |

### Conta Google

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `login` | `features/account/ui/account_screen.dart:61` | Entrar com Google | 24 dp (padrão) | normal | `conta_google_login.svg` |
| `person` | `features/account/ui/account_screen.dart:67` | Entrar com Google | 24 dp (padrão) | normal | `conta_google_person.svg` |
| `sync` | `features/account/ui/account_screen.dart:96` | Sincronizar agora | 24 dp (padrão) | normal | `conta_google_sync.svg` |

### Detalhes da HQ

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `edit_outlined` | `features/comic_details/ui/comic_details_screen.dart:99` | Editar informações | 24 dp (padrão) | normal | `detalhes_da_hq_edit_outlined.svg` |
| `chrome_reader_mode_outlined` | `features/comic_details/ui/comic_details_screen.dart:278` | — | 24 dp (padrão) | normal | `detalhes_da_hq_chrome_reader_mode_outlined.svg` |
| `link_off` | `features/comic_details/ui/comic_details_screen.dart:288` | Arquivo não encontrado | 24 dp (padrão) | normal | `detalhes_da_hq_link_off.svg` |
| `favorite` | `features/comic_details/ui/comic_details_screen.dart:314` | — | 24 dp (padrão) | normal | `detalhes_da_hq_favorite.svg` |
| `favorite_border` | `features/comic_details/ui/comic_details_screen.dart:315` | — | 24 dp (padrão) | normal | `detalhes_da_hq_favorite_border.svg` |
| `watch_later` | `features/comic_details/ui/comic_details_screen.dart:326` | — | 24 dp (padrão) | normal | `detalhes_da_hq_watch_later.svg` |
| `watch_later_outlined` | `features/comic_details/ui/comic_details_screen.dart:327` | — | 24 dp (padrão) | normal | `detalhes_da_hq_watch_later_outlined.svg` |
| `task_alt` | `features/comic_details/ui/comic_details_screen.dart:338` | — | 24 dp (padrão) | normal | `detalhes_da_hq_task_alt.svg` |
| `radio_button_unchecked` | `features/comic_details/ui/comic_details_screen.dart:339` | — | 24 dp (padrão) | normal | `detalhes_da_hq_radio_button_unchecked.svg` |
| `info_outline` | `features/comic_details/ui/comic_details_screen.dart:358` | Informações | 24 dp (padrão) | normal | `detalhes_da_hq_info_outline.svg` |
| `bookmark_border` | `features/comic_details/ui/comic_details_screen.dart:407` | — | 20 dp | normal | `detalhes_da_hq_bookmark_border.svg` |
| `layers_outlined` | `features/comic_details/ui/comic_details_screen.dart:592` | — | 18 dp | normal | `detalhes_da_hq_layers_outlined.svg` |
| `add` | `features/comic_details/ui/comic_details_screen.dart:612` | — | 18 dp | normal | `detalhes_da_hq_add.svg` |

### Detalhes · localizar arquivo

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `folder_open` | `features/comic_details/ui/relink_sheet.dart:135` | — | 24 dp (padrão) | normal | `detalhes_localizar_arquivo_folder_open.svg` |
| `verified` | `features/comic_details/ui/relink_sheet.dart:167` | — | 24 dp (padrão) | normal | `detalhes_localizar_arquivo_verified.svg` |
| `help_outline` | `features/comic_details/ui/relink_sheet.dart:167` | — | 24 dp (padrão) | normal | `detalhes_localizar_arquivo_help_outline.svg` |

### Escaneamento

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `cancel_outlined` | `features/scanner/ui/scan_status_banner.dart:65` | — | 24 dp (padrão) | normal | `escaneamento_cancel_outlined.svg` |
| `check_circle_outline` | `features/scanner/ui/scan_status_banner.dart:67` | — | 24 dp (padrão) | normal | `escaneamento_check_circle_outline.svg` |
| `warning_amber_outlined` | `features/scanner/ui/scan_status_banner.dart:68` | — | 24 dp (padrão) | normal | `escaneamento_warning_amber_outlined.svg` |
| `close` | `features/scanner/ui/scan_status_banner.dart:79` | Fechar | 24 dp (padrão) | normal | `escaneamento_close.svg` |
| `error_outline` | `features/scanner/ui/scan_status_banner.dart:88` | Escaneamento interrompido por um erro | 24 dp (padrão) | normal | `escaneamento_error_outline.svg` |
| `close` | `features/scanner/ui/scan_status_banner.dart:97` | Fechar | 24 dp (padrão) | normal | `escaneamento_close.svg` |

### Explorar (online)

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `search` | `features/online/ui/explore_screen.dart:74` | — | 24 dp (padrão) | normal | `explorar_online_search.svg` |
| `travel_explore` | `features/online/ui/explore_screen.dart:81` | — | 24 dp (padrão) | normal | `explorar_online_travel_explore.svg` |
| `search_off` | `features/online/ui/explore_screen.dart:95` | — | 24 dp (padrão) | normal | `explorar_online_search_off.svg` |

### Explorar · leitor

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `arrow_back` | `features/online/ui/online_reader_screen.dart:226` | Voltar | 24 dp (padrão) | normal | `explorar_leitor_arrow_back.svg` |
| `west` | `features/online/ui/online_reader_screen.dart:241` | Ler da esquerda | 24 dp (padrão) | normal | `explorar_leitor_west.svg` |
| `east` | `features/online/ui/online_reader_screen.dart:241` | Ler da esquerda | 24 dp (padrão) | normal | `explorar_leitor_east.svg` |
| `check_circle_outline` | `features/online/ui/online_reader_screen.dart:278` | — | 48 dp | normal | `explorar_leitor_check_circle_outline.svg` |

### Explorar · obra

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `chevron_right` | `features/online/ui/online_manga_screen.dart:156` | ${c.pages} páginas${c.volume == null ?  | 24 dp (padrão) | normal | `explorar_obra_chevron_right.svg` |

### Histórico

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `history` | `features/history/ui/history_tab.dart:69` | — | 24 dp (padrão) | normal | `historico_history.svg` |
| `delete_sweep_outlined` | `features/history/ui/history_tab.dart:80` | Limpar histórico | 24 dp (padrão) | normal | `historico_delete_sweep_outlined.svg` |
| `delete_outline` | `features/history/ui/history_tab.dart:108` | — | 24 dp (padrão) | normal | `historico_delete_outline.svg` |

### Início

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `auto_stories` | `features/home/ui/home_screen.dart:48` | — | 22 dp | normal | `inicio_auto_stories.svg` |
| `search` | `features/home/ui/home_screen.dart:63` | Buscar | 24 dp (padrão) | normal | `inicio_search.svg` |
| `auto_stories_outlined` | `features/home/ui/home_screen.dart:85` | — | 24 dp (padrão) | normal | `inicio_auto_stories_outlined.svg` |
| `create_new_folder_outlined` | `features/home/ui/home_screen.dart:92` | Adicionar pasta | 24 dp (padrão) | normal | `inicio_create_new_folder_outlined.svg` |
| `folder_outlined` | `features/home/ui/home_screen.dart:218` | — | 24 dp (padrão) | normal | `inicio_folder_outlined.svg` |
| `play_arrow` | `features/home/ui/home_screen.dart:405` | — | 24 dp (padrão) | normal | `inicio_play_arrow.svg` |
| `info_outline` | `features/home/ui/home_screen.dart:412` | Detalhes | 24 dp (padrão) | normal | `inicio_info_outline.svg` |

### Itens da biblioteca

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `more_vert` | `shared/widgets/comic_tiles.dart:65` | — | 24 dp (padrão) | normal | `itens_da_biblioteca_more_vert.svg` |
| `favorite` | `shared/widgets/comic_tiles.dart:132` | Mais ações | 18 dp | normal | `itens_da_biblioteca_favorite.svg` |
| `more_vert` | `shared/widgets/comic_tiles.dart:135` | Mais ações | 18 dp | normal | `itens_da_biblioteca_more_vert.svg` |

### Leitor

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `pause` | `features/reader/ui/reader_screen.dart:788` | — | 22 dp | normal | `leitor_pause.svg` |
| `link_off` | `features/reader/ui/reader_screen.dart:964` | — | 24 dp (padrão) | normal | `leitor_link_off.svg` |
| `error_outline` | `features/reader/ui/reader_screen.dart:964` | — | 24 dp (padrão) | normal | `leitor_error_outline.svg` |

### Leitor · barras

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `arrow_back` | `features/reader/ui/reader_controls.dart:70` | Voltar | 24 dp (padrão) | normal | `leitor_barras_arrow_back.svg` |
| `chat_bubble_outline` | `features/reader/ui/reader_controls.dart:103` | Desligar Bubble Zoom | 24 dp (padrão) | normal | `leitor_barras_chat_bubble_outline.svg` |
| `chat_bubble` | `features/reader/ui/reader_controls.dart:104` | Desligar Bubble Zoom | 24 dp (padrão) | selecionado | `leitor_barras_chat_bubble.svg` |
| `bookmark` | `features/reader/ui/reader_controls.dart:113` | Remover marcador | 24 dp (padrão) | normal | `leitor_barras_bookmark.svg` |
| `bookmark_border` | `features/reader/ui/reader_controls.dart:113` | Remover marcador | 24 dp (padrão) | normal | `leitor_barras_bookmark_border.svg` |
| `chevron_left` | `features/reader/ui/reader_controls.dart:179` | Próxima | 24 dp (padrão) | normal | `leitor_barras_chevron_left.svg` |
| `chevron_right` | `features/reader/ui/reader_controls.dart:212` | Anterior | 24 dp (padrão) | normal | `leitor_barras_chevron_right.svg` |

### Leitor · miniaturas

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `broken_image_outlined` | `features/reader/ui/thumbnails_sheet.dart:94` | — | 24 dp (padrão) | normal | `leitor_miniaturas_broken_image_outlined.svg` |

### Leitor · página

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `add_circle` | `features/reader/ui/spread_view.dart:182` | — | 16 dp | normal | `leitor_pagina_add_circle.svg` |
| `broken_image_outlined` | `features/reader/ui/spread_view.dart:251` | — | 48 dp | normal | `leitor_pagina_broken_image_outlined.svg` |

### Ler depois

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `watch_later_outlined` | `features/library/ui/read_later_tab.dart:32` | — | 24 dp (padrão) | normal | `ler_depois_watch_later_outlined.svg` |

### Navegação inferior

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `home_outlined` | `app/shells/main_shell.dart:27` | — | 24 dp (padrão) | normal | `navegacao_inferior_home_outlined.svg` |
| `home` | `app/shells/main_shell.dart:28` | — | 24 dp (padrão) | selecionado | `navegacao_inferior_home.svg` |
| `collections_bookmark_outlined` | `app/shells/main_shell.dart:32` | — | 24 dp (padrão) | normal | `navegacao_inferior_collections_bookmark_outlined.svg` |
| `collections_bookmark` | `app/shells/main_shell.dart:33` | — | 24 dp (padrão) | selecionado | `navegacao_inferior_collections_bookmark.svg` |
| `travel_explore_outlined` | `app/shells/main_shell.dart:37` | — | 24 dp (padrão) | normal | `navegacao_inferior_travel_explore_outlined.svg` |
| `travel_explore` | `app/shells/main_shell.dart:38` | — | 24 dp (padrão) | selecionado | `navegacao_inferior_travel_explore.svg` |
| `settings_outlined` | `app/shells/main_shell.dart:42` | — | 24 dp (padrão) | normal | `navegacao_inferior_settings_outlined.svg` |
| `settings` | `app/shells/main_shell.dart:43` | — | 24 dp (padrão) | selecionado | `navegacao_inferior_settings.svg` |

### Organizar por série

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `undo` | `features/organize/ui/organize_screen.dart:184` | Última organização: ${_lastMoves.length} arquivos | 24 dp (padrão) | normal | `organizar_por_serie_undo.svg` |
| `drive_file_move_outline` | `features/organize/ui/organize_screen.dart:224` | Mover $selecionados arquivo${selecionados == 1 ?  | 24 dp (padrão) | normal | `organizar_por_serie_drive_file_move_outline.svg` |

### Pastas

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `radar` | `features/scanner/ui/folders_screen.dart:79` | Escanear | 24 dp (padrão) | normal | `pastas_radar.svg` |
| `create_new_folder_outlined` | `features/scanner/ui/folders_screen.dart:87` | Adicionar pasta | 24 dp (padrão) | normal | `pastas_create_new_folder_outlined.svg` |
| `create_new_folder_outlined` | `features/scanner/ui/folders_screen.dart:102` | — | 24 dp (padrão) | normal | `pastas_create_new_folder_outlined.svg` |
| `folder` | `features/scanner/ui/folders_screen.dart:167` | ${folder.path}\n$count obra${count == 1 ?  | 24 dp (padrão) | normal | `pastas_folder.svg` |

### Permissão de arquivos

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `folder_shared_outlined` | `features/scanner/ui/storage_access.dart:16` | Acesso aos arquivos | 24 dp (padrão) | normal | `permissao_de_arquivos_folder_shared_outlined.svg` |

### Recortes

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `broken_image_outlined` | `features/crops/ui/crops_tab.dart:53` | — | 24 dp (padrão) | normal | `recortes_broken_image_outlined.svg` |
| `crop` | `features/crops/ui/crops_tab.dart:71` | — | 24 dp (padrão) | normal | `recortes_crop.svg` |

### Recortes · cortar

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `crop` | `features/crops/ui/crop_screen.dart:184` | Recortar | 24 dp (padrão) | normal | `recortes_cortar_crop.svg` |

### Recortes · visualizador

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `delete_outline` | `features/crops/ui/crop_viewer.dart:106` | Excluir | 24 dp (padrão) | normal | `recortes_visualizador_delete_outline.svg` |
| `share` | `features/crops/ui/crop_viewer.dart:130` | Compartilhar | 24 dp (padrão) | normal | `recortes_visualizador_share.svg` |
| `download` | `features/crops/ui/crop_viewer.dart:135` | Compartilhar | 24 dp (padrão) | normal | `recortes_visualizador_download.svg` |
| `chrome_reader_mode_outlined` | `features/crops/ui/crop_viewer.dart:146` | Página ${crop.page + 1} | 24 dp (padrão) | normal | `recortes_visualizador_chrome_reader_mode_outlined.svg` |

### Série

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `edit_outlined` | `features/series/ui/series_screen.dart:41` | Renomear série | 24 dp (padrão) | normal | `serie_edit_outlined.svg` |

### Tela de erro

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `error_outline` | `shared/widgets/error_view.dart:19` | — | 48 dp | normal | `tela_de_erro_error_outline.svg` |

### features/online/ui/online_widgets.dart

| Ícone atual | Onde (arquivo:linha) | Função | Tamanho | Estado | Arquivo novo |
|---|---|---|---|---|---|
| `menu_book_outlined` | `features/online/ui/online_widgets.dart:27` | — | 24 dp (padrão) | normal | `features_online_ui_online_widgets_dart_menu_book_outlined.svg` |
| `broken_image_outlined` | `features/online/ui/online_widgets.dart:33` | — | 24 dp (padrão) | normal | `features_online_ui_online_widgets_dart_broken_image_outlined.svg` |
