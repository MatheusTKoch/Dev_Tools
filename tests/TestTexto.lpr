{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestTexto;

uses
  SysUtils, uTexto;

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

function TemAAcute(const S: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 1 to Length(S) do
    if Ord(S[i]) = $E1 then
      Exit(True);
  for i := 1 to Length(S) - 1 do
    if (Ord(S[i]) = $C3) and (Ord(S[i + 1]) = $A1) then
      Exit(True);
end;

procedure EsperaErro(const Acao: string);
begin
  Falhar('deveria falhar: ' + Acao);
end;

function HexDaUuid(const S: string; Posicao: Integer): Char;
begin
  Result := S[Posicao];
end;

var
  i: Integer;
  Ids: array[1..8] of string;
  Distinto: Boolean;
  Compacto, Bonito, S: string;
begin
  Verificar(CodificarUrl('a b') = 'a%20b', 'espaco vira %20');
  Verificar(CodificarUrl(' ') = '%20', 'so espaco');
  Verificar(CodificarUrl('+') = '%2B', 'mais nao e espaco');
  Verificar(CodificarUrl('A-z_~.0') = 'A-z_~.0', 'nao reservados');
  Verificar(CodificarUrl('á') = '%C3%A1', 'utf-8');
  Verificar(DecodificarUrl('%20') = ' ', 'decode %20');
  Verificar(DecodificarUrl('+') = ' ', 'decode mais');
  Verificar(DecodificarUrl('%2B') = '+', 'decode %2B');
  S := DecodificarUrl('%C3%A1');
  Verificar((Length(S) = 2) and (Ord(S[1]) = $C3) and (Ord(S[2]) = $A1),
    'decode utf-8');
  S := DecodificarUrl('%c3%a1');
  Verificar((Length(S) = 2) and (Ord(S[1]) = $C3) and (Ord(S[2]) = $A1),
    'hex minusculo');
  try
    DecodificarUrl('%ZZ');
    EsperaErro('%ZZ');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;
  try
    DecodificarUrl('%A');
    EsperaErro('%A');
  except
    on E: Exception do
      Verificar(Pos('incompleto', E.Message) > 0, E.Message);
  end;
  try
    DecodificarUrl('%FF');
    EsperaErro('%FF');
  except
    on E: Exception do
      Verificar(Pos('UTF-8', E.Message) > 0, E.Message);
  end;
  try
    DecodificarUrl('%C3');
    EsperaErro('%C3');
  except
    on E: Exception do
      Verificar(Pos('UTF-8', E.Message) > 0, E.Message);
  end;
  try
    DecodificarUrl(#$C3#$A1);
    EsperaErro('byte cru');
  except
    on E: Exception do
      Verificar(Pos('Caractere', E.Message) > 0, E.Message);
  end;

  Distinto := False;
  for i := 1 to 8 do
  begin
    Ids[i] := NovoUUID;
    Verificar(Length(Ids[i]) = 36, 'tamanho uuid');
    Verificar((Ids[i][9] = '-') and (Ids[i][14] = '-') and (Ids[i][19] = '-') and
      (Ids[i][24] = '-'), 'hifens');
    Verificar(Ids[i][15] = '4', 'versao 4: ' + Ids[i]);
    Verificar(Pos(Ids[i][20], '89ab') > 0, 'variante: ' + Ids[i]);
    if (i > 1) and (Ids[i] <> Ids[1]) then
      Distinto := True;
  end;
  Verificar(Distinto, 'uuids diferentes');

  Verificar(TextoDeUnix(0, False) = '1970-01-01 00:00:00', 'epoca');
  Verificar(TextoDeUnix(-1, False) = '1969-12-31 23:59:59', 'negativo');
  Verificar(TextoDeUnix(946684800, False) = '2000-01-01 00:00:00', 'ano 2000');
  Verificar(TextoDeUnix(1500, True) = '1970-01-01 00:00:01.500', 'milissegundos');
  Verificar(TextoDeUnix(-1500, True) = '1969-12-31 23:59:58.500', 'ms negativo');
  Verificar(Length(TextoDeUnix(60000000000000000, False)) >= 19, 'limite segundos');
  Verificar(TextoDeUnix(-60000000000000000, False)[1] = '-', 'limite negativo');
  Verificar(Length(TextoDeUnix(High(Int64), True)) >= 19, 'ms no extremo');
  Verificar(Length(TextoDeUnix(Low(Int64), True)) >= 19, 'ms no extremo negativo');
  try
    TextoDeUnix(High(Int64), False);
    EsperaErro('int64 max');
  except
    on E: ERangeError do
      Falhar('ERangeError max');
    on E: Exception do
      Verificar(Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  try
    TextoDeUnix(Low(Int64), False);
    EsperaErro('int64 min');
  except
    on E: ERangeError do
      Falhar('ERangeError min');
    on E: Exception do
      Verificar(Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  try
    TextoDeUnix(60000000000000001, False);
    EsperaErro('logo apos o limite');
  except
    on E: ERangeError do
      Falhar('ERangeError apos');
    on E: Exception do
      Verificar(Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  Verificar(UnixDeTexto('1970-01-01 00:00:00', False) = 0, 'volta epoca');
  Verificar(UnixDeTexto('1970-01-01T00:00:00', False) = 0, 'iso com T');
  Verificar(UnixDeTexto('2000-02-29 00:00:00', False) =
    UnixDeTexto('2000-02-29T00:00:00', False), 'bissexto 2000');
  Verificar(TextoDeUnix(UnixDeTexto('2000-02-29 00:00:00', False), False) =
    '2000-02-29 00:00:00', 'bissexto volta');
  Verificar(UnixDeTexto('1969-12-31 23:59:59', False) = -1, 'volta negativo');
  Verificar(UnixDeTexto('2000-01-01 00:00:00', False) = 946684800, 'volta 2000');
  Verificar(UnixDeTexto('1970-01-01 00:00:01.500', True) = 1500, 'volta ms');
  Verificar(UnixDeTexto('1969-12-31 23:59:58.500', True) = -1500, 'volta ms negativo');
  Verificar(UnixDeTexto('1970-01-01 00:00:01', True) = 1000, 'ms sem fracao');
  try
    UnixDeTexto('1970-01-01 00:00:01.500', False);
    EsperaErro('fracao em segundos');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;
  try
    UnixDeTexto('1900-02-29 00:00:00', False);
    EsperaErro('1900-02-29');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;
  try
    UnixDeTexto('1970-02-31 00:00:00', False);
    EsperaErro('1970-02-31');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;
  try
    UnixDeTexto('1970-04-31 00:00:00', False);
    EsperaErro('1970-04-31');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;

  Compacto := JsonReformatar('{ "a" : 1 }', False);
  Verificar(Pos(#10, Compacto) = 0, 'compacto sem quebra: ' + Compacto);
  Verificar(Pos('"a":1', Compacto) > 0, 'compacto: ' + Compacto);
  Bonito := JsonReformatar('{"a":1}', True);
  Verificar(Pos(#10, Bonito) > 0, 'indentado: ' + Bonito);
  Compacto := JsonReformatar('{"nome":"\u00e1"}', False);
  Verificar(TemAAcute(Compacto), 'escape unicode');
  try
    JsonReformatar('{', False);
    EsperaErro('json incompleto');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;
  try
    JsonReformatar('', False);
    EsperaErro('json vazio');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;
  Writeln('OK');
end.
