{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uHash;

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

  function HashTexto(const Texto, Algoritmo: string): string;
  function HashArquivo(const Caminho, Algoritmo: string): string;
  function HmacSha256(const Mensagem, Chave: TBytes): TBytes;
  function HmacSha256Texto(const Mensagem, Chave: string; ChaveEmHex, SaidaBase64: Boolean): string;

implementation

uses
{$IFDEF FPC}
  Classes, md5, sha1, uBase64;
{$ELSE}
  System.Classes, System.Hash, uBase64;
{$ENDIF}

const
  BlocoHash = 65536;

var
  TabelaCRC: array[0..255] of Cardinal;
  TabelaCRCPronta: Boolean = False;

procedure GarantirTabelaCRC;
var
  i, j: Integer;
  C: Cardinal;
begin
  if TabelaCRCPronta then
    Exit;
  for i := 0 to 255 do
  begin
    C := Cardinal(i);
    for j := 1 to 8 do
      if (C and 1) <> 0 then
        C := (C shr 1) xor Cardinal($EDB88320)
      else
        C := C shr 1;
    TabelaCRC[i] := C;
  end;
  TabelaCRCPronta := True;
end;

function AtualizarCRC32(CRC: Cardinal; var Dados; Tamanho: Integer): Cardinal;
var
  P: PByte;
  i: Integer;
begin
  GarantirTabelaCRC;
  P := @Dados;
  Result := CRC;
  for i := 1 to Tamanho do
  begin
    Result := TabelaCRC[(Result xor P^) and $FF] xor (Result shr 8);
    Inc(P);
  end;
end;

function BytesParaHex(const Dados: array of Byte): string;
const
  Digitos = '0123456789abcdef';
var
  i: Integer;
begin
  SetLength(Result, Length(Dados) * 2);
  for i := 0 to High(Dados) do
  begin
    Result[i * 2 + 1] := Digitos[(Dados[i] shr 4) + 1];
    Result[i * 2 + 2] := Digitos[(Dados[i] and $0F) + 1];
  end;
end;

function HashStream(Stream: TStream; const Algoritmo: string): string;
var
  Buffer: array[0..BlocoHash - 1] of Byte;
  Lidos: Integer;
  CRC: Cardinal;
{$IFDEF FPC}
  ContextoMD5: TMD5Context;
  ResumoMD5: TMD5Digest;
  ContextoSHA1: TSHA1Context;
  ResumoSHA1: TSHA1Digest;
{$ELSE}
  HashMD5: THashMD5;
  HashSHA1: THashSHA1;
  HashSHA256: THashSHA2;
  HashSHA384: THashSHA2;
  HashSHA512: THashSHA2;
{$ENDIF}

  procedure Atualizar(var Dados; Tamanho: Integer);
  begin
    if Tamanho <= 0 then
      Exit;
    if Algoritmo = 'CRC32' then
      CRC := AtualizarCRC32(CRC, Dados, Tamanho)
    else if Algoritmo = 'MD5' then
{$IFDEF FPC}
      MD5Update(ContextoMD5, Dados, PtrUInt(Tamanho))
{$ELSE}
      HashMD5.Update(Dados, Cardinal(Tamanho))
{$ENDIF}
    else if Algoritmo = 'SHA-1' then
{$IFDEF FPC}
      SHA1Update(ContextoSHA1, Dados, PtrUInt(Tamanho))
{$ELSE}
      HashSHA1.Update(Dados, Cardinal(Tamanho))
{$ENDIF}
{$IFNDEF FPC}
    else if Algoritmo = 'SHA-256' then
      HashSHA256.Update(Dados, Cardinal(Tamanho))
    else if Algoritmo = 'SHA-384' then
      HashSHA384.Update(Dados, Cardinal(Tamanho))
    else if Algoritmo = 'SHA-512' then
      HashSHA512.Update(Dados, Cardinal(Tamanho))
{$ENDIF};
  end;

begin
  if (Algoritmo <> 'CRC32') and (Algoritmo <> 'MD5') and (Algoritmo <> 'SHA-1') and
    (Algoritmo <> 'SHA-256') and (Algoritmo <> 'SHA-384') and
    (Algoritmo <> 'SHA-512') then
    raise Exception.Create('Algoritmo de hash não suportado.');
{$IFDEF FPC}
  if (Algoritmo = 'SHA-256') or (Algoritmo = 'SHA-384') or (Algoritmo = 'SHA-512') then
    raise Exception.Create('SHA-2 está disponível no Delphi (System.Hash).');
{$ENDIF}

  CRC := Cardinal($FFFFFFFF);
{$IFDEF FPC}
  MD5Init(ContextoMD5);
  SHA1Init(ContextoSHA1);
{$ELSE}
  HashMD5 := THashMD5.Create;
  HashSHA1 := THashSHA1.Create;
  HashSHA256 := THashSHA2.Create(SHA256);
  HashSHA384 := THashSHA2.Create(SHA384);
  HashSHA512 := THashSHA2.Create(SHA512);
{$ENDIF}

  repeat
    Lidos := Stream.Read(Buffer, SizeOf(Buffer));
    if Lidos > 0 then
      Atualizar(Buffer, Lidos);
  until Lidos = 0;

  if Algoritmo = 'CRC32' then
    Result := LowerCase(IntToHex(UInt32(CRC xor Cardinal($FFFFFFFF))))
  else if Algoritmo = 'MD5' then
{$IFDEF FPC}
  begin
    MD5Final(ContextoMD5, ResumoMD5);
    Result := BytesParaHex(ResumoMD5);
  end
{$ELSE}
    Result := HashMD5.HashAsString
{$ENDIF}
  else if Algoritmo = 'SHA-1' then
{$IFDEF FPC}
  begin
    SHA1Final(ContextoSHA1, ResumoSHA1);
    Result := BytesParaHex(ResumoSHA1);
  end
{$ELSE}
    Result := HashSHA1.HashAsString
{$ENDIF}
{$IFNDEF FPC}
  else if Algoritmo = 'SHA-256' then
    Result := HashSHA256.HashAsString
  else if Algoritmo = 'SHA-384' then
    Result := HashSHA384.HashAsString
  else if Algoritmo = 'SHA-512' then
    Result := HashSHA512.HashAsString
{$ENDIF}
  else
    raise Exception.Create('Algoritmo de hash não suportado.');
end;

function HashTexto(const Texto, Algoritmo: string): string;
var
  Bytes: TBytes;
  Stream: TBytesStream;
begin
{$IFDEF FPC}
  SetLength(Bytes, Length(Texto));
  if Length(Texto) > 0 then
    Move(Texto[1], Bytes[0], Length(Texto));
{$ELSE}
  Bytes := TEncoding.UTF8.GetBytes(Texto);
{$ENDIF}
  Stream := TBytesStream.Create(Bytes);
  try
    Result := HashStream(Stream, Algoritmo);
  finally
    Stream.Free;
  end;
end;

function HashArquivo(const Caminho, Algoritmo: string): string;
var
  Stream: TFileStream;
begin
  if not FileExists(Caminho) then
    raise Exception.Create('O arquivo não existe.');
  Stream := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
  try
    Result := HashStream(Stream, Algoritmo);
  finally
    Stream.Free;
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

function DigitoHex(C: Char): Integer;
begin
  if (C >= '0') and (C <= '9') then
    Result := Ord(C) - Ord('0')
  else if (C >= 'A') and (C <= 'F') then
    Result := Ord(C) - Ord('A') + 10
  else if (C >= 'a') and (C <= 'f') then
    Result := Ord(C) - Ord('a') + 10
  else
    Result := -1;
end;

function BytesDeHex(const Texto: string): TBytes;
var
  S: string;
  i, H, L: Integer;
begin
  S := Trim(Texto);
  if S = '' then
    Exit(nil);
  if Odd(Length(S)) then
    raise Exception.Create('Chave hexadecimal inválida.');
  SetLength(Result, Length(S) div 2);
  for i := 0 to High(Result) do
  begin
    H := DigitoHex(S[i * 2 + 1]);
    L := DigitoHex(S[i * 2 + 2]);
    if (H < 0) or (L < 0) then
      raise Exception.Create('Chave hexadecimal inválida.');
    Result[i] := Byte((H shl 4) or L);
  end;
end;

{$IFDEF FPC}
function Soma32(A, B: Cardinal): Cardinal;
begin
  Result := Cardinal((UInt64(A) + UInt64(B)) and $FFFFFFFF);
end;

function RotR32(X: Cardinal; N: Integer): Cardinal;
begin
  Result := (X shr N) or (X shl (32 - N));
end;

function Sha256De(const Dados: TBytes): TBytes;
const
  Kt: array[0..63] of Cardinal = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2);
