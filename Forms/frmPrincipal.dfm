object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'DevTools'
  ClientHeight = 640
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object MainPanel: TPanel
    Left = 0
    Top = 0
    Width = 193
    Height = 640
    Align = alLeft
    TabOrder = 0
    object Base64Button: TButton
      AlignWithMargins = True
      Left = 4
      Top = 4
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Base64 Converter'
      TabOrder = 0
      OnClick = Base64ButtonClick
    end
    object CalcButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 43
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Calculadora'
      TabOrder = 1
      OnClick = CalcButtonClick
    end
    object HashButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 82
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Hash'
      TabOrder = 2
      OnClick = HashButtonClick
    end
    object CompButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 121
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Comprimir Arquivos'
      TabOrder = 3
      OnClick = CompButtonClick
    end
    object TextoButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 160
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Texto'
      TabOrder = 4
      OnClick = TextoButtonClick
    end
    object SenhaButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 199
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Senha'
      TabOrder = 5
      OnClick = SenhaButtonClick
    end
    object JwtButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 238
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'JWT'
      TabOrder = 6
      OnClick = JwtButtonClick
    end
    object LinhasButton: TButton
      AlignWithMargins = True
      Left = 4
      Top = 277
      Width = 185
      Height = 33
      Align = alTop
      Caption = 'Linhas'
      TabOrder = 7
      OnClick = LinhasButtonClick
    end
  end
  object MainClient: TPageControl
    Left = 193
    Top = 0
    Width = 431
    Height = 640
    ActivePage = TabBase64
    Align = alClient
    TabOrder = 1
    object TabBase64: TTabSheet
      Caption = 'B64'
      TabVisible = False
      object lblTitleBase64: TLabel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 151
        Height = 30
        AutoSize = False
        Caption = 'Conversor de Base 64'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblInputBase64: TLabel
        AlignWithMargins = True
        Left = 40
        Top = 60
        Width = 31
        Height = 15
        Caption = 'Input:'
      end
      object lblOutputBase64: TLabel
        Left = 40
        Top = 230
        Width = 41
        Height = 15
        Caption = 'Output:'
      end
      object memoInputBase64: TMemo
        AlignWithMargins = True
        Left = 30
        Top = 80
        Width = 370
        Height = 90
        Hint = 'Adicione o texto para converter'
        Ctl3D = True
        Lines.Strings = (
          'memoInput')
        ParentCtl3D = False
        ParentShowHint = False
        ShowHint = True
        TabOrder = 1
      end
      object memoOutputBase64: TMemo
        Left = 30
        Top = 250
        Width = 370
        Height = 90
        Lines.Strings = (
          'memoOutput')
        ParentShowHint = False
        ShowHint = False
        TabOrder = 0
      end
      object btnEncodeBase64: TButton
        Left = 30
        Top = 190
        Width = 75
        Height = 25
        Caption = 'Encode'
        TabOrder = 2
        OnClick = btnEncodeBase64Click
      end
      object btnDecodeBase64: TButton
        Left = 128
        Top = 190
        Width = 75
        Height = 25
        Caption = 'Decode'
        TabOrder = 3
        OnClick = btnDecodeBase64Click
      end
      object btnCopyBase64: TButton
        Left = 224
        Top = 190
        Width = 75
        Height = 25
        Caption = 'Copy'
        TabOrder = 4
        OnClick = btnCopyBase64Click
      end
      object btnClearBase64: TButton
        Left = 320
        Top = 190
        Width = 75
        Height = 25
        Caption = 'Clear'
        TabOrder = 5
        OnClick = btnClearBase64Click
      end
      object chkBase64Url: TCheckBox
        Left = 200
        Top = 56
        Width = 97
        Height = 17
        Caption = 'Base64url'
        TabOrder = 6
      end
      object btnEncodeArquivoBase64: TButton
        Left = 30
        Top = 348
        Width = 140
        Height = 25
        Caption = 'Encode file'
        TabOrder = 7
        OnClick = btnEncodeArquivoBase64Click
      end
      object btnDecodeArquivoBase64: TButton
        Left = 180
        Top = 348
        Width = 140
        Height = 25
        Caption = 'Decode file'
        TabOrder = 8
        OnClick = btnDecodeArquivoBase64Click
      end
    end
    object TabCalc: TTabSheet
      Caption = 'Calc'
      ImageIndex = 1
      TabVisible = False
      object lblTitleBase: TLabel
        Left = 0
        Top = 0
        Width = 143
        Height = 21
        Caption = 'Conversor de bases'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblInputBase: TLabel
        Left = 40
        Top = 40
        Width = 48
        Height = 15
        Caption = 'Entrada:'
      end
      object lblBinBase: TLabel
        Left = 40
        Top = 220
        Width = 42
        Height = 15
        Caption = 'Bin'#225'rio:'
      end
      object lblOctBase: TLabel
        Left = 40
        Top = 268
        Width = 35
        Height = 15
        Caption = 'Octal:'
      end
      object lblDecBase: TLabel
        Left = 40
        Top = 316
        Width = 49
        Height = 15
        Caption = 'Decimal:'
      end
      object lblHexBase: TLabel
        Left = 40
        Top = 364
        Width = 75
        Height = 15
        Caption = 'Hexadecimal:'
      end
      object edtValorBase: TEdit
        Left = 40
        Top = 58
        Width = 350
        Height = 23
        Hint = 'Prefixos 0b, 0o e 0x apenas na base correspondente. Sem sinal.'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 0
      end
      object radBaseOrigem: TRadioGroup
        Left = 40
        Top = 96
        Width = 350
        Height = 72
        Caption = 'Base de origem'
        Columns = 2
        ItemIndex = 2
        Items.Strings = (
          'Bin'#225'rio'
          'Octal'
          'Decimal'
          'Hexadecimal')
        TabOrder = 1
      end
      object btnConverterBase: TButton
        Left = 40
        Top = 180
        Width = 110
        Height = 25
        Caption = 'Converter'
        Default = True
        TabOrder = 2
        OnClick = btnConverterBaseClick
      end
      object btnLimparBase: TButton
        Left = 160
        Top = 180
        Width = 110
        Height = 25
        Caption = 'Limpar'
        TabOrder = 3
        OnClick = btnLimparBaseClick
      end
      object edtBinBase: TEdit
        Left = 40
        Top = 238
        Width = 350
        Height = 23
        ReadOnly = True
        TabOrder = 4
        TabStop = False
      end
      object edtOctBase: TEdit
        Left = 40
        Top = 286
        Width = 350
        Height = 23
        ReadOnly = True
        TabOrder = 5
        TabStop = False
      end
      object edtDecBase: TEdit
        Left = 40
        Top = 334
        Width = 350
        Height = 23
        ReadOnly = True
        TabOrder = 6
        TabStop = False
      end
      object edtHexBase: TEdit
        Left = 40
        Top = 382
        Width = 350
        Height = 23
        ReadOnly = True
        TabOrder = 7
        TabStop = False
      end
    end
    object TabHash: TTabSheet
      Caption = 'Hash'
      ImageIndex = 2
      TabVisible = False
      object lblHashTitleHash: TLabel
        AlignWithMargins = True
        Left = 0
        Top = 0
        Width = 132
        Height = 21
        Caption = 'Conversor de Hash'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblTypeSelectHash: TLabel
        Left = 40
        Top = 30
        Width = 97
        Height = 17
        Caption = 'Tipo de Entrada:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblSelectHash: TLabel
        Left = 40
        Top = 80
        Width = 48
        Height = 17
        Caption = 'Entrada:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblAlgoritmHash: TLabel
        Left = 40
        Top = 175
        Width = 61
        Height = 17
        Caption = 'Algoritmo:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblResultHash: TLabel
        Left = 40
        Top = 315
        Width = 61
        Height = 17
        Caption = 'Resultado:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object btnTextHash: TButton
        Left = 60
        Top = 50
        Width = 75
        Height = 25
        Caption = 'Texto'
        TabOrder = 0
        OnClick = btnTextHashClick
      end
      object btnFileHash: TButton
        Left = 160
        Top = 50
        Width = 75
        Height = 25
        Caption = 'Arquivo'
        TabOrder = 1
        OnClick = btnFileHashClick
      end
      object memoTextInputHash: TMemo
        Left = 40
        Top = 103
        Width = 353
        Height = 66
        Lines.Strings = (
          'memoTextInput')
        TabOrder = 2
      end
      object btnGenerateHash: TButton
        Left = 60
        Top = 278
        Width = 141
        Height = 25
        Caption = 'Gerar Hash'
        TabOrder = 3
        OnClick = btnGenerateHashClick
      end
      object btnClearHash: TButton
        Left = 228
        Top = 278
        Width = 141
        Height = 25
        Caption = 'Clear'
        TabOrder = 4
        OnClick = btnClearHashClick
      end
      object memoTextOutputHash: TMemo
        Left = 40
        Top = 340
        Width = 353
        Height = 68
        Lines.Strings = (
          'memoTextOutput')
        TabOrder = 5
      end
      object btnCopyHash: TButton
        Left = 320
        Top = 340
        Width = 73
        Height = 24
        Caption = 'Copy'
        TabOrder = 6
        OnClick = btnCopyHashClick
      end
      object radTypeHash: TRadioGroup
        Left = 40
        Top = 198
        Width = 353
        Height = 60
        Columns = 3
        Items.Strings = (
          'MD5'
          'SHA-1'
          'SHA-256'
          'SHA-384'
          'SHA-512'
          'CRC32')
        ShowFrame = False
        TabOrder = 7
      end
      object lblHmacTitulo: TLabel
        Left = 40
        Top = 416
        Width = 112
        Height = 21
        Caption = 'HMAC-SHA256'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblHmacMensagem: TLabel
        Left = 40
        Top = 444
        Width = 61
        Height = 15
        Caption = 'Mensagem:'
      end
      object lblHmacChave: TLabel
        Left = 40
        Top = 472
        Width = 38
        Height = 15
        Caption = 'Chave:'
      end
      object edtHmacMensagem: TEdit
        Left = 110
        Top = 440
        Width = 280
        Height = 23
        TabOrder = 8
      end
      object edtHmacChave: TEdit
        Left = 110
        Top = 468
        Width = 280
        Height = 23
        TabOrder = 9
      end
      object chkHmacHex: TCheckBox
        Left = 110
        Top = 496
        Width = 150
        Height = 17
        Caption = 'Chave em hexadecimal'
        TabOrder = 10
      end
      object chkHmacBase64: TCheckBox
        Left = 270
        Top = 496
        Width = 110
        Height = 17
        Caption = 'Sa'#237'da Base64'
        TabOrder = 11
      end
      object btnHmac: TButton
        Left = 110
        Top = 520
        Width = 120
        Height = 25
        Caption = 'Gerar HMAC'
        TabOrder = 12
        OnClick = btnHmacClick
      end
      object edtHmacSaida: TEdit
        Left = 110
        Top = 552
        Width = 280
        Height = 23
        ReadOnly = True
        TabOrder = 13
        TabStop = False
      end
    end
    object TabComp: TTabSheet
      Caption = 'Comp'
      ImageIndex = 3
      TabVisible = False
      object lblCompArquivos: TLabel
        Left = 2
        Top = 1
        Width = 172
        Height = 21
        Caption = 'Compressor de Arquivos'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblStatusArquivo: TLabel
        Left = 192
        Top = 84
        Width = 231
        Height = 15
        Anchors = [akLeft, akTop, akRight]
        AutoSize = False
        Caption = 'Nenhuma pasta selecionada!'
        EllipsisPosition = epPathEllipsis
        ShowAccelChar = False
      end
      object lblStatusCompressao: TLabel
        Left = 192
        Top = 188
        Width = 147
        Height = 15
        Caption = 'Compress'#227'o n'#227'o conclu'#237'da!'
      end
      object btnSelecionarArquivo: TButton
        Left = 64
        Top = 80
        Width = 110
        Height = 25
        Caption = 'Selecionar Pasta'
        TabOrder = 0
        OnClick = btnSelecionarArquivoClick
      end
      object btnSalvarArquivo: TButton
        Left = 64
        Top = 184
        Width = 110
        Height = 25
        Caption = 'Salvar Arquivo'
        TabOrder = 1
        OnClick = btnSalvarArquivoClick
      end
      object lblExtrairTitulo: TLabel
        Left = 2
        Top = 240
        Width = 82
        Height = 21
        Caption = 'Extrair ZIP'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblStatusZip: TLabel
        Left = 210
        Top = 284
        Width = 190
        Height = 15
        AutoSize = False
        Caption = 'Nenhum ZIP selecionado!'
        EllipsisPosition = epPathEllipsis
        ShowAccelChar = False
      end
      object lblStatusDestino: TLabel
        Left = 210
        Top = 324
        Width = 190
        Height = 15
        AutoSize = False
        Caption = 'Nenhuma pasta de destino!'
        EllipsisPosition = epPathEllipsis
        ShowAccelChar = False
      end
      object lblStatusExtracao: TLabel
        Left = 210
        Top = 400
        Width = 190
        Height = 15
        AutoSize = False
        Caption = 'Extra'#231#227'o n'#227'o conclu'#237'da!'
        ShowAccelChar = False
      end
      object btnSelecionarZip: TButton
        Left = 64
        Top = 280
        Width = 140
        Height = 25
        Caption = 'Selecionar ZIP'
        TabOrder = 2
        OnClick = btnSelecionarZipClick
      end
      object btnSelecionarDestino: TButton
        Left = 64
        Top = 320
        Width = 140
        Height = 25
        Caption = 'Pasta de destino'
        TabOrder = 3
        OnClick = btnSelecionarDestinoClick
      end
      object chkSubstituirZip: TCheckBox
        Left = 64
        Top = 360
        Width = 220
        Height = 17
        Caption = 'Substituir arquivos existentes'
        TabOrder = 4
      end
      object btnExtrairZip: TButton
        Left = 64
        Top = 396
        Width = 140
        Height = 25
        Caption = 'Extrair'
        TabOrder = 5
        OnClick = btnExtrairZipClick
      end
    end
    object TabTexto: TTabSheet
      Caption = 'Texto'
      ImageIndex = 4
      TabVisible = False
      object lblTitleTexto: TLabel
        Left = 8
        Top = 0
        Width = 148
        Height = 21
        Caption = 'Utilit'#225'rios de texto'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblUrlTexto: TLabel
        Left = 8
        Top = 28
        Width = 24
        Height = 15
        Caption = 'URL'
      end
      object lblUuidTexto: TLabel
        Left = 8
        Top = 164
        Width = 31
        Height = 15
        Caption = 'UUID'
      end
      object lblUnixTexto: TLabel
        Left = 8
        Top = 220
        Width = 62
        Height = 15
        Caption = 'Unix (UTC)'
      end
      object lblJsonTexto: TLabel
        Left = 8
        Top = 360
        Width = 28
        Height = 15
        Caption = 'JSON'
      end
      object edtUrlEntrada: TEdit
        Left = 8
        Top = 46
        Width = 390
        Height = 23
        TabOrder = 0
      end
      object btnUrlEncode: TButton
        Left = 8
        Top = 76
        Width = 100
        Height = 25
        Caption = 'Codificar'
        TabOrder = 1
        OnClick = btnUrlEncodeClick
      end
      object btnUrlDecode: TButton
        Left = 116
        Top = 76
        Width = 100
        Height = 25
        Caption = 'Decodificar'
        TabOrder = 2
        OnClick = btnUrlDecodeClick
      end
      object edtUrlSaida: TEdit
        Left = 8
        Top = 108
        Width = 390
        Height = 23
        ReadOnly = True
        TabOrder = 3
        TabStop = False
      end
      object btnUuidTexto: TButton
        Left = 8
        Top = 182
        Width = 75
        Height = 25
        Caption = 'Gerar'
        TabOrder = 4
        OnClick = btnUuidTextoClick
      end
      object edtUuidTexto: TEdit
        Left = 92
        Top = 182
        Width = 306
        Height = 23
        ReadOnly = True
        TabOrder = 5
        TabStop = False
      end
      object radUnixTexto: TRadioGroup
        Left = 8
        Top = 240
        Width = 250
        Height = 42
        Columns = 2
        ItemIndex = 0
        Items.Strings = (
          'Segundos'
          'Milissegundos')
        TabOrder = 6
      end
      object edtUnixTexto: TEdit
        Left = 8
        Top = 290
        Width = 150
        Height = 23
        TabOrder = 7
      end
      object btnUnixParaData: TButton
        Left = 168
        Top = 288
        Width = 90
        Height = 25
        Caption = 'Para data'
        TabOrder = 8
        OnClick = btnUnixParaDataClick
      end
      object edtDataUtc: TEdit
        Left = 8
        Top = 322
        Width = 220
        Height = 23
        Hint = 'yyyy-mm-dd hh:nn:ss ou .zzz em milissegundos'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 9
      end
      object btnDataParaUnix: TButton
        Left = 236
        Top = 320
        Width = 120
        Height = 25
        Caption = 'Para timestamp'
        TabOrder = 10
        OnClick = btnDataParaUnixClick
      end
      object memoJsonEntrada: TMemo
        Left = 8
        Top = 378
        Width = 390
        Height = 70
        ScrollBars = ssVertical
        TabOrder = 11
      end
      object btnJsonIndentar: TButton
        Left = 8
        Top = 454
        Width = 90
        Height = 25
        Caption = 'Indentar'
        TabOrder = 12
        OnClick = btnJsonIndentarClick
      end
      object btnJsonCompactar: TButton
        Left = 106
        Top = 454
        Width = 90
        Height = 25
        Caption = 'Compactar'
        TabOrder = 13
        OnClick = btnJsonCompactarClick
      end
      object memoJsonSaida: TMemo
        Left = 8
        Top = 486
        Width = 390
        Height = 70
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 14
      end
    end
    object TabSenha: TTabSheet
      Caption = 'Senha'
      ImageIndex = 5
      TabVisible = False
      object lblTitleSenha: TLabel
        Left = 16
        Top = 12
        Width = 148
        Height = 21
        Caption = 'Gerador de senha'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblSenhaAjuda: TLabel
        Left = 16
        Top = 40
        Width = 292
        Height = 15
        Caption = 'Senha: caracteres. Token: bytes aleat'#243'rios.'
      end
      object lblSenhaTamanho: TLabel
        Left = 16
        Top = 72
        Width = 51
        Height = 15
        Caption = 'Tamanho:'
      end
      object lblSenhaSaida: TLabel
        Left = 16
        Top = 360
        Width = 34
        Height = 15
        Caption = 'Sa'#237'da:'
      end
      object edtSenhaTamanho: TEdit
        Left = 88
        Top = 68
        Width = 64
        Height = 23
        TabOrder = 0
        Text = '16'
      end
      object chkSenhaMaiuscula: TCheckBox
        Left = 16
        Top = 104
        Width = 160
        Height = 17
        Caption = 'Mai'#250'sculas (A-Z)'
        Checked = True
        State = cbChecked
        TabOrder = 1
      end
      object chkSenhaMinuscula: TCheckBox
        Left = 16
        Top = 128
        Width = 160
        Height = 17
        Caption = 'Min'#250'sculas (a-z)'
        Checked = True
        State = cbChecked
        TabOrder = 2
      end
      object chkSenhaDigito: TCheckBox
        Left = 16
        Top = 152
        Width = 140
        Height = 17
        Caption = 'D'#237'gitos (0-9)'
        Checked = True
        State = cbChecked
        TabOrder = 3
      end
      object chkSenhaSimbolo: TCheckBox
        Left = 16
        Top = 176
        Width = 120
        Height = 17
        Caption = 'S'#237'mbolos'
        Checked = True
        State = cbChecked
        TabOrder = 4
      end
      object chkSenhaAmbiguo: TCheckBox
        Left = 16
        Top = 208
        Width = 280
        Height = 17
        Caption = 'Excluir amb'#237'guos (0, O, 1, l, I)'
        TabOrder = 5
      end
      object radSenhaModo: TRadioGroup
        Left = 16
        Top = 240
        Width = 390
        Height = 46
        Columns = 3
        ItemIndex = 0
        Items.Strings = (
          'Senha'
          'Token hex'
          'Token Base64url')
        TabOrder = 6
      end
      object btnGerarSenha: TButton
        Left = 16
        Top = 304
        Width = 120
        Height = 25
        Caption = 'Gerar'
        TabOrder = 7
        OnClick = btnGerarSenhaClick
      end
      object btnCopiarSenha: TButton
        Left = 148
        Top = 304
        Width = 90
        Height = 25
        Caption = 'Copiar'
        TabOrder = 8
        OnClick = btnCopiarSenhaClick
      end
      object edtSenhaSaida: TEdit
        Left = 16
        Top = 380
        Width = 390
        Height = 23
        ReadOnly = True
        TabOrder = 9
        TabStop = False
      end
    end
    object TabJwt: TTabSheet
      Caption = 'JWT'
      ImageIndex = 6
      TabVisible = False
      object lblTitleJwt: TLabel
        Left = 16
        Top = 8
        Width = 36
        Height = 21
        Caption = 'JWT'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblJwtAviso: TLabel
        Left = 16
        Top = 32
        Width = 220
        Height = 15
        Caption = 'A assinatura N'#195'O '#233' verificada.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clRed
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblJwtToken: TLabel
        Left = 16
        Top = 56
        Width = 35
        Height = 15
        Caption = 'Token:'
      end
      object lblJwtAlg: TLabel
        Left = 16
        Top = 168
        Width = 22
        Height = 15
        Caption = 'alg:'
      end
      object lblJwtTyp: TLabel
        Left = 200
        Top = 168
        Width = 22
        Height = 15
        Caption = 'typ:'
      end
      object lblJwtExp: TLabel
        Left = 16
        Top = 188
        Width = 23
        Height = 15
        Caption = 'exp:'
      end
      object lblJwtIat: TLabel
        Left = 16
        Top = 208
        Width = 18
        Height = 15
        Caption = 'iat:'
      end
      object lblJwtNbf: TLabel
        Left = 16
        Top = 228
        Width = 23
        Height = 15
        Caption = 'nbf:'
      end
      object lblJwtCab: TLabel
        Left = 16
        Top = 252
        Width = 70
        Height = 15
        Caption = 'Cabe'#231'alho:'
      end
      object lblJwtPay: TLabel
        Left = 16
        Top = 400
        Width = 44
        Height = 15
        Caption = 'Payload:'
      end
      object memoJwtEntrada: TMemo
        Left = 16
        Top = 74
        Width = 390
        Height = 56
        ScrollBars = ssVertical
        TabOrder = 0
      end
      object btnLerJwt: TButton
        Left = 16
        Top = 136
        Width = 90
        Height = 25
        Caption = 'Ler'
        TabOrder = 1
        OnClick = btnLerJwtClick
      end
      object memoJwtCab: TMemo
        Left = 16
        Top = 270
        Width = 390
        Height = 120
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 2
      end
      object memoJwtPay: TMemo
        Left = 16
        Top = 418
        Width = 390
        Height = 150
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 3
      end
    end
    object TabLinhas: TTabSheet
      Caption = 'Linhas'
      ImageIndex = 7
      TabVisible = False
      object lblTitleLinhas: TLabel
        Left = 8
        Top = 8
        Width = 52
        Height = 21
        Caption = 'Linhas'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object lblFinaisTitulo: TLabel
        Left = 8
        Top = 36
        Width = 92
        Height = 15
        Caption = 'Finais de linha'
      end
      object lblStatusFinal: TLabel
        Left = 8
        Top = 88
        Width = 248
        Height = 15
        Caption = 'Abra um arquivo para detectar o final.'
      end
      object lblContagemTitulo: TLabel
        Left = 8
        Top = 212
        Width = 56
        Height = 15
        Caption = 'Contagem'
      end
      object lblResultadoContagem: TLabel
        Left = 96
        Top = 282
        Width = 250
        Height = 15
        Caption = 'Caracteres, palavras, linhas e bytes.'
      end
      object lblDiffTitulo: TLabel
        Left = 8
        Top = 312
        Width = 23
        Height = 15
        Caption = 'Diff'
      end
      object lblDiffEsq: TLabel
        Left = 8
        Top = 332
        Width = 49
        Height = 15
        Caption = 'Esquerda'
      end
      object lblDiffDir: TLabel
        Left = 206
        Top = 332
        Width = 42
        Height = 15
        Caption = 'Direita'
      end
      object btnAbrirFinal: TButton
        Left = 8
        Top = 56
        Width = 110
        Height = 25
        Caption = 'Abrir arquivo'
        TabOrder = 0
        OnClick = btnAbrirFinalClick
      end
      object btnConverterFinal: TButton
        Left = 126
        Top = 56
        Width = 100
        Height = 25
        Caption = 'Converter'
        TabOrder = 1
        OnClick = btnConverterFinalClick
      end
      object btnSalvarFinal: TButton
        Left = 234
        Top = 56
        Width = 90
        Height = 25
        Caption = 'Salvar'
        TabOrder = 2
        OnClick = btnSalvarFinalClick
      end
      object radFinalLinha: TRadioGroup
        Left = 8
        Top = 108
        Width = 390
        Height = 42
        Columns = 3
        ItemIndex = 0
        Items.Strings = (
          'CRLF'
          'LF'
          'CR')
        TabOrder = 3
      end
      object memoFinal: TMemo
        Left = 8
        Top = 156
        Width = 390
        Height = 48
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 4
      end
      object memoContagem: TMemo
        Left = 8
        Top = 230
        Width = 390
        Height = 40
        ScrollBars = ssVertical
        TabOrder = 5
      end
      object btnContarTexto: TButton
        Left = 8
        Top = 278
        Width = 80
        Height = 25
        Caption = 'Contar'
        TabOrder = 6
        OnClick = btnContarTextoClick
      end
      object memoDiffA: TMemo
        Left = 8
        Top = 350
        Width = 188
        Height = 64
        ScrollBars = ssVertical
        TabOrder = 7
      end
      object memoDiffB: TMemo
        Left = 206
        Top = 350
        Width = 188
        Height = 64
        ScrollBars = ssVertical
        TabOrder = 8
      end
      object chkDiffEspaco: TCheckBox
        Left = 8
        Top = 422
        Width = 170
        Height = 17
        Caption = 'Ignorar espa'#231'o no fim'
        TabOrder = 9
      end
      object chkDiffCaixa: TCheckBox
        Left = 210
        Top = 422
        Width = 150
        Height = 17
        Caption = 'Ignorar mai'#250'sculas'
        TabOrder = 10
      end
      object btnDiffTexto: TButton
        Left = 8
        Top = 446
        Width = 100
        Height = 25
        Caption = 'Comparar'
        TabOrder = 11
        OnClick = btnDiffTextoClick
      end
      object memoDiffSaida: TMemo
        Left = 8
        Top = 478
        Width = 390
        Height = 90
        ReadOnly = True
        ScrollBars = ssBoth
        TabOrder = 12
      end
    end
  end
end
