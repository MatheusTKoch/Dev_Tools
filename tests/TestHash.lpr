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
  Verificar(HashTexto('123456789', 'CRC32') = 'cbf43926', 'crc 123456789');
  Verificar(HashTexto('abc', 'CRC32') = '352441c2', 'crc abc');
  Verificar(HashTexto('', 'MD5') = 'd41d8cd98f00b204e9800998ecf8427e', 'md5 vazio');
  Verificar(HashTexto('abc', 'MD5') = '900150983cd24fb0d6963f7d28e17f72', 'md5 abc');
  Verificar(HashTexto('abc', 'SHA-1') = 'a9993e364706816aba3e25717850c26c9cd0d89d', 'sha1 abc');

  SetLength(Texto, 70000);
  for i := 1 to 70000 do
    Texto[i] := 'A';
  Verificar(HashTexto(Texto, 'CRC32') = 'abc586b8', 'crc 70000 A');
  Verificar(HashTexto(Texto, 'MD5') = '757bf89552ce59b233ab47797fe563e9', 'md5 70000 A');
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
  Verificar(HashArquivo(Vazio, 'MD5') = 'd41d8cd98f00b204e9800998ecf8427e', 'md5 arquivo vazio');
  Verificar(HashArquivo(Letras, 'CRC32') = 'abc586b8', 'crc arquivo em blocos');
  Verificar(HashArquivo(Letras, 'MD5') = MD5Print(MD5File(Letras)),
    'md5 arquivo contra md5.pp');
  Verificar(HashArquivo(Padrao, 'CRC32') = '634f3d0d', 'crc padrao binario');
  Verificar(HashArquivo(Padrao, 'SHA-1') = SHA1Print(SHA1File(Padrao)),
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
