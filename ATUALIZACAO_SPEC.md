# ATUALIZAÇÃO DA ESPECIFICAÇÃO TÉCNICA DO KOMI — MÓDULOS LOCAL E ONLINE

Quero que você atualize a especificação técnica do projeto Komi, incorporando os requisitos abaixo ao documento existente.

**IMPORTANTE:** Não quero que você reconstrua o projeto do zero, elimine funcionalidades anteriores ou substitua decisões já estabelecidas. Quero uma atualização da documentação, mantendo todos os requisitos funcionais, regras de negócio, stack tecnológica, arquitetura, estrutura de pastas e modelo de dados já definidos.

A nova atualização deverá introduzir uma separação clara entre duas grandes áreas do aplicativo: **LOCAL e ONLINE**.

# 1. NOVA ORGANIZAÇÃO PRINCIPAL DO APLICATIVO

A navegação principal do Komi deverá apresentar duas seções independentes:

## 1.1. LOCAL — Minha biblioteca

Área destinada às obras armazenadas no dispositivo ou adicionadas à biblioteca local.

Deverá incluir:

- Biblioteca de mangás, manhwas, manhuas e HQs.
- Arquivos CBZ e CBR.
- Pastas contendo imagens JPG, JPEG, PNG e WEBP.
- Obras adicionadas manualmente.
- Escaneamento de diretórios locais.
- Pesquisa e filtros.
- Favoritos.
- Lista Ler Depois.
- Histórico de leitura.
- Continuar lendo.
- Coleções personalizadas.
- Agrupamento de séries.
- Progresso de leitura.
- Marcadores e anotações.
- Recortes de páginas.
- Gerenciamento de arquivos e armazenamento.

O acesso à biblioteca local não deverá exigir cadastro ou autenticação.

A integração com Google Drive deverá continuar disponível como origem externa de arquivos, mantendo suas regras próprias de autenticação, download e permissões.

## 1.2. ONLINE — Explorar e ler

Área destinada à descoberta, pesquisa e leitura de obras disponibilizadas por fontes da internet.

Deverá incluir:

- Catálogo de mangás.
- Catálogo de manhwas.
- Catálogo de manhuas.
- Catálogo de HQs.
- Pesquisa por título.
- Filtros por categoria.
- Filtros por gênero, quando disponíveis.
- Filtro por idioma.
- Identificação de obras disponíveis em português brasileiro.
- Visualização de capas.
- Informações das obras.
- Lista de capítulos.
- Leitura online dentro do aplicativo, quando tecnicamente possível e autorizada.
- Gerenciamento de fontes.
- Downloads autorizados para leitura offline.
- Histórico de leitura online.
- Favoritos online.

A interface deverá deixar evidente quando o usuário estiver navegando na biblioteca local ou no catálogo online.

# 2. SISTEMA DE FONTES ONLINE

O Komi deverá possuir um sistema modular de fontes.

A intenção é permitir que o aplicativo já venha com algumas fontes compatíveis e autorizadas configuradas, mas que o usuário também possa adicionar novas fontes posteriormente.

## 2.1. Fontes pré-configuradas

O aplicativo poderá disponibilizar fontes previamente configuradas, desde que:

- Exista possibilidade técnica de integração.
- A utilização da API ou do conteúdo seja permitida.
- As condições de uso da plataforma sejam respeitadas.
- A leitura dentro do Komi seja autorizada.

As fontes deverão ser organizadas por idioma e categoria.

O português brasileiro deverá ser priorizado.

## 2.2. Fontes personalizadas

O usuário deverá poder:

- Adicionar uma fonte por meio de endereço ou módulo compatível.
- Ativar e desativar fontes.
- Atualizar fontes.
- Remover fontes.
- Consultar informações da fonte.
- Verificar se a fonte está funcionando.
- Identificar o idioma disponibilizado.
- Visualizar possíveis erros de conexão ou indisponibilidade.

IMPORTANTE: não considerar que qualquer URL de site possa ser automaticamente transformada em uma fonte funcional.

Cada fonte deverá possuir um adaptador compatível com sua estrutura, API ou protocolo de integração.

Não desenvolver mecanismos destinados a contornar paywalls, autenticações, DRM, restrições técnicas ou direitos autorais.

# 3. PESQUISA E DESCOBERTA DE OBRAS

O usuário deverá conseguir pesquisar uma obra pelo nome e consultar resultados das fontes habilitadas.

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

O aplicativo deverá priorizar resultados em português brasileiro.

Quando uma obra não possuir tradução em português, o Komi poderá apresentar outras opções de idioma, identificando claramente a língua disponível.

Não deverá apresentar uma tradução como português quando ela não estiver disponível.

# 4. LEITURA ONLINE

O usuário deverá conseguir abrir uma obra encontrada em uma fonte e visualizar seus capítulos dentro do Komi, quando a fonte permitir essa integração.

O fluxo deverá ser:

