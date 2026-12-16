{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestHash;

{ Verificacao dos hashes no Free Pascal. SHA-2 fica no System.Hash do Delphi. }

uses
  SysUtils, Classes, uHash, md5, sha1;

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

procedure Gravar(const Caminho: string; const Dados: array of Byte);
var
  Stream: TFileStream;
  i: Integer;
  Buffer: array of Byte;
begin
  ForceDirectories(ExtractFilePath(Caminho));
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    if Length(Dados) > 0 then
    begin
      SetLength(Buffer, Length(Dados));
      for i := 0 to High(Dados) do
        Buffer[i] := Dados[i];
      Stream.WriteBuffer(Buffer[0], Length(Buffer));
    end;
  finally
    Stream.Free;
  end;
end;

procedure GravarRepetido(const Caminho: string; Valor: Byte; Quantidade: Integer);
var
  Stream: TFileStream;
  Buffer: array[0..4095] of Byte;
  Restante, N, i: Integer;
begin
  ForceDirectories(ExtractFilePath(Caminho));
  for i := 0 to High(Buffer) do
    Buffer[i] := Valor;
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    Restante := Quantidade;
    while Restante > 0 do
    begin
      if Restante > SizeOf(Buffer) then
        N := SizeOf(Buffer)
      else
        N := Restante;
      Stream.WriteBuffer(Buffer, N);
      Dec(Restante, N);
    end;
  finally
    Stream.Free;
  end;
end;

procedure GravarPadrao(const Caminho: string; Quantidade: Integer);
var
  Stream: TFileStream;
  i: Integer;
  B: Byte;
begin
  ForceDirectories(ExtractFilePath(Caminho));
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    for i := 0 to Quantidade - 1 do
    begin
      B := Byte(i mod 256);
      Stream.WriteBuffer(B, 1);
    end;
  finally
    Stream.Free;
  end;
end;

procedure TesteVetores;
var
  Texto: string;
  i: Integer;
begin
  Verificar(HashTexto('', 'CRC32') = '00000000', 'crc vazio');
  Verificar(HashTexto('123456789', 'CRC32') = 'CBF43926', 'crc 123456789');
  Verificar(HashTexto('abc', 'CRC32') = '352441C2', 'crc abc');
  Verificar(HashTexto('', 'MD5') = 'D41D8CD98F00B204E9800998ECF8427E', 'md5 vazio');
  Verificar(HashTexto('abc', 'MD5') = '900150983CD24FB0D6963F7D28E17F72', 'md5 abc');
  Verificar(HashTexto('abc', 'SHA-1') = 'A9993E364706816ABA3E25717850C26C9CD0D89D', 'sha1 abc');

  SetLength(Texto, 70000);
  for i := 1 to 70000 do
    Texto[i] := 'A';
  Verificar(HashTexto(Texto, 'CRC32') = 'ABC586B8', 'crc 70000 A');
  Verificar(HashTexto(Texto, 'MD5') = '757BF89552CE59B233AB47797FE563E9', 'md5 70000 A');
  Writeln('vetores ok');
end;

procedure TesteArquivo;
var
  Base, Vazio, Letras, Padrao: string;
begin
  Base := IncludeTrailingPathDelimiter(GetTempDir) + 'devtools-hash-test';
  ForceDirectories(Base);
  Vazio := IncludeTrailingPathDelimiter(Base) + 'vazio.bin';
  Letras := IncludeTrailingPathDelimiter(Base) + 'letras.bin';
  Padrao := IncludeTrailingPathDelimiter(Base) + 'padrao.bin';
  Gravar(Vazio, []);
  GravarRepetido(Letras, Ord('A'), 70000);
  GravarPadrao(Padrao, 70000);

  Verificar(HashArquivo(Vazio, 'CRC32') = '00000000', 'crc arquivo vazio');
  Verificar(HashArquivo(Vazio, 'MD5') = 'D41D8CD98F00B204E9800998ECF8427E', 'md5 arquivo vazio');
  Verificar(HashArquivo(Letras, 'CRC32') = 'ABC586B8', 'crc arquivo em blocos');
  Verificar(HashArquivo(Letras, 'MD5') = UpperCase(MD5Print(MD5File(Letras))),
    'md5 arquivo contra md5.pp');
  Verificar(HashArquivo(Padrao, 'CRC32') = '634F3D0D', 'crc padrao binario');
  Verificar(HashArquivo(Padrao, 'SHA-1') = UpperCase(SHA1Print(SHA1File(Padrao))),
    'sha1 arquivo contra sha1.pp');
  Verificar(HashArquivo(Letras, 'SHA-1') = HashTexto(StringOfChar('A', 70000), 'SHA-1'),
    'sha1 arquivo igual ao texto');

  try
    HashArquivo(IncludeTrailingPathDelimiter(Base) + 'nao-existe.bin', 'MD5');
    Falhar('arquivo inexistente deveria falhar');
  except
    on E: Exception do
      Verificar(Pos('existe', E.Message) > 0, 'mensagem de arquivo: ' + E.Message);
  end;

  try
    HashTexto('abc', 'FOO');
    Falhar('algoritmo invalido deveria falhar');
  except
    on E: Exception do
      Verificar(Pos('suportado', E.Message) > 0, 'mensagem de algoritmo: ' + E.Message);
  end;

  DeleteFile(Vazio);
  DeleteFile(Letras);
  DeleteFile(Padrao);
  RemoveDir(Base);
  Writeln('arquivo ok');
end;

begin
  TesteVetores;
  TesteArquivo;
  Writeln('OK');
end.
