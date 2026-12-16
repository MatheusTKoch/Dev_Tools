unit frmPrincipal;

interface

uses
  System.SysUtils, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.StdCtrls, uBase64, uCompressao, uHash,
  uBaseNumerica, uTexto, uSenha, uJwt, uLinhas;

type
  TForm1 = class(TForm)
    MainPanel: TPanel;
    MainClient: TPageControl;
    Base64Button: TButton;
    CalcButton: TButton;
    HashButton: TButton;
    CompButton: TButton;
    TextoButton: TButton;
    SenhaButton: TButton;
    JwtButton: TButton;
    LinhasButton: TButton;
    TabBase64: TTabSheet;
    TabCalc: TTabSheet;
    TabHash: TTabSheet;
    TabComp: TTabSheet;
    TabTexto: TTabSheet;
    TabSenha: TTabSheet;
    TabJwt: TTabSheet;
    TabLinhas: TTabSheet;
    lblTitleBase64: TLabel;
    lblInputBase64: TLabel;
    lblOutputBase64: TLabel;
    btnEncodeBase64: TButton;
    btnDecodeBase64: TButton;
    btnCopyBase64: TButton;
    btnClearBase64: TButton;
    memoOutputBase64: TMemo;
    memoInputBase64: TMemo;
    chkBase64Url: TCheckBox;
    btnEncodeArquivoBase64: TButton;
    btnDecodeArquivoBase64: TButton;
    lblHashTitleHash: TLabel;
    lblTypeSelectHash: TLabel;
    btnTextHash: TButton;
    btnFileHash: TButton;
    lblSelectHash: TLabel;
    memoTextInputHash: TMemo;
    lblAlgoritmHash: TLabel;
    btnGenerateHash: TButton;
    btnClearHash: TButton;
    memoTextOutputHash: TMemo;
    lblResultHash: TLabel;
    btnCopyHash: TButton;
    radTypeHash: TRadioGroup;
    lblHmacTitulo: TLabel;
    lblHmacMensagem: TLabel;
    edtHmacMensagem: TEdit;
    lblHmacChave: TLabel;
    edtHmacChave: TEdit;
    chkHmacHex: TCheckBox;
    chkHmacBase64: TCheckBox;
    btnHmac: TButton;
    edtHmacSaida: TEdit;
    lblCompArquivos: TLabel;
    btnSelecionarArquivo: TButton;
    lblStatusArquivo: TLabel;
    btnSalvarArquivo: TButton;
    lblStatusCompressao: TLabel;
    lblExtrairTitulo: TLabel;
    btnSelecionarZip: TButton;
    lblStatusZip: TLabel;
    btnSelecionarDestino: TButton;
    lblStatusDestino: TLabel;
    chkSubstituirZip: TCheckBox;
    btnExtrairZip: TButton;
    lblStatusExtracao: TLabel;
    lblTitleBase: TLabel;
    lblInputBase: TLabel;
    edtValorBase: TEdit;
    radBaseOrigem: TRadioGroup;
    btnConverterBase: TButton;
    btnLimparBase: TButton;
    lblBinBase: TLabel;
    edtBinBase: TEdit;
    lblOctBase: TLabel;
    edtOctBase: TEdit;
    lblDecBase: TLabel;
    edtDecBase: TEdit;
    lblHexBase: TLabel;
    edtHexBase: TEdit;
    lblTitleTexto: TLabel;
    lblUrlTexto: TLabel;
    edtUrlEntrada: TEdit;
    btnUrlEncode: TButton;
    btnUrlDecode: TButton;
    edtUrlSaida: TEdit;
    lblUuidTexto: TLabel;
    btnUuidTexto: TButton;
    edtUuidTexto: TEdit;
    lblUnixTexto: TLabel;
    radUnixTexto: TRadioGroup;
    edtUnixTexto: TEdit;
    btnUnixParaData: TButton;
    edtDataUtc: TEdit;
    btnDataParaUnix: TButton;
    lblJsonTexto: TLabel;
    memoJsonEntrada: TMemo;
    btnJsonIndentar: TButton;
    btnJsonCompactar: TButton;
    memoJsonSaida: TMemo;
    lblTitleLinhas: TLabel;
    lblFinaisTitulo: TLabel;
    lblStatusFinal: TLabel;
    btnAbrirFinal: TButton;
    btnConverterFinal: TButton;
    btnSalvarFinal: TButton;
    radFinalLinha: TRadioGroup;
    memoFinal: TMemo;
    lblContagemTitulo: TLabel;
    memoContagem: TMemo;
    btnContarTexto: TButton;
    lblResultadoContagem: TLabel;
    lblDiffTitulo: TLabel;
    lblDiffEsq: TLabel;
    lblDiffDir: TLabel;
    memoDiffA: TMemo;
    memoDiffB: TMemo;
    chkDiffEspaco: TCheckBox;
    chkDiffCaixa: TCheckBox;
    btnDiffTexto: TButton;
    memoDiffSaida: TMemo;
    lblTitleSenha: TLabel;
    lblSenhaAjuda: TLabel;
    lblSenhaTamanho: TLabel;
    edtSenhaTamanho: TEdit;
    chkSenhaMaiuscula: TCheckBox;
    chkSenhaMinuscula: TCheckBox;
    chkSenhaDigito: TCheckBox;
    chkSenhaSimbolo: TCheckBox;
    chkSenhaAmbiguo: TCheckBox;
    radSenhaModo: TRadioGroup;
    btnGerarSenha: TButton;
    btnCopiarSenha: TButton;
    lblSenhaSaida: TLabel;
    edtSenhaSaida: TEdit;
    lblTitleJwt: TLabel;
    lblJwtAviso: TLabel;
    lblJwtToken: TLabel;
    memoJwtEntrada: TMemo;
    btnLerJwt: TButton;
    lblJwtAlg: TLabel;
    lblJwtTyp: TLabel;
    lblJwtExp: TLabel;
    lblJwtIat: TLabel;
    lblJwtNbf: TLabel;
    lblJwtCab: TLabel;
    memoJwtCab: TMemo;
    lblJwtPay: TLabel;
    memoJwtPay: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure HighlightActiveButton(Button: TButton);
    procedure DestacarModoHash(Botao: TButton);
    procedure Base64ButtonClick(Sender: TObject);
    procedure CalcButtonClick(Sender: TObject);
    procedure HashButtonClick(Sender: TObject);
    procedure CompButtonClick(Sender: TObject);
    procedure btnClearBase64Click(Sender: TObject);
    procedure btnCopyBase64Click(Sender: TObject);
    procedure btnEncodeBase64Click(Sender: TObject);
    procedure btnEncodeArquivoBase64Click(Sender: TObject);
    procedure btnDecodeArquivoBase64Click(Sender: TObject);
    procedure ErrorTreatment(const Operation: string; E: exception);
    procedure btnClearHashClick(Sender: TObject);
    procedure btnCopyHashClick(Sender: TObject);
    procedure btnFileHashClick(Sender: TObject);
    procedure btnTextHashClick(Sender: TObject);
    procedure btnGenerateHashClick(Sender: TObject);
    procedure btnHmacClick(Sender: TObject);
    procedure btnSelecionarArquivoClick(Sender: TObject);
    procedure btnSalvarArquivoClick(Sender: TObject);
    procedure btnSelecionarZipClick(Sender: TObject);
    procedure btnSelecionarDestinoClick(Sender: TObject);
    procedure btnExtrairZipClick(Sender: TObject);
    procedure btnDecodeBase64Click(Sender: TObject);
    procedure btnConverterBaseClick(Sender: TObject);
    procedure btnLimparBaseClick(Sender: TObject);
    procedure TextoButtonClick(Sender: TObject);
    procedure btnUrlEncodeClick(Sender: TObject);
    procedure btnUrlDecodeClick(Sender: TObject);
    procedure btnUuidTextoClick(Sender: TObject);
    procedure btnUnixParaDataClick(Sender: TObject);
    procedure btnDataParaUnixClick(Sender: TObject);
    procedure btnJsonIndentarClick(Sender: TObject);
    procedure btnJsonCompactarClick(Sender: TObject);
    procedure SenhaButtonClick(Sender: TObject);
    procedure btnGerarSenhaClick(Sender: TObject);
    procedure btnCopiarSenhaClick(Sender: TObject);
    procedure JwtButtonClick(Sender: TObject);
    procedure LinhasButtonClick(Sender: TObject);
    procedure btnLerJwtClick(Sender: TObject);
    procedure LimparJwt;
    procedure btnAbrirFinalClick(Sender: TObject);
    procedure btnConverterFinalClick(Sender: TObject);
    procedure btnSalvarFinalClick(Sender: TObject);
    procedure btnContarTextoClick(Sender: TObject);
    procedure btnDiffTextoClick(Sender: TObject);
    procedure MostrarFinal;

  private
    FPastaSelecionada: string;
    FTextoFinal: string;
    FNomeArquivoFinal: string;
    FArquivoZipExtrair: string;
    FPastaDestinoExtrair: string;
    FArquivoHash: string;
    FModoArquivoHash: Boolean;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

