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
| **D-BZ-1** | Modelo de detecção | `ogkalu/comic-text-and-bubble-detector` (Apache-2.0), após verificar o model card e a conversão ONNX. |
| **D-BZ-2** | Empacotar o modelo no APK ou baixar sob demanda | Empacotar se o tamanho for aceitável (a confirmar no benchmark); download só com verificação de integridade (hash) e origem fixa, sem executar nada baixado. |
| **D-BZ-3** | Licença de distribuição do Komi | Necessária antes de qualquer modelo GPL. Sem decisão, usar só modelos permissivos. |
| **D-BZ-4** | Dataset para avaliação | eBDtheque: licença não confirmada, acesso por cadastro e uso “científico”. **Não redistribuir** dados. Usar apenas páginas próprias do usuário para o benchmark local. |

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