1. Acessar ONLINE.
2. Escolher uma categoria.
3. Pesquisar uma obra.
4. Abrir os detalhes.
5. Consultar os capítulos.
6. Selecionar um capítulo.
7. Abrir o leitor.
8. Ler utilizando os recursos disponíveis no Komi.

O leitor online deverá compartilhar a experiência de leitura do leitor local sempre que tecnicamente possível.

Deverão ser preservados os recursos compatíveis:

- Navegação por páginas.
- Direção LTR e RTL.
- Zoom.
- Ajuste de imagem.
- Navegação por gestos.
- Progresso de leitura.
- Marcadores, quando aplicáveis.
- Bubble Zoom, quando as imagens puderem ser processadas.

O leitor não deverá modificar os arquivos ou conteúdos disponibilizados pelas fontes.

# 5. INTEGRAÇÃO ENTRE LOCAL E ONLINE

Apesar de serem duas áreas separadas, deverá existir integração entre elas.

O usuário poderá encontrar uma obra na seção ONLINE e adicioná-la à sua biblioteca LOCAL.

O aplicativo deverá distinguir:

- Obra disponível somente online.
- Obra disponível online e adicionada à biblioteca.
- Obra baixada para leitura offline, quando permitido.
- Obra importada de arquivo local.
- Obra proveniente do Google Drive.

A inclusão de uma obra online na biblioteca local não deverá significar automaticamente que seu conteúdo foi baixado.

O Komi deverá manter a referência à fonte original e identificar se o conteúdo continua disponível online.

# 6. PROGRESSO DE LEITURA

O progresso deverá ser controlado de maneira independente para cada origem e obra.

Regras:

- Progresso de leitura local separado do progresso online.
- Histórico independente por origem.
- Identificação da última página ou capítulo lido.
- Identificação da última posição válida.
- Salvamento automático.
- Recuperação do progresso.
- Continuação da leitura de onde o usuário parou.

Quando uma obra estiver disponível nas duas modalidades, o aplicativo deverá evitar misturar os progressos sem uma correspondência confiável entre capítulos e páginas.

# 7. DOWNLOADS E LEITURA OFFLINE

O módulo online poderá permitir downloads para leitura offline quando a fonte autorizar.

Requisitos:

- Download de capítulos ou obras permitidas.
- Armazenamento organizado.
- Identificação do conteúdo baixado.
- Consulta do espaço utilizado.
- Exclusão de downloads pelo usuário.
- Leitura sem conexão quando houver cópia local autorizada.
- Preservação dos dados de progresso.

Os downloads online deverão ser diferenciados dos arquivos locais importados pelo usuário.

A limpeza de cache não deverá excluir automaticamente downloads que o usuário tenha marcado para manter offline.

# 8. BUBBLE ZOOM NAS DUAS MODALIDADES

O Bubble Zoom deverá ser pensado para funcionar tanto nas obras locais quanto nas obras online.

Deverá manter as características já especificadas:

- Identificação de balões.
- Ampliação de textos.
- Modo automático.
- Modo manual.
- Controle de velocidade.
- Pausa por pressão prolongada.
- Retomada da sequência.
- Identificação da ordem de leitura.
- Correção manual.
- Preservação do conteúdo ampliado.

A implementação deverá considerar que o acesso às imagens online pode possuir restrições técnicas ou de processamento.

Quando não for possível processar uma página, o leitor deverá continuar funcionando normalmente, sem Bubble Zoom naquela página.

# 9. ATUALIZAÇÃO DA ARQUITETURA E ESTRUTURA DE PASTAS

Incorporar os novos módulos à estrutura de pastas já definida.

Estrutura complementar sugerida:

```text
lib/
├── features/
│   ├── local_library/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── controllers/
│   │
│   ├── explore/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── controllers/
│   │
│   ├── online_sources/
│   │   ├── models/
│   │   ├── adapters/
│   │   ├── source_registry/
│   │   ├── source_manager/
│   │   └── services/
│   │
│   ├── online_reader/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── controllers/
│   │
│   └── downloads/
│       ├── models/
│       ├── services/
│       └── controllers/
```

Essa estrutura é complementar à arquitetura já existente. Não remover os módulos anteriores.

# 10. ATUALIZAÇÃO DO MODELO DE DADOS

Revisar o modelo SQLite já especificado para contemplar as novas funcionalidades.

Avaliar a necessidade das seguintes entidades:

**OnlineSource**
- id
- name
- base_url
- source_type
- language
- is_enabled
- is_available
- version
- created_at
- updated_at

**OnlineComic**
- id
- source_id
- source_identifier
- title
- original_title
- description
- cover_url
- language
- category
- author
- created_at
- updated_at

**OnlineChapter**
- id
- online_comic_id
- source_chapter_id
- title
- chapter_number
- published_at
- created_at

**OnlineReadingProgress**
- id
- online_comic_id
- chapter_id
- current_page
- highest_page
- progress_percent
- last_read_at
- updated_at

