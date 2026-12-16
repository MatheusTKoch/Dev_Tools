{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestJwt;

uses
  SysUtils, uBase64, uTexto, uJwt;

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

function Parte(const Json: RawByteString): string;
var
  B: TBytes;
  i: Integer;
begin
  SetLength(B, Length(Json));
  for i := 1 to Length(Json) do
    B[i - 1] := Ord(Json[i]);
  Result := EncodeBytesBase64(B, True);
end;

function TokenDe(const Cab, Pay, Ass: string): string;
begin
  Result := Cab + '.' + Pay + '.' + Ass;
end;

function TemATil(const S: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 1 to Length(S) do
    if Ord(S[i]) = $E3 then
      Exit(True)
    else if (i < Length(S)) and (Ord(S[i]) = $C3) and (Ord(S[i + 1]) = $A3) then
      Exit(True);
end;

var
  Amostra, Cab, Pay, ComPad: string;
  J: TJwtLido;
  Dados: TBytes;
begin
  Amostra := 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.' +
    'eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.' +
    'SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';
  J := LerJwt('  ' + Amostra + #10, 1516239022);
  Verificar(J.Alg = 'HS256', 'alg');
  Verificar(J.Typ = 'JWT', 'typ');
  Verificar(Pos('HS256', J.Cabecalho) > 0, 'cab');
  Verificar(Pos(#10, J.Cabecalho) > 0, 'indent cab');
  Verificar(Pos('John Doe', J.Payload) > 0, 'nome');
  Verificar(Pos(#10, J.Payload) > 0, 'indent pay');
  Verificar(J.Iat.Presente, 'iat presente');
  Verificar(J.Iat.Valor = 1516239022, 'iat valor');
  Verificar(J.Iat.TextoUtc = '2018-01-18 01:30:22', 'iat data');
  Verificar(J.Iat.TextoUtc = TextoDeUnix(1516239022, False), 'iat utexto');
  Verificar(not J.Exp.Presente, 'sem exp');
  Verificar(not J.Nbf.Presente, 'sem nbf');
  Verificar(not J.Expirado, 'sem expiracao');
  Verificar(not J.AssinaturaVazia, 'tem assinatura');

  J := LerJwt('Bearer ' + Amostra, 1);
  Verificar(J.Alg = 'HS256', 'bearer');
  J := LerJwt(#9 + 'bearer' + #9 + Amostra + '  ', 1);
  Verificar(J.Typ = 'JWT', 'bearer tab');

  Cab := Parte('{"alg":"none","typ":"JWT"}');
  Verificar(Length(Cab) mod 4 <> 0, 'falta padding');
  Pay := Parte('{"sub":"a"}');
  J := LerJwt(TokenDe(Cab, Pay, ''), 1);
  Verificar(J.Alg = 'none', 'alg none');
  Verificar(J.AssinaturaVazia, 'assinatura vazia');
  Verificar(J.Typ = 'JWT', 'typ none');
  ComPad := Cab;
  while Length(ComPad) mod 4 <> 0 do
    ComPad := ComPad + '=';
  J := LerJwt(TokenDe(ComPad, Pay, ''), 1);
  Verificar(J.Alg = 'none', 'com padding');

  try
    LerJwt(TokenDe(Cab + '+', Pay, ''), 1);
    Falhar('base64 ruim');
  except
    on E: Exception do
      Verificar(Pos('Base64', E.Message) > 0, E.Message);
  end;

  try
    LerJwt(Cab + '.' + Pay, 1);
    Falhar('duas partes');
  except
    on E: Exception do
      Verificar(Pos('3 partes', E.Message) > 0, E.Message);
  end;

  try
    LerJwt('a.b.c.d', 1);
    Falhar('quatro partes');
  except
    on E: Exception do
      Verificar(Pos('3 partes', E.Message) > 0, E.Message);
  end;

  try
    LerJwt('a.b.c.d.e', 1);
    Falhar('jwe');
  except
    on E: Exception do
      Verificar(Pos('JWE', E.Message) > 0, E.Message);
  end;

  try
    LerJwt(TokenDe(Cab, Parte('nao-json'), 'x'), 1);
    Falhar('payload');
  except
    on E: Exception do
      Verificar(Pos('JSON', E.Message) > 0, E.Message);
  end;

  Pay := Parte('{"exp":9999999999,"iat":1516239022,"nbf":1516230000}');
  Cab := Parte('{"alg":"HS256","typ":"JWT"}');
  J := LerJwt(TokenDe(Cab, Pay, 'assinatura'), 9999999999);
  Verificar(J.Exp.Valor = 9999999999, 'exp grande');
  Verificar(J.Exp.TextoUtc = '2286-11-20 17:46:39', 'exp data');
  Verificar(J.Exp.TextoUtc = TextoDeUnix(9999999999, False), 'exp utexto');
  Verificar(J.Expirado, 'expirado no instante');
  Verificar(J.Nbf.TextoUtc = TextoDeUnix(1516230000, False), 'nbf');
  J := LerJwt(TokenDe(Cab, Pay, 'assinatura'), 9999999998);
  Verificar(not J.Expirado, 'ainda valido');

  SetLength(Dados, 14);
  Dados[0] := Ord('{'); Dados[1] := Ord('"'); Dados[2] := Ord('n');
  Dados[3] := Ord('o'); Dados[4] := Ord('m'); Dados[5] := Ord('e');
  Dados[6] := Ord('"'); Dados[7] := Ord(':'); Dados[8] := Ord('"');
  Dados[9] := $C3; Dados[10] := $A3;
  Dados[11] := Ord('"'); Dados[12] := Ord('}'); Dados[13] := 0;
  SetLength(Dados, 13);
  Pay := EncodeBytesBase64(Dados, True);
  J := LerJwt(TokenDe(Cab, Pay, 'x'), 1);
  Verificar(TemATil(J.Payload), 'utf8');

  try
    LerJwt('   ', 1);
    Falhar('vazio');
  except
    on E: Exception do
      Verificar(Pos('vazio', E.Message) > 0, E.Message);
  end;

  try
    LerJwt(TokenDe(Parte('{"typ":"JWT"}'), Parte('{"sub":"a"}'), 'x'), 1);
    Falhar('sem alg');
  except
    on E: Exception do
      Verificar(Pos('alg', E.Message) > 0, E.Message);
  end;

  try
    LerJwt(TokenDe(Parte('{"alg":"HS256"}'), Parte('{"sub":"a"}'), ''), 1);
    Falhar('sem assinatura');
  except
    on E: Exception do
      Verificar(Pos('assinatura', E.Message) > 0, E.Message);
  end;

  Cab := Parte('{"alg":"HS256"}');
  try
    LerJwt(TokenDe(Cab, Parte('{"exp":9223372036854775807}'), 'x'), 1);
    Falhar('exp max');
  except
    on E: ERangeError do
      Falhar('ERangeError exp');
    on E: Exception do
      Verificar(Pos('exp', E.Message) * Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  try
    LerJwt(TokenDe(Cab, Parte('{"exp":-9223372036854775808}'), 'x'), 1);
    Falhar('exp min');
  except
    on E: ERangeError do
      Falhar('ERangeError exp min');
    on E: Exception do
      Verificar(Pos('exp', E.Message) * Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  try
    LerJwt(TokenDe(Cab, Parte('{"iat":9223372036854775807}'), 'x'), 1);
    Falhar('iat max');
  except
    on E: ERangeError do
      Falhar('ERangeError iat');
    on E: Exception do
      Verificar(Pos('iat', E.Message) * Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  try
    LerJwt(TokenDe(Cab, Parte('{"nbf":-9223372036854775808}'), 'x'), 1);
    Falhar('nbf min');
  except
    on E: ERangeError do
      Falhar('ERangeError nbf');
    on E: Exception do
      Verificar(Pos('nbf', E.Message) * Pos('fora do intervalo', E.Message) > 0, E.Message);
  end;
  J := LerJwt(TokenDe(Cab, Parte('{"exp":60000000000000000}'), 'x'), 1);
  Verificar(J.Exp.Presente, 'exp no limite');
  Verificar(J.Exp.TextoUtc = TextoDeUnix(60000000000000000, False), 'exp limite data');
  Verificar(not J.Expirado, 'exp limite ainda valido');

  Writeln('OK');
end.
