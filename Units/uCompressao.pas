{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
unit uCompressao;

interface

  function CaminhoRelativoNoZip(const PastaBase, Arquivo: string): string;
  function CompactarPasta(const PastaOrigem, ArquivoZip: string): Integer;
  procedure SubstituirArquivo(const Origem, Destino: string);
  function CaminhoSeguroNoZip(const NomeNoZip: string): string;
  procedure GarantirCaminhoNoDestino(const PastaDestino, CaminhoDisco: string);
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

procedure RecusarCaminho;
begin
  raise Exception.Create('Caminho inseguro no ZIP.');
end;

function SemCauda(const S: string): string;
var
  i: Integer;
begin
  i := Length(S);
  while (i > 0) and ((S[i] = ' ') or (S[i] = '.')) do
    Dec(i);
  Result := Copy(S, 1, i);
end;

function EhDispositivoDos(const Nome: string): Boolean;
var
  Base: string;
  Ponto, N: Integer;
begin
  Ponto := Pos('.', Nome);
  if Ponto = 0 then
    Base := Nome
  else
    Base := Copy(Nome, 1, Ponto - 1);
  Base := UpperCase(Base);
  Result := (Base = 'CON') or (Base = 'PRN') or (Base = 'AUX') or (Base = 'NUL');
  if Result then
    Exit;
  if Length(Base) = 4 then
  begin
    N := Ord(Base[4]) - Ord('0');
    Result := ((Copy(Base, 1, 3) = 'COM') or (Copy(Base, 1, 3) = 'LPT')) and
      (N >= 1) and (N <= 9);
  end;
end;

procedure AceitarParte(const Bruta: string; Partes: TStringList);
var
  Parte: string;
begin
  if (Bruta = '') or (Bruta = '.') then
    Exit;
  Parte := SemCauda(Bruta);
  if (Parte = '') or (Parte = '.') or (Parte = '..') or EhDispositivoDos(Parte) then
    RecusarCaminho;
  Partes.Add(Parte);
end;

function CaminhoSeguroNoZip(const NomeNoZip: string): string;
var
  S, Parte: string;
  i, Inicio: Integer;
  Diretorio: Boolean;
  Partes: TStringList;
begin
  if Pos(#0, NomeNoZip) > 0 then
    RecusarCaminho;
  S := StringReplace(NomeNoZip, '\', '/', [rfReplaceAll]);
  if S = '' then
    RecusarCaminho;
  if S[1] = '/' then
    RecusarCaminho;
  if Pos(':', S) > 0 then
    RecusarCaminho;

  Diretorio := S[Length(S)] = '/';
  Partes := TStringList.Create;
  try
    Inicio := 1;
    for i := 1 to Length(S) do
      if S[i] = '/' then
      begin
        Parte := Copy(S, Inicio, i - Inicio);
        Inicio := i + 1;
        AceitarParte(Parte, Partes);
      end;
    if Inicio <= Length(S) then
      AceitarParte(Copy(S, Inicio, MaxInt), Partes);
    if Partes.Count = 0 then
      RecusarCaminho;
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
  GarantirCaminhoNoDestino(PastaDestino, Result);
end;

{$IFDEF MSWINDOWS}
function EhReparsePoint(const Caminho: string): Boolean;
var
  Busca: TSearchRec;
begin
  Result := False;
  if FindFirst(Caminho, faAnyFile or faSymLink, Busca) = 0 then
  try
    Result := (Busca.Attr and faSymLink) <> 0;
  finally
    FindClose(Busca);
  end;
end;

procedure RecusarAtalhoIntermediario(const Base, Alvo: string);
var
  Rel, Acum, Parte: string;
  i, Inicio: Integer;
  Partes: TStringList;
begin
  Rel := Copy(Alvo, Length(Base) + 1, MaxInt);
  Partes := TStringList.Create;
  try
    Inicio := 1;
    for i := 1 to Length(Rel) do
      if Rel[i] = PathDelim then
      begin
        Parte := Copy(Rel, Inicio, i - Inicio);
        Inicio := i + 1;
        if Parte <> '' then
          Partes.Add(Parte);
      end;
    if Inicio <= Length(Rel) then
    begin
      Parte := Copy(Rel, Inicio, MaxInt);
      if Parte <> '' then
        Partes.Add(Parte);
    end;
    if Partes.Count = 0 then
      Exit;
    Acum := ExcludeTrailingPathDelimiter(Base);
    for i := 0 to Partes.Count - 2 do
    begin
      Acum := Acum + PathDelim + Partes[i];
      if DirectoryExists(Acum) and EhReparsePoint(Acum) then
        RecusarCaminho;
    end;
    if EhReparsePoint(Alvo) then
      RecusarCaminho;
  finally
    Partes.Free;
  end;
end;
{$ENDIF}

procedure GarantirCaminhoNoDestino(const PastaDestino, CaminhoDisco: string);
var
  Base, Alvo: string;
  Dentro: Boolean;
begin
  Base := IncludeTrailingPathDelimiter(ExpandFileName(PastaDestino));
  Alvo := ExpandFileName(CaminhoDisco);
{$IFDEF MSWINDOWS}
  Dentro := SameText(Copy(Alvo, 1, Length(Base)), Base);
{$ELSE}
  Dentro := Copy(Alvo, 1, Length(Base)) = Base;
{$ENDIF}
  if not Dentro then
    RecusarCaminho;
{$IFDEF MSWINDOWS}
  RecusarAtalhoIntermediario(Base, Alvo);
{$ENDIF}
end;

function MesmoDestino(const A, B: string): Boolean;
begin
{$IFDEF MSWINDOWS}
  Result := SameFileName(A, B);
{$ELSE}
  Result := SameText(A, B);
{$ENDIF}
end;

procedure ReservarDestino(const Disco: string; Vistos: TStringList);
var
  i: Integer;
begin
  for i := 0 to Vistos.Count - 1 do
    if MesmoDestino(Vistos[i], Disco) then
      RecusarCaminho;
  Vistos.Add(Disco);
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
  Vistos: TStringList;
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
    Vistos := TStringList.Create;
    try
      for i := 0 to Zip.Entries.Count - 1 do
      begin
        Rel := CaminhoSeguroNoZip(String(Zip.Entries[i].ArchiveFileName));
        Disco := CaminhoNoDisco(PastaDestino, Rel);
        if EhDiretorioNoZip(Rel) then
          Continue;
        ReservarDestino(Disco, Vistos);
        if (not Substituir) and FileExists(Disco) then
          raise Exception.Create('O arquivo já existe no destino: ' + Rel);
      end;
    finally
      Vistos.Free;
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
    Vistos := TStringList.Create;
    try
      for i := 0 to Zip.FileCount - 1 do
      begin
        Rel := CaminhoSeguroNoZip(Zip.FileNames[i]);
        Disco := CaminhoNoDisco(PastaDestino, Rel);
        if EhDiretorioNoZip(Rel) then
          Continue;
        ReservarDestino(Disco, Vistos);
        if (not Substituir) and FileExists(Disco) then
          raise Exception.Create('O arquivo já existe no destino: ' + Rel);
      end;
    finally
      Vistos.Free;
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
