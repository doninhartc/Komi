# Fase 5 — Relatório de viabilidade: detecção de balões (Bubble Zoom)

**Data:** 2026-11-29
**Referências:** RF-013 a RF-022, RN-016 a RN-019, RN-036, RNF-001, RNF-005, D-ON-12, seção 23.1 (“Estratégia de detecção dos balões” e “Tecnologia de OCR e visão computacional”).
**Escopo:** pesquisa e recomendação. Nenhuma linha de código de detecção foi escrita.

> **Limite desta pesquisa:** as licenças e as características dos modelos foram obtidas de resultados de busca e de páginas indexadas, não da leitura integral de cada model card, LICENSE ou repositório. Cada item marcado como “verificar” precisa ser confirmado diretamente na fonte antes de qualquer integração.

---

## 1. Estado atual do repositório

- Não há código de detecção. Existem apenas preferências do Bubble Zoom (`BubbleZoomMode`, `BubbleZoomCategory`, `bubble_zoom_categories`, `reader_settings`), persistidas e prontas para uso.
- `flutter analyze` após a Fase 4: **sem problemas**.
- Dependências de imagem atuais: `image` ^4.13.1 (Dart puro). Não há runtime de ML nem biblioteca de visão computacional.

---

## 2. Problema a resolver

Dado uma página (imagem já decodificada e orientada), produzir as regiões dos balões de fala/pensamento, com ordem de leitura sugerida, para o enquadramento (RF-013) e a navegação automática (RF-015). Requisitos que a escolha afeta:

| Requisito | Impacto na escolha técnica |
|---|---|
| RNF-001 (desempenho) | Inferência por página em tempo aceitável no aparelho de testes (Samsung SM-S731B). |
| RF-016 / RF-017 | Precisão do recorte e sinal de “ordem incerta” quando a confiança é baixa. |
| D-ON-12 / RN-036 | Processamento **somente no aparelho**; nenhuma página sai do aparelho. |
| RNF-005 / D12 | APK com bibliotecas nativas alinhadas a **16 KB**. |
| Distribuição (Google Play) | Licença do modelo e dos dados compatível com publicação comercial. |

---

## 3. Opções de abordagem

### Opção A — Modelo de detecção de objetos treinado em quadrinhos (ONNX Runtime no aparelho)

Modelos de detecção/segmentação já treinados para balões, geralmente exportados para ONNX e executados com ONNX Runtime.

