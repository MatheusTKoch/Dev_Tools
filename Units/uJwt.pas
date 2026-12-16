{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uJwt;

{ Mostra cabeçalho e payload de um JWT. A assinatura não é verificada. }

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

type
  TCampoTempo = record
    Presente: Boolean;
    Valor: Int64;
    TextoUtc: string;
  end;

  TJwtLido = record
    Alg: string;
    Typ: string;
    Cabecalho: string;
    Payload: string;
    Exp: TCampoTempo;
    Iat: TCampoTempo;
    Nbf: TCampoTempo;
    Expirado: Boolean;
    AssinaturaVazia: Boolean;
  end;

  function AgoraUnixUtc: Int64;
  function LerJwt(const Token: string; AgoraUnix: Int64): TJwtLido;

implementation

uses
{$IFDEF FPC}
  DateUtils, fpjson, jsonparser, uBase64, uTexto;
{$ELSE}
  System.DateUtils, System.JSON, uBase64, uTexto;
{$ENDIF}

function AgoraUnixUtc: Int64;
begin
  Result := DateTimeToUnix(LocalTimeToUniversal(Now));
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

function Separar(const S: string): TArray<string>;
var
  i, n, Inicio: Integer;
begin
  Result := nil;
  n := 1;
  for i := 1 to Length(S) do
    if S[i] = '.' then
      Inc(n);
  SetLength(Result, n);
  n := 0;
  Inicio := 1;
  for i := 1 to Length(S) do
    if S[i] = '.' then
    begin
      Result[n] := Copy(S, Inicio, i - Inicio);
      Inc(n);
      Inicio := i + 1;
    end;
  Result[n] := Copy(S, Inicio, MaxInt);
end;

function Preparar(const Token: string): string;
begin
  Result := Trim(Token);
  if (Length(Result) >= 7) and (CompareText(Copy(Result, 1, 7), 'Bearer ') = 0) then
    Result := Trim(Copy(Result, 8, MaxInt))
  else if (Length(Result) >= 7) and (CompareText(Copy(Result, 1, 6), 'Bearer') = 0) and
    (Result[7] = #9) then
    Result := Trim(Copy(Result, 8, MaxInt));
  if Result = '' then
    raise Exception.Create('JWT vazio.');
end;

function TextoBase64Url(const Parte, Rotulo: string): string;
var
  Dados: TBytes;
begin
  if Parte = '' then
    raise Exception.Create(Rotulo + ' vazio.');
  try
    Dados := DecodeBytesBase64(Parte, True);
  except
    on E: Exception do
      raise Exception.Create(Rotulo + ': ' + E.Message);
  end;
  if not Utf8Valido(Dados) then
    raise Exception.Create(Rotulo + ' não é UTF-8 válido.');
  Result := TextoUtf8(Dados);
end;

function InteiroDe(const S: string; out Valor: Int64): Boolean;
var
  i, Ini, D: Integer;
  Neg: Boolean;
  U: UInt64;
begin
  Result := False;
  if S = '' then
    Exit;
  Neg := S[1] = '-';
  if Neg then
    Ini := 2
  else
    Ini := 1;
  if Ini > Length(S) then
    Exit;
  U := 0;
  for i := Ini to Length(S) do
  begin
    if (S[i] < '0') or (S[i] > '9') then
      Exit;
    D := Ord(S[i]) - Ord('0');
    if U > (High(UInt64) div 10) then
      Exit;
    if (U = High(UInt64) div 10) and (D > Integer(High(UInt64) mod 10)) then
      Exit;
    U := U * 10 + UInt64(D);
  end;
  if Neg then
  begin
    if U > UInt64(High(Int64)) + 1 then
      Exit;
    if U = UInt64(High(Int64)) + 1 then
      Valor := Low(Int64)
    else
      Valor := -Int64(U);
  end
  else
  begin
    if U > UInt64(High(Int64)) then
      Exit;
    Valor := Int64(U);
  end;
  Result := True;
end;

{$IFDEF FPC}
function ObjetoJson(const Texto, Rotulo: string): TJSONObject;
var
  V: TJSONData;
begin
  V := nil;
  try
    V := GetJSON(Texto);
  except
    on E: Exception do
      raise Exception.Create(Rotulo + ' não é JSON válido.');
  end;
  if V = nil then
    raise Exception.Create(Rotulo + ' não é JSON válido.');
  if not (V is TJSONObject) then
  begin
    V.Free;
    raise Exception.Create(Rotulo + ' não é um objeto JSON.');
  end;
  Result := TJSONObject(V);
end;

function Achar(O: TJSONObject; const Nome: string): TJSONData;
begin
  Result := O.Find(Nome);
end;

function EhTexto(D: TJSONData): Boolean;
begin
  Result := D is TJSONString;
end;

function EhNumero(D: TJSONData): Boolean;
begin
  Result := D is TJSONNumber;
end;

function TextoDoNo(D: TJSONData): string;
begin
  Result := D.AsString;
end;
{$ELSE}
function ObjetoJson(const Texto, Rotulo: string): TJSONObject;
var
  V: TJSONValue;
begin
  V := nil;
  try
    V := TJSONObject.ParseJSONValue(Texto);
  except
    on E: Exception do
      raise Exception.Create(Rotulo + ' não é JSON válido.');
  end;
  if V = nil then
    raise Exception.Create(Rotulo + ' não é JSON válido.');
  if not (V is TJSONObject) then
  begin
    V.Free;
    raise Exception.Create(Rotulo + ' não é um objeto JSON.');
  end;
  Result := TJSONObject(V);
end;

function Achar(O: TJSONObject; const Nome: string): TJSONValue;
begin
  Result := O.GetValue(Nome);
end;

function EhTexto(D: TJSONValue): Boolean;
begin
  Result := D is TJSONString;
end;

function EhNumero(D: TJSONValue): Boolean;
begin
  Result := D is TJSONNumber;
end;

function TextoDoNo(D: TJSONValue): string;
begin
  if D is TJSONString then
    Result := TJSONString(D).Value
  else
    Result := D.ToString;
end;
{$ENDIF}

function CampoTexto(O: TJSONObject; const Nome: string; Obrigatorio: Boolean): string;
var
  D: {$IFDEF FPC}TJSONData{$ELSE}TJSONValue{$ENDIF};
begin
  D := Achar(O, Nome);
  if D = nil then
  begin
    if Obrigatorio then
      raise Exception.Create('O cabeçalho não tem ' + Nome + '.');
    Exit('');
  end;
  if not EhTexto(D) then
    raise Exception.Create('O campo ' + Nome + ' não é texto.');
  Result := TextoDoNo(D);
end;

procedure LerTempo(O: TJSONObject; const Nome: string; out Campo: TCampoTempo);
var
  D: {$IFDEF FPC}TJSONData{$ELSE}TJSONValue{$ENDIF};
  N: Int64;
begin
  Campo.Presente := False;
  Campo.Valor := 0;
  Campo.TextoUtc := '';
  D := Achar(O, Nome);
  if D = nil then
    Exit;
  if not EhNumero(D) then
    raise Exception.Create('O campo ' + Nome + ' não é um número.');
  if not InteiroDe(TextoDoNo(D), N) then
    raise Exception.Create('O campo ' + Nome + ' não é um inteiro.');
  Campo.Presente := True;
  Campo.Valor := N;
  try
    Campo.TextoUtc := TextoDeUnix(N, False);
  except
    on E: ERangeError do
      raise Exception.Create('O campo ' + Nome + ' está fora do intervalo de data.');
    on E: Exception do
      if Pos('intervalo de data', E.Message) > 0 then
        raise Exception.Create('O campo ' + Nome + ' está fora do intervalo de data.')
      else
        raise;
  end;
end;

function LerJwt(const Token: string; AgoraUnix: Int64): TJwtLido;
var
  S, Cab, Pay: string;
  Partes: TArray<string>;
  CabObj, PayObj: TJSONObject;
begin
  Result.Alg := '';
  Result.Typ := '';
  Result.Cabecalho := '';
  Result.Payload := '';
  Result.Exp.Presente := False;
  Result.Exp.Valor := 0;
  Result.Exp.TextoUtc := '';
  Result.Iat := Result.Exp;
  Result.Nbf := Result.Exp;
  Result.Expirado := False;
  Result.AssinaturaVazia := False;

  S := Preparar(Token);
  Partes := Separar(S);
  if Length(Partes) = 5 then
    raise Exception.Create('Token JWE (5 partes) não é um JWT.');
  if Length(Partes) <> 3 then
    raise Exception.Create('O JWT deve ter 3 partes.');

  Cab := TextoBase64Url(Partes[0], 'O cabeçalho');
  Pay := TextoBase64Url(Partes[1], 'O payload');
  CabObj := ObjetoJson(Cab, 'O cabeçalho');
  try
    PayObj := ObjetoJson(Pay, 'O payload');
    try
      Result.Alg := CampoTexto(CabObj, 'alg', True);
      Result.Typ := CampoTexto(CabObj, 'typ', False);
      LerTempo(PayObj, 'exp', Result.Exp);
      LerTempo(PayObj, 'iat', Result.Iat);
      LerTempo(PayObj, 'nbf', Result.Nbf);
    finally
      PayObj.Free;
    end;
  finally
    CabObj.Free;
  end;

  Result.AssinaturaVazia := Partes[2] = '';
  if Result.AssinaturaVazia and (CompareText(Result.Alg, 'none') <> 0) then
    raise Exception.Create('JWT sem assinatura.');
  if Result.Exp.Presente then
    Result.Expirado := AgoraUnix >= Result.Exp.Valor;
  Result.Cabecalho := JsonReformatar(Cab, True);
  Result.Payload := JsonReformatar(Pay, True);
end;

end.
