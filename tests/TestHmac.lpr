{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestHmac;

uses
  SysUtils, uHash;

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

function Repetir(B: Byte; N: Integer): TBytes;
var
  i: Integer;
begin
  Result := nil;
  SetLength(Result, N);
  for i := 0 to N - 1 do
    Result[i] := B;
end;

function Sequencia(Ate: Integer): TBytes;
var
  i: Integer;
begin
  Result := nil;
  SetLength(Result, Ate);
  for i := 1 to Ate do
    Result[i - 1] := Byte(i);
end;

function Texto(const S: string): TBytes;
var
  i: Integer;
begin
  Result := nil;
  SetLength(Result, Length(S));
  for i := 1 to Length(S) do
    Result[i - 1] := Ord(S[i]);
end;

procedure Igual(const Mac: TBytes; const Esperado: string; const Nome: string);
var
  S: string;
  i: Integer;
begin
  S := '';
  for i := 0 to High(Mac) do
    S := S + LowerCase(IntToHex(Mac[i], 2));
  Verificar(S = Esperado, Nome + ' = ' + S);
end;

var
  Mac: TBytes;
begin
  Igual(HmacSha256(Texto('Hi There'), Repetir($0b, 20)),
    'b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7', 'rfc 1');
  Igual(HmacSha256(Texto('what do ya want for nothing?'), Texto('Jefe')),
    '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843', 'rfc 2');
  Igual(HmacSha256(Repetir($dd, 50), Repetir($aa, 20)),
    '773ea91e36800e46854db8ebd09181a72959098b3ef8c122d9635514ced565fe', 'rfc 3');
  Igual(HmacSha256(Repetir($cd, 50), Sequencia(25)),
    '82558a389a443c0ea4cc819899f2083a85f0faa3e578f8077a2e3ff46729665b', 'rfc 4');
  Igual(HmacSha256(Texto('Test Using Larger Than Block-Size Key - Hash Key First'),
    Repetir($aa, 131)),
    '60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54', 'chave longa');
  Igual(HmacSha256(Texto('Test Using Larger Than Block-Size Key and Larger Than One Block-Size Data'),
    Repetir($aa, 131)),
    'c9731f25665706dab8200d9ce68fad2cbac48efc4a5f72292e4eeb81e7d29298', 'rfc 7');
  Igual(HmacSha256(nil, nil),
    'b613679a0814d9ec772f95d778c35fc5ff1697c493715653c6c712144292c5ad', 'vazio');

  Verificar(HmacSha256Texto('Hi There',
    '0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b', True, False) =
    'b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7',
    'chave hex');
  Verificar(HmacSha256Texto('what do ya want for nothing?', 'Jefe', False, True) =
    'W9zBRr9gdU5qBCQmCJV1x1oAPwidJzmDnexYuWTsOEM=', 'saida base64');
  Mac := nil;
  SetLength(Mac, 2);
  Mac[0] := $C3;
  Mac[1] := $A1;
  Igual(HmacSha256(Mac, Texto('chave')),
    'fe8d3071d2dc891497b563b1e9d0c9080f2508fb5e7fe702f52499a8bd0d084f', 'utf-8');
  try
    HmacSha256Texto('a', 'abc', True, False);
    Falhar('hex impar');
  except
    on E: Exception do
      Verificar(Pos('hexadecimal', E.Message) > 0, E.Message);
  end;
  try
    HmacSha256Texto('a', 'zz', True, False);
    Falhar('hex invalido');
  except
    on E: Exception do
      Verificar(Pos('hexadecimal', E.Message) > 0, E.Message);
  end;
  Writeln('OK');
end.
