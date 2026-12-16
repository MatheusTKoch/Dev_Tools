{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uCompressao;

interface

  function CaminhoRelativoNoZip(const PastaBase, Arquivo: string): string;
  function CompactarPasta(const PastaOrigem, ArquivoZip: string): Integer;
  procedure SubstituirArquivo(const Origem, Destino: string);
  function CaminhoSeguroNoZip(const NomeNoZip: string): string;
  function ExtrairZip(const ArquivoZip, PastaDestino: string;
    Substituir: Boolean): Integer;

implementation

{ Delphi grava com System.Zip. O ramo FPC existe para compilar e testar
  a mesma rotina neste repositório, onde não há VCL. }

uses
{$IFDEF FPC}
  SysUtils, Classes, Zipper;
{$ELSE}
  System.SysUtils, System.Classes, System.Zip;
{$ENDIF}

var
  SementePronta: Boolean = False;

function DelimitadorDe(const Caminho: string): Char;
var
  i: Integer;
begin
  for i := 1 to Length(Caminho) do
    if (Caminho[i] = '\') or (Caminho[i] = '/') then
      Exit(Caminho[i]);
  Result := #0;
end;

function ComDelimitadorFinal(const PastaBase, Arquivo: string): string;
var
  Delim: Char;
begin
  Result := PastaBase;
  Delim := DelimitadorDe(Result);
  if Delim = #0 then
    Delim := DelimitadorDe(Arquivo);
  if Delim = #0 then
    Delim := PathDelim;
  if (Result <> '') and (Result[Length(Result)] <> '\') and
    (Result[Length(Result)] <> '/') then
    Result := Result + Delim;
end;

function NomeArquivo(const Caminho: string): string;
var
  i: Integer;
begin
  for i := Length(Caminho) downto 1 do
    if (Caminho[i] = '\') or (Caminho[i] = '/') then
      Exit(Copy(Caminho, i + 1, MaxInt));
  Result := Caminho;
end;

function CaminhoRelativoNoZip(const PastaBase, Arquivo: string): string;
var
  Base, Relativo: string;
  Delim: Char;
begin
  Base := ComDelimitadorFinal(PastaBase, Arquivo);
  if (Length(Arquivo) >= Length(Base)) and
    SameText(Copy(Arquivo, 1, Length(Base)), Base) then
    Relativo := Copy(Arquivo, Length(Base) + 1, MaxInt)
  else
    Relativo := NomeArquivo(Arquivo);

  Delim := DelimitadorDe(Relativo);
  if (Delim <> #0) and (Delim <> '/') then
    Result := StringReplace(Relativo, Delim, '/', [rfReplaceAll])
  else
    Result := Relativo;
end;

procedure ColetarArquivos(const Pasta: string; Arquivos: TStringList);
var
  Busca: TSearchRec;
  Caminho: string;
  Codigo: Integer;
begin
  Codigo := FindFirst(IncludeTrailingPathDelimiter(Pasta) + '*',
    faAnyFile or faSymLink, Busca);
  if Codigo <> 0 then
    raise Exception.Create('Não foi possível ler a pasta selecionada. ' +
      SysErrorMessage(Codigo));
  try
    repeat
      if (Busca.Name = '.') or (Busca.Name = '..') then
        Continue;
      Caminho := IncludeTrailingPathDelimiter(Pasta) + Busca.Name;
      if (Busca.Attr and faSymLink) <> 0 then
        Continue;
      if (Busca.Attr and faDirectory) <> 0 then
        ColetarArquivos(Caminho, Arquivos)
      else
        Arquivos.Add(Caminho);
    until FindNext(Busca) <> 0;
  finally
    FindClose(Busca);
  end;
end;

function DeveCompactar(const PastaOrigem, Arquivo, DestinoZip,
  Temporario: string): Boolean;
begin
  Result := (not SameFileName(Arquivo, DestinoZip)) and
    (not SameFileName(Arquivo, Temporario)) and
    (CaminhoRelativoNoZip(PastaOrigem, Arquivo) <> '');
end;

function NomeUnico(const Diretorio, NomeBase, Sufixo: string): string;
var
  Pasta: string;
begin
  if not SementePronta then
  begin
    Randomize;
    SementePronta := True;
  end;

  Pasta := IncludeTrailingPathDelimiter(Diretorio);
  repeat
    Result := Pasta + NomeBase + '.' + IntToHex(Random($7FFFFFFF), 8) + Sufixo;
  until not FileExists(Result);
end;

procedure SubstituirArquivo(const Origem, Destino: string);
var
  Backup: string;
  TinhaDestino: Boolean;
begin
  TinhaDestino := FileExists(Destino);
  Backup := '';
  if TinhaDestino then
  begin
    Backup := NomeUnico(ExtractFilePath(Destino), NomeArquivo(Destino), '.bak');
    if not RenameFile(Destino, Backup) then
    begin
      DeleteFile(Origem);
      raise Exception.Create('Não foi possível substituir o arquivo de destino.');
    end;
  end;

  if not RenameFile(Origem, Destino) then
  begin
    if TinhaDestino and (not RenameFile(Backup, Destino)) then
      raise Exception.Create(
        'Não foi possível substituir o arquivo de destino. ' +
        'O arquivo anterior ficou em ' + Backup + ' e o novo em ' + Origem + '.');
    raise Exception.Create('Não foi possível substituir o arquivo de destino.');
  end;

  if TinhaDestino and (not DeleteFile(Backup)) then
    raise Exception.Create(
      'O arquivo foi gravado, mas a cópia anterior não pôde ser removida.');
end;

function CompactarPasta(const PastaOrigem, ArquivoZip: string): Integer;
var
  Arquivos, Incluidos: TStringList;
  i: Integer;
  Parcial, Relativo: string;
{$IFDEF FPC}
  Zip: TZipper;
{$ELSE}
  Zip: TZipFile;
{$ENDIF}
begin
  Result := 0;
  if Trim(ArquivoZip) = '' then
    raise Exception.Create('Informe o arquivo ZIP de destino.');
  if not DirectoryExists(PastaOrigem) then
    raise Exception.Create('A pasta selecionada não existe.');

  Parcial := NomeUnico(ExtractFilePath(ArquivoZip), NomeArquivo(ArquivoZip), '.part');

  Arquivos := TStringList.Create;
  Incluidos := TStringList.Create;
  try
    ColetarArquivos(PastaOrigem, Arquivos);
    for i := 0 to Arquivos.Count - 1 do
      if DeveCompactar(PastaOrigem, Arquivos[i], ArquivoZip, Parcial) then
        Incluidos.Add(Arquivos[i]);

    if Incluidos.Count = 0 then
      Exit;

{$IFDEF FPC}
    Zip := TZipper.Create;
{$ELSE}
    Zip := TZipFile.Create;
{$ENDIF}
    try
      try
{$IFDEF FPC}
        Zip.FileName := Parcial;
        Zip.UseLanguageEncoding := True;
        for i := 0 to Incluidos.Count - 1 do
        begin
          Relativo := CaminhoRelativoNoZip(PastaOrigem, Incluidos[i]);
          Zip.Entries.AddFileEntry(Incluidos[i], Relativo);
        end;
        Zip.ZipAllFiles;
{$ELSE}
        Zip.Open(Parcial, zmWrite);
        for i := 0 to Incluidos.Count - 1 do
        begin
          Relativo := CaminhoRelativoNoZip(PastaOrigem, Incluidos[i]);
          Zip.Add(Incluidos[i], Relativo);
        end;
        Zip.Close;
{$ENDIF}
      finally
        Zip.Free;
      end;
    except
      on E: Exception do
      begin
        if FileExists(Parcial) then
          DeleteFile(Parcial);
        raise;
      end;
    end;

    SubstituirArquivo(Parcial, ArquivoZip);
    Result := Incluidos.Count;
  finally
    Incluidos.Free;
    Arquivos.Free;
  end;
end;

function CaminhoSeguroNoZip(const NomeNoZip: string): string;
var
  S, Parte: string;
  i, Inicio: Integer;
  Diretorio: Boolean;
  Partes: TStringList;
begin
  if Pos(#0, NomeNoZip) > 0 then
    raise Exception.Create('Caminho inseguro no ZIP.');
  S := StringReplace(NomeNoZip, '\', '/', [rfReplaceAll]);
  if S = '' then
    raise Exception.Create('Caminho inseguro no ZIP.');
  if S[1] = '/' then
    raise Exception.Create('Caminho inseguro no ZIP.');
  if Pos(':', S) > 0 then
    raise Exception.Create('Caminho inseguro no ZIP.');

  Diretorio := S[Length(S)] = '/';
  Partes := TStringList.Create;
  try
    Inicio := 1;
    for i := 1 to Length(S) do
      if S[i] = '/' then
      begin
        Parte := Copy(S, Inicio, i - Inicio);
        Inicio := i + 1;
        if (Parte <> '') and (Parte <> '.') then
        begin
          if Parte = '..' then
            raise Exception.Create('Caminho inseguro no ZIP.');
          Partes.Add(Parte);
        end;
      end;
    if Inicio <= Length(S) then
    begin
      Parte := Copy(S, Inicio, MaxInt);
      if (Parte <> '') and (Parte <> '.') then
      begin
        if Parte = '..' then
          raise Exception.Create('Caminho inseguro no ZIP.');
        Partes.Add(Parte);
      end;
    end;
    if Partes.Count = 0 then
      raise Exception.Create('Caminho inseguro no ZIP.');
    Result := Partes[0];
    for i := 1 to Partes.Count - 1 do
      Result := Result + '/' + Partes[i];
    if Diretorio then
      Result := Result + '/';
  finally
    Partes.Free;
  end;
end;

function EhDiretorioNoZip(const Relativo: string): Boolean;
begin
  Result := (Relativo <> '') and (Relativo[Length(Relativo)] = '/');
end;

function CaminhoNoDisco(const PastaDestino, Relativo: string): string;
var
  S: string;
begin
  S := Relativo;
  if EhDiretorioNoZip(S) then
    SetLength(S, Length(S) - 1);
  Result := IncludeTrailingPathDelimiter(PastaDestino) +
    StringReplace(S, '/', PathDelim, [rfReplaceAll]);
end;

procedure GravarBytes(const Caminho: string; const Dados: TBytes);
var
  Pasta: string;
  Stream: TFileStream;
begin
  Pasta := ExtractFilePath(Caminho);
  if (Pasta <> '') and (not ForceDirectories(Pasta)) then
    raise Exception.Create('Não foi possível criar a pasta de destino.');
  Stream := TFileStream.Create(Caminho, fmCreate);
  try
    if Length(Dados) > 0 then
      Stream.WriteBuffer(Dados[0], Length(Dados));
  finally
    Stream.Free;
  end;
end;

{$IFDEF FPC}
type
  TExtratorSeguro = class
    Pasta: string;
    procedure AoCriar(Sender: TObject; var AStream: TStream;
      AItem: TFullZipFileEntry);
  end;

procedure TExtratorSeguro.AoCriar(Sender: TObject; var AStream: TStream;
  AItem: TFullZipFileEntry);
var
  Rel, Disco: string;
begin
  Rel := CaminhoSeguroNoZip(String(AItem.ArchiveFileName));
  Disco := CaminhoNoDisco(Pasta, Rel);
  if EhDiretorioNoZip(Rel) or AItem.IsDirectory then
  begin
    if not ForceDirectories(Disco) then
      raise Exception.Create('Não foi possível criar a pasta de destino.');
    AStream := nil;
  end
  else
  begin
    if not ForceDirectories(ExtractFilePath(Disco)) then
      raise Exception.Create('Não foi possível criar a pasta de destino.');
    AStream := TFileStream.Create(Disco, fmCreate);
  end;
end;
{$ENDIF}

function ExtrairZip(const ArquivoZip, PastaDestino: string;
  Substituir: Boolean): Integer;
var
  i: Integer;
  Rel, Disco: string;
{$IFDEF FPC}
  Zip: TUnZipper;
  Extrator: TExtratorSeguro;
{$ELSE}
  Zip: TZipFile;
  Dados: TBytes;
{$ENDIF}
begin
  Result := 0;
  if not FileExists(ArquivoZip) then
    raise Exception.Create('O arquivo ZIP não existe.');
  if not DirectoryExists(PastaDestino) then
    raise Exception.Create('A pasta de destino não existe.');

{$IFDEF FPC}
  Zip := TUnZipper.Create;
{$ELSE}
  Zip := TZipFile.Create;
{$ENDIF}
  try
{$IFDEF FPC}
    Zip.FileName := ArquivoZip;
    Zip.Examine;
    for i := 0 to Zip.Entries.Count - 1 do
    begin
      Rel := CaminhoSeguroNoZip(String(Zip.Entries[i].ArchiveFileName));
      if EhDiretorioNoZip(Rel) then
        Continue;
      Disco := CaminhoNoDisco(PastaDestino, Rel);
      if (not Substituir) and FileExists(Disco) then
        raise Exception.Create('O arquivo já existe no destino: ' + Rel);
    end;
    Extrator := TExtratorSeguro.Create;
    try
      Extrator.Pasta := PastaDestino;
      Zip.OnCreateStream := Extrator.AoCriar;
      Zip.UnZipAllFiles;
    finally
      Extrator.Free;
    end;
    for i := 0 to Zip.Entries.Count - 1 do
    begin
      Rel := CaminhoSeguroNoZip(String(Zip.Entries[i].ArchiveFileName));
      if not EhDiretorioNoZip(Rel) then
        Inc(Result);
    end;
{$ELSE}
    Zip.Open(ArquivoZip, zmRead);
    for i := 0 to Zip.FileCount - 1 do
    begin
      Rel := CaminhoSeguroNoZip(Zip.FileNames[i]);
      if EhDiretorioNoZip(Rel) then
        Continue;
      Disco := CaminhoNoDisco(PastaDestino, Rel);
      if (not Substituir) and FileExists(Disco) then
        raise Exception.Create('O arquivo já existe no destino: ' + Rel);
    end;
    for i := 0 to Zip.FileCount - 1 do
    begin
      Rel := CaminhoSeguroNoZip(Zip.FileNames[i]);
      Disco := CaminhoNoDisco(PastaDestino, Rel);
      if EhDiretorioNoZip(Rel) then
      begin
        if not ForceDirectories(Disco) then
          raise Exception.Create('Não foi possível criar a pasta de destino.');
      end
      else
      begin
        Zip.Read(i, Dados);
        GravarBytes(Disco, Dados);
        Inc(Result);
      end;
    end;
    Zip.Close;
{$ENDIF}
  finally
    Zip.Free;
  end;
end;

end.
