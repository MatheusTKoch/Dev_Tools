{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestExtrair;

uses
  SysUtils, Classes, Zipper, uCompressao;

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

procedure EsperaInseguro(const Nome: string);
var
  Viu: Boolean;
begin
  Viu := False;
  try
    CaminhoSeguroNoZip(Nome);
  except
    on E: Exception do
    begin
      Viu := Pos('inseguro', E.Message) > 0;
      if not Viu then
        Falhar('mensagem: ' + E.Message);
    end;
  end;
  if not Viu then
    Falhar('deveria recusar: ' + Nome);
end;

procedure Gravar(const Caminho, Texto: string);
var
  Stream: TFileStream;
begin
  ForceDirectories(ExtractFilePath(Caminho));
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    if Texto <> '' then
      Stream.WriteBuffer(Texto[1], Length(Texto));
  finally
    Stream.Free;
  end;
end;

function Ler(const Caminho: string): string;
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure ZipCom(const ZipPath, Disco, NomeNoZip: string);
var
  Zip: TZipper;
begin
  Zip := TZipper.Create;
  try
    Zip.FileName := ZipPath;
    Zip.Entries.AddFileEntry(Disco, NomeNoZip);
    Zip.ZipAllFiles;
  finally
    Zip.Free;
  end;
end;

procedure ZipDois(const ZipPath, Disco, NomeA, NomeB: string);
var
  Zip: TZipper;
begin
  Zip := TZipper.Create;
  try
    Zip.FileName := ZipPath;
    Zip.Entries.AddFileEntry(Disco, NomeA);
    Zip.Entries.AddFileEntry(Disco, NomeB);
    Zip.ZipAllFiles;
  finally
    Zip.Free;
  end;
end;

var
  Base, Origem, ZipBom, ZipMau, Destino, Fora: string;
  Qtd: Integer;
begin
  Verificar(CaminhoSeguroNoZip('foo/bar.txt') = 'foo/bar.txt', 'relativo');
  Verificar(CaminhoSeguroNoZip('foo\bar.txt') = 'foo/bar.txt', 'barra invertida');
  Verificar(CaminhoSeguroNoZip('./foo/bar.txt') = 'foo/bar.txt', 'ponto');
  Verificar(CaminhoSeguroNoZip('foo//bar.txt') = 'foo/bar.txt', 'barra dupla');
  Verificar(CaminhoSeguroNoZip('foo/bar/') = 'foo/bar/', 'diretorio');
  EsperaInseguro('../x');
  EsperaInseguro('foo/../../x');
  EsperaInseguro('foo/../bar');
  EsperaInseguro('/etc/passwd');
  EsperaInseguro('\windows\system');
  EsperaInseguro('C:/x');
  EsperaInseguro('C:x');
  EsperaInseguro('c:x');
  EsperaInseguro('');
  EsperaInseguro('foo/..');
  EsperaInseguro('.');
  EsperaInseguro('.. ');
  EsperaInseguro('foo/.. /x');
  EsperaInseguro('.../x');
  EsperaInseguro('NUL');
  EsperaInseguro('foo/NUL');
  EsperaInseguro('nul.txt');
  EsperaInseguro('CON');
  EsperaInseguro('prn.txt');
  EsperaInseguro('AUX');
  EsperaInseguro('COM1');
  EsperaInseguro('com9.txt');
  EsperaInseguro('LPT1');
  EsperaInseguro('lpt9.dat');
  Verificar(CaminhoSeguroNoZip('foo.../x') = 'foo/x', 'pontos finais');
  Verificar(CaminhoSeguroNoZip('a..b/c') = 'a..b/c', 'pontos no meio');
  Verificar(CaminhoSeguroNoZip('COM10/x') = 'COM10/x', 'com10 nao e dispositivo');
  Verificar(CaminhoSeguroNoZip('nota.txt') = 'nota.txt', 'nome comum');

  Base := IncludeTrailingPathDelimiter(GetTempDir) + 'devtools-extrair-test';
  ForceDirectories(Base);
  Origem := IncludeTrailingPathDelimiter(Base) + 'ok.txt';
  Gravar(Origem, 'ola');
  ZipBom := IncludeTrailingPathDelimiter(Base) + 'bom.zip';
  Destino := IncludeTrailingPathDelimiter(Base) + 'saida';
  ForceDirectories(Destino);
  ZipCom(ZipBom, Origem, 'sub/ok.txt');
  Qtd := ExtrairZip(ZipBom, Destino, False);
  Verificar(Qtd = 1, 'um arquivo');
  Verificar(Ler(IncludeTrailingPathDelimiter(Destino) + 'sub' + PathDelim + 'ok.txt') = 'ola',
    'conteudo');

  Gravar(Origem, 'novo');
  ZipCom(ZipBom, Origem, 'sub/ok.txt');
  try
    ExtrairZip(ZipBom, Destino, False);
    Falhar('deveria recusar sobrescrever');
  except
    on E: Exception do
      Verificar(Pos('existe', E.Message) > 0, E.Message);
  end;
  Verificar(Ler(IncludeTrailingPathDelimiter(Destino) + 'sub' + PathDelim + 'ok.txt') = 'ola',
    'original permanece');
  Qtd := ExtrairZip(ZipBom, Destino, True);
  Verificar(Qtd = 1, 'substituiu');
  Verificar(Ler(IncludeTrailingPathDelimiter(Destino) + 'sub' + PathDelim + 'ok.txt') = 'novo',
    'conteudo novo');

  ZipMau := IncludeTrailingPathDelimiter(Base) + 'mau.zip';
  Fora := IncludeTrailingPathDelimiter(Base) + 'fora.txt';
  DeleteFile(Fora);
  ZipCom(ZipMau, Origem, '../fora.txt');
  try
    ExtrairZip(ZipMau, Destino, True);
    Falhar('zip-slip deveria falhar');
  except
    on E: Exception do
      Verificar(Pos('inseguro', E.Message) > 0, E.Message);
  end;
  Verificar(not FileExists(Fora), 'nao escapou da pasta');

  GarantirCaminhoNoDestino(Destino,
    IncludeTrailingPathDelimiter(Destino) + 'sub' + PathDelim + 'a.txt');
  try
    GarantirCaminhoNoDestino(Destino, IncludeTrailingPathDelimiter(Base) + 'fora.txt');
    Falhar('prefixo deveria falhar');
  except
    on E: Exception do
      Verificar(Pos('inseguro', E.Message) > 0, 'prefixo: ' + E.Message);
  end;
  ForceDirectories(IncludeTrailingPathDelimiter(Base) + 'foo');
  ForceDirectories(IncludeTrailingPathDelimiter(Base) + 'foo2');
  try
    GarantirCaminhoNoDestino(IncludeTrailingPathDelimiter(Base) + 'foo',
      IncludeTrailingPathDelimiter(Base) + 'foo2' + PathDelim + 'a.txt');
    Falhar('prefixo foo2 deveria falhar');
  except
    on E: Exception do
      Verificar(Pos('inseguro', E.Message) > 0, 'prefixo foo2: ' + E.Message);
  end;

  ZipDois(ZipMau, Origem, 'A.txt', 'a.txt');
  try
    ExtrairZip(ZipMau, Destino, True);
    Falhar('nomes com caixa diferente deveriam falhar');
  except
    on E: Exception do
      Verificar(Pos('inseguro', E.Message) > 0, 'caixa: ' + E.Message);
  end;
  Verificar(not FileExists(IncludeTrailingPathDelimiter(Destino) + 'A.txt'),
    'nao gravou A.txt');
  Verificar(not FileExists(IncludeTrailingPathDelimiter(Destino) + 'a.txt'),
    'nao gravou a.txt');

  DeleteFile(Origem);
  DeleteFile(ZipBom);
  DeleteFile(ZipMau);
  DeleteFile(IncludeTrailingPathDelimiter(Destino) + 'sub' + PathDelim + 'ok.txt');
  RemoveDir(IncludeTrailingPathDelimiter(Destino) + 'sub');
  RemoveDir(Destino);
  RemoveDir(Base);
  Writeln('OK');
end.
