# KOMI — Especificação Técnica do Projeto

**Documento:** Especificação funcional e técnica  
**Projeto:** Komi — Leitor de Mangás, Manhwas e Quadrinhos  
**Versão:** 1.0 — Especificação inicial  
**Plataforma inicial:** Android  
**Linguagem:** Dart  
**Framework:** Flutter  
**Ambiente de desenvolvimento:** Visual Studio Code  
**Sistema operacional de desenvolvimento:** Kali Linux  
**Identificador técnico do projeto:** `komi`

---

# 1. Visão geral do projeto

O Komi é um aplicativo de leitura de mangás, manhwas e quadrinhos, desenvolvido inicialmente para Android, com foco em experiência de leitura, organização de bibliotecas locais, integração com Google Drive e recursos avançados de visualização.

O aplicativo deverá priorizar uma experiência simples, fluida, personalizável e orientada ao leitor, oferecendo recursos que facilitem a leitura em dispositivos móveis.

Um dos principais diferenciais será o **Bubble Zoom**, recurso de ampliação inteligente dos balões e elementos textuais das páginas, permitindo acompanhar a leitura sem a necessidade de ampliar e reposicionar manualmente cada região.

## 1.1 Objetivos principais

- Permitir leitura de arquivos locais sem necessidade de cadastro.
- Organizar automaticamente os arquivos compatíveis em uma biblioteca.
- Oferecer leitura confortável em telas de dispositivos móveis.
- Preservar o progresso individual de cada obra.
- Disponibilizar ferramentas de organização e personalização.
- Integrar o Google Drive para navegação e leitura de arquivos armazenados na nuvem.
- Implementar o Bubble Zoom com modos automático e manual.
- Disponibilizar mecanismos de backup e restauração dos dados.

## 1.2 Princípios do aplicativo

1. Prioridade para funcionamento local e offline.
2. Preservação dos arquivos originais.
3. Controle do leitor sobre a experiência de leitura.
4. Interface limpa, intuitiva e personalizável.
5. Salvamento automático do progresso.
6. Separação entre arquivos originais e dados internos do aplicativo.
7. Não realizar alterações em arquivos externos sem autorização explícita.

---

# 2. Stack tecnológica

## 2.1 Tecnologias definidas

| Tecnologia | Finalidade |
|---|---|
| Flutter | Framework de desenvolvimento multiplataforma |
| Dart | Linguagem de programação |
| Visual Studio Code | Ambiente de desenvolvimento |
| Android SDK | Compilação e execução Android |
| Android Studio | Gerenciamento do SDK e emuladores |
| SQLite | Banco de dados local |
| Google Drive API | Integração com armazenamento em nuvem |

## 2.2 Tecnologias previstas

| Tecnologia | Aplicação |
|---|---|
| Drift | Camada de persistência e acesso ao SQLite |
| Riverpod | Gerenciamento de estado |
| Bibliotecas de arquivos compactados | Leitura de CBZ e CBR |
| Image processing | Processamento e visualização de imagens |
| Google Sign-In / OAuth 2.0 | Autenticação para acesso ao Drive |
| Android Storage APIs | Acesso aos arquivos locais |
| Image cropper | Recorte de regiões das páginas |
| Share API | Compartilhamento de imagens e arquivos |

**Observação:** Drift e Riverpod são escolhas previstas, ainda sujeitas à confirmação na implementação. A biblioteca de arquivos compactados deverá ser validada para garantir compatibilidade real com RAR/CBR no Android.

## 2.3 Formatos de arquivos

### Primeira versão

- `.cbz`
- `.cbr`
- `.jpg`
- `.jpeg`
- `.png`
- `.webp`

### Versões futuras

- PDF.

O formato CBR utiliza arquivos RAR. Portanto, sua leitura exige uma biblioteca ou mecanismo que ofereça suporte efetivo à extração de RAR no Android.

Não considerar uma biblioteca compatível com CBR apenas por oferecer suporte a ZIP ou CBZ.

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
- Cache.
- Processamento de imagens.

