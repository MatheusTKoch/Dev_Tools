{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uSenha;

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

type
  TClasseSenha = (csMaiuscula, csMinuscula, csDigito, csSimbolo);
  TClassesSenha = set of TClasseSenha;

  function IndiceAceito(Valor: Byte; Limite: Integer; out Indice: Integer): Boolean;
  function IndiceAceito16(Valor: Word; Limite: Integer; out Indice: Integer): Boolean;
  function GerarSenha(Tamanho: Integer; Classes: TClassesSenha; ExcluirAmbiguos: Boolean): string;
  function GerarTokenHex(QuantidadeBytes: Integer): string;
  function GerarTokenBase64Url(QuantidadeBytes: Integer): string;

implementation

uses
{$IFDEF FPC}
  Classes, uBase64;
{$ELSE}
  System.Classes, uBase64;
{$ENDIF}

const
  LetrasMaiusculas = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  LetrasMinusculas = 'abcdefghijklmnopqrstuvwxyz';
  Digitos = '0123456789';
  Simbolos = '!@#$%^&*()-_=+[]{}:;,.?/';
  Ambiguos = '0Oo1lI';
  TamanhoMaximo = 4096;
  BytesMaximos = 1024;

{$IFNDEF FPC}
function BCryptGenRandom(hAlgorithm: Pointer; pbBuffer: Pointer; cbBuffer: Cardinal;
  dwFlags: Cardinal): Integer; stdcall; external 'bcrypt.dll' name 'BCryptGenRandom';
{$ENDIF}

procedure BytesAleatorios(var Dados: TBytes);
{$IFDEF FPC}
var
  Arq: TFileStream;
  Lidos, Total: Integer;
{$ENDIF}
begin
  if Length(Dados) = 0 then
    Exit;
{$IFDEF FPC}
  Arq := TFileStream.Create('/dev/urandom', fmOpenRead or fmShareDenyNone);
  try
    Total := 0;
    while Total < Length(Dados) do
    begin
      Lidos := Arq.Read(Dados[Total], Length(Dados) - Total);
      if Lidos <= 0 then
        raise Exception.Create('Não foi possível ler /dev/urandom.');
      Inc(Total, Lidos);
    end;
  finally
    Arq.Free;
  end;
{$ELSE}
  if BCryptGenRandom(nil, @Dados[0], Cardinal(Length(Dados)), $00000002) <> 0 then
    raise Exception.Create('Não foi possível gerar bytes aleatórios.');
{$ENDIF}
end;

function IndiceAceito(Valor: Byte; Limite: Integer; out Indice: Integer): Boolean;
var
  Teto: Integer;
begin
  if (Limite < 1) or (Limite > 256) then
    raise Exception.Create('Limite de índice inválido.');
  Teto := 256 - (256 mod Limite);
  if Integer(Valor) >= Teto then
  begin
    Indice := -1;
    Result := False;
  end
  else
  begin
    Indice := Integer(Valor) mod Limite;
    Result := True;
  end;
end;

function IndiceAceito16(Valor: Word; Limite: Integer; out Indice: Integer): Boolean;
var
  Teto, N: Integer;
begin
  if (Limite < 1) or (Limite > 65536) then
    raise Exception.Create('Limite de índice inválido.');
  N := Integer(Valor);
  Teto := 65536 - (65536 mod Limite);
  if N >= Teto then
  begin
    Indice := -1;
    Result := False;
  end
  else
  begin
    Indice := N mod Limite;
    Result := True;
  end;
end;

function ProximoIndice(Limite: Integer): Integer;
var
  Bloco: TBytes;
  N: Integer;
begin
  Result := -1;
  if Limite <= 256 then
  begin
    SetLength(Bloco, 1);
    repeat
      BytesAleatorios(Bloco);
    until IndiceAceito(Bloco[0], Limite, Result);
  end
  else
  begin
    SetLength(Bloco, 2);
    repeat
      BytesAleatorios(Bloco);
      N := Integer(Bloco[0]) or (Integer(Bloco[1]) shl 8);
    until IndiceAceito16(Word(N), Limite, Result);
  end;
end;

function FiltrarAmbiguos(const Origem: string; Excluir: Boolean): string;
var
  i: Integer;
begin
  if not Excluir then
    Exit(Origem);
  Result := '';
  for i := 1 to Length(Origem) do
    if Pos(Origem[i], Ambiguos) = 0 then
      Result := Result + Origem[i];
end;

function AlfabetoDaClasse(Classe: TClasseSenha; ExcluirAmbiguos: Boolean): string;
begin
  case Classe of
    csMaiuscula: Result := FiltrarAmbiguos(LetrasMaiusculas, ExcluirAmbiguos);
    csMinuscula: Result := FiltrarAmbiguos(LetrasMinusculas, ExcluirAmbiguos);
    csDigito: Result := FiltrarAmbiguos(Digitos, ExcluirAmbiguos);
    csSimbolo: Result := FiltrarAmbiguos(Simbolos, ExcluirAmbiguos);
  else
    Result := '';
  end;
end;

function GerarSenha(Tamanho: Integer; Classes: TClassesSenha; ExcluirAmbiguos: Boolean): string;
var
  Listas: array[TClasseSenha] of string;
  Todas: string;
  Classe: TClasseSenha;
  N, i, j: Integer;
  C: Char;
begin
  if Tamanho <= 0 then
    raise Exception.Create('O tamanho deve ser maior que zero.');
  if Tamanho > TamanhoMaximo then
    raise Exception.Create('O tamanho é grande demais.');
  if Classes = [] then
    raise Exception.Create('Selecione ao menos uma classe de caracteres.');
  N := 0;
  Todas := '';
  for Classe := Low(TClasseSenha) to High(TClasseSenha) do
    if Classe in Classes then
    begin
      Listas[Classe] := AlfabetoDaClasse(Classe, ExcluirAmbiguos);
      if Listas[Classe] = '' then
        raise Exception.Create('Uma classe ficou vazia.');
      Todas := Todas + Listas[Classe];
      Inc(N);
    end
    else
      Listas[Classe] := '';
  if Tamanho < N then
    raise Exception.Create('O tamanho é menor que o número de classes.');
  SetLength(Result, Tamanho);
  i := 1;
  for Classe := Low(TClasseSenha) to High(TClasseSenha) do
    if Listas[Classe] <> '' then
    begin
      Result[i] := Listas[Classe][ProximoIndice(Length(Listas[Classe])) + 1];
      Inc(i);
    end;
  while i <= Tamanho do
  begin
    Result[i] := Todas[ProximoIndice(Length(Todas)) + 1];
    Inc(i);
  end;
  for i := Tamanho downto 2 do
  begin
    j := ProximoIndice(i) + 1;
    C := Result[i];
    Result[i] := Result[j];
    Result[j] := C;
  end;
end;

procedure ValidarQuantidade(QuantidadeBytes: Integer);
begin
  if QuantidadeBytes <= 0 then
    raise Exception.Create('A quantidade de bytes deve ser maior que zero.');
  if QuantidadeBytes > BytesMaximos then
    raise Exception.Create('A quantidade de bytes é grande demais.');
end;

function GerarTokenHex(QuantidadeBytes: Integer): string;
var
  Dados: TBytes;
  i: Integer;
begin
  ValidarQuantidade(QuantidadeBytes);
  SetLength(Dados, QuantidadeBytes);
  BytesAleatorios(Dados);
  Result := '';
  for i := 0 to High(Dados) do
    Result := Result + LowerCase(IntToHex(Dados[i], 2));
end;

function GerarTokenBase64Url(QuantidadeBytes: Integer): string;
var
  Dados: TBytes;
begin
  ValidarQuantidade(QuantidadeBytes);
  SetLength(Dados, QuantidadeBytes);
  BytesAleatorios(Dados);
  Result := EncodeBytesBase64(Dados, True);
end;

end.
