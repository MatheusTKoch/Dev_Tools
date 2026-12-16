# DevTools

DevTools é um programa de desktop para o desenvolvedor. A barra da esquerda troca de página. Cada página faz uma tarefa pequena: compactar, calcular hash, converter base, codificar Base64, tratar texto, gerar senha, ler um JWT ou comparar linhas.

O programa é uma aplicação VCL para Windows, Win32 e Win64, feita no Delphi 12 (`ProjectVersion` 20.1 no `DevTools.dproj`). O título da janela é DevTools.

## Páginas

### Base64

Codifica e decodifica texto em Base64. A caixa **URL** usa o alfabeto Base64url (`-` e `_` no lugar de `+` e `/`) e, na codificação, não grava o preenchimento `=`. A decodificação aceita o texto com ou sem `=`.

Também codifica um arquivo para o memo e grava o texto decodificado num arquivo. Um arquivo maior que 32 MB não entra no memo.

### Calculadora

Converte um inteiro sem sinal entre binário, octal, decimal e hexadecimal, de 0 a 2^64−1. Não aceita sinal. O prefixo `0b`, `0o` ou `0x` só vale na base correspondente. Um zero à esquerda não muda a base.

### Hash

Calcula CRC32, MD5, SHA-1, SHA-256, SHA-384 e SHA-512 de um texto ou de um arquivo. O arquivo é lido em blocos de 64 KB, sem o teto antigo de 10 MB. A saída é hexadecimal minúsculo. No Delphi, SHA-256, SHA-384 e SHA-512 vêm de `System.Hash`.

Na mesma página, HMAC-SHA256. A mensagem e a chave são UTF-8. A chave pode ser hexadecimal. A saída é hex minúsculo ou Base64 comum. No Delphi o cálculo é `THashSHA2.GetHMACAsBytes`.

### Comprimir arquivos

Compacta uma pasta inteira, com subpastas, num ZIP. Os nomes dentro do arquivo são relativos e usam `/`. Não entra o próprio ZIP se o destino estiver dentro da pasta, e atalho não é seguido. Pasta sem arquivo para gravar não cria ZIP e não apaga um ZIP que já exista. A troca do arquivo final é por um parcial e um backup, para não deixar o destino pela metade.

**Extrair ZIP** pede o arquivo e a pasta de destino. Antes de gravar, cada nome é conferido. São recusados `..`, caminho absoluto, letra de unidade, espaço ou ponto no fim do segmento, nomes de dispositivo DOS (`CON`, `PRN`, `AUX`, `NUL`, `COM1`–`COM9`, `LPT1`–`LPT9`, com ou sem extensão) e dois itens que só diferem na caixa. O caminho final tem de continuar dentro da pasta de destino. No Windows, um diretório intermediário que já é ponto de nova análise é recusado, e o arquivo final também, se já existir e for atalho.

A caixa **Substituir arquivos existentes** começa desmarcada. Se algum arquivo já está no destino, a extração para e não grava nada. Marcada, substitui. O rótulo diz quantos arquivos saíram.

No Delphi a leitura do ZIP é `System.Zip`.

### Texto

- **URL:** codifica no RFC 3986 (espaço vira `%20`, `+` vira `%2B`). Na volta, `%20` e `+` viram espaço.
- **UUID:** gera um UUID versão 4.
- **Unix (UTC):** converte segundos ou milissegundos para data UTC, e o contrário. A data aceita espaço ou `T` entre o dia e a hora. O valor é sempre UTC, não o fuso da máquina.
- **JSON:** indenta ou compacta.

### Senha

Gera senha ou token. O tamanho é a quantidade de caracteres da senha, ou de bytes do token.

A senha usa maiúsculas, minúsculas, dígitos e símbolos. Dá para tirar os ambíguos `0`, `O`, `o`, `1`, `l` e `I`. Cada classe marcada entra pelo menos uma vez. O índice até 256 sai de um byte; acima disso, de dois bytes. O resto da divisão é descartado, para cada posição ter a mesma chance.

O token é hex minúsculo ou Base64url, sem `=`. **Copiar** seleciona o resultado e manda para a área de transferência.

No Windows os bytes vêm de `BCryptGenRandom`. O teste no Free Pascal lê `/dev/urandom`.

### JWT