## 3.2 Organização de pastas

Estrutura proposta:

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
│   │   │   └── google_drive/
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
│   │   ├── reader/
│   │   ├── bubble_zoom/
│   │   ├── bookmarks/
│   │   ├── collections/
│   │   ├── favorites/
│   │   ├── history/
│   │   ├── google_drive/
│   │   ├── backup/
│   │   ├── settings/
│   │   └── storage/
│   │
│   └── shared/
│       ├── widgets/
│       ├── components/
│       └── helpers/
│
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── pubspec.yaml
└── README.md
```

A estrutura deverá ser criada progressivamente, conforme as funcionalidades forem implementadas.

---

# 4. Requisitos funcionais

## RF-001 — Biblioteca local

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

## RF-002 — Tela inicial

A tela inicial deverá apresentar seções organizadas:

1. Continuar lendo.
2. Adicionados recentemente.
3. Favoritos.
4. Minhas pastas e coleções.
5. Google Drive.

As seções sem conteúdo deverão permanecer ocultas.

Quando a biblioteca estiver vazia, o aplicativo deverá apresentar orientações para adicionar arquivos e iniciar uma leitura.

## RF-003 — Escaneamento de arquivos

O aplicativo deverá identificar arquivos compatíveis armazenados em diretórios autorizados pelo usuário.

Regras:

- O escaneamento ocorrerá somente mediante solicitação explícita.
- Não deverá ocorrer automaticamente a cada abertura do aplicativo.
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

## RF-004 — Identificação e metadados

O aplicativo deverá utilizar o arquivo `ComicInfo.xml`, quando disponível e válido, para obter informações da obra.

Na ausência de metadados válidos:

- O título deverá ser obtido do nome do arquivo ou da pasta.
- A capa deverá ser identificada a partir das imagens disponíveis.
- O usuário poderá editar informações internas do aplicativo.
- O usuário poderá selecionar outra imagem como capa.

As alterações de metadados deverão ocorrer somente no banco de dados interno, sem modificar os arquivos originais.

## RF-005 — Tratamento de arquivos indisponíveis

Quando um arquivo cadastrado deixar de existir no local original:

- A obra deverá permanecer registrada.
- O progresso deverá ser preservado.
- Os metadados deverão ser preservados.
- A obra deverá ser identificada como indisponível.
- O usuário deverá ter a opção de localizar novamente o arquivo e vinculá-lo ao cadastro existente.

---

# 5. Requisitos do leitor

## RF-006 — Abertura e navegação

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

O aplicativo deverá oferecer:

- Grade de miniaturas.
- Identificação das páginas.
- Navegação direta para uma página específica.
- Seleção de página para abertura imediata.

## RF-010 — Progresso de leitura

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

## RF-011 — Interrupções

Ao alternar entre aplicativos, receber interrupções ou retornar ao leitor:

- Restaurar a mesma página.
- Restaurar o zoom.
- Restaurar a posição da imagem.
- Restaurar a configuração de leitura.
- Manter os controles ocultos.

O salvamento deverá ocorrer de forma contínua, sem depender exclusivamente do fechamento do aplicativo.

## RF-012 — Teclas de volume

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

---

# 7. Favoritos, histórico, coleções e marcadores

## RF-023 — Favoritos

O usuário poderá marcar e desmarcar obras como favoritas.

A biblioteca deverá permitir filtrar essas obras.

## RF-024 — Ler depois

O usuário poderá marcar obras para leitura posterior.

O estado deverá ser independente dos favoritos.

## RF-025 — Histórico

O aplicativo deverá manter histórico de leitura e permitir acesso às obras abertas recentemente.

## RF-026 — Coleções

O usuário poderá criar coleções personalizadas e adicionar ou remover obras.

## RF-027 — Séries

O aplicativo deverá permitir agrupar obras pertencentes a uma mesma série.

O agrupamento poderá ser baseado nos metadados ou ser ajustado manualmente.

## RF-028 — Marcadores e anotações

O usuário poderá:

- Criar marcadores em páginas específicas.
- Adicionar anotações.
- Editar anotações.
- Excluir marcadores.
- Consultar os marcadores da obra.

Os marcadores deverão permanecer vinculados à obra e à página correspondente.

---

# 8. Recortes e compartilhamento

## RF-029 — Recorte de imagens

O usuário poderá selecionar regiões específicas das páginas.

O recorte deverá:

- Ser armazenado separadamente do arquivo original.
- Permitir exportação.
- Permitir compartilhamento.
- Não alterar a página original.

Os recortes não deverão ser incluídos no backup por padrão.

---

# 9. Integração com Google Drive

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

Não haverá sincronização de progresso de leitura entre dispositivos na primeira versão.

A integração deverá respeitar permissões concedidas pelo usuário.

---

# 10. Backup e restauração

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

Os recortes de imagens ficarão excluídos por padrão.

Os arquivos originais dos quadrinhos não deverão ser copiados automaticamente para o backup.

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

---

# 12. Configurações gerais

## RF-039 — Preferências de leitura

O aplicativo deverá disponibilizar configurações para:

- Direção de leitura.
- Página única ou dupla.
- Ajuste de imagem.
- Controle pelas teclas de volume.
- Ativação do Bubble Zoom.
- Modo automático ou manual.
- Categorias de elementos reconhecidos.
- Velocidade do Bubble Zoom.

## RF-040 — Preferências gerais

As configurações deverão ser persistidas localmente e recuperadas na próxima abertura.

---

# 13. Regras de negócio

| Código | Regra |
|---|---|
| RN-001 | A biblioteca local não exige cadastro. |
| RN-002 | O escaneamento só ocorre mediante solicitação do usuário. |
| RN-003 | O escaneamento é recursivo por padrão. |
| RN-004 | Pastas vazias não geram obras. |
| RN-005 | Imagens em diretórios diferentes formam obras independentes. |
| RN-006 | Uma pasta com uma imagem pode representar uma obra válida. |
| RN-007 | Arquivos originais nunca são alterados automaticamente. |
| RN-008 | Obras duplicadas não devem ser cadastradas novamente. |
| RN-009 | Metadados locais devem ser preservados quando a origem ficar indisponível. |
| RN-010 | O leitor abre na última página válida. |
| RN-011 | O progresso é salvo automaticamente. |
| RN-012 | Conclusão da obra é independente do percentual de leitura. |
| RN-013 | A primeira página aparece isoladamente no modo de páginas duplas. |
| RN-014 | As teclas de volume só controlam a leitura quando o leitor está ativo. |
| RN-015 | A direção de leitura não modifica a função das teclas de volume. |
| RN-016 | O Bubble Zoom permanece desativado até ativação explícita. |
| RN-017 | As preferências do Bubble Zoom são persistidas. |
| RN-018 | O elemento ampliado permanece visível enquanto a sequência estiver pausada. |
| RN-019 | A ordem incerta de leitura exige intervenção do usuário. |
| RN-020 | Os recortes são armazenados separadamente dos originais. |
| RN-021 | O Drive não é modificado durante a leitura. |
| RN-022 | A limpeza do cache não exclui dados de leitura. |
| RN-023 | A restauração não deve gerar duplicações. |
| RN-024 | Os recortes não entram no backup por padrão. |

---

# 14. Modelo de dados

O banco de dados local deverá utilizar SQLite.

A camada de persistência poderá utilizar Drift, com suporte a migrações e consultas reativas.

O modelo abaixo representa uma proposta inicial de entidades e relacionamentos para atender aos requisitos funcionais.

## 14.1 Entidade: Comic

Representa uma obra cadastrada.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| title | TEXT | Título |
| original_title | TEXT | Título original, se disponível |
| description | TEXT | Descrição |
| cover_path | TEXT | Caminho da capa |
| source_type | TEXT | LOCAL ou DRIVE |
| source_path | TEXT | Caminho ou identificador da origem |
| source_identifier | TEXT | Identificador único da origem |
| series_id | INTEGER | Série associada |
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

## 14.2 Entidade: ReadingProgress

Armazena o progresso individual.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra associada |
| current_page | INTEGER | Última página |
| highest_page | INTEGER | Página mais avançada |
| progress_percent | REAL | Percentual |
| zoom_scale | REAL | Zoom atual |
| pan_x | REAL | Posição horizontal |
| pan_y | REAL | Posição vertical |
| last_read_at | DATETIME | Última leitura |
| updated_at | DATETIME | Atualização |

O estado deverá permitir recuperação de posições inválidas por meio de um registro anterior válido.

## 14.3 Entidade: ReadingStateHistory

Armazena estados anteriores válidos para recuperação.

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

## 14.4 Entidade: Collection

Representa coleções personalizadas.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| name | TEXT | Nome |
| description | TEXT | Descrição |
| created_at | DATETIME | Criação |

## 14.5 Entidade: CollectionComic

Relaciona obras e coleções.

| Campo | Tipo | Descrição |
|---|---|---|
| collection_id | INTEGER | Coleção |
| comic_id | INTEGER | Obra |
| position | INTEGER | Ordem |

Relacionamento N:N.

## 14.6 Entidade: Series

Representa séries de obras.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| name | TEXT | Nome |
| description | TEXT | Descrição |

## 14.7 Entidade: Bookmark

Representa marcadores e anotações.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra |
| page_number | INTEGER | Página |
| title | TEXT | Título |
| note | TEXT | Anotação |
| created_at | DATETIME | Criação |
| updated_at | DATETIME | Atualização |

## 14.8 Entidade: Crop

Armazena recortes realizados pelo usuário.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| comic_id | INTEGER | Obra |
| page_number | INTEGER | Página |
| image_path | TEXT | Caminho do recorte |
| created_at | DATETIME | Criação |

## 14.9 Entidade: ReaderSettings

Armazena preferências gerais do leitor.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| reading_direction | TEXT | LTR ou RTL |
| page_mode | TEXT | SINGLE ou DOUBLE |
| fit_mode | TEXT | PAGE, WIDTH, HEIGHT ou ORIGINAL |
| volume_keys_enabled | BOOLEAN | Teclas de volume |
| bubble_zoom_enabled | BOOLEAN | Bubble Zoom |
| bubble_zoom_mode | TEXT | AUTO ou MANUAL |
| bubble_zoom_speed | REAL | Velocidade |
| updated_at | DATETIME | Atualização |

## 14.10 Entidade: BubbleZoomCategory

Armazena as categorias habilitadas.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| category | TEXT | Tipo de elemento |
| is_enabled | BOOLEAN | Ativado |

Categorias previstas:

- SPEECH
- THOUGHT
- NARRATION
- CAPTION
- ONOMATOPOEIA

## 14.11 Entidade: ScanHistory

Registra os escaneamentos.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| root_path | TEXT | Diretório escaneado |
| started_at | DATETIME | Início |
| finished_at | DATETIME | Finalização |
| files_found | INTEGER | Arquivos encontrados |
| comics_added | INTEGER | Obras adicionadas |
| errors_count | INTEGER | Erros |
| status | TEXT | Estado do processo |

## 14.12 Entidade: BackupHistory

Registra operações de backup e restauração.

| Campo | Tipo | Descrição |
|---|---|---|
| id | INTEGER | Identificador |
| operation | TEXT | BACKUP ou RESTORE |
| destination | TEXT | Destino |
| file_path | TEXT | Local do arquivo |
| status | TEXT | Resultado |
| created_at | DATETIME | Data |

---

# 15. Relacionamentos do banco

Relacionamentos principais:

```text
Series
  |
  | 1:N
  |
