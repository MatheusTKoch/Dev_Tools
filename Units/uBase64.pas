{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uBase64;

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

  function EncodeBase64(const Texto: string; Url: Boolean = False): string;
  function DecodeBase64(const Texto: string; Url: Boolean = False): string;
  function EncodeBytesBase64(const Dados: TBytes; Url: Boolean = False): string;
  function DecodeBytesBase64(const Texto: string; Url: Boolean = False): TBytes;
  function EncodeArquivoBase64(const Caminho: string; Url: Boolean = False): string;
  procedure GravarArquivoBase64(const Texto, Caminho: string; Url: Boolean = False);

implementation

uses
{$IFDEF FPC}
  Classes;
{$ELSE}
  System.Classes;
{$ENDIF}

function AlfabetoDe(Url: Boolean): string;
begin
  if Url then
    Result := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_'
  else
    Result := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
end;

function EncodeBytesBase64(const Dados: TBytes; Url: Boolean): string;
var
  Alfabeto: string;
  i, n, p: Integer;
  b0, b1, b2: Byte;
  V: Cardinal;
begin
  n := Length(Dados);
  if n = 0 then
    Exit('');
  Alfabeto := AlfabetoDe(Url);
  if Url then
    SetLength(Result, (n * 4 + 2) div 3)
  else
    SetLength(Result, ((n + 2) div 3) * 4);
  p := 1;
  i := 0;
  while i < n do
  begin
    b0 := Dados[i];
    if i + 1 < n then
      b1 := Dados[i + 1]
    else
      b1 := 0;
    if i + 2 < n then
      b2 := Dados[i + 2]
    else
      b2 := 0;
    V := (Cardinal(b0) shl 16) or (Cardinal(b1) shl 8) or Cardinal(b2);
    Result[p] := Alfabeto[((V shr 18) and 63) + 1];
    Result[p + 1] := Alfabeto[((V shr 12) and 63) + 1];
    Inc(p, 2);
    if i + 1 < n then
    begin
      Result[p] := Alfabeto[((V shr 6) and 63) + 1];
      Inc(p);
    end
    else if not Url then
    begin
      Result[p] := '=';
      Inc(p);
    end;
    if i + 2 < n then
    begin
      Result[p] := Alfabeto[(V and 63) + 1];
      Inc(p);
    end
    else if not Url then
    begin
      Result[p] := '=';
      Inc(p);
    end;
    Inc(i, 3);
  end;
end;

function IndiceBase64(C: Char; Url: Boolean): Integer;
begin
  if (C >= 'A') and (C <= 'Z') then
    Exit(Ord(C) - Ord('A'));
  if (C >= 'a') and (C <= 'z') then
    Exit(Ord(C) - Ord('a') + 26);
  if (C >= '0') and (C <= '9') then
    Exit(Ord(C) - Ord('0') + 52);
  if Url then
  begin
    if C = '-' then
      Exit(62);
    if C = '_' then
      Exit(63);
  end
  else
  begin
    if C = '+' then
      Exit(62);
    if C = '/' then
      Exit(63);
  end;
  Result := -1;
end;

function SemEspaco(const Texto: string): string;
var
  i, n: Integer;
begin
  SetLength(Result, Length(Texto));
  n := 0;
  for i := 1 to Length(Texto) do
    if (Texto[i] <> ' ') and (Texto[i] <> #9) and (Texto[i] <> #10) and
      (Texto[i] <> #13) then
    begin
      Inc(n);
      Result[n] := Texto[i];
    end;
  SetLength(Result, n);
end;

function DecodeBytesBase64(const Texto: string; Url: Boolean): TBytes;
var
  S, Corpo: string;
  i, n, Pad, Posicao, Falta, Indice: Integer;
  Quad: array[0..3] of Integer;
  V: Cardinal;
  Saida: Integer;
begin
  S := SemEspaco(Texto);
  if S = '' then
    Exit(nil);

  n := Length(S);
  Pad := 0;
  while (n > 0) and (S[n] = '=') do
  begin
    Inc(Pad);
    Dec(n);
  end;
  if Pad > 2 then
    raise Exception.Create('Preenchimento Base64 inválido.');
  if (Pad > 0) and ((n + Pad) mod 4 <> 0) then
    raise Exception.Create('Preenchimento Base64 inválido.');
  for i := 1 to n do
    if S[i] = '=' then
      raise Exception.Create('Preenchimento Base64 inválido.');
  if (n mod 4) = 1 then
    raise Exception.Create('Conteúdo Base64 inválido.');

  SetLength(Corpo, n);
  for i := 1 to n do
  begin
    Indice := IndiceBase64(S[i], Url);
    if Indice < 0 then
      raise Exception.Create('Conteúdo Base64 inválido.');
    Corpo[i] := S[i];
  end;

  Saida := (n div 4) * 3;
  case n mod 4 of
    2: Inc(Saida);
    3: Inc(Saida, 2);
  end;
  SetLength(Result, Saida);
  Posicao := 0;
  i := 1;
  while i <= n do
  begin
    Falta := n - i + 1;
    if Falta > 4 then
      Falta := 4;
    if (Falta < 4) and (i + Falta - 1 <> n) then
      raise Exception.Create('Conteúdo Base64 inválido.');
    if Falta = 1 then
      raise Exception.Create('Conteúdo Base64 inválido.');
    Quad[0] := IndiceBase64(Corpo[i], Url);
    Quad[1] := IndiceBase64(Corpo[i + 1], Url);
    if Falta > 2 then
      Quad[2] := IndiceBase64(Corpo[i + 2], Url)
    else
      Quad[2] := 0;
    if Falta > 3 then
      Quad[3] := IndiceBase64(Corpo[i + 3], Url)
    else
      Quad[3] := 0;
    V := (Cardinal(Quad[0]) shl 18) or (Cardinal(Quad[1]) shl 12) or
      (Cardinal(Quad[2]) shl 6) or Cardinal(Quad[3]);
    Result[Posicao] := Byte((V shr 16) and $FF);
    Inc(Posicao);
    if Falta > 2 then
    begin
      Result[Posicao] := Byte((V shr 8) and $FF);
      Inc(Posicao);
    end;
    if Falta > 3 then
    begin
      Result[Posicao] := Byte(V and $FF);
      Inc(Posicao);
    end;
    Inc(i, 4);
  end;
end;

function TextoParaBytes(const Texto: string): TBytes;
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

function BytesParaTexto(const Dados: TBytes): string;
begin
{$IFDEF FPC}
  SetLength(Result, Length(Dados));
  if Length(Dados) > 0 then
    Move(Dados[0], Result[1], Length(Dados));
{$ELSE}
  Result := TEncoding.UTF8.GetString(Dados);
{$ENDIF}
end;

function EncodeBase64(const Texto: string; Url: Boolean): string;
begin
  if Texto = '' then
    Exit('');
  Result := EncodeBytesBase64(TextoParaBytes(Texto), Url);
end;

function DecodeBase64(const Texto: string; Url: Boolean): string;
begin
  if Trim(Texto) = '' then
    Exit('');
  Result := BytesParaTexto(DecodeBytesBase64(Texto, Url));
end;

function EncodeArquivoBase64(const Caminho: string; Url: Boolean): string;
const
  MaximoMemo = Int64(32) * 1024 * 1024;
var
  Stream: TFileStream;
  Dados: TBytes;
  Tamanho: Int64;
begin
  if not FileExists(Caminho) then
    raise Exception.Create('O arquivo não existe.');
  Stream := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
  try
    Tamanho := Stream.Size;
    if Tamanho > MaximoMemo then
      raise Exception.Create('O arquivo é grande demais para exibir no memo.');
    SetLength(Dados, Integer(Tamanho));
    if Tamanho > 0 then
      Stream.ReadBuffer(Dados[0], Integer(Tamanho));
  finally
    Stream.Free;
  end;
  Result := EncodeBytesBase64(Dados, Url);
end;

procedure GravarArquivoBase64(const Texto, Caminho: string; Url: Boolean);
var
  Dados: TBytes;
  Stream: TFileStream;
begin
  Dados := DecodeBytesBase64(Texto, Url);
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    if Length(Dados) > 0 then
      Stream.WriteBuffer(Dados[0], Length(Dados));
  finally
    Stream.Free;
  end;
end;

end.
