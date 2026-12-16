{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uLinhas;

{ Finais de linha, contagem e diff por LCS. O memo do VCL troca o final
  ao exibir; a detecção usa o texto cru do arquivo. }

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

type
  TFinalLinha = (flNenhum, flLF, flCR, flCRLF, flMisto);

  TContagem = record
    Caracteres: Integer;
    Palavras: Integer;
    Linhas: Integer;
    BytesUtf8: Integer;
  end;

const
  LimiteCelulasDiff = 400000;

  function DetectarFinalLinha(const Texto: string): TFinalLinha;
  function NomeFinalLinha(Final: TFinalLinha): string;
  function ConverterFinalLinha(const Texto: string; Destino: TFinalLinha): string;
  function ContarTexto(const Texto: string): TContagem;
  function DiffTexto(const Esquerda, Direita: string;
    IgnorarEspacoFim, IgnorarCaixa: Boolean): string;
  function LerTextoArquivo(const Caminho: string): string;
  procedure GravarTextoArquivo(const Caminho, Texto: string);

implementation

uses
{$IFDEF FPC}
  Classes;
{$ELSE}
  System.Classes;
{$ENDIF}

function MarcaDe(Final: TFinalLinha): string;
begin
  case Final of
    flLF: Result := #10;
    flCR: Result := #13;
    flCRLF: Result := #13#10;
  else
    raise Exception.Create('Final de linha inválido.');
  end;
end;

function DetectarFinalLinha(const Texto: string): TFinalLinha;
var
  i, Tipos: Integer;
  ViuLF, ViuCR, ViuCRLF: Boolean;
begin
  ViuLF := False;
  ViuCR := False;
  ViuCRLF := False;
  i := 1;
  while i <= Length(Texto) do
  begin
    if (Texto[i] = #13) and (i < Length(Texto)) and (Texto[i + 1] = #10) then
    begin
      ViuCRLF := True;
      Inc(i, 2);
    end
    else if Texto[i] = #13 then
    begin
      ViuCR := True;
      Inc(i);
    end
    else if Texto[i] = #10 then
    begin
      ViuLF := True;
      Inc(i);
    end
    else
      Inc(i);
  end;
  Tipos := 0;
  if ViuLF then
    Inc(Tipos);
  if ViuCR then
    Inc(Tipos);
  if ViuCRLF then
    Inc(Tipos);
  if Tipos = 0 then
    Result := flNenhum
  else if Tipos > 1 then
    Result := flMisto
  else if ViuCRLF then
    Result := flCRLF
  else if ViuCR then
    Result := flCR
  else
    Result := flLF;
end;

function NomeFinalLinha(Final: TFinalLinha): string;
begin
  case Final of
    flNenhum: Result := 'sem final de linha';
    flLF: Result := 'LF';
    flCR: Result := 'CR';
    flCRLF: Result := 'CRLF';
    flMisto: Result := 'misto';
  else
    Result := '';
  end;
end;

function ConverterFinalLinha(const Texto: string; Destino: TFinalLinha): string;
var
  Marca: string;
  i, p, k: Integer;
begin
  Marca := MarcaDe(Destino);
  SetLength(Result, Length(Texto) * Length(Marca));
  p := 0;
  i := 1;
  while i <= Length(Texto) do
  begin
    if (Texto[i] = #13) or (Texto[i] = #10) then
    begin
      if (Texto[i] = #13) and (i < Length(Texto)) and (Texto[i + 1] = #10) then
        Inc(i);
      for k := 1 to Length(Marca) do
      begin
        Inc(p);
        Result[p] := Marca[k];
      end;
    end
    else
    begin
      Inc(p);
      Result[p] := Texto[i];
    end;
    Inc(i);
  end;
  SetLength(Result, p);
end;

procedure AcrescentarLinha(var Linhas: TArray<string>; var Quantidade: Integer;
  const Trecho: string);
begin
  if Quantidade = Length(Linhas) then
  begin
    if Quantidade = 0 then
      SetLength(Linhas, 16)
    else
      SetLength(Linhas, Quantidade * 2);
  end;
  Linhas[Quantidade] := Trecho;
  Inc(Quantidade);
end;

function QuebrarLinhas(const Texto: string): TArray<string>;
var
  i, Inicio, N: Integer;
begin
  Result := nil;
  N := 0;
  Inicio := 1;
  i := 1;
  while i <= Length(Texto) do
  begin
    if (Texto[i] = #13) or (Texto[i] = #10) then
    begin
      AcrescentarLinha(Result, N, Copy(Texto, Inicio, i - Inicio));
      if (Texto[i] = #13) and (i < Length(Texto)) and (Texto[i + 1] = #10) then
        Inc(i);
      Inicio := i + 1;
    end;
    Inc(i);
  end;
  if Inicio <= Length(Texto) then
    AcrescentarLinha(Result, N, Copy(Texto, Inicio, MaxInt));
  SetLength(Result, N);
end;

function EhEspacoAscii(C: Char): Boolean;
begin
  Result := (C = ' ') or (C = #9) or (C = #10) or (C = #13) or (C = #11) or (C = #12);
end;

procedure RecusarUtf8;
begin
  raise Exception.Create('O texto não é UTF-8 válido.');
end;

{$IFDEF FPC}
procedure AvancarUtf8(const Texto: string; var i: Integer; out Espaco: Boolean);
var
  B, Falta, C: Integer;
begin
  B := Ord(Texto[i]);
  if B <= $7F then
  begin
    Espaco := EhEspacoAscii(Texto[i]);
    Inc(i);
    Exit;
  end;
  Espaco := False;
  if (B >= $C2) and (B <= $DF) then
    Falta := 1
  else if (B and $F0) = $E0 then
    Falta := 2
  else if (B >= $F0) and (B <= $F4) then
    Falta := 3
  else
    RecusarUtf8;
  if i + Falta > Length(Texto) then
    RecusarUtf8;
  for C := 1 to Falta do
    if (Ord(Texto[i + C]) and $C0) <> $80 then
      RecusarUtf8;
  if (B = $E0) and (Ord(Texto[i + 1]) < $A0) then
    RecusarUtf8;
  if (B = $ED) and (Ord(Texto[i + 1]) >= $A0) then
    RecusarUtf8;
  if (B = $F0) and (Ord(Texto[i + 1]) < $90) then
    RecusarUtf8;
  if (B = $F4) and (Ord(Texto[i + 1]) > $8F) then
    RecusarUtf8;
  Inc(i, Falta + 1);
end;
{$ENDIF}

function ContarTexto(const Texto: string): TContagem;
var
  i: Integer;
  EmPalavra, Espaco: Boolean;
{$IFNDEF FPC}
  Bytes: TBytes;
{$ENDIF}
begin
  Result.Caracteres := 0;
  Result.Palavras := 0;
  Result.Linhas := Length(QuebrarLinhas(Texto));
  Result.BytesUtf8 := 0;
  EmPalavra := False;
  i := 1;
{$IFDEF FPC}
  Result.BytesUtf8 := Length(Texto);
  while i <= Length(Texto) do
  begin
    AvancarUtf8(Texto, i, Espaco);
    Inc(Result.Caracteres);
    if Espaco then
      EmPalavra := False
    else
    begin
      if not EmPalavra then
        Inc(Result.Palavras);
      EmPalavra := True;
    end;
  end;
{$ELSE}
  Bytes := TEncoding.UTF8.GetBytes(Texto);
  Result.BytesUtf8 := Length(Bytes);
  while i <= Length(Texto) do
  begin
    Inc(Result.Caracteres);
    Espaco := EhEspacoAscii(Texto[i]);
    if Espaco then
      EmPalavra := False
    else
    begin
      if not EmPalavra then
        Inc(Result.Palavras);
      EmPalavra := True;
    end;
    if (Ord(Texto[i]) >= $D800) and (Ord(Texto[i]) <= $DBFF) and
      (i < Length(Texto)) and (Ord(Texto[i + 1]) >= $DC00) and
      (Ord(Texto[i + 1]) <= $DFFF) then
      Inc(i);
    Inc(i);
  end;
{$ENDIF}
end;

function ChaveLinha(const Texto: string; IgnorarEspacoFim, IgnorarCaixa: Boolean): string;
begin
  Result := Texto;
  if IgnorarEspacoFim then
    Result := TrimRight(Result);
  if IgnorarCaixa then
    Result := LowerCase(Result);
end;

function DiffTexto(const Esquerda, Direita: string;
  IgnorarEspacoFim, IgnorarCaixa: Boolean): string;
var
  E, D, ChaveE, ChaveD: TArray<string>;
  DP: array of Integer;
  n, m, i, j, Colunas: Integer;
  Ops: TStringList;

  function Casa(X, Y: Integer): Integer;
  begin
    Result := X * Colunas + Y;
  end;

  function Prefixo(const Marca, Texto: string): string;
  begin
    Result := Marca + Texto;
  end;

begin
  E := QuebrarLinhas(Esquerda);
  D := QuebrarLinhas(Direita);
  n := Length(E);
  m := Length(D);
  if Int64(n) * Int64(m) > LimiteCelulasDiff then
    raise Exception.Create('O diff é grande demais para calcular aqui.');
  if (n = 0) and (m = 0) then
    Exit('');

  SetLength(ChaveE, n);
  SetLength(ChaveD, m);
  for i := 0 to n - 1 do
    ChaveE[i] := ChaveLinha(E[i], IgnorarEspacoFim, IgnorarCaixa);
  for j := 0 to m - 1 do
    ChaveD[j] := ChaveLinha(D[j], IgnorarEspacoFim, IgnorarCaixa);

  Colunas := m + 1;
  SetLength(DP, (n + 1) * Colunas);
  for i := 1 to n do
    for j := 1 to m do
      if ChaveE[i - 1] = ChaveD[j - 1] then
        DP[Casa(i, j)] := DP[Casa(i - 1, j - 1)] + 1
      else if DP[Casa(i - 1, j)] >= DP[Casa(i, j - 1)] then
        DP[Casa(i, j)] := DP[Casa(i - 1, j)]
      else
        DP[Casa(i, j)] := DP[Casa(i, j - 1)];

  Ops := TStringList.Create;
  try
    i := n;
    j := m;
    while (i > 0) or (j > 0) do
    begin
      if (i > 0) and (j > 0) and (ChaveE[i - 1] = ChaveD[j - 1]) then
      begin
        Ops.Add(Prefixo('  ', E[i - 1]));
        Dec(i);
        Dec(j);
      end
      else if (i > 0) and ((j = 0) or (DP[Casa(i - 1, j)] > DP[Casa(i, j - 1)])) then
      begin
        Ops.Add(Prefixo('- ', E[i - 1]));
        Dec(i);
      end
      else
      begin
        Ops.Add(Prefixo('+ ', D[j - 1]));
        Dec(j);
      end;
    end;
    Result := '';
    for i := Ops.Count - 1 downto 0 do
    begin
      if Result <> '' then
        Result := Result + #10;
      Result := Result + Ops[i];
    end;
  finally
    Ops.Free;
  end;
end;

function Utf8Valido(const Dados: TBytes): Boolean;
var
  i, Falta, B, C: Integer;
begin
  Result := True;
  i := 0;
  while i <= High(Dados) do
  begin
    B := Dados[i];
    if B <= $7F then
      Falta := 0
    else if (B >= $C2) and (B <= $DF) then
      Falta := 1
    else if (B and $F0) = $E0 then
      Falta := 2
    else if (B >= $F0) and (B <= $F4) then
      Falta := 3
    else
      Exit(False);
    if i + Falta > High(Dados) then
      Exit(False);
    for C := 1 to Falta do
      if (Dados[i + C] and $C0) <> $80 then
        Exit(False);
    if (B = $E0) and (Dados[i + 1] < $A0) then
      Exit(False);
    if (B = $ED) and (Dados[i + 1] >= $A0) then
      Exit(False);
    if (B = $F0) and (Dados[i + 1] < $90) then
      Exit(False);
    if (B = $F4) and (Dados[i + 1] > $8F) then
      Exit(False);
    Inc(i, Falta + 1);
  end;
end;

function BytesDoTexto(const Texto: string): TBytes;
begin
  Result := nil;
{$IFDEF FPC}
  SetLength(Result, Length(Texto));
  if Length(Texto) > 0 then
    Move(Texto[1], Result[0], Length(Texto));
{$ELSE}
  Result := TEncoding.UTF8.GetBytes(Texto);
{$ENDIF}
end;

function TextoDosBytes(const Dados: TBytes): string;
begin
  if not Utf8Valido(Dados) then
    RecusarUtf8;
{$IFDEF FPC}
  SetLength(Result, Length(Dados));
  if Length(Dados) > 0 then
    Move(Dados[0], Result[1], Length(Dados));
  SetCodePage(RawByteString(Result), CP_UTF8, False);
{$ELSE}
  Result := TEncoding.UTF8.GetString(Dados);
{$ENDIF}
end;

function LerTextoArquivo(const Caminho: string): string;
var
  Arq: TFileStream;
  Dados: TBytes;
begin
  if not FileExists(Caminho) then
    raise Exception.Create('O arquivo não existe.');
  Arq := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Dados, Arq.Size);
    if Length(Dados) > 0 then
      Arq.ReadBuffer(Dados[0], Length(Dados));
  finally
    Arq.Free;
  end;
  Result := TextoDosBytes(Dados);
end;

procedure GravarTextoArquivo(const Caminho, Texto: string);
var
  Arq: TFileStream;
  Dados: TBytes;
begin
  Dados := BytesDoTexto(Texto);
  Arq := TFileStream.Create(Caminho, fmCreate);
  try
    if Length(Dados) > 0 then
      Arq.WriteBuffer(Dados[0], Length(Dados));
  finally
    Arq.Free;
  end;
end;

end.
