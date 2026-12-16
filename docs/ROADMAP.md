# Roteiro — Dev_Tools

Ferramenta de desktop para o desenvolvedor, feita em Delphi (VCL, Win32/Win64, `ProjectVersion` 20.1). Cada etapa abaixo é um pedaço que dá para revisar sozinho. A etapa 1 vem primeiro porque é o que já estava começado e parado.

Não há outras branches, issues nem pull requests. O que está pela metade está no código da `main`.

## O que o programa já faz

- **Base64:** codifica e decodifica texto (`Units/uBase64.pas`). O Encode lê o memo de entrada e grava o de saída; o Decode faz o caminho inverso.
- **Hash:** MD5, SHA-1, SHA-256, SHA-384 e SHA-512 sobre o texto do memo.
- **Navegação:** barra lateral com quatro botões e um `TPageControl` de abas ocultas.

## Situação na main, antes da etapa 1

| Peça | Onde | Situação |
| --- | --- | --- |
| Compactar arquivos | `TabComp`, `btnSelecionarArquivoClick`, `Button1` | Commit "Iniciando opcao de compressao de arquivos". `System.Zip` no `uses`, botão "Salvar Arquivo" sem `OnClick`, handler de seleção vazio. |
| CRC32 | `radTypeHash` | O item existe. O botão antigo `btnCrc32Hash` só mudava o destaque e foi removido sem implementar o cálculo. |
| Hash de arquivo | `btnFileHashClick` | Lê o arquivo para `Buffer` e não usa o buffer. O memo recebe o arquivo como texto (`LoadFromFile`), então binário não fecha com o hash do arquivo. Há um teto de 10 MB que a etapa 2 remove. |
| SHA-512 duplicado | `btnGenerateHashClick` | O mesmo `if` aparece duas vezes. |
| Aba Calculadora | `TabCalc` | Existe desde a primeira tela e só troca de página. Nenhum controle. |
| README | `README.md` | Só o título. |
| Units soltas | `frmPrincipal` | `IdNetworkCalculator`, `Vcl.CheckLst` e `Vcl.ControlList` estão no `uses` e não há componente correspondente no formulário. |
| Skin | `DevTools.skincfg` | Aponta para DevExpress (WXICompact). Fora de escopo: a biblioteca não está no repositório. |

## Decisões

- Calculadora da etapa 3: conversor de bases (binário, octal, decimal, hexadecimal). Sem calculadora de sub-rede.
- Hash de arquivo: sem teto de 10 MB; leitura em blocos.
- Compactação: só pasta. Sem lista de arquivos soltos.
- Skin DevExpress: fora de escopo.
- Não alterar os caminhos absolutos de saída do `.dproj` (`C:\Users\Matheus\Documents\Delphi\Dev_Tools\...`): são da máquina local.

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
8. O zip parcial nasce na pasta do destino, com nome aleatório. A troca é por um `.bak` único: destino → backup, parcial → destino, e o backup sai no sucesso. Um nome que a rotina não criou não é apagado.

`Button1` passa a se chamar `btnSalvarArquivo`, no mesmo padrão dos outros botões (`btnSelecionarArquivo`, `btnEncodeBase64`).

A rotina fica em `Units/uCompressao.pas`, no mesmo espírito de `uBase64`. No Delphi ela grava com `System.Zip`. O ramo `FPC` usa `Zipper` para o teste desta máquina, porque aqui não há compilador Delphi nem VCL. A tela continua VCL e não compila no Free Pascal.

`System.Zip` não grava ZIP64: no máximo 65.535 entradas e 4 GB. Isso entra no README.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -FuUnits tests/TestCompressao.lpr
```

## Etapa 2 — Hash de ponta a ponta

**Status:** implementada nesta branch, aguardando revisão.

- Calcular CRC32 (o item já está no grupo).
- Hashear arquivo pelos bytes, em blocos, sem carregar o arquivo inteiro e sem o teto de 10 MB.
- Remover o `if` de SHA-512 duplicado.
- Avisar quando nenhum algoritmo estiver marcado.
- Corrigir `HighlightActiveButton(btnFileHash)`: esse botão não está na barra, e a rotina apaga o destaque do botão Hash.
- Usar `ErrorTreatment` na leitura do arquivo.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -FuUnits tests/TestHash.lpr
```

## Etapa 3 — Conversor de bases

**Status:** implementada nesta branch, aguardando revisão.

Preencher `TabCalc` com conversor binário, octal, decimal e hexadecimal. O valor é sem sinal, de 0 a 2^64-1. Prefixo `0b`, `0o` ou `0x` só vale na base correspondente. Um zero à esquerda não muda a base.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -FuUnits tests/TestBaseNumerica.lpr
```

## Etapa 4 — Base64 além do texto

**Status:** implementada nesta branch, aguardando revisão.

- Codificar e decodificar arquivo.
- Base64url, para token e query string. A codificação URL não grava `=`. Arquivo acima de 32 MB não entra no memo.
- Tirar o `ShowMessage` de dentro de `uBase64` e tratar o erro no formulário com `ErrorTreatment`.
- Manter o fluxo atual dos memos (entrada → saída no Encode, saída → entrada no Decode).

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -FuUnits tests/TestBase64.lpr
```

## Etapa 5 — Título e uses

