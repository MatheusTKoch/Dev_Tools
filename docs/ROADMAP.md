# Roteiro — Dev_Tools

Ferramenta de desktop para o desenvolvedor, feita em Delphi (VCL, Win32/Win64, `ProjectVersion` 20.1). Cada etapa abaixo é um pedaço que dá para revisar sozinho. A etapa 1 vem primeiro porque é o que já estava começado e parado.

Não há outras branches, issues nem pull requests. O que está pela metade está no código da `main`.

## O que o programa já faz

- **Base64:** codifica e decodifica texto (`Units/uBase64.pas`). O Encode lê o memo de entrada e grava o de saída; o Decode faz o caminho inverso.
- **Hash:** MD5, SHA-1, SHA-256, SHA-384 e SHA-512 sobre o texto do memo.
- **Navegação:** barra lateral com quatro botões e um `TPageControl` de abas ocultas.

## O que ficou pela metade

| Peça | Onde | Situação |
| --- | --- | --- |
| Compactar arquivos | `TabComp`, `btnSelecionarArquivoClick`, `Button1` | Commit "Iniciando opcao de compressao de arquivos". `System.Zip` no `uses`, botão "Salvar Arquivo" sem `OnClick`, handler de seleção vazio. |
| CRC32 | `radTypeHash` | O item existe. O botão antigo `btnCrc32Hash` só mudava o destaque e foi removido sem implementar o cálculo. |
| Hash de arquivo | `btnFileHashClick` | Lê o arquivo para `Buffer` e não usa o buffer. O memo recebe o arquivo como texto (`LoadFromFile`), então binário não fecha com o hash do arquivo. |
| SHA-512 duplicado | `btnGenerateHashClick` | O mesmo `if` aparece duas vezes. |
| Aba Calculadora | `TabCalc` | Existe desde a primeira tela e só troca de página. Nenhum controle. |
| README | `README.md` | Só o título. |
| Units soltas | `frmPrincipal` | `IdNetworkCalculator`, `Vcl.CheckLst` e `Vcl.ControlList` estão no `uses` e não há componente correspondente no formulário. |
| Skin | `DevTools.skincfg` | Aponta para DevExpress (WXICompact). O código não instancia skin. A biblioteca não está no repositório. |

## Etapa 1 — Compactação de pastas em ZIP

**Status:** implementada nesta branch, aguardando revisão.

O botão da barra diz "Selecionar Pasta" e o outro "Salvar Arquivo". O fluxo fecha assim:

1. Escolher a pasta (`TFileOpenDialog` com `fdoPickFolders`) e mostrar o caminho em `lblStatusArquivo`.
2. Escolher o `.zip` de destino.
3. Gravar os arquivos da pasta, com subpastas, em nomes relativos com `/`.
4. Não incluir o próprio zip quando o destino está dentro da pasta.
5. Não seguir atalho (evita loop).
6. Atualizar `lblStatusCompressao` e usar `ErrorTreatment` se a gravação falhar.
7. Pasta vazia não cria zip e não apaga um zip que já exista.
8. O zip é gerado em arquivo temporário e só substitui o destino no fim.

`Button1` passa a se chamar `btnSalvarArquivo`, no mesmo padrão dos outros botões (`btnSelecionarArquivo`, `btnEncodeBase64`).

A rotina fica em `Units/uCompressao.pas`, no mesmo espírito de `uBase64`. No Delphi ela grava com `System.Zip`. O ramo `FPC` usa `Zipper` para o teste desta máquina, porque aqui não há compilador Delphi nem VCL. A tela continua VCL e não compila no Free Pascal.

Verificação prevista: `tests/TestCompressao.lpr` (Free Pascal).

Fora desta etapa: selecionar arquivos soltos, escolher nível de compressão, barra de progresso.

## Etapa 2 — Hash de ponta a ponta

- Calcular CRC32 (o item já está no grupo).
- Hashear arquivo pelos bytes, e não pelo texto carregado no memo. O limite de 10 MB precisa de decisão (ver perguntas).
- Remover o `if` de SHA-512 duplicado.
- Avisar quando nenhum algoritmo estiver marcado.
- Corrigir `HighlightActiveButton(btnFileHash)`: esse botão não está na barra, e a rotina apaga o destaque do botão Hash.
- Usar `ErrorTreatment` na leitura do arquivo.

## Etapa 3 — Aba Calculadora

Preencher `TabCalc`, hoje vazia. Proposta padrão, se não houver outro direcionamento: conversor de bases (binário, octal, decimal, hexadecimal), que combina com as ferramentas de conversão já existentes.

## Etapa 4 — Base64 além do texto

- Codificar e decodificar arquivo.
- Base64url, para token e query string.
- Tirar o `ShowMessage` de dentro de `uBase64` e tratar o erro no formulário com `ErrorTreatment`.
- Manter o fluxo atual dos memos (entrada → saída no Encode, saída → entrada no Decode).

## Etapa 5 — README e acabamento

- README em pt-BR: para que serve o programa e o que cada botão faz.
- Preencher `Application.Title` (hoje fica vazio).
- Remover do `uses` só o que a etapa 3 não for usar.
- Não alterar os caminhos absolutos de saída do `.dproj` (`C:\Users\Matheus\Documents\Delphi\Dev_Tools\...`) sem combinar: são da máquina local.

## Etapa 6 — Utilitários de texto

Uma página nova na mesma barra, sem rede:

- URL encode e decode.
- Gerar UUID.
- Unix timestamp para data/hora local e o inverso.
- JSON indentado e compacto (`System.JSON`).

## Perguntas em aberto

1. A aba Calculadora deve ser conversor de bases ou calculadora de sub-rede? `IdNetworkCalculator` está no `uses` desde o commit de 01/05/2025, mas nunca houve componente na tela. Pode ser resíduo do IDE.
2. O hash de arquivo deve manter o teto de 10 MB ou passar a ler em bloco, sem carregar o arquivo inteiro?
3. Além da pasta, a compactação precisa aceitar uma lista de arquivos soltos?
4. O `DevTools.skincfg` (DevExpress) entra em alguma etapa? Sem os pacotes no repositório, a etapa não compila.
