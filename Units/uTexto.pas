{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uTexto;

{ URL no RFC 3986: espaço vira %20. Na volta, %20 e '+' viram espaço.
  Data Unix é sempre UTC, nunca o fuso local.
  JSON no Delphi usa System.JSON; no Free Pascal, fpjson. }

interface

  function CodificarUrl(const Texto: string): string;
  function DecodificarUrl(const Texto: string): string;
  function NovoUUID: string;
  function TextoDeUnix(const Valor: Int64; Milissegundos: Boolean): string;
  function UnixDeTexto(const Texto: string; Milissegundos: Boolean): Int64;
  function JsonReformatar(const Texto: string; Indentar: Boolean): string;

implementation

uses
{$IFDEF FPC}
  SysUtils, fpjson, jsonparser;
{$ELSE}
  System.SysUtils, System.JSON;
{$ENDIF}

function BytesUtf8(const Texto: string): TBytes;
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

function TextoUtf8(const Dados: TBytes): string;
begin
{$IFDEF FPC}
  SetLength(Result, Length(Dados));
  if Length(Dados) > 0 then
    Move(Dados[0], Result[1], Length(Dados));
  SetCodePage(RawByteString(Result), CP_UTF8, False);
{$ELSE}
  Result := TEncoding.UTF8.GetString(Dados);
{$ENDIF}
end;

function ReservadoUrl(B: Byte): Boolean;
begin
  Result := ((B >= Ord('A')) and (B <= Ord('Z'))) or
    ((B >= Ord('a')) and (B <= Ord('z'))) or
    ((B >= Ord('0')) and (B <= Ord('9'))) or
    (B = Ord('-')) or (B = Ord('.')) or (B = Ord('_')) or (B = Ord('~'));
end;

function CodificarUrl(const Texto: string): string;
const
  Hex = '0123456789ABCDEF';
var
  Dados: TBytes;
  i: Integer;
  B: Byte;
begin
  Dados := BytesUtf8(Texto);
  Result := '';
  for i := 0 to High(Dados) do
  begin
    B := Dados[i];
    if ReservadoUrl(B) then
      Result := Result + Char(B)
    else
      Result := Result + '%' + Hex[(B shr 4) + 1] + Hex[(B and $0F) + 1];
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
    begin
      if (Dados[i + C] and $C0) <> $80 then
        Exit(False);
    end;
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

function ValorHex(C: Char): Integer;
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

function DecodificarUrl(const Texto: string): string;
var
  Dados: TBytes;
  i, n, H, L: Integer;
begin
  SetLength(Dados, Length(Texto));
  n := 0;
  i := 1;
  while i <= Length(Texto) do
  begin
    if Texto[i] = '+' then
    begin
      Dados[n] := Ord(' ');
      Inc(n);
      Inc(i);
    end
    else if Texto[i] = '%' then
    begin
      if i + 2 > Length(Texto) then
        raise Exception.Create('Percent-encoding incompleto.');
      H := ValorHex(Texto[i + 1]);
      L := ValorHex(Texto[i + 2]);
      if (H < 0) or (L < 0) then
        raise Exception.Create('Percent-encoding inválido.');
      Dados[n] := Byte((H shl 4) or L);
      Inc(n);
      Inc(i, 3);
    end
    else
    begin
      if Ord(Texto[i]) > 127 then
        raise Exception.Create('Caractere inválido na URL.');
      Dados[n] := Byte(Ord(Texto[i]));
      Inc(n);
      Inc(i);
    end;
  end;
  SetLength(Dados, n);
  if not Utf8Valido(Dados) then
    raise Exception.Create('UTF-8 inválido.');
  Result := TextoUtf8(Dados);
end;

function NovoUUID: string;
var
  G: TGUID;
begin
  G := TGUID.NewGuid;
  G.D3 := (G.D3 and $0FFF) or $4000;
  G.D4[0] := (G.D4[0] and $3F) or $80;
  Result := LowerCase(G.ToString);
  if (Result <> '') and (Result[1] = '{') and (Result[Length(Result)] = '}') then
    Result := Copy(Result, 2, Length(Result) - 2);
end;

function DivPiso(const N, D: Int64): Int64;
begin
  Result := N div D;
  if N mod D < 0 then
    Dec(Result);
end;

function ModPiso(const N, D: Int64): Int64;
begin
  Result := N mod D;
  if Result < 0 then
    Inc(Result, D);
end;

procedure CivilDeDias(Z: Int64; out Ano, Mes, Dia: Integer);
var
  Era, Doe, Yoe, Doy, Mp, Y: Int64;
begin
  Z := Z + 719468;
  Era := DivPiso(Z, 146097);
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe div 1460 + Doe div 36524 - Doe div 146096) div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe div 4 - Yoe div 100);
  Mp := (5 * Doy + 2) div 153;
  Dia := Doy - (153 * Mp + 2) div 5 + 1;
  if Mp < 10 then
    Mes := Mp + 3
  else
    Mes := Mp - 9;
  Ano := Y;
  if Mes <= 2 then
    Inc(Ano);
end;

function DiasDeCivil(Ano, Mes, Dia: Integer): Int64;
var
  Y, Era, DiaDoAno, DiaDaEra, MesAjustado: Int64;
begin
  Y := Ano;
  if Mes <= 2 then
    Dec(Y);
  Era := DivPiso(Y, 400);
  Y := Y - Era * 400;
  if Mes > 2 then
    MesAjustado := Mes - 3
  else
    MesAjustado := Mes + 9;
  DiaDoAno := (153 * MesAjustado + 2) div 5 + Dia - 1;
  DiaDaEra := Y * 365 + Y div 4 - Y div 100 + DiaDoAno;
  Result := Era * 146097 + DiaDaEra - 719468;