**Status:** implementada nesta branch, aguardando revisão.

- `Application.Title` passa a ser `DevTools`, igual à legenda da janela.
- Saíram do `uses` de `frmPrincipal` as units sem tipo no código nem no `.dfm`: `Winapi.Windows`, `Winapi.Messages`, `System.Variants`, `System.Classes`, `System.NetEncoding`, `Vcl.Menus`, `IdBaseComponent`, `IdNetworkCalculator`, `Vcl.CheckLst` e `Vcl.ControlList`.
- Ficaram as units dos controles do formulário e do código: `System.SysUtils`, `Vcl.Graphics`, `Vcl.Controls`, `Vcl.Forms`, `Vcl.Dialogs`, `Vcl.ExtCtrls`, `Vcl.ComCtrls`, `Vcl.StdCtrls` e as units do projeto.

## Etapa 6 — Utilitários de texto

**Status:** implementada nesta branch, aguardando revisão.

Uma página nova na mesma barra, sem rede. A data Unix é sempre UTC.

- URL encode e decode. A ida segue o RFC 3986 (espaço vira `%20`). A volta aceita `%20` e `+`.
- Gerar UUID versão 4.
- Unix timestamp em segundos ou milissegundos, inclusive negativos, de e para `yyyy-mm-dd hh:nn:ss` UTC.
- JSON indentado e compacto (`System.JSON` no Delphi, `fpjson` no teste).

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -FuUnits tests/TestTexto.lpr
```

## Etapa 7 — Extrair ZIP

**Status:** implementada nesta branch, aguardando revisão.

Na página de compressão, escolher um ZIP e uma pasta de destino. A extração usa `System.Zip` no Delphi. Entrada com `..`, caminho absoluto ou letra de unidade é recusada antes de gravar qualquer arquivo. A caixa "Substituir arquivos existentes" vem desmarcada: se um arquivo já existe, a extração para e não grava nada. O rótulo mostra quantos arquivos saíram.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -FuUnits tests/TestExtrair.lpr
```

## Etapa 8 — HMAC-SHA256

**Status:** implementada nesta branch, aguardando revisão.

Na página de hash. Mensagem e chave são texto em UTF-8. A chave pode ser hexadecimal. A saída é hex minúsculo ou Base64. No Delphi, `THashSHA2.GetHMACAsBytes` com `SHA256`. O teste usa os vetores do RFC 4231, inclusive chave maior que o bloco, mensagem vazia e o caso 7.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -Cior -FuUnits tests/TestHmac.lpr
```

## Etapa 9 — Gerador de senha e token

**Status:** implementada nesta branch, aguardando revisão.

Botão **Senha** na barra. O tamanho é a quantidade de caracteres da senha, ou de bytes do token. A senha usa maiúsculas, minúsculas, dígitos e símbolos, com opção de tirar `0`, `O`, `o`, `1`, `l` e `I`. Cada classe marcada entra pelo menos uma vez. O índice até 256 sai de um byte; acima disso, de dois bytes (0..65535). Nos dois casos o resto da divisão é descartado, para não enviesar. O token é hex minúsculo ou Base64url, sem `=`. No Delphi os bytes vêm de `BCryptGenRandom`. No teste, de `/dev/urandom`.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -Cior -FuUnits tests/TestSenha.lpr
```

## Etapa 10 — Visualizador de JWT

**Status:** implementada nesta branch, aguardando revisão.

Botão **JWT** na barra. Cola o token (aceita espaços e o prefixo `Bearer`), separa as 3 partes e decodifica cabeçalho e payload em Base64url, com ou sem `=`. Mostra o JSON indentado, `alg` e `typ`. `exp`, `iat` e `nbf` viram data UTC; `exp` diz se já passou em relação ao UTC de agora. `alg: none` com assinatura vazia é aceito. JWE (5 partes) é recusado. A página deixa claro que a assinatura **não** é verificada. `TextoDeUnix` recusa um instante fora de ±6×10^16 segundos (em milissegundos o limite é o mesmo instante), e o JWT repete isso com o nome do campo (`exp`, `iat` ou `nbf`).

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -Cior -FuUnits tests/TestJwt.lpr
```

## Etapa 11 — Texto: finais de linha, contagem e diff

**Status:** implementada nesta branch, aguardando revisão.

Botão **Linhas** na barra, página própria com a altura de 640. **Abrir arquivo** lê os bytes crus (o memo do VCL trocaria o final) e diz se é LF, CR, CRLF, misto ou sem quebra. **Converter** troca para o final escolhido e **Salvar** grava esses bytes. **Contar** mostra caracteres (pontos de código), palavras, linhas e bytes UTF-8. O diff é por LCS, linha a linha, com opção de ignorar espaço no fim e maiúsculas. Acima de 400000 células (linhas da esquerda vezes as da direita) a conta é recusada para a tela não travar.

Verificação, na raiz do repositório:

```bash
fpc -Mdelphi -Cior -FuUnits tests/TestLinhas.lpr
```

## Etapa 12 — README

README em pt-BR: para que serve o programa e o que cada botão faz. Incluir o limite do `System.Zip` sem ZIP64 (65.535 entradas e 4 GB).

## Backlog

- Complemento de dois para números negativos no conversor de bases (por exemplo, -1 = ffffffffffffffff).
