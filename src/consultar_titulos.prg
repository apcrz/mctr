/**
 * Modulo de Consulta de Títulos
 * Allan Possani da Cruz
 * 07/06/2026
 */

//--------------------------------------------------
FUNCTION ConsultaTitulo()
//--------------------------------------------------
  LOCAL oBrw, oCol
  LOCAL nTop := 03, nLeft := 01, nBottom := 21, nRight := 78
  LOCAL nKey
  LOCAL cTelaSalva

  cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)

  SELECT Titulos
  SET ORDER TO 1
  GO TOP

  Janela(nTop, nLeft, nBottom, nRight, "Consulta de Titulos")
  Aviso("Setas: navegar | ENTER: detalhar | ESC: sair")

  oBrw := TBrowseNew(nTop+2, nLeft+1, nBottom-1, nRight-1)
  oBrw:goTopBlock    := {|| (dbSelectArea("TITULOS"), dbGoTop()) }
  oBrw:goBottomBlock := {|| (dbSelectArea("TITULOS"), dbGoBottom()) }
  oBrw:skipBlock     := {|n| TBSkip(n, "TITULOS") }

  oCol := TBColumnNew("ID Titulo ", {|| Titulos->TITULO_ID })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Sacado                        ", {|| PadR(Titulos->SACADO, 30) })
  oCol:width := 30
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Emissao   ", {|| DToC(Titulos->EMISSAO) })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Vencimento", {|| DToC(Titulos->VENCIMENTO) })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("   Valor  ", {|| Transform(Titulos->VALOR_ORIG, "999,999.99") })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Situacao", {|| DescSituacao(Titulos->SITUACAO) })
  oCol:width := 8
  oBrw:AddColumn(oCol)

  do while .T.

    do while !oBrw:stabilize()
    enddo

    nKey := Inkey(0)

    do case
      case nKey == 27
        exit
      case nKey == 13
        if !EOF()
          DetalharTitulo()
          Aviso("Setas: navegar | ENTER: detalhar | ESC: sair")
          oBrw:refreshAll()
        endif
      otherwise
        oBrw:applyKey(nKey)
    endcase

  enddo

  RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
  Aviso("")

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION DetalharTitulo()
//--------------------------------------------------
  LOCAL nTop := 04, nLeft := 03, nBottom := 20, nRight := 77
  LOCAL cTelaSalva

  cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)
  Janela(nTop, nLeft, nBottom, nRight, "Detalhe do Titulo")

  @ nTop+02, nLeft+02 SAY "Titulo    : " + Titulos->TITULO_ID
  @ nTop+03, nLeft+02 SAY "Documento : " + Titulos->CNPJ_CPF
  @ nTop+04, nLeft+02 SAY "Sacado    : " + PadR(Titulos->SACADO, 50)
  @ nTop+05, nLeft+02 SAY "Emissao   : " + DToC(Titulos->EMISSAO)
  @ nTop+06, nLeft+02 SAY "Vencimento: " + DToC(Titulos->VENCIMENTO)
  @ nTop+07, nLeft+02 SAY "Valor Orig: " + Transform(Titulos->VALOR_ORIG, "999,999.99")
  @ nTop+08, nLeft+02 SAY "Nosso Num : " + Titulos->NOSSO_NUM
  @ nTop+09, nLeft+02 SAY "Juros % am: " + Transform(Titulos->JUROS_PERC, "99.99") + "%"
  @ nTop+10, nLeft+02 SAY "Multa %   : " + Transform(Titulos->MULTA_PERC, "99.99") + "%"
  @ nTop+11, nLeft+02 SAY "Situacao  : " + DescSituacao(Titulos->SITUACAO)

  if Titulos->SITUACAO == "B"
    @ nTop+12, nLeft+02 SAY "Dt. Baixa : " + DToC(Titulos->DT_BAIXA)
    @ nTop+13, nLeft+02 SAY "Vl. Pago  : " + Transform(Titulos->VL_PAGO, "999,999.99")
  endif

  Aviso("Qualquer tecla para voltar")
  Inkey(0)
  Aviso("")

  RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)

RETURN NIL

//--------------------------------------------------
STATIC FUNCTION DescSituacao(cSit)
//--------------------------------------------------
  do case
    case cSit == "A" ; RETURN "Aberto  "
    case cSit == "B" ; RETURN "Baixado "
    case cSit == "C" ; RETURN "Cancelad"
  endcase
RETURN "?       "
