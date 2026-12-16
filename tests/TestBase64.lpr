{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestBase64;

uses
  SysUtils, Classes, uBase64;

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

procedure EsperaErro(const Texto: string; Url: Boolean; const Trecho: string);
var
  Viu: Boolean;
begin
  Viu := False;
  try
    DecodeBase64(Texto, Url);
  except
    on E: Exception do
    begin
      Viu := Pos(Trecho, E.Message) > 0;
      if not Viu then
        Falhar(Trecho + ' nao apareceu em: ' + E.Message);
    end;
  end;
  if not Viu then
    Falhar('deveria falhar: ' + Texto);
end;

function BytesDe(const Valores: array of Byte): TBytes;
var
  i: Integer;
begin
  Result := nil;
  SetLength(Result, Length(Valores));
  for i := 0 to High(Valores) do
    Result[i] := Valores[i];
end;

function Iguais(const A, B: TBytes): Boolean;
var
  i: Integer;
begin
  Result := Length(A) = Length(B);
  if not Result then
    Exit;
  for i := 0 to High(A) do
    if A[i] <> B[i] then
      Exit(False);
end;

procedure Gravar(const Caminho: string; const Dados: TBytes);
var
  Stream: TFileStream;
begin
  ForceDirectories(ExtractFilePath(Caminho));
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    if Length(Dados) > 0 then
      Stream.WriteBuffer(Dados[0], Length(Dados));
  finally
    Stream.Free;
  end;
end;

function Ler(const Caminho: string): TBytes;
var
  Stream: TFileStream;
begin
  Result := nil;
  Stream := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[0], Stream.Size);
  finally
    Stream.Free;
  end;
end;

var
  Dados, Volta: TBytes;
  Codigo, Base, Origem, Destino: string;
  Stream: TFileStream;
  B: Byte;
begin
  Verificar(EncodeBase64('') = '', 'vazio');
  Verificar(DecodeBase64('') = '', 'decode vazio');
  Verificar(EncodeBase64('f') = 'Zg==', 'rfc f');
  Verificar(EncodeBase64('fo') = 'Zm8=', 'rfc fo');
  Verificar(EncodeBase64('foo') = 'Zm9v', 'rfc foo');
  Verificar(EncodeBase64('foob') = 'Zm9vYg==', 'rfc foob');
  Verificar(EncodeBase64('fooba') = 'Zm9vYmE=', 'rfc fooba');
  Verificar(EncodeBase64('foobar') = 'Zm9vYmFy', 'rfc foobar');
  Verificar(EncodeBase64('f', True) = 'Zg', 'url sem igual');
  Verificar(EncodeBase64('fo', True) = 'Zm8', 'url dois sem igual');
  Verificar(EncodeBase64('foo', True) = 'Zm9v', 'url tres');
  Verificar(Pos('=', EncodeBase64('f', True)) = 0, 'url nao grava igual');
  Verificar(DecodeBase64('Zm9vYmFy') = 'foobar', 'rfc volta');
  Verificar(DecodeBase64('Zm8') = 'fo', 'sem padding');
  Verificar(DecodeBase64('Zm8=') = 'fo', 'com padding');
  Verificar(DecodeBase64('Zg') = 'f', 'um byte sem padding');
  Verificar(DecodeBase64('Zm9v'#13#10'YmFy') = 'foobar', 'ignora quebra');

  Dados := BytesDe([251, 239, 255, 0, 16, 255]);
  Codigo := EncodeBytesBase64(Dados, False);
  Verificar(Codigo = '++//ABD/', 'alfabeto padrao');
  Verificar(EncodeBytesBase64(Dados, True) = '--__ABD_', 'alfabeto url');
  Verificar(Pos('+', Codigo) > 0, 'tem mais');
  Verificar(Pos('/', Codigo) > 0, 'tem barra');
  Verificar(Iguais(DecodeBytesBase64(Codigo, False), Dados), 'volta padrao');
  Verificar(Iguais(DecodeBytesBase64('--__ABD_', True), Dados), 'volta url');
  Codigo := EncodeBytesBase64(BytesDe([251]), True);
  while (Codigo <> '') and (Codigo[Length(Codigo)] = '=') do
    SetLength(Codigo, Length(Codigo) - 1);
  Verificar(Iguais(DecodeBytesBase64(Codigo, True), BytesDe([251])),
    'url sem padding');

  EsperaErro('A', False, 'inv');
  EsperaErro('Zg=', False, 'inv');
  EsperaErro('!!!!', False, 'inv');
  EsperaErro('+', True, 'inv');
  EsperaErro('-', False, 'inv');
  EsperaErro('====', False, 'inv');

  Base := IncludeTrailingPathDelimiter(GetTempDir) + 'devtools-b64-test';
  ForceDirectories(Base);
  Origem := IncludeTrailingPathDelimiter(Base) + 'origem.bin';
  Destino := IncludeTrailingPathDelimiter(Base) + 'volta.bin';
  Dados := BytesDe([0, 1, 255, 10, 251, 239, 255]);
  Gravar(Origem, Dados);
  Codigo := EncodeArquivoBase64(Origem, True);
  Verificar(Pos('+', Codigo) = 0, 'arquivo url sem mais');
  Verificar(Pos('/', Codigo) = 0, 'arquivo url sem barra');
  Verificar(Pos('=', Codigo) = 0, 'arquivo url sem igual');
  GravarArquivoBase64(Codigo, Destino, True);
  Volta := Ler(Destino);
  Verificar(Iguais(Volta, Dados), 'arquivo ida e volta');
  DeleteFile(Origem);
  DeleteFile(Destino);
  Origem := IncludeTrailingPathDelimiter(Base) + 'grande.bin';
  Stream := TFileStream.Create(Origem, fmCreate);
  try
    Stream.Seek(Int64(32) * 1024 * 1024, soBeginning);
    B := 0;
    Stream.WriteBuffer(B, 1);
  finally
    Stream.Free;
  end;
  try
    EncodeArquivoBase64(Origem, False);
    Falhar('arquivo grande deveria falhar');
  except
    on E: Exception do
      Verificar(Pos('grande', E.Message) > 0, 'mensagem de tamanho: ' + E.Message);
  end;
  DeleteFile(Origem);
  RemoveDir(Base);
  Writeln('OK');
end.
