program DevTools;

uses
  Vcl.Forms,
  frmPrincipal in 'Forms\frmPrincipal.pas' {Form1},
  uBase64 in 'Units\uBase64.pas',
  uCompressao in 'Units\uCompressao.pas',
  uHash in 'Units\uHash.pas',
  uBaseNumerica in 'Units\uBaseNumerica.pas',
  uTexto in 'Units\uTexto.pas',
  uSenha in 'Units\uSenha.pas',
  uJwt in 'Units\uJwt.pas',
  uLinhas in 'Units\uLinhas.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'DevTools';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