procedure TForm1.ErrorTreatment(const Operation: string; E: exception);
begin
  MessageDlg('Erro durante a operação de ' + Operation + ': ' + E.Message,
    mtError, [mbOK], 0);
end;

procedure TForm1.HighlightActiveButton(Button: TButton);
var
  AllButtons: array of TButton;
  i: Integer;
begin
  AllButtons := [Base64Button, CalcButton, HashButton, CompButton, TextoButton,
    SenhaButton, JwtButton, LinhasButton];

  for i := 0 to Length(AllButtons) - 1 do
  begin
    AllButtons[i].Font.Style := [];
    AllButtons[i].Font.Color := clWindowText;
  end;

  Button.Font.Color := clBlue;
end;

procedure TForm1.DestacarModoHash(Botao: TButton);
begin
  btnTextHash.Font.Style := [];
  btnTextHash.Font.Color := clWindowText;
  btnFileHash.Font.Style := [];
  btnFileHash.Font.Color := clWindowText;
  Botao.Font.Color := clBlue;
end;

procedure TForm1.Base64ButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabBase64;
  HighlightActiveButton(Base64Button);
  memoInputBase64.Text := '';
  memoOutputBase64.Text := '';
end;

procedure TForm1.btnClearBase64Click(Sender: TObject);
begin
  memoInputBase64.Text := '';
  memoOutputBase64.Text := '';
