{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}
program TestBaseNumerica;

uses
  SysUtils, uBaseNumerica;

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

procedure EsperaErro(const Texto: string; Base: Integer; const Trecho: string);
var
  Viu: Boolean;
begin
  Viu := False;
  try
    ValorDaBase(Texto, Base);
  except
    on E: Exception do
    begin
      Viu := Pos(Trecho, E.Message) > 0;
      if not Viu then
        Falhar(Trecho + ' nao apareceu em: ' + E.Message);
    end;
  end;
  if not Viu then
    Falhar('deveria falhar: ' + Texto);
end;

procedure IdaEVolta(const Valor: UInt64);
var
  Base: Integer;
begin
  for Base in [2, 8, 10, 16] do
    Verificar(ValorDaBase(TextoDaBase(Valor, Base), Base) = Valor,
      'ida e volta ' + IntToStr(Base) + ' de ' + TextoDaBase(Valor, 10));
end;

begin
  EsperaErro('', 10, 'Informe');
  EsperaErro('   ', 16, 'Informe');
  EsperaErro('-1', 10, 'sinal');
  EsperaErro('+1', 10, 'sinal');
  EsperaErro('2', 2, 'base');
  EsperaErro('8', 8, 'base');
  EsperaErro('g', 16, 'base');
  EsperaErro('0x', 16, 'Informe');
  EsperaErro('0b', 2, 'Informe');
  EsperaErro('0x10', 10, 'prefixo');
  EsperaErro('0b10', 16, 'prefixo');
  EsperaErro('18446744073709551616', 10, '64 bits');
  EsperaErro('10000000000000000', 16, '64 bits');
  EsperaErro('1' + StringOfChar('0', 64), 2, '64 bits');
  EsperaErro('3', 99, 'suportada');

  Verificar(ValorDaBase('0', 10) = 0, 'zero');
  Verificar(ValorDaBase('010', 10) = 10, 'zero a esquerda nao e octal');
  Verificar(ValorDaBase('1010', 2) = 10, 'binario');
  Verificar(ValorDaBase('0b1010', 2) = 10, 'prefixo 0b');
  Verificar(ValorDaBase('0B1010', 2) = 10, 'prefixo 0B');
  Verificar(ValorDaBase('17', 8) = 15, 'octal');
  Verificar(ValorDaBase('0o10', 8) = 8, 'prefixo 0o');
  Verificar(ValorDaBase('255', 10) = 255, 'decimal');
  Verificar(ValorDaBase('ff', 16) = 255, 'hex');
  Verificar(ValorDaBase('  0xFF  ', 16) = 255, 'prefixo 0x e espacos');
  Verificar(ValorDaBase('0X00ff', 16) = 255, 'prefixo e zeros');

  Verificar(TextoDaBase(0, 2) = '0', 'texto zero');
  Verificar(TextoDaBase(10, 2) = '1010', 'texto binario');
  Verificar(TextoDaBase(15, 8) = '17', 'texto octal');
  Verificar(TextoDaBase(255, 10) = '255', 'texto decimal');
  Verificar(TextoDaBase(255, 16) = 'ff', 'texto hex');
  Verificar(TextoDaBase(High(UInt64), 16) = 'ffffffffffffffff', 'hex maximo');
  Verificar(TextoDaBase(High(UInt64), 10) = '18446744073709551615', 'dec maximo');
  Verificar(ValorDaBase('ffffffffffffffff', 16) = High(UInt64), 'valor maximo hex');
  Verificar(ValorDaBase('18446744073709551615', 10) = High(UInt64), 'valor maximo dec');
  Verificar(ValorDaBase(StringOfChar('1', 64), 2) = High(UInt64), 'valor maximo bin');

  IdaEVolta(0);
  IdaEVolta(1);
  IdaEVolta(255);
  IdaEVolta(High(UInt64));
  Writeln('OK');
end.