end;

function Dois(N: Integer): string;
begin
  Result := IntToStr(N);
  if N < 10 then
    Result := '0' + Result;
end;

function Tres(N: Integer): string;
begin
  Result := IntToStr(N);
  while Length(Result) < 3 do
    Result := '0' + Result;
end;

function TextoDeUnix(const Valor: Int64; Milissegundos: Boolean): string;
const
  LimiteSegundos = 60000000000000000;
var
  Seg, Frac, Resto, Dias: Int64;
  Ano, Mes, Dia, Hora, Minuto, Segundo: Integer;
begin
  if Milissegundos then
  begin
    Seg := DivPiso(Valor, 1000);
    Frac := ModPiso(Valor, 1000);
  end
  else
  begin
    Seg := Valor;
    Frac := 0;
  end;
  if (Seg > LimiteSegundos) or (Seg < -LimiteSegundos) then
    raise Exception.Create('Timestamp fora do intervalo de data.');
  Dias := DivPiso(Seg, 86400);
  Resto := ModPiso(Seg, 86400);
  CivilDeDias(Dias, Ano, Mes, Dia);
  Hora := Resto div 3600;
  Minuto := (Resto mod 3600) div 60;
  Segundo := Resto mod 60;
  if Ano < 0 then
  begin
    Result := IntToStr(-Ano);
    if Length(Result) < 4 then
      Result := StringOfChar('0', 4 - Length(Result)) + Result;
    Result := '-' + Result;
  end
  else
  begin
    Result := IntToStr(Ano);
    if Length(Result) < 4 then
      Result := StringOfChar('0', 4 - Length(Result)) + Result;
  end;
  Result := Result + '-' + Dois(Mes) + '-' + Dois(Dia) + ' ' +
    Dois(Hora) + ':' + Dois(Minuto) + ':' + Dois(Segundo);
  if Milissegundos then
    Result := Result + '.' + Tres(Integer(Frac));
end;

function Pedaco(const S: string; Inicio, Tam: Integer): Integer;
var
  i: Integer;
begin
  if (Inicio < 1) or (Inicio + Tam - 1 > Length(S)) then
    raise Exception.Create('Data UTC inválida.');
  Result := 0;
  for i := Inicio to Inicio + Tam - 1 do
  begin
    if (S[i] < '0') or (S[i] > '9') then
      raise Exception.Create('Data UTC inválida.');
    Result := Result * 10 + Ord(S[i]) - Ord('0');
  end;
end;

function UnixDeTexto(const Texto: string; Milissegundos: Boolean): Int64;
var
  S: string;
  Ano, Mes, Dia, Hora, Minuto, Segundo, Frac: Integer;
  Seg: Int64;
begin
  S := Trim(Texto);
  if Milissegundos then
  begin
    if Length(S) = 19 then
      S := S + '.000'
    else if Length(S) <> 23 then
      raise Exception.Create('Data UTC inválida.');
  end
  else if Length(S) <> 19 then
    raise Exception.Create('Data UTC inválida.');

  if (S[5] <> '-') or (S[8] <> '-') or ((S[11] <> ' ') and (S[11] <> 'T')) or
    (S[14] <> ':') or (S[17] <> ':') then
    raise Exception.Create('Data UTC inválida.');
  S[11] := ' ';
  if Milissegundos and (S[20] <> '.') then
    raise Exception.Create('Data UTC inválida.');

  Ano := Pedaco(S, 1, 4);
  Mes := Pedaco(S, 6, 2);
  Dia := Pedaco(S, 9, 2);
  Hora := Pedaco(S, 12, 2);
  Minuto := Pedaco(S, 15, 2);
  Segundo := Pedaco(S, 18, 2);
  if Milissegundos then
    Frac := Pedaco(S, 21, 3)
  else
    Frac := 0;
  if (Mes < 1) or (Mes > 12) or (Dia < 1) or (Dia > 31) or (Hora > 23) or
    (Minuto > 59) or (Segundo > 59) then
    raise Exception.Create('Data UTC inválida.');
  Seg := DiasDeCivil(Ano, Mes, Dia) * 86400 + Int64(Hora) * 3600 +
    Int64(Minuto) * 60 + Segundo;
  if Milissegundos then
    Result := Seg * 1000 + Frac
  else
    Result := Seg;
  if TextoDeUnix(Result, Milissegundos) <> S then
    raise Exception.Create('Data UTC inválida.');
end;

function JsonReformatar(const Texto: string; Indentar: Boolean): string;
var
{$IFDEF FPC}
  V: TJSONData;
{$ELSE}
  V: TJSONValue;
{$ENDIF}
begin
  if Trim(Texto) = '' then
    raise Exception.Create('JSON inválido.');
{$IFDEF FPC}
  try
    V := GetJSON(Texto);
  except
    on E: Exception do
      raise Exception.Create('JSON inválido.');
  end;
  if V = nil then
    raise Exception.Create('JSON inválido.');
  try
    if Indentar then
      Result := V.FormatJSON([], 2)
    else
      Result := V.FormatJSON([foSingleLineArray, foSingleLineObject, foskipWhiteSpace], 0);
  finally
    V.Free;
  end;
{$ELSE}
  try
    V := TJSONObject.ParseJSONValue(Texto);
  except
    on E: Exception do
      raise Exception.Create('JSON inválido.');
  end;
  if V = nil then
    raise Exception.Create('JSON inválido.');
  try
    if Indentar then
      Result := V.Format(2)
    else
      Result := V.ToJSON;
  finally
    V.Free;
  end;
{$ENDIF}
end;

end.
