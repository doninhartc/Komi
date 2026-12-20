# Bloco 6 — decisões de escopo (tomadas em 20/12/2026)

O Leonardo pediu que eu decidisse sozinha, escolhendo a opção mais segura e grátis.

## 1. Acesso aos arquivos: manter `MANAGE_EXTERNAL_STORAGE` por enquanto, migrar para SAF só se for à Google Play

- **Hoje:** o app usa "acesso a todos os arquivos" (decisão D1 do `Requisitos.md`). Isso permite escanear pastas rápido e ler CBR/CBZ com caminhos reais pelo libarchive nativo. É o que funciona no celular do Leonardo.
- **Motivo de manter:** trocar para o seletor do Android (SAF) em tudo exige reescrever escaneamento, leitura e cache (os arquivos viram `content://`), sem ganho para uso pessoal.
- **Quando mudar:** se um dia o app for para a Google Play. A loja só aceita `MANAGE_EXTERNAL_STORAGE` para apps cuja função principal exige isso (gerenciadores de arquivos, antivírus…). Um leitor de quadrinhos provavelmente seria recusado. Nesse caso a migração para SAF (pasta escolhida com `ACTION_OPEN_DOCUMENT_TREE`, permissão persistida) passa a ser obrigatória.
- **Já feito na direção do SAF:** adicionar uma obra pelo seletor de arquivos do Android (inclui o Drive) copia o arquivo para o app e não precisa da permissão ampla.

## 2. Publicação na Google Play: não agora

- A conta de desenvolvedor da Play custa uma taxa única (US$ 25), e o projeto é "nada pago".
- Distribuição por enquanto: APK direto (debug assinado com a chave já cadastrada no login Google). Para ter versão de release assinada, ver `android/key.properties.example`; trocar a chave exige cadastrar o novo SHA-1 no Google Cloud antes, ou o login quebra.
- Publicar o APK em um release público do GitHub deixaria o arquivo acessível a qualquer pessoa: só com autorização expressa do Leonardo.

## 3. Outras decisões do plano

- **Login por e-mail e senha:** a criação do projeto Firebase no console é irreversível (adicionar o Firebase ao projeto Google Cloud "Komi"). Parei antes e deixei como passo do Leonardo. A sincronização continua precisando de conta Google de qualquer jeito (usa o Drive).
- **Chave de release:** preparada mas não ativada (mesmo motivo do SHA-1).
- **R8/redução de tamanho no release:** não ativado. Exige teste em aparelho com release (ONNX e libarchive por JNI podem ser removidos pelo minificador).
- **Extração progressiva de CBZ/CBR:** não feita. Exige mudar o código nativo (Kotlin) que extrai tudo de uma vez; fica como próxima etapa de desempenho.
- **Textos em ARB (gen-l10n):** não feito. São centenas de textos; fica como etapa própria.
