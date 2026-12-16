{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestCompressao;

{ Verificacao da rotina de ZIP no Free Pascal. Nao entra no projeto Delphi. }

uses
{$IFDEF UNIX}
  BaseUnix,
{$ENDIF}
  SysUtils, Classes, uCompressao, Zipper;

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

procedure TesteCaminhoRelativo;
begin
  Verificar(CaminhoRelativoNoZip('C:\dados\pasta', 'C:\dados\pasta\sub\a.txt') = 'sub/a.txt',
    'caminho windows aninhado');
  Verificar(CaminhoRelativoNoZip('C:\dados\pasta\', 'C:\dados\pasta\a.txt') = 'a.txt',
    'caminho windows com barra');
  Verificar(CaminhoRelativoNoZip('/tmp/pasta', '/tmp/pasta/sub/a.txt') = 'sub/a.txt',
    'caminho unix');
  Verificar(CaminhoRelativoNoZip('C:\dados\pasta', 'D:\outro\a.txt') = 'a.txt',
    'caminho fora da pasta');
  Verificar(CaminhoRelativoNoZip('C:\Dados\Pasta', 'c:\dados\pasta\A.TXT') = 'A.TXT',
    'caminho com caixa diferente');
  Verificar(CaminhoRelativoNoZip('pasta', 'pasta/a.txt') = 'a.txt',
    'pasta sem barra');
  Writeln('caminhos ok');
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

function Ler(const Caminho: string): TBytes;
var
  Stream: TFileStream;
  Dados: TBytes;
begin
  Dados := nil;
  Stream := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Dados, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Dados[0], Stream.Size);
    Result := Dados;
  finally
    Stream.Free;
  end;
end;

procedure ApagarPasta(const Pasta: string);
var
  Busca: TSearchRec;
  Caminho: string;
begin
  if not DirectoryExists(Pasta) then
    Exit;
  if FindFirst(IncludeTrailingPathDelimiter(Pasta) + '*', faAnyFile or faSymLink, Busca) = 0 then
  try
    repeat
      if (Busca.Name = '.') or (Busca.Name = '..') then
        Continue;
      Caminho := IncludeTrailingPathDelimiter(Pasta) + Busca.Name;
      if (Busca.Attr and faSymLink) <> 0 then
        DeleteFile(Caminho)
      else if (Busca.Attr and faDirectory) <> 0 then
        ApagarPasta(Caminho)
      else
        DeleteFile(Caminho);
    until FindNext(Busca) <> 0;
  finally
    FindClose(Busca);
  end;
  RemoveDir(Pasta);
end;

function PastaTem(const Pasta, Sufixo: string): Boolean;
var
  Busca: TSearchRec;
begin
  Result := FindFirst(IncludeTrailingPathDelimiter(Pasta) + '*' + Sufixo,
    faAnyFile, Busca) = 0;
  if Result then
    FindClose(Busca);
end;

function TemEntrada(Unzip: TUnZipper; const Nome: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to Unzip.Entries.Count - 1 do
    if Unzip.Entries[i].ArchiveFileName = Nome then
      Exit(True);
end;

procedure ExigirZip(const ZipPath, Extraido: string; Qtd: Integer);
var
  Unzip: TUnZipper;
  Dados: TBytes;
begin
  Unzip := TUnZipper.Create;
  try
    Unzip.FileName := ZipPath;
    Unzip.OutputPath := Extraido;
    Unzip.Examine;
    Verificar(Unzip.Entries.Count = Qtd, 'quantidade de entradas ' + IntToStr(Unzip.Entries.Count));
    Verificar(TemEntrada(Unzip, 'sub/a.txt'), 'entrada sub/a.txt');
    Verificar(TemEntrada(Unzip, 'b.bin'), 'entrada b.bin');
    Verificar(TemEntrada(Unzip, 'meu arquivo.txt'), 'entrada com espaco');
    Verificar(TemEntrada(Unzip, 'vazio.txt'), 'entrada vazia');
    Verificar(TemEntrada(Unzip, '.oculto'), 'entrada oculta');
    Verificar(not TemEntrada(Unzip, 'loop'), 'atalho nao entra');
    Verificar(not TemEntrada(Unzip, 'dentro.zip'), 'o proprio zip nao entra');
    Unzip.UnZipAllFiles;
  finally
    Unzip.Free;
  end;

  Dados := Ler(IncludeTrailingPathDelimiter(Extraido) + 'b.bin');
  Verificar((Length(Dados) = 4) and (Dados[0] = 0) and (Dados[1] = 1) and
    (Dados[2] = 255) and (Dados[3] = 10), 'conteudo b.bin');
  Dados := Ler(IncludeTrailingPathDelimiter(Extraido) + 'vazio.txt');
  Verificar(Length(Dados) = 0, 'arquivo vazio');
  Dados := Ler(IncludeTrailingPathDelimiter(Extraido) + '.oculto');
  Verificar((Length(Dados) = 1) and (Dados[0] = Ord('z')), 'arquivo oculto');
end;

procedure TesteCompactacao;
var
  Base, Origem, Destino, Extraido, ZipFora, ZipDentro, Sentinela: string;
  Qtd: Integer;
begin
  Base := IncludeTrailingPathDelimiter(GetTempDir) + 'devtools-zip-test';
  Sentinela := IncludeTrailingPathDelimiter(GetTempDir) +
    'devtools-compactar-pacote.zip.part';
  Gravar(Sentinela, [42]);
  ApagarPasta(Base);
  Origem := IncludeTrailingPathDelimiter(Base) + 'origem';
  Destino := IncludeTrailingPathDelimiter(Base) + 'saida';
  Extraido := IncludeTrailingPathDelimiter(Base) + 'extraido';
  ForceDirectories(IncludeTrailingPathDelimiter(Origem) + 'sub');
  ForceDirectories(IncludeTrailingPathDelimiter(Origem) + 'vazia');
  ForceDirectories(Destino);

  Gravar(IncludeTrailingPathDelimiter(Origem) + 'sub' + PathDelim + 'a.txt',
    [Ord('o'), Ord('l'), Ord('a')]);
  Gravar(IncludeTrailingPathDelimiter(Origem) + 'b.bin', [0, 1, 255, 10]);
  Gravar(IncludeTrailingPathDelimiter(Origem) + 'meu arquivo.txt', [Ord('x')]);
  Gravar(IncludeTrailingPathDelimiter(Origem) + 'vazio.txt', []);
  Gravar(IncludeTrailingPathDelimiter(Origem) + '.oculto', [Ord('z')]);
{$IFDEF UNIX}
  if fpSymlink(PAnsiChar(AnsiString(Origem)),
    PAnsiChar(AnsiString(IncludeTrailingPathDelimiter(Origem) + 'loop'))) <> 0 then
    Falhar('nao criou o atalho');
{$ENDIF}

  ZipFora := IncludeTrailingPathDelimiter(Destino) + 'pacote.zip';
  Qtd := CompactarPasta(Origem, ZipFora);
  Verificar(Qtd = 5, 'contagem fora da pasta');
  Verificar(not PastaTem(Destino, '.part'), 'sem .part apos sucesso');
  Verificar(not PastaTem(Destino, '.bak'), 'sem .bak apos sucesso');
  ExigirZip(ZipFora, Extraido, 5);
  Verificar(Ler(IncludeTrailingPathDelimiter(Extraido) + 'sub' + PathDelim + 'a.txt')[0] = Ord('o'),
    'conteudo inicial');

  Gravar(IncludeTrailingPathDelimiter(Origem) + 'sub' + PathDelim + 'a.txt',
    [Ord('n'), Ord('o'), Ord('v'), Ord('o')]);
  Qtd := CompactarPasta(Origem, ZipFora);
  Verificar(Qtd = 5, 'contagem na substituicao');
  ApagarPasta(Extraido);
  ForceDirectories(Extraido);
  ExigirZip(ZipFora, Extraido, 5);
  Verificar(Ler(IncludeTrailingPathDelimiter(Extraido) + 'sub' + PathDelim + 'a.txt')[0] = Ord('n'),
    'zip substituido');

  ZipDentro := IncludeTrailingPathDelimiter(Origem) + 'dentro.zip';
  Gravar(ZipDentro, [1, 2, 3]);
  Qtd := CompactarPasta(Origem, ZipDentro);
  Verificar(Qtd = 5, 'contagem com destino interno');
  ApagarPasta(Extraido);
  ForceDirectories(Extraido);
  ExigirZip(ZipDentro, Extraido, 5);

  Qtd := CompactarPasta(IncludeTrailingPathDelimiter(Origem) + 'vazia',
    IncludeTrailingPathDelimiter(Destino) + 'vazio.zip');
  Verificar(Qtd = 0, 'pasta vazia retorna 0');
  Verificar(not FileExists(IncludeTrailingPathDelimiter(Destino) + 'vazio.zip'),
    'pasta vazia nao cria zip');

  Gravar(IncludeTrailingPathDelimiter(Destino) + 'preservar.zip', [9]);
  try
    CompactarPasta(IncludeTrailingPathDelimiter(Base) + 'nao-existe',
      IncludeTrailingPathDelimiter(Destino) + 'preservar.zip');
    Falhar('pasta inexistente deveria falhar');
  except
    on E: Exception do
      Verificar((Pos('selecionada', E.Message) > 0) and (Pos('existe', E.Message) > 0),
        'mensagem de pasta inexistente: ' + E.Message);
  end;
  Verificar(FileExists(IncludeTrailingPathDelimiter(Destino) + 'preservar.zip'),
    'falha nao apaga o destino');
  Verificar(Ler(IncludeTrailingPathDelimiter(Destino) + 'preservar.zip')[0] = 9,
    'destino antigo permanece');
  Verificar(FileExists(Sentinela) and (Ler(Sentinela)[0] = 42),
    'part alheio preservado');
  DeleteFile(Sentinela);

  ApagarPasta(Base);
  Writeln('compactacao ok');
end;

{$IFDEF UNIX}
procedure TesteSubstituicaoEntreVolumes;
var
  Base, Destino, Novo: string;
  Dados: TBytes;
begin
  Base := IncludeTrailingPathDelimiter(GetTempDir) + 'devtools-zip-replace';
  ApagarPasta(Base);
  ForceDirectories(Base);
  Destino := IncludeTrailingPathDelimiter(Base) + 'out.zip';
  Novo := '/dev/shm/devtools-replace-new.zip';
  Gravar(Destino, [9, 9, 9]);
  Gravar(Novo, [1, 2, 3, 4]);
  try
    try
      SubstituirArquivo(Novo, Destino);
      Falhar('volumes diferentes deveriam falhar o rename');
    except
      on E: Exception do
        Verificar(Pos('substituir', E.Message) > 0,
          'mensagem substituicao: ' + E.Message);
    end;
    Dados := Ler(Destino);
    Verificar((Length(Dados) = 3) and (Dados[0] = 9) and (Dados[1] = 9) and
      (Dados[2] = 9), 'destino original preservado');
    Verificar(FileExists(Novo) and (Ler(Novo)[0] = 1), 'novo zip preservado');
    Verificar(not PastaTem(Base, '.bak'), 'bak nao ficou para tras');
  finally
    DeleteFile(Novo);
    ApagarPasta(Base);
  end;
  Writeln('substituicao entre volumes ok');
end;
{$ENDIF}

begin
  TesteCaminhoRelativo;
  TesteCompactacao;
{$IFDEF UNIX}
  TesteSubstituicaoEntreVolumes;
{$ENDIF}
  Writeln('OK');
end.
