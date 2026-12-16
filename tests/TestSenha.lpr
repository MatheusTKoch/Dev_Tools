{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestSenha;

uses
  SysUtils, uSenha;

procedure Falhar(const Msg: string);
begin
  Writeln('FALHOU: ', Msg);
  Halt(1);
end;

procedure Verificar(Cond: Boolean; const Msg: string);
begin
  if not Cond then
    Falhar(Msg);
end;

procedure EsperaErro(const Trecho: string);
begin
  Falhar('esperava erro: ' + Trecho);
end;

function SoDigitosHex(const S: string): Boolean;
var
  i: Integer;
begin
  Result := True;
  for i := 1 to Length(S) do
    if not (S[i] in ['0'..'9', 'a'..'f']) then
      Exit(False);
end;

function SoBase64Url(const S: string): Boolean;
var
  i: Integer;
begin
  Result := True;
  for i := 1 to Length(S) do
    if not (S[i] in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_']) then
      Exit(False);
end;

function TemClasse(const S, Alfabeto: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 1 to Length(S) do
    if Pos(S[i], Alfabeto) > 0 then
      Exit(True);
end;

function SoNoAlfabeto(const S, Alfabeto: string): Boolean;
var
  i: Integer;
begin
  Result := True;
  for i := 1 to Length(S) do
    if Pos(S[i], Alfabeto) = 0 then
      Exit(False);
end;

procedure ConferirVies;
var
  Limite, Valor, Indice, Aceitos, Recusados: Integer;
  Conta: array[0..255] of Integer;
  Esperado: Integer;
begin
  for Limite := 1 to 256 do
  begin
    for Valor := 0 to 255 do
      Conta[Valor] := 0;
    Aceitos := 0;
    Recusados := 0;
    for Valor := 0 to 255 do
      if IndiceAceito(Byte(Valor), Limite, Indice) then
      begin
        Verificar((Indice >= 0) and (Indice < Limite), 'indice fora');
        Inc(Conta[Indice]);
        Inc(Aceitos);
      end
      else
      begin
        Verificar(Indice = -1, 'recusa sem -1');
        Inc(Recusados);
      end;
    Esperado := 256 div Limite;
    Verificar(Aceitos = Esperado * Limite, 'aceitos');
    Verificar(Recusados = 256 mod Limite, 'recusados');
    for Valor := 0 to Limite - 1 do
      Verificar(Conta[Valor] = Esperado, 'vies ' + IntToStr(Limite));
  end;
end;

procedure ConferirVies16(Limite: Integer);
var
  Valor, Indice, Aceitos, Esperado: Integer;
  Conta: array of Integer;
begin
  SetLength(Conta, Limite);
  Aceitos := 0;
  for Valor := 0 to 65535 do
    if IndiceAceito16(Word(Valor), Limite, Indice) then
    begin
      Verificar((Indice >= 0) and (Indice < Limite), 'indice16 fora');
      Inc(Conta[Indice]);
      Inc(Aceitos);
    end
    else
      Verificar(Indice = -1, 'recusa16 sem -1');
  Esperado := 65536 div Limite;
  Verificar(Aceitos = Esperado * Limite, 'aceitos16');
  Verificar(65536 - Aceitos = 65536 mod Limite, 'recusados16');
  for Valor := 0 to Limite - 1 do
    Verificar(Conta[Valor] = Esperado, 'vies16 ' + IntToStr(Limite));
end;

procedure ConferirLonga(Tamanho: Integer);
var
  S: string;
begin
  S := GerarSenha(Tamanho, [csMaiuscula, csMinuscula, csDigito, csSimbolo], False);
  Verificar(Length(S) = Tamanho, 'tamanho ' + IntToStr(Tamanho));
  Verificar(TemClasse(S, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'), 'maiuscula longa');
  Verificar(TemClasse(S, 'abcdefghijklmnopqrstuvwxyz'), 'minuscula longa');
  Verificar(TemClasse(S, '0123456789'), 'digito longo');
  Verificar(TemClasse(S, '!@#$%^&*()-_=+[]{}:;,.?/'), 'simbolo longo');
end;

var
  S, Hexa, Url: string;
  i: Integer;
  Indice: Integer;
begin
  try
    GerarSenha(0, [csMaiuscula], False);
    EsperaErro('tamanho zero');
  except
    on E: Exception do
      Verificar(Pos('maior que zero', E.Message) > 0, E.Message);
  end;
  try
    GerarSenha(-1, [csDigito], False);
    EsperaErro('tamanho negativo');
  except
    on E: Exception do
      Verificar(Pos('maior que zero', E.Message) > 0, E.Message);
  end;
  try
    GerarSenha(8, [], False);
    EsperaErro('sem classe');
  except
    on E: Exception do
      Verificar(Pos('ao menos', E.Message) > 0, E.Message);
  end;
  try
    GerarSenha(2, [csMaiuscula, csMinuscula, csDigito], False);
    EsperaErro('menor que classes');
  except
    on E: Exception do
      Verificar(Pos('menor que', E.Message) > 0, E.Message);
  end;
  try
    GerarSenha(4097, [csDigito], False);
    EsperaErro('tamanho demais');
  except
    on E: Exception do
      Verificar(Pos('grande demais', E.Message) > 0, E.Message);
  end;
  try
    GerarTokenHex(0);
    EsperaErro('token zero');
  except
    on E: Exception do
      Verificar(Pos('maior que zero', E.Message) > 0, E.Message);
  end;
  try
    GerarTokenBase64Url(-3);
    EsperaErro('token negativo');
  except
    on E: Exception do
      Verificar(Pos('maior que zero', E.Message) > 0, E.Message);
  end;
  try
    GerarTokenHex(1025);
    EsperaErro('token demais');
  except
    on E: Exception do
      Verificar(Pos('grande demais', E.Message) > 0, E.Message);
  end;
  try
    IndiceAceito(0, 0, Indice);
    EsperaErro('limite');
  except
    on E: Exception do
      Verificar(Pos('Limite', E.Message) > 0, E.Message);
  end;

  for i := 1 to 40 do
  begin
    S := GerarSenha(4, [csMaiuscula, csMinuscula, csDigito, csSimbolo], False);
    Verificar(Length(S) = 4, 'tamanho 4');
    Verificar(TemClasse(S, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'), 'maiuscula');
    Verificar(TemClasse(S, 'abcdefghijklmnopqrstuvwxyz'), 'minuscula');
    Verificar(TemClasse(S, '0123456789'), 'digito');
    Verificar(TemClasse(S, '!@#$%^&*()-_=+[]{}:;,.?/'), 'simbolo');
  end;

  S := GerarSenha(80, [csMaiuscula, csMinuscula, csDigito, csSimbolo], True);
  Verificar(Length(S) = 80, 'tamanho 80');
  Verificar(Pos('0', S) = 0, 'zero');
  Verificar(Pos('O', S) = 0, 'O');
  Verificar(Pos('o', S) = 0, 'o');
  Verificar(Pos('1', S) = 0, 'um');
  Verificar(Pos('l', S) = 0, 'l');
  Verificar(Pos('I', S) = 0, 'I');
  Verificar(TemClasse(S, 'ABCDEFGHJKLMNPQRSTUVWXYZ'), 'maiuscula sem ambiguo');
  Verificar(TemClasse(S, 'abcdefghijkmnopqrstuvwxyz'), 'minuscula sem ambiguo');
  Verificar(TemClasse(S, '23456789'), 'digito sem ambiguo');

  S := GerarSenha(24, [csDigito], True);
  Verificar(SoNoAlfabeto(S, '23456789'), 'so digitos sem ambiguo');

  S := GerarSenha(24, [csMaiuscula], False);
  Verificar(SoNoAlfabeto(S, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'), 'so maiusculas');

  Hexa := GerarTokenHex(16);
  Verificar(Length(Hexa) = 32, 'hex tamanho');
  Verificar(SoDigitosHex(Hexa), 'hex alfabeto');

  Url := GerarTokenBase64Url(16);
  Verificar(Length(Url) = (16 * 4 + 2) div 3, 'base64url tamanho');
  Verificar(SoBase64Url(Url), 'base64url alfabeto');
  Verificar(Pos('=', Url) = 0, 'sem padding');
  Verificar(Pos('+', Url) = 0, 'sem mais');
  Verificar(Pos('/', Url) = 0, 'sem barra');

  Verificar(IndiceAceito(249, 10, Indice) and (Indice = 9), '249');
  Verificar(not IndiceAceito(255, 10, Indice), '255 recusado');
  ConferirVies;
  ConferirLonga(300);
  ConferirLonga(4096);
  ConferirVies16(257);
  ConferirVies16(1000);
  ConferirVies16(4096);
  Writeln('OK');
end.