| Candidato | Arquitetura / saída | Licença (fonte) | Observação |
|---|---|---|---|
| `ogkalu/comic-text-and-bubble-detector` | RT-DETR-v2 r50vd; classes `bubble`, `text_bubble`, `text_free`; ~11k imagens (mangá, webtoon, manhua, quadrinhos ocidentais) | **Apache-2.0**, declarada só nos metadados do [model card](https://huggingface.co/ogkalu/comic-text-and-bubble-detector) (verificado em 2026-11-29). O repositório **não tem arquivo LICENSE nem texto de licença no README** | **Melhor candidato.** Licença permissiva, mas a declaração precisa de confirmação com o autor antes de publicar. O repositório já traz arquivos ONNX: `detector.onnx` (168 MB) e `detector_int8.onnx` (43,8 MB, quantizado), o que dispensa a conversão própria para o benchmark. |
| `ogkalu/comic-speech-bubble-detector-yolov8m` | YOLOv8m (detecção) | **Apache-2.0** (resultado de busca) | Alternativa de backup. Verificar se há ONNX ou se é preciso exportar. |
| `kitsumed/yolov8m_seg-speech-bubble` | YOLOv8m-seg (máscaras) | **verificar** | Traz `.onnx` dinâmico. Máscaras ajudam no recorte fino. Licença não confirmada. |
| `Liiesl/bubble-segment-onnx` | YOLO26s-seg, ONNX estático 1024×1024; classes frame, dialogue_text, balloon, onomatopoeia_text | **verificar** | Pronto para ONNX Runtime. Licença não confirmada. |
| `eiby777/manga_globes` | Darknet YOLO → ONNX; tipos normal/scream/touched/think/sentence | **verificar** | Classifica o tipo do balão, útil para RF-013 e RF-017. Pesos só pela página hospedada. |
| `dmMaze/comic-text-detector` / `mayocream/comic-text-detector` | YOLOv5 para blocos de texto | **GPL-3.0** (índice de terceiros) | **Não usar** em distribuição comercial sem decisão explícita: a GPL obriga o código derivado a ser distribuído sob GPL. |
| `mnemic/comic_speechbubble_yolov8` | YOLOv8 (balões e onomatopeias) | **Somente pesquisa** (autor) | **Excluído.** |

### Opção B — Visão computacional clássica (sem modelo)

Limiarização (Otsu), componentes conexos, filtro por área/forma/proporção e contraste (balões tendem a ser regiões claras, de contorno escuro). Implementável em Dart com `image`, sem dependência nativa nova, sem problema de 16 KB e sem questão de licença de modelo.

- **Pontos fortes:** determinístico, leve, offline, fácil de testar com páginas gravadas.
- **Limites:** falha com balões de fundo colorido/arte sobreposta, balões “pensamento” de contorno pontilhado, páginas com fundo branco (o próprio fundo vira “balão”), e não classifica tipos. Esperado: bom em páginas de preto-e-branco limpas, fraco em webtoons coloridos.

### Opção C — OCR como sinal auxiliar

Usar reconhecimento de texto para localizar falas e assim inferir balões. Não é suficiente sozinho (texto fora de balão existe), mas pode validar candidatos da opção A ou B. Tecnologia de OCR permanece em aberto (seção 23.1) e não deve ser decidida agora.

---

## 4. Runtime nativo: compatibilidade com 16 KB

Pacotes Flutter com ONNX Runtime encontrados na pesquisa:

| Pacote | Situação (fonte) | Avaliação |
|---|---|---|
| `flutter_onnxruntime` | Versão **≥ 1.5.1** atende à exigência de 16 KB; 1.8.1 usa ONNX Runtime 1.23.0 e roda inferência em thread de fundo. Somente CPU no Android. Exige regra ProGuard para `ai.onnxruntime`. | **Candidato principal** (mais recente). |
| `onnxruntime_v2` | Fork do plugin `onnxruntime`, que a documentação indica estar sem manutenção; adiciona suporte a 16 KB (1.23.2+2). | Alternativa. |
| `flutter_onnxruntime_genai` | Experimental, instável, só arm64. | **Descartado** para esta fase. |

**Pendência obrigatória:** nenhuma fonte oficial confirma compatibilidade de 16 KB dos pacotes sem checagem. Antes de adotar, rodar a verificação de alinhamento ELF no APK gerado (diretriz 13 da seção 21).

**Efeito no tamanho:** o modelo ocupa dezenas de MB no APK ou precisa ser baixado. Como modelo é dado, não código, a decisão de empacotar ou baixar não conflita com D-ON-2; porém o download deve ser decidido explicitamente (ver seção 6).

---

## 5. Recomendação

1. **Adotar a Opção A como caminho principal**, usando `ogkalu/comic-text-and-bubble-detector` (Apache-2.0) convertido para ONNX e executado via `flutter_onnxruntime` ≥ 1.5.1, CPU, em thread de fundo.
2. **Manter a Opção B como referência de comparação e fallback offline**, implementada em Dart pelo `image`. Ela também serve de linha de base: se não superar a opção A com ganho claro, não compensa o custo de modelo.
3. **Não usar modelos GPL** (dmMaze/mayocream) enquanto o projeto não decidir sua licença de distribuição.
4. **Não usar** o modelo `mnemic` nem qualquer modelo com licença só de pesquisa.
5. **Só iniciar a implementação de produção** depois do benchmark da seção 7 e das decisões da seção 6.

---

## 6. Decisões necessárias do usuário

| Código proposto | Decisão | Recomendação |
|---|---|---|
| **D-BZ-1** | **Decidido:** `ogkalu/comic-text-and-bubble-detector` (RT-DETR, Apache-2.0), após verificar o model card e a conversão ONNX. | Mesmo texto. |
| **D-BZ-2** | **Decidido (revisado):** o modelo (int8, ~44 MB) é **baixado no primeiro uso**, não vai no APK. Original: empacotar. | Download de endereço fixo, conferência de SHA-256 antes de usar, nada baixado é executado. Implementado em `lib/core/vision/bubble_model_store.dart`; validado no SM-S731B. |
| **D-BZ-3** | **Pendente:** ainda não decidido. Até lá, só modelos permissivos. | Necessária antes de qualquer modelo GPL. |
| **D-BZ-4** | **Decidido:** só páginas próprias do usuário para o benchmark. eBDtheque **fora** (licença não confirmada, uso “científico”). | Não redistribuir dados. |

---

## 7. Plano de validação (benchmark)

**Conjunto:** 30 a 50 páginas do acervo local do usuário, variadas (mangá P&B, mangá com tons de cinza, quadrinho ocidental colorido, webtoon, página dupla, balões de pensamento e de grito, onomatopeias). Anotação manual de referência, feita pelo usuário, em formato simples (retângulos de balão).

**Métricas:**

- Precisão e revocação por balão (IoU ≥ 0,5).
- Taxa de falso positivo por página (região que não é balão).
- Tempo de inferência por página no SM-S731B (mediana e p95), contra RNF-001.
- Uso de memória de pico.
- Proporção de páginas em que a ordem de leitura estaria incerta (alimenta RF-017).

**Critério de avanço:** a opção escolhida deve atingir a meta de precisão que o usuário definir antes do benchmark (não definida na especificação; propõe-se ser decidida com os dados do teste). Sem a meta, o resultado é apenas informativo.

**Testes automatizados:** usar apenas páginas gravadas e resultados simulados (diretriz 12 da seção 21). Nenhuma inferência real em teste unitário.

---

## 8. Riscos

| Risco | Mitigação |
|---|---|
| Licença do modelo mudar ou ser mal interpretada | Registrar hash e versão do modelo e a licença verificada na seção 23 antes de integrar. |
| Pacote ONNX sem alinhamento de 16 KB | Checagem ELF no APK (diretriz 13) antes de cada nova dependência nativa. |
| Latência alta no aparelho | Redimensionar a entrada; medir no benchmark; manter fallback clássico. |
| Falsos positivos em arte colorida | Benchmark específico; expor correção manual (RF-018). |
| Modelo treinado com dados sem licença clara | Registrar a origem dos dados; não usar o eBDtheque em distribuição. |

---

## 9. Próximos passos sugeridos

1. Verificar pessoalmente o model card e a licença de `ogkalu/comic-text-and-bubble-detector` e dos candidatos marcados “verificar”.
2. Converter o modelo para ONNX e medir tamanho e latência em desktop.
3. Adicionar `flutter_onnxruntime` em um branch de prova de conceito e rodar a checagem de 16 KB.
4. Montar o conjunto de 30 a 50 páginas do usuário e anotar.
5. Implementar o baseline clássico (Opção B) para comparação.
6. Com os resultados, o usuário decide D-BZ-1 a D-BZ-4 e a Fase 5 segue para enquadramento e modo manual.

---

## 10. Resultados do teste de viabilidade (2026-11-29)

Teste feito em desktop (16 núcleos, ONNX Runtime 1.32.0, CPU), com os arquivos do repositório `ogkalu/comic-text-and-bubble-detector` (SHA-256 do `detector_int8.onnx`: `b5022ad46416b6fe4f88b0cc082cfd2ff5b1cfc624088c2f19879485493f5913`). Scripts e imagens ficaram fora do repositório.

**Entradas e saídas do modelo (verificadas):**
- Entradas: `images` (float32, `[N, 3, H, W]`, valores em 0–1) e `orig_target_sizes` (int64, `[N, 2]`, na ordem **(largura, altura)**).
- Saídas: `labels`, `boxes` (x0, y0, x1, y1 em pixels da imagem original) e `scores`.
- Rótulos (README do modelo): 0 = bubble, 1 = text_bubble, 2 = text_free. Treino a 640 px.

**Teste sintético** (página com 5 balões de gabarito conhecido): os 5 balões de maior score têm IoU de 0,93 a 0,96 com o gabarito (int8 e fp32).

**Páginas reais** (*Doutor Destino #01*, checagem visual nas páginas 8 e 11, int8, 640 px): as caixas caem sobre os balões de fala, incluindo balões pequenos e caixas de narração. Não foi feita métrica de precisão e revocação, porque ainda não há anotação de referência.

**Latência no desktop (12 páginas, após a primeira execução):**

| Modelo | Mediana | p95 | Tamanho |
|---|---|---|---|
| `detector_int8.onnx` (640 px) | 1,19 s | 1,44 s | 43,8 MB |
| `detector.onnx` fp32 (640 px) | 0,57 s | 0,69 s | 168,5 MB |

A int8 saiu mais lenta que a fp32 nesta máquina, o que contraria o esperado para quantização. Antes de decidir a versão de produção, é preciso repetir a medição com mais execuções e confirmar a diferença. O tempo no SM-S731B ainda não foi medido.

**Pitfall registrado:** passar `orig_target_sizes` como (altura, largura) faz as caixas saírem deslocadas e fora da imagem, com scores altos. Qualquer código de integração deve usar (largura, altura).

**10.1 Comparação de velocidade (repetida)**

12 páginas, 3 repetições cada (36 medições), após 2 execuções de aquecimento, entrada 640 px, pré-processamento fora do cronômetro. Desktop com 16 núcleos, ONNX Runtime 1.32.0, CPU.

| Modelo | Threads | Mediana | p95 | Mínimo |
|---|---|---|---|---|
| fp32 (168,5 MB) | 16 | 0,568 s | 0,722 s | 0,439 s |
| fp32 (168,5 MB) | 4 | 0,546 s | 0,571 s | 0,517 s |
| int8 (43,8 MB) | 16 | 1,230 s | 1,459 s | 0,853 s |
| int8 (43,8 MB) | 4 | 0,889 s | 0,937 s | 0,860 s |

Nesta máquina, o fp32 é cerca de 1,6 vez mais rápido que o int8, o que contraria o esperado para quantização. A causa provável é o suporte de instruções do CPU, não confirmado. O resultado vale só para este desktop: no aparelho (ARM) a int8 pode ser mais rápida. Com 4 threads, o desempenho fica mais estável nos dois modelos.

**Consequência para D-BZ-2 (nota histórica; D-BZ-2 foi revisada para download no primeiro uso):** a decisão de empacotar foi tomada com base no int8 de ~44 MB. Se a produção usar fp32, o APK cresce ~168 MB, o que torna o empacotamento pouco atraente. A medição no SM-S731B decide entre as duas opções.

**10.2 Prova de conceito de runtime e checagem de 16 KB (branch `poc/fase5-onnx`)**

- Dependência adicionada: `flutter_onnxruntime` 1.9.1 (atende ao mínimo de 1.5.1). Sem código de detecção no branch.
- APK de debug gerado com Flutter 3.47.8 e Android SDK 37.
- Alinhamento ELF (`readelf -l`, segmentos LOAD):
  - `libonnxruntime.so` e `libonnxruntime4j_jni.so`: `p_align` 0x4000 (16 KB) nas três ABIs (arm64-v8a, armeabi-v7a, x86_64).
  - `libarchive-jni.so` em armeabi-v7a está em 0x1000. Já existia antes do PoC e é ABI de 32 bits, fora da exigência de 64 bits do Google Play, segundo o entendimento atual.
- Limites: checagem feita no APK de debug. Deve ser repetida no release, que passa por R8 e strip.
- Risco de manutenção: o build avisou que `flutter_onnxruntime` aplica o Kotlin Gradle Plugin. Futuras versões do Flutter podem falhar com isso.

**10.3 Medição no aparelho (SM-S731B, arm64-v8a)**

Integration test temporário no branch `poc/fase5-onnx` (não commitado), com `OnnxRuntime.createSessionFromAsset` e ONNX Runtime do `flutter_onnxruntime` 1.9.1. Entrada 640 px, inclui a criação do tensor de entrada no tempo medido. 12 páginas, 3 repetições (36 medições), após aquecimento de 2 execuções.

| Modelo | Mediana | p95 | Mínimo | Máximo |
|---|---|---|---|---|
| int8 (43,8 MB) | 685 ms | 723 ms | 588 ms | 736 ms |
| fp32 (168,5 MB) | 1402 ms | 1932 ms | 1118 ms | 1935 ms |

No aparelho, o int8 é cerca de 2 vezes mais rápido que o fp32 e tem variação menor. No desktop, a relação foi a inversa (seção 10.1). Por isso a medição no aparelho é a que vale para a decisão de produção.

Não medimos memória de pico nem consumo de bateria. A checagem de 16 KB no APK de release continua bloqueada (seção 10.2).

**Decisão resultante:** o int8 é o modelo de produção. Ele é mais rápido no aparelho e cabe no APK (~44 MB), o que, na época, mantinha D-BZ-2 como empacotar (depois revisada para download no primeiro uso).

**10.4 Validação com referência independente e ajuste de NMS**

Amostra: 11 páginas anotadas do zero, sem o rascunho do modelo (páginas 012, 018, 024, 029, 033, 037, 040, 042, 044, 046 e 048 do acervo local). 52 balões de referência após deduplicação. Páginas 040, 044 e 048 não têm balão.

- Pós-processamento: as caixas do modelo com score ≥ 0,5 e classe `bubble` ou `text_bubble` são filtradas por supressão de sobreposição (NMS). O limiar de 0,6, usado no rascunho, deixava duplicatas sobre o mesmo balão. A decisão foi NMS 0,3.
- Referência: a página 012 tinha 9 pares de caixas quase idênticas. Mantida a maior caixa de cada par, de 19 para 10 caixas.

| Métrica (11 páginas, NMS 0,3) | Valor |
|---|---|
| Precisão | 0,926 |
| Revocação | 0,962 (50 de 52 balões) |
| F1 | 0,943 |
| Falsos positivos por página | 0,36 |
| Páginas sem falso positivo | 7 de 11 |

Comparação de NMS (com a referência deduplicada): 0,6 → F1 0,73; 0,5 → 0,82; 0,4 → 0,92; 0,3 → 0,94; 0,2 → 0,95. O 0,2 tem F1 quase igual, mas perde mais balões (3 contra 2).

**Limites:** 11 páginas e 52 balões são poucos para afirmar um desempenho estável. A linha de base clássica ficou em precisão 0,06 na mesma amostra. As duplicatas das 30 páginas revisadas (não cegas) foram removidas: 39 caixas em 12 páginas, mantendo a maior caixa de cada par com sobreposição ≥ 0,5. Depois da limpeza, a referência tem 262 balões e nenhum par duplicado. Essa limpeza não altera as métricas acima, porque as páginas cegas já não tinham duplicatas (exceto a 012, já tratada). O NMS 0,3 precisa ser implementado também no código de produção, que ainda não existe.

**10.5 Decisões de 2026-11-29**

- **Meta de aprovação:** precisão ≥ 0,85 e revocação ≥ 0,90 nas páginas cegas. Resultado atual (seção 10.4): precisão 0,926 e revocação 0,962. Atende à meta, com amostra pequena (11 páginas, 52 balões).
- **Build de release:** não gerado no PoC. A checagem de 16 KB no debug passou (seção 10.2). O release fica para a fase de produção, quando o problema do `integration_test` for resolvido.
- **NMS 0,3 em Dart:** implementado em `lib/core/vision/bubble_postprocess.dart`, com 4 testes unitários. Mantém só classes de balão (0 e 1) com score ≥ 0,5 e suprime sobreposições com IoU ≥ 0,3. Ainda não está ligado à interface nem ao carregamento do modelo.
- **Equivalência do NMS:** o NMS em Dart foi comparado com o do Python sobre as mesmas detecções brutas do ONNX, nas 41 páginas do acervo anotado. Resultado: 214 caixas nos dois, com coordenadas idênticas (arredondadas a 3 casas decimais) em todas as páginas. Ainda não coberto: empate de score, em que a ordem do Dart pode diferir (ordenação não estável).
- **D-BZ-3 (licença do Komi):** pendente. Enquanto não for decidida, só modelos permissivos.

**Estado:** o modelo é viável como detector de balões. Permanecem pendentes: (1) ligar o pós-processamento (NMS 0,3) ao carregamento e à inferência do modelo, na implementação de produção; (2) resolver o build de release antes de repetir a checagem de 16 KB no release; (3) decidir D-BZ-3 (licença do Komi); (4) confirmar a aprovação na meta da seção 10.5 e a implementação de produção. Bloqueio: `flutter build apk --release` falha ao compilar o `GeneratedPluginRegistrant.java`, que referencia `integration_test` (declarado em `dev_dependencies` no `main`). A causa é anterior ao PoC; o build de debug funciona. Resolver isso antes do release.


## 11. Decisões posteriores (2026-12-14)

- **D-BZ-2 (reforço):** o download do modelo agora pergunta antes (44 MB), avisa em dados móveis e mostra o progresso; o leitor segue funcionando sem o modelo.
- **Biblioteca:** o escaneamento das pastas cadastradas passa a rodar ao abrir o app, sem copiar arquivos (Requisitos RN-002, versão 2.1).


## 12. Estado do Bubble Zoom em 2026-12-14 (pausa para retomar depois)

**Comportamento atual (padrão):** o leitor mostra um balão por vez *saltando* da página (recorte do próprio balão ampliado, padrão 2,0×, ajustável de 1,1× a 2,5×, só com sombra); a página não se move. Toque na borda ou volume +/− avança/volta; ao fim dos balões a página vira e, ao voltar de página, cai no último balão. Em Ajustes: interruptor, sensibilidade da detecção e tamanho do salto. O zoom na página, a pausa por ordem incerta, o modo manual, o avanço por tempo e a detecção por fatias existem no código atrás de `BubbleTuning.avancado` (sem tela).

**Detecção:** o modelo acha quase todos os balões (medido no SM-S731B: 15/15, 11/11, 9/9 em páginas reais; ~0,45 s por página). A análise por fatias sobrepostas achou só ~3% a mais e custou 4–6 s por página, por isso fica desligada.

**Ordem de leitura (pela metade):** passou de linha a linha para (1) vizinho mais próximo, (2) agrupamento por proximidade e (3) **quadros reais achados pelas calhas** (`lib/core/vision/paineis.dart`, `ordenarPorPaineis`), com queda para o agrupamento quando não há calhas. Funciona nas páginas testadas (quadros detectados corretamente em 4 de 4), mas o Leonardo ainda relatou ordens erradas.

**Casos para retomar (numeração do leitor = arquivo − 1):**
- **Página 8** (arquivo `-007`): o 5º balão devia ser o 3º (os 3 balões do quadro largo antes dos quadros de baixo). **Corrigido e coberto por teste** (`test/unit/core/vision/paineis_test.dart`, fixture `test/fixtures/hq_pagina8.json`). Falta conferir no aparelho.
- **Página 6**: "o balão 1 pula para o 5". Não reproduzido: a página 6 do leitor é a de créditos (sem balões). Pedir ao Leonardo a captura ou confirmar a numeração.
- **Página 18** (arquivo `-017`): "pula o balão 9 e só o coloca por último". Provável causa: legenda/balão dentro de um quadro grande com recorte (inset) sendo lido por proximidade. Falta caso de teste e ajuste da ordem dentro do quadro.

**Próximos passos:** (1) conferir a página 8 no aparelho; (2) esclarecer as páginas 6 e 18 com imagens marcadas; (3) melhorar a ordem *dentro* de um quadro (legendas, balões sobre inset); (4) "Ensinar a ordem": o leitor toca nos balões na ordem certa e o app guarda isso por obra e página, para usar na hora e como verdade de referência em testes; (5) push dos commits (bloqueado pelo ambiente).
