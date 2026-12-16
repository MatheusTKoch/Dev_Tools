{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestLinhas;

uses
  SysUtils, Classes, uLinhas;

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

function Acento: string;
begin
  SetLength(Result, 2);
  Result[1] := Char($C3);
  Result[2] := Char($A1);
end;

function Emoji: string;
begin
  SetLength(Result, 4);
  Result[1] := Char($F0);
  Result[2] := Char($9F);
  Result[3] := Char($98);
  Result[4] := Char($80);
end;

function RepetirLinhas(Quantidade: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Quantidade do
  begin
    if Result <> '' then
      Result := Result + #10;
    Result := Result + 'l';
  end;
end;

var
  C: TContagem;
  Caminho: string;
  Arq: TFileStream;
  Dados: TBytes;
begin
  Verificar(DetectarFinalLinha('') = flNenhum, 'vazio');
  Verificar(DetectarFinalLinha('abc') = flNenhum, 'sem quebra');
  Verificar(DetectarFinalLinha('a' + #10) = flLF, 'lf com fim');
  Verificar(DetectarFinalLinha('a' + #10 + 'b') = flLF, 'lf');
  Verificar(DetectarFinalLinha('a' + #13) = flCR, 'cr');
  Verificar(DetectarFinalLinha('a' + #13#10 + 'b' + #13#10) = flCRLF, 'crlf');
  Verificar(DetectarFinalLinha('a' + #13#10 + 'b' + #10) = flMisto, 'misto');
  Verificar(DetectarFinalLinha('a' + #13 + 'b' + #13#10) = flMisto, 'cr e crlf');
  Verificar(NomeFinalLinha(flMisto) = 'misto', 'nome');

  Verificar(ConverterFinalLinha('', flLF) = '', 'converter vazio');
  Verificar(ConverterFinalLinha('a' + #13#10 + 'b', flLF) = 'a' + #10 + 'b', 'para lf');
  Verificar(ConverterFinalLinha('a' + #10 + 'b' + #10, flCRLF) = 'a' + #13#10 + 'b' + #13#10,
    'para crlf com fim');
  Verificar(ConverterFinalLinha('a' + #10 + 'b' + #13 + 'c' + #13#10, flCR) =
    'a' + #13 + 'b' + #13 + 'c' + #13, 'misto para cr');
  try
    ConverterFinalLinha('a', flMisto);
    Falhar('destino misto');
  except
    on E: Exception do
      Verificar(Pos('inv', E.Message) > 0, E.Message);
  end;

  C := ContarTexto('');
  Verificar((C.Caracteres = 0) and (C.Palavras = 0) and (C.Linhas = 0) and
    (C.BytesUtf8 = 0), 'contagem vazia');
  C := ContarTexto('a b');
  Verificar((C.Caracteres = 3) and (C.Palavras = 2) and (C.Linhas = 1) and
    (C.BytesUtf8 = 3), 'contagem simples');
  C := ContarTexto('a' + #13#10 + 'b');
  Verificar((C.Caracteres = 4) and (C.Palavras = 2) and (C.Linhas = 2) and
    (C.BytesUtf8 = 4), 'contagem crlf');
  C := ContarTexto('a' + #10);
  Verificar(C.Linhas = 1, 'linha com fim');
  C := ContarTexto(#10);
  Verificar((C.Linhas = 1) and (C.Palavras = 0) and (C.Caracteres = 1), 'so quebra');
  C := ContarTexto(Acento);
  Verificar((C.Caracteres = 1) and (C.BytesUtf8 = 2) and (C.Palavras = 1), 'acento');
  C := ContarTexto(Acento + ' b');
  Verificar((C.Caracteres = 3) and (C.BytesUtf8 = 4) and (C.Palavras = 2), 'acento e palavra');
  C := ContarTexto(Emoji);
  Verificar((C.Caracteres = 1) and (C.BytesUtf8 = 4) and (C.Palavras = 1), 'emoji');
  try
    ContarTexto(#$FF);
    Falhar('utf8');
  except
    on E: Exception do
      Verificar(Pos('UTF-8', E.Message) > 0, E.Message);
  end;

  Verificar(DiffTexto('', '', False, False) = '', 'diff vazio');
  Verificar(DiffTexto('', 'a', False, False) = '+ a', 'so direita');
  Verificar(DiffTexto('a', '', False, False) = '- a', 'so esquerda');
  Verificar(DiffTexto('a' + #10, 'a', False, False) = '  a', 'fim nao cria linha');
  Verificar(DiffTexto('a' + #10 + 'b' + #10 + 'c', 'a' + #10 + 'b' + #10 + 'c', False, False) =
    '  a' + #10 + '  b' + #10 + '  c', 'igual');
  Verificar(DiffTexto('a' + #10 + 'b' + #10 + 'c', 'a' + #10 + 'x' + #10 + 'c', False, False) =
    '  a' + #10 + '- b' + #10 + '+ x' + #10 + '  c', 'meio');
  Verificar(DiffTexto('a', 'b', False, False) = '- a' + #10 + '+ b', 'tudo mudou');
  Verificar(DiffTexto('a ', 'a', False, False) = '- a ' + #10 + '+ a', 'espaco conta');
  Verificar(DiffTexto('a ', 'a', True, False) = '  a ', 'ignora fim');
  Verificar(DiffTexto('A', 'a', False, False) = '- A' + #10 + '+ a', 'caixa conta');
  Verificar(DiffTexto('A', 'a', False, True) = '  A', 'ignora caixa');
  Verificar(DiffTexto(#10, '', False, False) = '- ', 'linha vazia removida');
  try
    DiffTexto(RepetirLinhas(700), RepetirLinhas(700), False, False);
    Falhar('cap');
  except
    on E: Exception do
      Verificar(Pos('grande', E.Message) > 0, E.Message);
  end;
  Verificar(DiffTexto(RepetirLinhas(2), RepetirLinhas(2), False, False) = '  l' + #10 + '  l',
    'dentro do cap');

  Caminho := GetTempDir + 'devtools-finais.txt';
  Dados := nil;
  SetLength(Dados, 4);
  Dados[0] := Ord('a');
  Dados[1] := 13;
  Dados[2] := 10;
  Dados[3] := Ord('b');
  Arq := TFileStream.Create(Caminho, fmCreate);
  try
    Arq.WriteBuffer(Dados[0], Length(Dados));
  finally
    Arq.Free;
  end;
  Verificar(LerTextoArquivo(Caminho) = 'a' + #13#10 + 'b', 'leu cru');
  Verificar(DetectarFinalLinha(LerTextoArquivo(Caminho)) = flCRLF, 'detectou arquivo');
  GravarTextoArquivo(Caminho, ConverterFinalLinha(LerTextoArquivo(Caminho), flLF));
  Verificar(LerTextoArquivo(Caminho) = 'a' + #10 + 'b', 'gravou lf');
  DeleteFile(Caminho);
  SetLength(Dados, 1);
  Dados[0] := $FF;
  Arq := TFileStream.Create(Caminho, fmCreate);
  try
    Arq.WriteBuffer(Dados[0], 1);
  finally
    Arq.Free;
  end;
  try
    LerTextoArquivo(Caminho);
    Falhar('arquivo utf8');
  except
    on E: Exception do
      Verificar(Pos('UTF-8', E.Message) > 0, E.Message);
  end;
  DeleteFile(Caminho);
  try
    LerTextoArquivo(Caminho);
    Falhar('ausente');
  except
    on E: Exception do
      Verificar(Pos('existe', E.Message) > 0, E.Message);
  end;

  Writeln('OK');
end.