var
  Estado: array[0..7] of Cardinal;
  W: array[0..63] of Cardinal;
  Bloco: array[0..63] of Byte;
  Total, Off, N, i, j: Integer;
  A, B, C, D, E, F, G, H, T1, T2: Cardinal;
  Bits: UInt64;

  procedure Processar;
  var
    k: Integer;
  begin
    for k := 0 to 15 do
      W[k] := (Cardinal(Bloco[k * 4]) shl 24) or (Cardinal(Bloco[k * 4 + 1]) shl 16) or
        (Cardinal(Bloco[k * 4 + 2]) shl 8) or Cardinal(Bloco[k * 4 + 3]);
    for k := 16 to 63 do
      W[k] := Soma32(Soma32(Soma32(RotR32(W[k - 2], 17) xor RotR32(W[k - 2], 19) xor
        (W[k - 2] shr 10), W[k - 7]), RotR32(W[k - 15], 7) xor RotR32(W[k - 15], 18) xor
        (W[k - 15] shr 3)), W[k - 16]);
    A := Estado[0]; B := Estado[1]; C := Estado[2]; D := Estado[3];
    E := Estado[4]; F := Estado[5]; G := Estado[6]; H := Estado[7];
    for k := 0 to 63 do
    begin
      T1 := Soma32(Soma32(Soma32(Soma32(H, RotR32(E, 6) xor RotR32(E, 11) xor RotR32(E, 25)),
        (E and F) xor ((not E) and G)), Kt[k]), W[k]);
      T2 := Soma32(RotR32(A, 2) xor RotR32(A, 13) xor RotR32(A, 22),
        (A and B) xor (A and C) xor (B and C));
      H := G; G := F; F := E; E := Soma32(D, T1);
      D := C; C := B; B := A; A := Soma32(T1, T2);
    end;
    Estado[0] := Soma32(Estado[0], A);
    Estado[1] := Soma32(Estado[1], B);
    Estado[2] := Soma32(Estado[2], C);
    Estado[3] := Soma32(Estado[3], D);
    Estado[4] := Soma32(Estado[4], E);
    Estado[5] := Soma32(Estado[5], F);
    Estado[6] := Soma32(Estado[6], G);
    Estado[7] := Soma32(Estado[7], H);
  end;

