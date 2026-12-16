{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uHash;

interface

  function HashTexto(const Texto, Algoritmo: string): string;
  function HashArquivo(const Caminho, Algoritmo: string): string;

implementation

uses
{$IFDEF FPC}
  SysUtils, Classes, md5, sha1;
{$ELSE}
  System.SysUtils, System.Classes, System.Hash;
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

end.