**Download**
- id
- source_id
- online_comic_id
- chapter_id
- local_path
- file_size
- download_status
- is_available_offline
- created_at

**ComicSourceLink**
- id
- local_comic_id
- source_id
- online_comic_id
- created_at

Avaliar os relacionamentos, índices e restrições de unicidade.

Não criar duplicações desnecessárias de entidades que já existem no modelo atual.

O objetivo é manter a biblioteca local e o catálogo online separados, mas permitir referências entre eles.

# 11. NOVOS REQUISITOS FUNCIONAIS

Adicionar à lista existente:

| Código | Descrição |
|---|---|
| RF-054 | Separar a navegação principal em LOCAL e ONLINE. |
| RF-055 | Manter biblioteca local e catálogo online independentes. |
| RF-056 | Disponibilizar catálogo de mangás, manhwas, manhuas e HQs online. |
| RF-057 | Disponibilizar fontes online pré-configuradas e autorizadas. |
| RF-058 | Permitir adicionar fontes personalizadas compatíveis. |
| RF-059 | Gerenciar fontes: ativar, desativar, atualizar e remover. |
| RF-060 | Pesquisar obras em fontes habilitadas. |
| RF-061 | Priorizar conteúdo em português brasileiro. |
| RF-062 | Exibir informações e capítulos das obras. |
| RF-063 | Permitir leitura online dentro do Komi quando autorizada. |
| RF-064 | Permitir adicionar obras online à biblioteca local. |
| RF-065 | Identificar a origem de cada obra. |
| RF-066 | Manter progresso online independente do local. |
| RF-067 | Permitir downloads autorizados para leitura offline. |
| RF-068 | Gerenciar downloads e espaço ocupado. |
| RF-069 | Preservar histórico e progresso das obras online. |
| RF-070 | Permitir Bubble Zoom nas páginas online quando tecnicamente possível. |
| RF-071 | Permitir verificar disponibilidade e funcionamento das fontes. |
| RF-072 | Preservar o estado de navegação ao alternar entre LOCAL e ONLINE. |

# 12. REGRAS DE NEGÓCIO ADICIONAIS

- RN-025: LOCAL e ONLINE deverão funcionar como áreas independentes.
- RN-026: A biblioteca local deverá continuar funcionando sem internet.
- RN-027: A pesquisa online deverá utilizar apenas fontes habilitadas.
- RN-028: As fontes deverão respeitar suas políticas e permissões.
- RN-029: O usuário poderá adicionar fontes compatíveis.
- RN-030: A adição de uma obra online à biblioteca não implica download automático.
- RN-031: O progresso local e online deverá ser independente.
- RN-032: Downloads deverão respeitar as permissões da fonte.
- RN-033: Downloads protegidos para uso offline não deverão ser removidos pela limpeza comum de cache.
- RN-034: O aplicativo deverá identificar claramente a origem do conteúdo.
- RN-035: A indisponibilidade de uma fonte não deverá comprometer a biblioteca local.
- RN-036: O Bubble Zoom deverá funcionar apenas quando houver acesso tecnicamente permitido às imagens.

# 13. INTERFACE E EXPERIÊNCIA DO USUÁRIO

A navegação deverá deixar LOCAL e ONLINE claramente separados.

Sugestão:

**LOCAL**
- Biblioteca
- Continuar lendo
- Favoritos
- Ler depois
- Coleções
- Histórico
- Google Drive

**ONLINE**
- Explorar
- Mangás
- Manhwas
- Manhuas
- HQs
- Pesquisar
- Fontes
- Downloads

A identidade visual deverá continuar coerente entre as duas áreas.

O leitor deverá ser compartilhado sempre que possível, evitando desenvolver dois leitores completamente diferentes.

# 14. ORIENTAÇÕES IMPORTANTES PARA A ATUALIZAÇÃO

Antes de finalizar:

1. Leia toda a especificação técnica anterior.
2. Preserve os requisitos já definidos.
3. Incorpore todos os itens desta atualização.
4. Atualize a numeração dos requisitos, se necessário.
5. Atualize as regras de negócio.
6. Atualize a arquitetura.
7. Atualize a estrutura de pastas.
8. Atualize o modelo de dados.
9. Atualize o planejamento de desenvolvimento.
10. Atualize os critérios de aceite.
11. Identifique decisões técnicas ainda pendentes.
12. Diferencie funcionalidades planejadas das efetivamente implementadas.

Não implemente código neste momento. Primeiro, quero a documentação técnica consolidada e coerente.

**RESULTADO ESPERADO:** uma nova versão completa da especificação técnica do Komi, incluindo biblioteca local, catálogo online, fontes personalizadas, leitura online, downloads autorizados, integração entre as duas áreas e Bubble Zoom compartilhado.

O documento deverá estar organizado em Markdown limpo, pronto para ser utilizado como referência oficial de desenvolvimento.