Cola um token, com espaços em volta ou o prefixo `Bearer`. A página separa as três partes, decodifica o cabeçalho e o payload em Base64url (com ou sem `=`) e mostra o JSON indentado, `alg` e `typ`. `exp`, `iat` e `nbf` viram data UTC. `exp` diz se esse instante já passou.

`alg: none` com a terceira parte vazia é aceito. Cinco partes é JWE e é recusado.

A assinatura **não é verificada**. O aviso em vermelho na página é essa regra.

### Linhas

Página própria, na mesma janela de 640 px de altura.

**Abrir arquivo** lê os bytes do arquivo. O memo do VCL trocaria o final de linha, então a detecção usa o arquivo, não o memo. O rótulo diz LF, CR, CRLF, misto ou sem quebra. **Converter** troca para o final escolhido. **Salvar** grava esses bytes.

**Contar** mostra pontos de código, palavras, linhas e bytes UTF-8.

O diff é por LCS, linha a linha, com marcas de linha igual, removida e adicionada. Dá para ignorar espaço no fim da linha e diferença de maiúsculas. Se o produto das duas quantidades de linhas passa de 400000, a conta é recusada para a tela não travar.

## Requisitos

- Delphi 12, projeto VCL (`DevTools.dproj`, `ProjectVersion` 20.1).
- Windows, plataforma Win32 ou Win64.
- Os pacotes de runtime do `.dproj` incluem Indy: `IndySystem`, `IndyCore`, `IndyProtocols`, `IndyIPClient`, `IndyIPCommon` e `IndyIPServer`. O código do programa não chama unidade Indy; a lista é a do projeto.

## Como compilar

Abra `DevTools.dproj` no Delphi 12 e compile Win32 ou Win64, Debug ou Release.

No grupo Win32 do projeto, o executável vai para `C:\Users\Matheus\Documents\Delphi\Dev_Tools\Exe\`. Esse caminho é da máquina local e fica como está no `.dproj`. O grupo base usa `.\$(Platform)\$(Config)`.

O programa que sobe é o `DevTools.exe` descrito em `DevTools.dpr`.

## Testes com Free Pascal

A lógica das units também compila no Free Pascal 3.2.2, em modo Delphi, na raiz do repositório. O executável de cada teste sai ao lado do `.lpr`. Os dez programas imprimem `OK`.

```bash
for t in TestCompressao TestHash TestBaseNumerica TestBase64 TestTexto TestExtrair TestHmac TestSenha TestJwt TestLinhas; do
  fpc -Mdelphi -Cior -FuUnits "tests/$t.lpr" && "tests/$t" || exit 1
done
```

Um teste sozinho:

```bash
fpc -Mdelphi -Cior -FuUnits tests/TestExtrair.lpr && tests/TestExtrair
```

O Free Pascal não executa a tela VCL. SHA-256, SHA-384 e SHA-512 da página de hash, `THashSHA2.GetHMACAsBytes`, `System.Zip`, a checagem de ponto de nova análise e `BCryptGenRandom` só existem no Delphi/Windows. O HMAC e o ZIP de teste no Free Pascal usam o código alternativo das units.

## Limites conhecidos

- `System.Zip` não grava ZIP64. O ZIP fica em no máximo 65.535 entradas e 4 GB.
- O diff recusa mais de 400000 células (linhas da esquerda vezes linhas da direita).
- A senha vai até 4096 caracteres. O token vai até 1024 bytes.
- Data Unix: o instante, em segundos, tem de caber em ±6×10^16. Em milissegundos o limite é o mesmo instante. Fora disso, a conversão recusa em vez de estourar a faixa do ano.
- Arquivo Base64 acima de 32 MB não é mostrado no memo.
- A janela tem 640 px de altura.

## Estrutura

| Pasta ou arquivo | Conteúdo |
| --- | --- |
| `DevTools.dpr`, `DevTools.dproj` | Projeto Delphi. |
| `Forms/` | Formulário principal (`frmPrincipal.pas` e `.dfm`). |
| `Units/` | Lógica sem a tela: `uBase64`, `uBaseNumerica`, `uHash`, `uCompressao`, `uTexto`, `uSenha`, `uJwt`, `uLinhas`. |
| `tests/` | Os dez programas de teste em Free Pascal. |
| `docs/ROADMAP.md` | Roteiro das etapas. As etapas 1 a 12 estão implementadas. |
| `README.md` | Este guia. |