Comic
  |
  | 1:1
  |
ReadingProgress
  |
  | 1:N
  |
ReadingStateHistory

Comic
  |
  | 1:N
  |
Bookmark

Comic
  |
  | 1:N
  |
Crop

Comic
  |
  | N:N
  |
Collection
  |
  | 1:N
  |
CollectionComic

ReaderSettings
  |
  | 1:N
  |
BubbleZoomCategory
```

Observações:

- A relação entre Comic e Collection será implementada por tabela intermediária.
- ReadingProgress deverá possuir restrição de unicidade por obra.
- O cadastro de uma obra deverá possuir identificador estável para controle de duplicidade.
- Os caminhos dos arquivos deverão ser tratados de forma segura.
- O banco deverá utilizar chaves estrangeiras e migrações versionadas.
- Os registros de progresso deverão ser preservados quando a origem da obra ficar indisponível.

---

# 16. Requisitos não funcionais

## RNF-001 — Desempenho

- A biblioteca deverá carregar de maneira eficiente.
- O leitor deverá apresentar transições suaves.
- O carregamento de imagens deverá evitar travamentos.
- O escaneamento deverá ocorrer sem bloquear a interface.
- O processamento de imagens deverá considerar o consumo de memória.

## RNF-002 — Confiabilidade

- Falhas em um arquivo não deverão interromper o processamento de outros arquivos.
- O progresso deverá ser salvo continuamente.
- O aplicativo deverá recuperar estados inválidos.
- As migrações do banco deverão preservar os dados existentes.

## RNF-003 — Segurança

- O aplicativo deverá respeitar permissões de armazenamento do Android.
- A autenticação do Google deverá utilizar OAuth 2.0.
- Tokens deverão ser armazenados com proteção adequada.
- O acesso ao Drive deverá respeitar as permissões concedidas.

## RNF-004 — Usabilidade

- Interface limpa e intuitiva.
- Controles acessíveis.
- Navegação simples.
- Configurações persistentes.
- Feedback visual discreto.
- Prioridade para a experiência de leitura.

## RNF-005 — Compatibilidade

- Desenvolvimento inicial voltado para Android.
- Compatibilidade com diferentes resoluções.
- Suporte às versões Android definidas na configuração final do projeto.
- Tratamento de diferentes proporções de tela.

## RNF-006 — Manutenibilidade

- Código organizado por funcionalidades.
- Separação de responsabilidades.
- Reutilização de componentes.
- Testes unitários e de integração.
- Documentação técnica atualizada.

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

Esses recursos poderão ser avaliados futuramente, sem comprometer a arquitetura inicial.

---

# 18. Estratégia de testes

## 18.1 Testes unitários

Deverão contemplar:

- Cálculo de progresso.
- Ordenação natural de páginas.
- Identificação de duplicidade.
- Regras de escaneamento.
- Cálculo de enquadramento.
- Regras de páginas duplas.
- Persistência de configurações.
- Regras de recuperação do progresso.

## 18.2 Testes de integração

Deverão contemplar:

- Importação de CBZ.
- Importação de CBR.
- Leitura de pastas de imagens.
- Acesso ao SQLite.
- Recuperação de estado.
- Integração com Google Drive.
- Backup e restauração.
- Permissões Android.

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

## 18.4 Testes de usabilidade

Deverão verificar:

- Facilidade de navegação.
- Leitura em telas pequenas.
- Conforto no uso do zoom.
- Comportamento das teclas de volume.
- Clareza dos controles.
- Facilidade de organização da biblioteca.

---

# 19. Ordem recomendada de desenvolvimento

A implementação deverá ocorrer em etapas, priorizando a construção de uma versão funcional antes de incorporar recursos avançados.

## Fase 1 — Fundação

- Configuração Flutter.
- Estrutura de pastas.
- Tema visual.
- Navegação.
- Banco SQLite.
- Entidades e repositórios.

## Fase 2 — Biblioteca local

- Seleção de diretórios.
- Permissões Android.
- Escaneamento.
- Identificação de arquivos.
- Cadastro de obras.
- Capas e metadados.
- Controle de duplicidade.

## Fase 3 — Leitor básico

- Abertura de obras.
- Renderização de imagens.
- Navegação.
- Direção LTR/RTL.
- Página única e dupla.
- Zoom.
- Salvamento de progresso.

## Fase 4 — Organização

- Favoritos.
- Ler depois.
- Histórico.
- Coleções.
- Séries.
- Marcadores.
- Anotações.

## Fase 5 — Bubble Zoom

- Pesquisa e validação da tecnologia de detecção.
- Identificação de regiões.
- Enquadramento.
- Modo manual.
- Modo automático.
- Controle de velocidade.
- Pausa e retomada.
- Correção manual.

## Fase 6 — Integração e armazenamento

- Google Drive.
- Download sob demanda.
- Cache.
- Gerenciamento de espaço.
- Backup.
- Restauração.
- Exportação.

## Fase 7 — Refinamento

- Testes de desempenho.
- Testes em diferentes dispositivos.
- Correções.
- Otimização de memória.
- Ajustes de interface.
- Preparação para distribuição Android.

---

# 20. Critérios de aceite da primeira versão

A primeira versão funcional será considerada apta para validação quando:

1. O aplicativo abrir normalmente no Android.
2. O usuário conseguir adicionar diretórios locais.
3. O escaneamento encontrar obras compatíveis.
4. CBZ, CBR e pastas de imagens puderem ser abertas.
5. A biblioteca exibir as obras cadastradas.
6. A pesquisa e a organização funcionarem.
7. O leitor permitir navegação entre páginas.
8. O zoom funcionar adequadamente.
9. O progresso for salvo e recuperado.
10. As configurações de leitura forem persistidas.
11. Arquivos originais permanecerem intactos.
12. Obras indisponíveis preservarem seus metadados e progresso.

O Bubble Zoom deverá possuir critérios de aceite próprios, considerando a qualidade real da identificação automática e a validação com páginas variadas.

---

# 21. Decisões técnicas pendentes

Os seguintes pontos deverão ser validados antes ou durante as respectivas fases:

| Item | Situação |
|---|---|
| Nome e identidade visual definitiva | Em aberto |
| Biblioteca de extração CBR/RAR | Necessita validação |
| Biblioteca de leitura CBZ | Necessita validação |
| Drift como camada SQLite | Previsto |
| Riverpod como gerenciamento de estado | Previsto |
| Estratégia de detecção dos balões | Em aberto |
| Tecnologia de OCR e visão computacional | Em aberto |
| Estratégia de processamento em segundo plano | A definir |
| Versão mínima do Android | A definir |
| Formato definitivo do backup | A definir |
| Posicionamento adaptativo do indicador de pausa | A refinar |

As decisões pendentes não deverão ser tratadas como funcionalidades já implementadas.

---

# 22. Diretrizes de desenvolvimento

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

---

# 23. Estado atual do projeto

O projeto já possui:

- Flutter instalado e atualizado.
- Dart instalado.
- Android SDK configurado.
- Android Studio instalado.
- Projeto Flutter criado na pasta `~/projetos/Komi`.
- Identificador técnico `komi`.
- Estrutura inicial do Flutter gerada.
- `flutter analyze` executado sem problemas.

**Pendência atual:** criação e reconhecimento de um emulador Android.

O aplicativo ainda não possui as funcionalidades descritas neste documento implementadas. O desenvolvimento deverá começar pela configuração do ambiente de execução e pela fundação arquitetural.

---

# 24. Considerações finais

O Komi deverá ser desenvolvido como um leitor local-first, com uma arquitetura preparada para expansão e com foco especial na experiência de leitura em dispositivos móveis.

O Bubble Zoom representa seu principal diferencial funcional, mas sua implementação deverá ser precedida de validação técnica para garantir identificação adequada dos elementos e uma experiência confortável.

Este documento constitui a referência inicial de requisitos funcionais, regras de negócio, arquitetura, modelo de dados e planejamento de desenvolvimento do projeto Komi.

**Toda implementação deverá respeitar esta especificação, salvo alterações formalmente definidas durante a evolução do projeto.**
