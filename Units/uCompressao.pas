{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uCompressao;

interface

  function CaminhoRelativoNoZip(const PastaBase, Arquivo: string): string;
  function CompactarPasta(const PastaOrigem, ArquivoZip: string): Integer;
  procedure SubstituirArquivo(const Origem, Destino: string);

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

end.
