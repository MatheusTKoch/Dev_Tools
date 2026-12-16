{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uBaseNumerica;

{ Valores sem sinal, de 0 a 2^64-1. Prefixo 0b, 0o ou 0x só na base correspondente.
  Um zero à esquerda não muda a base: em decimal, 010 vale dez. }

interface

  function ValorDaBase(const Texto: string; Base: Integer): UInt64;
  function TextoDaBase(const Valor: UInt64; Base: Integer): string;

implementation

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

function BaseSuportada(Base: Integer): Boolean;
begin
  Result := (Base = 2) or (Base = 8) or (Base = 10) or (Base = 16);
end;

function DigitoDaBase(C: Char; Base: Integer): Integer;
begin
  if (C >= '0') and (C <= '9') then
    Result := Ord(C) - Ord('0')
  else if (C >= 'a') and (C <= 'f') then
    Result := Ord(C) - Ord('a') + 10
  else if (C >= 'A') and (C <= 'F') then
    Result := Ord(C) - Ord('A') + 10
  else
    Result := -1;
  if (Result < 0) or (Result >= Base) then
    raise Exception.Create('Dígito inválido para a base.');
end;

function ValorDaBase(const Texto: string; Base: Integer): UInt64;
var
  S: string;
  i, Digito, Prefixo: Integer;
  Limite: UInt64;
begin
  if not BaseSuportada(Base) then
    raise Exception.Create('Base não suportada.');

  S := Trim(Texto);
  if S = '' then
    raise Exception.Create('Informe um valor.');
  if (S[1] = '-') or (S[1] = '+') then
    raise Exception.Create('Números com sinal não são aceitos.');

  Prefixo := 0;
  if (Length(S) >= 2) and (S[1] = '0') then
  begin
    if (S[2] = 'b') or (S[2] = 'B') then
      Prefixo := 2
    else if (S[2] = 'o') or (S[2] = 'O') then
      Prefixo := 8
    else if (S[2] = 'x') or (S[2] = 'X') then
      Prefixo := 16;
    if Prefixo <> 0 then
    begin
      if Prefixo <> Base then
        raise Exception.Create('O prefixo não corresponde à base selecionada.');
      S := Copy(S, 3, MaxInt);
      if S = '' then
        raise Exception.Create('Informe um valor.');
    end;
  end;

  Limite := High(UInt64);
  Result := 0;
  for i := 1 to Length(S) do
  begin
    Digito := DigitoDaBase(S[i], Base);
    if Result > (Limite div UInt64(Base)) then
      raise Exception.Create('Valor maior que 64 bits.');
    Result := Result * UInt64(Base);
    if Result > Limite - UInt64(Digito) then
      raise Exception.Create('Valor maior que 64 bits.');
    Result := Result + UInt64(Digito);
  end;
end;

function TextoDaBase(const Valor: UInt64; Base: Integer): string;
const
  Digitos = '0123456789abcdef';
var
  N, Resto: UInt64;
begin
  if not BaseSuportada(Base) then
    raise Exception.Create('Base não suportada.');
  if Valor = 0 then
    Exit('0');

  N := Valor;
  Result := '';
  while N > 0 do
  begin
    Resto := N mod UInt64(Base);
    Result := Digitos[Integer(Resto) + 1] + Result;
    N := N div UInt64(Base);
  end;
end;

end.