end;

procedure TForm1.btnCopyBase64Click(Sender: TObject);
begin
  memoOutputBase64.SelectAll;
  memoOutputBase64.CopyToClipboard;
  memoOutputBase64.HideSelection := true;
end;

procedure TForm1.btnCopyHashClick(Sender: TObject);
begin
  memoTextOutputHash.SelectAll;
  memoTextOutputHash.CopyToClipboard;
  memoTextOutputHash.HideSelection := true;
end;

procedure TForm1.btnDecodeBase64Click(Sender: TObject);
begin
  try
    memoInputBase64.Text := uBase64.DecodeBase64(memoOutputBase64.Text,
      chkBase64Url.Checked);
  except
    on E: Exception do
    begin
      memoInputBase64.Text := '';
      ErrorTreatment('decodificação', E);
    end;
  end;
end;

procedure TForm1.btnEncodeBase64Click(Sender: TObject);
begin
  try
    memoOutputBase64.Text := uBase64.EncodeBase64(memoInputBase64.Text,
      chkBase64Url.Checked);
  except
    on E: Exception do
    begin
      memoOutputBase64.Text := '';
      ErrorTreatment('codificação', E);
    end;
  end;
end;

procedure TForm1.btnEncodeArquivoBase64Click(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Title := 'Selecione o arquivo';
    OpenDialog.Filter := 'Todos os arquivos (*.*)|*.*';
    OpenDialog.Options := OpenDialog.Options + [ofFileMustExist, ofPathMustExist];
    if not OpenDialog.Execute then
      Exit;
    Screen.Cursor := crHourGlass;
    try
      try
        memoOutputBase64.Text := uBase64.EncodeArquivoBase64(OpenDialog.FileName,
          chkBase64Url.Checked);
      finally
        Screen.Cursor := crDefault;
      end;
    except
      on E: Exception do
      begin
        memoOutputBase64.Text := '';
        ErrorTreatment('codificação do arquivo', E);
      end;
    end;
  finally
    OpenDialog.Free;
  end;
end;

procedure TForm1.btnDecodeArquivoBase64Click(Sender: TObject);
var
  SaveDialog: TSaveDialog;
begin
  SaveDialog := TSaveDialog.Create(nil);
  try
    SaveDialog.Title := 'Salvar arquivo decodificado';
    SaveDialog.Filter := 'Todos os arquivos (*.*)|*.*';
    SaveDialog.Options := SaveDialog.Options + [ofOverwritePrompt];
    if not SaveDialog.Execute then
      Exit;
    Screen.Cursor := crHourGlass;
    try
      try
        uBase64.GravarArquivoBase64(memoOutputBase64.Text, SaveDialog.FileName,
          chkBase64Url.Checked);
      finally
        Screen.Cursor := crDefault;
      end;
    except
      on E: Exception do
        ErrorTreatment('decodificação do arquivo', E);
    end;
  finally
    SaveDialog.Free;
  end;
end;

procedure TForm1.btnFileHashClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Title := 'Selecione o arquivo';
    OpenDialog.Filter := 'Todos os arquivos (*.*)|*.*';
    OpenDialog.Options := OpenDialog.Options + [ofFileMustExist, ofPathMustExist];
    if not OpenDialog.Execute then
      Exit;

    FArquivoHash := OpenDialog.FileName;
    FModoArquivoHash := True;
    DestacarModoHash(btnFileHash);
    memoTextInputHash.ReadOnly := True;
    memoTextInputHash.Text := FArquivoHash;
    memoTextOutputHash.Text := '';
  finally
    OpenDialog.Free;
  end;
end;

procedure TForm1.btnSelecionarArquivoClick(Sender: TObject);
var
  PastaDialog: TFileOpenDialog;
begin
  PastaDialog := TFileOpenDialog.Create(nil);
  try
    PastaDialog.Title := 'Selecione a pasta para compactar';
    PastaDialog.Options := [fdoPickFolders, fdoPathMustExist, fdoForceFileSystem];
    if PastaDialog.Execute then
    begin
      FPastaSelecionada := PastaDialog.FileName;
      lblStatusArquivo.AutoSize := False;
      lblStatusArquivo.ShowAccelChar := False;
      lblStatusArquivo.EllipsisPosition := epPathEllipsis;
      lblStatusArquivo.Anchors := [akLeft, akTop, akRight];
      lblStatusArquivo.Width := TabComp.ClientWidth - lblStatusArquivo.Left - 8;
      lblStatusArquivo.Caption := FPastaSelecionada;
      lblStatusCompressao.Caption := 'Compressão não concluída!';
    end;
  finally
    PastaDialog.Free;
  end;
end;

procedure TForm1.btnSalvarArquivoClick(Sender: TObject);
var
  SaveDialog: TSaveDialog;
  Qtd: Integer;
begin
  if Trim(FPastaSelecionada) = '' then
  begin
    ShowMessage('Selecione uma pasta antes de compactar.');
    Exit;
  end;

  if not DirectoryExists(FPastaSelecionada) then
  begin
    ShowMessage('A pasta selecionada não existe.');
    Exit;
  end;

  SaveDialog := TSaveDialog.Create(nil);
  try
    SaveDialog.Title := 'Salvar arquivo compactado';
    SaveDialog.Filter := 'Arquivo ZIP (*.zip)|*.zip';
    SaveDialog.DefaultExt := 'zip';
    SaveDialog.Options := SaveDialog.Options + [ofOverwritePrompt, ofExtensionDifferent];
    SaveDialog.InitialDir := ExtractFileDir(
      ExcludeTrailingPathDelimiter(FPastaSelecionada));
    SaveDialog.FileName := ExtractFileName(
      ExcludeTrailingPathDelimiter(FPastaSelecionada)) + '.zip';
    if not SaveDialog.Execute then
      Exit;

    lblStatusCompressao.Caption := 'Compactando...';
    lblStatusCompressao.Update;
    Screen.Cursor := crHourGlass;
    try
      try
        Qtd := uCompressao.CompactarPasta(FPastaSelecionada, SaveDialog.FileName);
      finally
        Screen.Cursor := crDefault;
      end;

      if Qtd = 0 then
      begin
        lblStatusCompressao.Caption := 'Compressão não concluída!';
        if FileExists(SaveDialog.FileName) then
          ShowMessage('A pasta não contém arquivos para compactar. ' +
            'O arquivo existente não foi alterado.')
        else
          ShowMessage('A pasta não contém arquivos para compactar.');
      end
      else if Qtd = 1 then
        lblStatusCompressao.Caption := '1 arquivo compactado.'
      else
        lblStatusCompressao.Caption := IntToStr(Qtd) + ' arquivos compactados.';
    except
      on E: Exception do
      begin
        lblStatusCompressao.Caption := 'Compressão não concluída!';
        ErrorTreatment('compactação', E);
      end;
    end;
  finally
    SaveDialog.Free;
  end;
end;

procedure TForm1.btnGenerateHashClick(Sender: TObject);
var
  Algoritmo: string;
begin
  if radTypeHash.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um algoritmo.');
    Exit;
  end;

  Algoritmo := radTypeHash.Items[radTypeHash.ItemIndex];
  try
    if FModoArquivoHash then
    begin
      if Trim(FArquivoHash) = '' then
      begin
        ShowMessage('Selecione um arquivo.');
        Exit;
      end;
      Screen.Cursor := crHourGlass;
      try
        memoTextOutputHash.Text := uHash.HashArquivo(FArquivoHash, Algoritmo);
      finally
        Screen.Cursor := crDefault;
      end;
    end
    else
      memoTextOutputHash.Text := uHash.HashTexto(memoTextInputHash.Text, Algoritmo);
  except
    on E: Exception do
    begin
      memoTextOutputHash.Text := '';
      if FModoArquivoHash then
        ErrorTreatment('leitura do arquivo', E)
      else
        ErrorTreatment('geração do hash', E);
    end;
  end;
  memoTextOutputHash.SetFocus;
end;

procedure TForm1.btnHmacClick(Sender: TObject);
begin
  try
    edtHmacSaida.Text := uHash.HmacSha256Texto(edtHmacMensagem.Text, edtHmacChave.Text,
      chkHmacHex.Checked, chkHmacBase64.Checked);
  except
    on E: Exception do
    begin
      edtHmacSaida.Text := '';
      ErrorTreatment('HMAC-SHA256', E);
    end;
  end;
end;

procedure TForm1.btnTextHashClick(Sender: TObject);
begin
  if FModoArquivoHash then
  begin
    memoTextInputHash.Text := '';
    memoTextOutputHash.Text := '';
  end;
  FModoArquivoHash := False;
  FArquivoHash := '';
  memoTextInputHash.ReadOnly := False;
  DestacarModoHash(btnTextHash);
  memoTextInputHash.SetFocus;
end;

procedure TForm1.btnClearHashClick(Sender: TObject);
begin
  memoTextInputHash.Text := '';
  memoTextOutputHash.Text := '';
  FModoArquivoHash := False;
  FArquivoHash := '';
  memoTextInputHash.ReadOnly := False;
  DestacarModoHash(btnTextHash);
end;

procedure TForm1.CalcButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabCalc;
  HighlightActiveButton(CalcButton);
end;

procedure TForm1.btnLimparBaseClick(Sender: TObject);
begin
  edtValorBase.Text := '';
  edtBinBase.Text := '';
  edtOctBase.Text := '';
  edtDecBase.Text := '';
  edtHexBase.Text := '';
  edtValorBase.SetFocus;
end;

procedure TForm1.btnConverterBaseClick(Sender: TObject);
const
  Bases: array[0..3] of Integer = (2, 8, 10, 16);
var
  Valor: UInt64;
begin
  if radBaseOrigem.ItemIndex < 0 then
  begin
    ShowMessage('Selecione a base de origem.');
    Exit;
  end;

  try
    Valor := uBaseNumerica.ValorDaBase(edtValorBase.Text,
      Bases[radBaseOrigem.ItemIndex]);
    edtBinBase.Text := uBaseNumerica.TextoDaBase(Valor, 2);
    edtOctBase.Text := uBaseNumerica.TextoDaBase(Valor, 8);
    edtDecBase.Text := uBaseNumerica.TextoDaBase(Valor, 10);
    edtHexBase.Text := uBaseNumerica.TextoDaBase(Valor, 16);
  except
    on E: Exception do
    begin
      edtBinBase.Text := '';
      edtOctBase.Text := '';
      edtDecBase.Text := '';
      edtHexBase.Text := '';
      ErrorTreatment('conversão de base', E);
    end;
  end;
end;

procedure TForm1.CompButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabComp;
  HighlightActiveButton(CompButton);
end;

procedure TForm1.btnSelecionarZipClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Title := 'Selecione o arquivo ZIP';
    OpenDialog.Filter := 'Arquivo ZIP (*.zip)|*.zip';
    OpenDialog.Options := OpenDialog.Options + [ofFileMustExist, ofPathMustExist];
    if not OpenDialog.Execute then
      Exit;
    FArquivoZipExtrair := OpenDialog.FileName;
    lblStatusZip.Caption := FArquivoZipExtrair;
    lblStatusExtracao.Caption := 'Extração não concluída!';
  finally
    OpenDialog.Free;
  end;
end;

procedure TForm1.btnSelecionarDestinoClick(Sender: TObject);
var
  PastaDialog: TFileOpenDialog;
begin
  PastaDialog := TFileOpenDialog.Create(nil);
  try
    PastaDialog.Title := 'Selecione a pasta de destino';
    PastaDialog.Options := [fdoPickFolders, fdoPathMustExist, fdoForceFileSystem];
    if not PastaDialog.Execute then
      Exit;
    FPastaDestinoExtrair := PastaDialog.FileName;
    lblStatusDestino.Caption := FPastaDestinoExtrair;
    lblStatusExtracao.Caption := 'Extração não concluída!';
  finally
    PastaDialog.Free;
  end;
end;

procedure TForm1.btnExtrairZipClick(Sender: TObject);
var
  Qtd: Integer;
begin
  if Trim(FArquivoZipExtrair) = '' then
  begin
    ShowMessage('Selecione um arquivo ZIP.');
    Exit;
  end;
  if Trim(FPastaDestinoExtrair) = '' then
  begin
    ShowMessage('Selecione a pasta de destino.');
    Exit;
  end;

  lblStatusExtracao.Caption := 'Extraindo...';
  lblStatusExtracao.Update;
  Screen.Cursor := crHourGlass;
  try
    try
      Qtd := uCompressao.ExtrairZip(FArquivoZipExtrair, FPastaDestinoExtrair,
        chkSubstituirZip.Checked);
    finally
      Screen.Cursor := crDefault;
    end;
    if Qtd = 0 then
      lblStatusExtracao.Caption := 'Nenhum arquivo no ZIP.'
    else if Qtd = 1 then
      lblStatusExtracao.Caption := '1 arquivo extraído.'
    else
      lblStatusExtracao.Caption := IntToStr(Qtd) + ' arquivos extraídos.';
  except
    on E: Exception do
    begin
      lblStatusExtracao.Caption := 'Extração não concluída!';
      ErrorTreatment('extração', E);
    end;
  end;
end;

procedure TForm1.TextoButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabTexto;
  HighlightActiveButton(TextoButton);
end;

procedure TForm1.SenhaButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabSenha;
  HighlightActiveButton(SenhaButton);
end;

procedure TForm1.btnGerarSenhaClick(Sender: TObject);
var
  Classes: TClassesSenha;
  N: Integer;
begin
  try
    N := StrToInt(Trim(edtSenhaTamanho.Text));
    case radSenhaModo.ItemIndex of
      1:
        edtSenhaSaida.Text := uSenha.GerarTokenHex(N);
      2:
        edtSenhaSaida.Text := uSenha.GerarTokenBase64Url(N);
    else
      begin
        Classes := [];
        if chkSenhaMaiuscula.Checked then
          Include(Classes, csMaiuscula);
        if chkSenhaMinuscula.Checked then
          Include(Classes, csMinuscula);
        if chkSenhaDigito.Checked then
          Include(Classes, csDigito);
        if chkSenhaSimbolo.Checked then
          Include(Classes, csSimbolo);
        edtSenhaSaida.Text := uSenha.GerarSenha(N, Classes, chkSenhaAmbiguo.Checked);
      end;
    end;
  except
    on E: Exception do
    begin
      edtSenhaSaida.Text := '';
      ErrorTreatment('geração da senha', E);
    end;
  end;
end;

procedure TForm1.btnCopiarSenhaClick(Sender: TObject);
begin
  edtSenhaSaida.SelectAll;
  edtSenhaSaida.CopyToClipboard;
end;

procedure TForm1.JwtButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabJwt;
  HighlightActiveButton(JwtButton);
end;

procedure TForm1.LinhasButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabLinhas;
  HighlightActiveButton(LinhasButton);
end;

procedure TForm1.LimparJwt;
begin
  lblJwtAlg.Caption := 'alg:';
  lblJwtTyp.Caption := 'typ:';
  lblJwtExp.Caption := 'exp:';
  lblJwtIat.Caption := 'iat:';
  lblJwtNbf.Caption := 'nbf:';
  memoJwtCab.Text := '';
  memoJwtPay.Text := '';
end;

function LinhaTempo(const Nome: string; const Campo: TCampoTempo; MostrarValidade: Boolean;
  Expirado: Boolean): string;
begin
  if not Campo.Presente then
    Exit(Nome + ': (ausente)');
  Result := Nome + ': ' + Campo.TextoUtc + ' UTC';
  if MostrarValidade then
  begin
    if Expirado then
      Result := Result + ' (expirado)'
    else
      Result := Result + ' (válido)';
  end;
end;

procedure TForm1.btnLerJwtClick(Sender: TObject);
var
  J: TJwtLido;
begin
  try
    J := uJwt.LerJwt(memoJwtEntrada.Text, uJwt.AgoraUnixUtc);
    lblJwtAlg.Caption := 'alg: ' + J.Alg;
    if J.Typ = '' then
      lblJwtTyp.Caption := 'typ: (ausente)'
    else
      lblJwtTyp.Caption := 'typ: ' + J.Typ;
    lblJwtExp.Caption := LinhaTempo('exp', J.Exp, True, J.Expirado);
    lblJwtIat.Caption := LinhaTempo('iat', J.Iat, False, False);
    lblJwtNbf.Caption := LinhaTempo('nbf', J.Nbf, False, False);
    memoJwtCab.Text := J.Cabecalho;
    memoJwtPay.Text := J.Payload;
  except
    on E: Exception do
    begin
      LimparJwt;
      ErrorTreatment('leitura do JWT', E);
    end;
  end;
end;

procedure TForm1.btnUrlEncodeClick(Sender: TObject);
begin
  try
    edtUrlSaida.Text := uTexto.CodificarUrl(edtUrlEntrada.Text);
  except
    on E: Exception do
    begin
      edtUrlSaida.Text := '';
      ErrorTreatment('codificação de URL', E);
    end;
  end;
end;

procedure TForm1.btnUrlDecodeClick(Sender: TObject);
begin
  try
    edtUrlSaida.Text := uTexto.DecodificarUrl(edtUrlEntrada.Text);
  except
    on E: Exception do
    begin
      edtUrlSaida.Text := '';
      ErrorTreatment('decodificação de URL', E);
    end;
  end;
end;

procedure TForm1.btnUuidTextoClick(Sender: TObject);
begin
  try
    edtUuidTexto.Text := uTexto.NovoUUID;
  except
    on E: Exception do
      ErrorTreatment('geração do UUID', E);
  end;
end;

function MilissegundosUnix(Formulario: TForm1): Boolean;
begin
  Result := Formulario.radUnixTexto.ItemIndex = 1;
end;

procedure TForm1.btnUnixParaDataClick(Sender: TObject);
var
  Valor: Int64;
begin
  if radUnixTexto.ItemIndex < 0 then
  begin
    ShowMessage('Selecione segundos ou milissegundos.');
    Exit;
  end;
  try
    Valor := StrToInt64(Trim(edtUnixTexto.Text));
    edtDataUtc.Text := uTexto.TextoDeUnix(Valor, MilissegundosUnix(Self));
  except
    on E: Exception do
    begin
      edtDataUtc.Text := '';
      ErrorTreatment('conversão do timestamp', E);
    end;
  end;
end;

procedure TForm1.btnDataParaUnixClick(Sender: TObject);
begin
  if radUnixTexto.ItemIndex < 0 then
  begin
    ShowMessage('Selecione segundos ou milissegundos.');
    Exit;
  end;
  try
    edtUnixTexto.Text := IntToStr(uTexto.UnixDeTexto(edtDataUtc.Text,
      MilissegundosUnix(Self)));
  except
    on E: Exception do
    begin
      edtUnixTexto.Text := '';
      ErrorTreatment('conversão da data UTC', E);
    end;
  end;
end;

procedure TForm1.btnJsonIndentarClick(Sender: TObject);
begin
  try
    memoJsonSaida.Text := uTexto.JsonReformatar(memoJsonEntrada.Text, True);
  except
    on E: Exception do
    begin
      memoJsonSaida.Text := '';
      ErrorTreatment('formatação do JSON', E);
    end;
  end;
end;

procedure TForm1.btnJsonCompactarClick(Sender: TObject);
begin
  try
    memoJsonSaida.Text := uTexto.JsonReformatar(memoJsonEntrada.Text, False);
  except
    on E: Exception do
    begin
      memoJsonSaida.Text := '';
      ErrorTreatment('formatação do JSON', E);
    end;
  end;
end;

procedure TForm1.MostrarFinal;
begin
  if FNomeArquivoFinal = '' then
    lblStatusFinal.Caption := 'Abra um arquivo para detectar o final.'
  else
    lblStatusFinal.Caption := uLinhas.NomeFinalLinha(uLinhas.DetectarFinalLinha(FTextoFinal)) +
      ' — ' + ExtractFileName(FNomeArquivoFinal);
  memoFinal.Text := FTextoFinal;
end;

procedure TForm1.btnAbrirFinalClick(Sender: TObject);
var
  Dialogo: TOpenDialog;
begin
  Dialogo := TOpenDialog.Create(nil);
  try
    Dialogo.Title := 'Selecione o arquivo de texto';
    Dialogo.Filter := 'Texto (*.txt)|*.txt|Todos os arquivos (*.*)|*.*';
    Dialogo.Options := Dialogo.Options + [ofFileMustExist, ofPathMustExist];
    if not Dialogo.Execute then
      Exit;
    Screen.Cursor := crHourGlass;
    try
      try
        FTextoFinal := uLinhas.LerTextoArquivo(Dialogo.FileName);
        FNomeArquivoFinal := Dialogo.FileName;
        MostrarFinal;
      except
        on E: Exception do
        begin
          FTextoFinal := '';
          FNomeArquivoFinal := '';
          MostrarFinal;
          ErrorTreatment('leitura do arquivo', E);
        end;
      end;
    finally
      Screen.Cursor := crDefault;
    end;
  finally
    Dialogo.Free;
  end;
end;

procedure TForm1.btnConverterFinalClick(Sender: TObject);
var
  Destino: TFinalLinha;
begin
  if FNomeArquivoFinal = '' then
  begin
    ShowMessage('Abra um arquivo primeiro.');
    Exit;
  end;
  case radFinalLinha.ItemIndex of
    0: Destino := flCRLF;
    1: Destino := flLF;
    2: Destino := flCR;
  else
    begin
      ShowMessage('Selecione o final de linha.');
      Exit;
    end;
  end;
  try
    FTextoFinal := uLinhas.ConverterFinalLinha(FTextoFinal, Destino);
    MostrarFinal;
  except
    on E: Exception do
      ErrorTreatment('conversão do final de linha', E);
  end;
end;

procedure TForm1.btnSalvarFinalClick(Sender: TObject);
var
  Dialogo: TSaveDialog;
begin
  if FNomeArquivoFinal = '' then
  begin
    ShowMessage('Abra um arquivo primeiro.');
    Exit;
  end;
  Dialogo := TSaveDialog.Create(nil);
  try
    Dialogo.Title := 'Salvar o arquivo de texto';
    Dialogo.Filter := 'Texto (*.txt)|*.txt|Todos os arquivos (*.*)|*.*';
    Dialogo.Options := Dialogo.Options + [ofOverwritePrompt, ofPathMustExist];
    Dialogo.FileName := FNomeArquivoFinal;
    if not Dialogo.Execute then
      Exit;
    Screen.Cursor := crHourGlass;
    try
      try
        uLinhas.GravarTextoArquivo(Dialogo.FileName, FTextoFinal);
        FNomeArquivoFinal := Dialogo.FileName;
        MostrarFinal;
      except
        on E: Exception do
          ErrorTreatment('gravação do arquivo', E);
      end;
    finally
      Screen.Cursor := crDefault;
    end;
  finally
    Dialogo.Free;
  end;
end;

procedure TForm1.btnContarTextoClick(Sender: TObject);
var
  C: TContagem;
begin
  try
    C := uLinhas.ContarTexto(memoContagem.Text);
    lblResultadoContagem.Caption := IntToStr(C.Caracteres) + ' caracteres, ' +
      IntToStr(C.Palavras) + ' palavras, ' + IntToStr(C.Linhas) + ' linhas, ' +
      IntToStr(C.BytesUtf8) + ' bytes UTF-8';
  except
    on E: Exception do
    begin
      lblResultadoContagem.Caption := '';
      ErrorTreatment('contagem do texto', E);
    end;
  end;
end;

procedure TForm1.btnDiffTextoClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  try
    try
      memoDiffSaida.Text := uLinhas.DiffTexto(memoDiffA.Text, memoDiffB.Text,
        chkDiffEspaco.Checked, chkDiffCaixa.Checked);
    except
      on E: Exception do
      begin
        memoDiffSaida.Text := '';
        ErrorTreatment('diff', E);
      end;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TForm1.HashButtonClick(Sender: TObject);
begin
  MainClient.ActivePage := TabHash;
  HighlightActiveButton(HashButton);
  FModoArquivoHash := False;
  FArquivoHash := '';
  memoTextInputHash.ReadOnly := False;
  DestacarModoHash(btnTextHash);
  memoTextInputHash.Text := '';
  memoTextOutputHash.Text := '';
  memoTextInputHash.SetFocus;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  MainClient.Style := tsFlatButtons;

  MainPanel.Width := 150;
  MainPanel.Align := alLeft;
  MainPanel.BevelOuter := bvNone;

  Base64Button.Align := alTop;
  Base64Button.Height := 40;
  Base64Button.AlignWithMargins := true;
  Base64Button.Margins.Top := 5;
  Base64Button.Margins.Left := 5;
  Base64Button.Margins.Right := 5;

  CalcButton.Align := alTop;
  CalcButton.Height := 40;
  CalcButton.AlignWithMargins := true;
  CalcButton.Margins.Top := 5;
  CalcButton.Margins.Left := 5;
  CalcButton.Margins.Right := 5;

  HashButton.Align := alTop;
  HashButton.Height := 40;
  HashButton.AlignWithMargins := true;
  HashButton.Margins.Top := 5;
  HashButton.Margins.Left := 5;
  HashButton.Margins.Right := 5;

  CompButton.Align := alTop;
  CompButton.Height := 40;
  CompButton.AlignWithMargins := true;
  CompButton.Margins.Top := 5;
  CompButton.Margins.Left := 5;
  CompButton.Margins.Right := 5;

  TextoButton.Align := alTop;
  TextoButton.Height := 40;
  TextoButton.AlignWithMargins := true;
  TextoButton.Margins.Top := 5;
  TextoButton.Margins.Left := 5;
  TextoButton.Margins.Right := 5;

  SenhaButton.Align := alTop;
  SenhaButton.Height := 40;
  SenhaButton.AlignWithMargins := true;
  SenhaButton.Margins.Top := 5;
  SenhaButton.Margins.Left := 5;
  SenhaButton.Margins.Right := 5;

  JwtButton.Align := alTop;
  JwtButton.Height := 40;
  JwtButton.AlignWithMargins := true;
  JwtButton.Margins.Top := 5;
  JwtButton.Margins.Left := 5;
  JwtButton.Margins.Right := 5;

  LinhasButton.Align := alTop;
  LinhasButton.Height := 40;
  LinhasButton.AlignWithMargins := true;
  LinhasButton.Margins.Top := 5;
  LinhasButton.Margins.Left := 5;
  LinhasButton.Margins.Right := 5;

  MainClient.ActivePageIndex := 0;
  HighlightActiveButton(Base64Button);

  lblStatusArquivo.AutoSize := False;
  lblStatusArquivo.ShowAccelChar := False;
  lblStatusArquivo.EllipsisPosition := epPathEllipsis;
  lblStatusArquivo.Anchors := [akLeft, akTop, akRight];
  lblStatusArquivo.Width := TabComp.ClientWidth - lblStatusArquivo.Left - 8;
end;

{$R *.dfm}

end.
