/**
 * Modulo de Baoxa de Titulos a Receber
 * Allan Possani da Cruz
 * 07/06/2026
 */

//--------------------------------------------------
FUNCTION ListarTitulosBaixar()
//--------------------------------------------------
  LOCAL oBrw, oCol
  LOCAL nTop := 03, nLeft := 01, nBottom := 21, nRight := 78
  LOCAL nKey
  LOCAL cTelaSalva

  cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)

  SELECT Titulos
  SET ORDER TO 1
  SET FILTER TO Titulos->SITUACAO == "A"
  GO TOP

  if EOF()
    Alert("Nao ha titulos em aberto para baixar.")
    RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
    RETURN .T.
  endif

  Janela(nTop, nLeft, nBottom, nRight, "Baixa de Titulos")
  Aviso("ENTER: selecionar para baixa | ESC: sair")

  oBrw := TBrowseNew(nTop+1, nLeft+1, nBottom-1, nRight-1)
  oBrw:goTopBlock    := {|| (dbSelectArea("TITULOS"), dbGoTop()) }
  oBrw:goBottomBlock := {|| (dbSelectArea("TITULOS"), dbGoBottom()) }
  oBrw:skipBlock     := {|n| TBSkip(n, "TITULOS") }

  oCol := TBColumnNew("ID Titulo ", {|| Titulos->TITULO_ID })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Sacado                        ", {|| PadR(Titulos->SACADO, 30) })
  oCol:width := 30
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Vencimento", {|| DToC(Titulos->VENCIMENTO) })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("   Valor  ", {|| Transform(Titulos->VALOR_ORIG, "999,999.99") })
  oCol:width := 10
  oBrw:AddColumn(oCol)

  oCol := TBColumnNew("Atraso", {|| DiasAtraso(Titulos->VENCIMENTO) })
  oCol:width := 6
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
          if EfetuarBaixa()
            oBrw:refreshAll()
            GO TOP
          endif
          Aviso("ENTER: selecionar para baixa | ESC: sair")
        endif
      otherwise
        oBrw:applyKey(nKey)
    endcase

  enddo

  SELECT Titulos
  SET FILTER TO
  SET ORDER TO 1

  RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
  Aviso("")

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION DiasAtraso(dVenc)
//--------------------------------------------------
  LOCAL nDias := Date() - dVenc
RETURN iif(nDias > 0, LTrim(Str(nDias)) + " d", "  -   ")

//--------------------------------------------------
STATIC FUNCTION EfetuarBaixa()
//--------------------------------------------------
  LOCAL nTop := 05, nLeft := 05, nBottom := 18, nRight := 74
  LOCAL cTelaSalva
  LOCAL nDias, nJuros, nMulta, nVlCalculado
  LOCAL M_DT_BAIXA, M_VL_PAGO
  LOCAL lOk := .F.

  nDias := Date() - Titulos->VENCIMENTO
  if nDias < 0
    nDias := 0
  endif

  nMulta       := iif(nDias > 0, Titulos->VALOR_ORIG * (Titulos->MULTA_PERC / 100), 0)
  nJuros       := Titulos->VALOR_ORIG * (Titulos->JUROS_PERC / 100 / 30) * nDias
  nVlCalculado := Titulos->VALOR_ORIG + nMulta + nJuros

  M_DT_BAIXA := Date()
  M_VL_PAGO  := nVlCalculado

  cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)
  Janela(nTop, nLeft, nBottom, nRight, "Efetuar Baixa")

  @ nTop+02, nLeft+02 SAY "Titulo    : " + Titulos->TITULO_ID
  @ nTop+03, nLeft+02 SAY "Sacado    : " + PadR(Titulos->SACADO, 40)
  @ nTop+04, nLeft+02 SAY "Vencimento: " + DToC(Titulos->VENCIMENTO)
  @ nTop+05, nLeft+02 SAY "Valor orig: " + Transform(Titulos->VALOR_ORIG, "999,999.99")
  @ nTop+06, nLeft+02 SAY "Dias atr. : " + LTrim(Str(nDias))
  @ nTop+07, nLeft+02 SAY "Multa     : " + Transform(nMulta, "999,999.99")
  @ nTop+08, nLeft+02 SAY "Juros     : " + Transform(nJuros, "999,999.99")
  @ nTop+09, nLeft+02 SAY "Vl.Calc.  : " + Transform(nVlCalculado, "999,999.99")
  @ nTop+10, nLeft    SAY "+--------------------------------------------------------------------+"
  @ nTop+11, nLeft+02 SAY "Dt. Baixa :"
  @ nTop+12, nLeft+02 SAY "Vl. Pago  :"

  @ nTop+11, nLeft+14 GET M_DT_BAIXA ;
    WHEN Aviso("Confirme ou altere a data da baixa")

  @ nTop+12, nLeft+14 GET M_VL_PAGO ;
    PICTURE "999,999.99" ;
    VALID M_VL_PAGO > 0 ;
    WHEN Aviso("Confirme ou altere o valor pago")

  READ

  if LastKey() != 27

    if Alert("Confirma a baixa do titulo " + Titulos->TITULO_ID + "?", {"Sim", "Nao"}) == 1

      if RegLock()
        REPLACE ;
          SITUACAO WITH "B", ;
          DT_BAIXA WITH M_DT_BAIXA, ;
          VL_PAGO  WITH M_VL_PAGO
        Commit()
        Alert("Titulo baixado com sucesso!")
        lOk := .T.
      else
        Alert("Registro em uso por outro usuario.")
      endif

    endif

  endif

  RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)

RETURN lOk