begin
  Estado[0] := $6a09e667; Estado[1] := $bb67ae85; Estado[2] := $3c6ef372;
  Estado[3] := $a54ff53a; Estado[4] := $510e527f; Estado[5] := $9b05688c;
  Estado[6] := $1f83d9ab; Estado[7] := $5be0cd19;
  Total := Length(Dados);
  Off := 0;
  while Total - Off >= 64 do
  begin
    Move(Dados[Off], Bloco[0], 64);
    Processar;
    Inc(Off, 64);
  end;
  FillChar(Bloco, SizeOf(Bloco), 0);
  N := Total - Off;
  if N > 0 then
    Move(Dados[Off], Bloco[0], N);
  Bloco[N] := $80;
  if N >= 56 then
  begin
    Processar;
    FillChar(Bloco, SizeOf(Bloco), 0);
  end;
  Bits := UInt64(Total) * 8;
  for i := 0 to 7 do
    Bloco[63 - i] := Byte((Bits shr (i * 8)) and $FF);
  Processar;
  Result := nil;
  SetLength(Result, 32);
  for i := 0 to 7 do
    for j := 0 to 3 do
      Result[i * 4 + j] := Byte((Estado[i] shr ((3 - j) * 8)) and $FF);
end;

function Juntar(const A, B: TBytes): TBytes;
begin
  Result := nil;
  SetLength(Result, Length(A) + Length(B));
  if Length(A) > 0 then
    Move(A[0], Result[0], Length(A));
  if Length(B) > 0 then
    Move(B[0], Result[Length(A)], Length(B));
end;

function HmacSha256Fpc(const Mensagem, Chave: TBytes): TBytes;
const
  Bloco = 64;
var
  ChaveBloco, Ipad, Opad: TBytes;
  i: Integer;
begin
  if Length(Chave) > Bloco then
    ChaveBloco := Sha256De(Chave)
  else
  begin
    SetLength(ChaveBloco, Length(Chave));
    if Length(Chave) > 0 then
      Move(Chave[0], ChaveBloco[0], Length(Chave));
  end;
  SetLength(ChaveBloco, Bloco);
  SetLength(Ipad, Bloco);
  SetLength(Opad, Bloco);
  for i := 0 to Bloco - 1 do
  begin
    Ipad[i] := ChaveBloco[i] xor $36;
    Opad[i] := ChaveBloco[i] xor $5C;
  end;
  Result := Sha256De(Juntar(Opad, Sha256De(Juntar(Ipad, Mensagem))));
end;
{$ENDIF}

function HmacSha256(const Mensagem, Chave: TBytes): TBytes;
begin
{$IFDEF FPC}
  Result := HmacSha256Fpc(Mensagem, Chave);
{$ELSE}
  Result := THashSHA2.GetHMACAsBytes(Mensagem, Chave, SHA256);
{$ENDIF}
end;

function HmacSha256Texto(const Mensagem, Chave: string; ChaveEmHex, SaidaBase64: Boolean): string;
var
  Mac, ChaveBytes: TBytes;
begin
  if ChaveEmHex then
    ChaveBytes := BytesDeHex(Chave)
  else
    ChaveBytes := TextoParaBytes(Chave);
  Mac := HmacSha256(TextoParaBytes(Mensagem), ChaveBytes);
  if SaidaBase64 then
    Result := EncodeBytesBase64(Mac, False)
  else
    Result := BytesParaHex(Mac);
end;

end.
