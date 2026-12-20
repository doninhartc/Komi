# Relatório — blocos 1 a 5 do plano (20/12/2026)

Branch: `feat/plano-blocos` (sobre `feat/conta-banco-v3`, que é o PR 1).

## O que mudou

**Bloco 1 — Base.** Erros em português com "Tentar de novo" (`userMessage`/`ErrorView`) no lugar da exceção crua; CI em `.github/workflows/ci.yml`; assinatura de release própria preparada (só vale com `android/key.properties`).

**Bloco 2 — Login.** Boas-vindas no primeiro uso com "Continuar com Google" e "Continuar sem conta" (mesmo peso); Conta no topo dos Ajustes.

**Bloco 3 — Simplicidade.** 4 destinos (Início, Biblioteca, Explorar, Ajustes). Coleções, Séries, Pastas e Recortes viraram chips na Biblioteca; Ler depois e Histórico viraram seções do Início ("Ver tudo"). Botão único "Adicionar". Ao escolher uma pasta, o escaneamento começa sozinho. ⋮ sempre visível nas obras. "Desfazer" em marcador, histórico e coleção. Dica das zonas de toque na primeira leitura. Detalhes técnicos da obra em "Informações" recolhido. Versão real do app em Ajustes.

**Bloco 4 — Desempenho.** Cache de leitura limitado a 1 GB, com tela *Ajustes → Armazenamento* e "Limpar cache". Busca com espera de 250 ms. Slider da página sem marcas acima de 50 páginas. Abas mostram "carregando" em vez de "vazio". Remoção de obra em ordem segura (banco primeiro, arquivos depois).

**Bloco 5 — Acessibilidade.** Rótulos nas capas e na página do leitor (aumentar/diminuir = próxima/anterior). Layout acompanha o tamanho do texto (testado a 200%). Respeita "remover animações". Testes de contraste, de rótulo e de área de toque nas telas principais.

**Bloco 6 — Decisões.** Em `docs/decisoes_bloco6_escopo.md`.

## Não feito (e por quê)

- E-mail e senha (Firebase): irreversível no console; fica para o Leonardo (ver decisões).
- Troca da chave de release: exige cadastrar o novo SHA-1 no Google Cloud, senão o login quebra.
- Extração progressiva de CBZ/CBR, R8 no release e textos em ARB: precisam de trabalho nativo/aparelho ou são grandes; detalhes nas decisões.

## O que só o Leonardo pode testar (no celular, com cabo)

1. Instalar a branch e abrir: boas-vindas, "Continuar sem conta", **Adicionar → pasta HQs** (escaneia sozinho).
2. Ver o Início com capas (destaque, fileiras, Top 10) e as seções Ler depois/Histórico.
3. Biblioteca: chips, ⋮, FAB Adicionar. Desfazer ao remover um marcador.
4. Entrar com Google e ligar a sincronização.
5. Bubble Zoom (até 400%) e a dica das zonas de toque na primeira leitura.
