/**
 * Relatorio de Inadimplencia com Tela de Filtros Previa e Exportacao TXT
 * Allan Possani da Cruz
 * 08/06/2026
 */

//--------------------------------------------------
FUNCTION RelatorioInadimplencia()
//--------------------------------------------------
   LOCAL nTop := 05, nLeft := 05, nBottom := 13, nRight := 75
   LOCAL cTelaSalva
   LOCAL dDataIni  := CToD("01/01/1900")
   LOCAL dDataFim  := Date() - 1 
   LOCAL cSacado   := Space(40)
   LOCAL lProcessa := .F.

   cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)

   do while .T.
      Janela(nTop, nLeft, nBottom, nRight, "Filtros do Relatorio")
      
      @ nTop+2, nLeft+2 SAY "Vencimento Inicial:" GET dDataIni
      @ nTop+3, nLeft+2 SAY "Vencimento Final  :" GET dDataFim
      @ nTop+5, nLeft+2 SAY "Sacado (Branco=All):" GET cSacado PICTURE "@!"
      
      Aviso("F2: Processar | ESC: Cancelar")
      
      READ
      
      if LastKey() == 27
         lProcessa := .F.
         exit
      endif
      
      lProcessa := .T.
      exit
   enddo

   RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
   Aviso("")

   if lProcessa
      GerarRelatorioMatriz(dDataIni, dDataFim, AllTrim(cSacado))
   endif

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION GerarRelatorioMatriz(dDataIni, dDataFim, cFiltroSacado)
//--------------------------------------------------
   LOCAL oBrw, oCol
   LOCAL nTop := 03, nLeft := 01, nBottom := 21, nRight := 78
   LOCAL nKey, cTelaSalva
   LOCAL aTitulos    := {}
   LOCAL nTotalOrig  := 0
   LOCAL nTotalCalc  := 0
   LOCAL nCount      := 0
   LOCAL nElemento   := 1

   SELECT Titulos
   SET ORDER TO 2 
   GO TOP

   Aviso("Filtrando registros... aguarde.")

   do while !EOF()
      
      if Titulos->VENCIMENTO < dDataIni
         SKIP
         LOOP
      endif
      if Titulos->VENCIMENTO > dDataFim
         SKIP
         LOOP
      endif

      if Titulos->SITUACAO == "A"
         if Empty(cFiltroSacado) .OR. cFiltroSacado $ Titulos->SACADO
            
            nValCalculado := CalcTotal(Titulos->VALOR_ORIG, Titulos->VENCIMENTO, Titulos->JUROS_PERC, Titulos->MULTA_PERC)
            nDiasAtraso   := Date() - Titulos->VENCIMENTO

            AAdd(aTitulos, { ;
               Titulos->TITULO_ID, ;   
               Titulos->SACADO, ;      
               Titulos->VENCIMENTO, ;  
               nDiasAtraso, ;          
               Titulos->VALOR_ORIG, ;  
               nValCalculado, ;        
               Titulos->CNPJ_CPF, ;    
               Titulos->EMISSAO, ;     
               Titulos->JUROS_PERC, ;  
               Titulos->MULTA_PERC ;   
            })

            nTotalOrig += Titulos->VALOR_ORIG
            nTotalCalc += nValCalculado
            nCount++
         endif
      endif
      
      SKIP
   enddo

   if nCount == 0
      Alert("Nenhum titulo encontrado para os filtros informados.")
      Aviso("")
      RETURN .F.
   endif

   cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)
   Janela(nTop, nLeft, nBottom, nRight, "Relatorio de Inadimplencia")
   Aviso("Setas: navegar | ENTER: detalhar | F5: Exportar TXT | ESC: sair")

   oBrw := TBrowseNew(nTop+1, nLeft+1, nBottom-3, nRight-1)
   
   oBrw:goTopBlock    := {|| nElemento := 1 }
   oBrw:goBottomBlock := {|| nElemento := Len(aTitulos) }
   oBrw:skipBlock     := {|nReq| nEfetivo := if(nElemento + nReq < 1, 1 - nElemento, ;
                                    if(nElemento + nReq > Len(aTitulos), Len(aTitulos) - nElemento, nReq)), ;
                                 nElemento += nEfetivo, nEfetivo }

   oCol := TBColumnNew("ID Titulo ", {|| aTitulos[nElemento][1] })
   oCol:width := 10
   oBrw:AddColumn(oCol)

   oCol := TBColumnNew("Sacado                   ", {|| PadR(aTitulos[nElemento][2], 25) })
   oCol:width := 25
   oBrw:AddColumn(oCol)

   oCol := TBColumnNew("Vencimento", {|| DToC(aTitulos[nElemento][3]) })
   oCol:width := 10
   oBrw:AddColumn(oCol)

   oCol := TBColumnNew("  Atraso", {|| LTrim(Str(if(aTitulos[nElemento][4] > 0, aTitulos[nElemento][4], 0))) + " d" })
   oCol:width := 8
   oBrw:AddColumn(oCol)

   oCol := TBColumnNew("  Valor Orig", {|| Transform(aTitulos[nElemento][5], "999,999.99") })
   oCol:width := 12
   oBrw:AddColumn(oCol)

   oCol := TBColumnNew("  Valor c/Enc", {|| Transform(aTitulos[nElemento][6], "999,999.99") })
   oCol:width := 13
   oBrw:AddColumn(oCol)

   do while .T.

      do while !oBrw:stabilize()
      enddo

      @ nBottom-1, nLeft+1 SAY PadR("Titulos: " + LTrim(Str(nCount)) + "   Total orig: " + Transform(nTotalOrig, "999,999.99") + "   Total c/enc: " + Transform(nTotalCalc, "999,999.99"), nRight - nLeft - 1)

      nKey := Inkey(0)

      do case
         case nKey == 27
            exit
         case nKey == 13
            DetalharInadimplenteMatriz(aTitulos[nElemento])
            Aviso("Setas: navegar | ENTER: detalhar | F5: Exportar TXT | ESC: sair")
            oBrw:refreshAll()
         case nKey == -4 
            ExportarParaTXT(aTitulos, nTotalOrig, nTotalCalc, nCount)
            Aviso("Setas: navegar | ENTER: detalhar | F5: Exportar TXT | ESC: sair")
         otherwise
            oBrw:applyKey(nKey)
      endcase

   enddo

   RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
   Aviso("")

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION ExportarParaTXT(aTitulos, nTotalOrig, nTotalCalc, nCount)
//--------------------------------------------------
   LOCAL cArquivo := "inadimplentes.txt"
   LOCAL nHandle
   LOCAL i, cLinha
   LOCAL cCRLF := Chr(13) + Chr(10)

   nHandle := FCreate(cArquivo, 0)

   if nHandle == -1
      Alert("Erro ao criar o arquivo TXT.")
      RETURN .F.
   endif

   Aviso("Gerando arquivo TXT... aguarde.")

   FWrite(nHandle, "================================================================================" + cCRLF)
   FWrite(nHandle, "RELATORIO DE INADIMPLENCIA - EXPORTACAO" + cCRLF)
   FWrite(nHandle, "Data de Geracao: " + DToC(Date()) + " - " + Time() + cCRLF)
   FWrite(nHandle, "================================================================================" + cCRLF)
   FWrite(nHandle, "ID TITULO  SACADO                     VENC.      DIAS    VALOR ORIG    VALOR ENC" + cCRLF)
   FWrite(nHandle, "--------------------------------------------------------------------------------" + cCRLF)

   for i := 1 to Len(aTitulos)
      cLinha := PadR(aTitulos[i][1], 10) + " " + ;
                PadR(aTitulos[i][2], 25) + " " + ;
                DToC(aTitulos[i][3]) + " " + ;
                PadL(LTrim(Str(if(aTitulos[i][4] > 0, aTitulos[i][4], 0))), 5) + " d " + ;
                Transform(aTitulos[i][5], "999,999.99") + " " + ;
                Transform(aTitulos[i][6], "999,999.99") + cCRLF
      FWrite(nHandle, cLinha)
   next

   FWrite(nHandle, "--------------------------------------------------------------------------------" + cCRLF)
   FWrite(nHandle, "Total de Titulos: " + LTrim(Str(nCount)) + cCRLF)
   FWrite(nHandle, "Total Original  : " + Transform(nTotalOrig, "999,999.99") + cCRLF)
   FWrite(nHandle, "Total c/ Encargos: " + Transform(nTotalCalc, "999,999.99") + cCRLF)
   FWrite(nHandle, "================================================================================" + cCRLF)

   FClose(nHandle)
   Alert("Arquivo " + cArquivo + " gerado com sucesso!")

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION DetalharInadimplenteMatriz(aReg)
//--------------------------------------------------
   LOCAL nTop := 04, nLeft := 03, nBottom := 20, nRight := 76
   LOCAL cTelaSalva
   LOCAL nDias, nJuros, nMulta, nVlCalculado

   nDias        := aReg[4]
   nMulta       := if(nDias > 0, aReg[5] * (aReg[10] / 100), 0)
   nJuros       := if(nDias > 0, aReg[5] * (aReg[9] / 100 / 30) * nDias, 0)
   nVlCalculado := aReg[6]

   cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)
   Janela(nTop, nLeft, nBottom, nRight, "Detalhe do Inadimplente")

   @ nTop+02, nLeft+02 SAY "Titulo    : " + aReg[1]
   @ nTop+03, nLeft+02 SAY "Documento : " + aReg[7]
   @ nTop+04, nLeft+02 SAY "Sacado    : " + PadR(aReg[2], 50)
   @ nTop+05, nLeft+02 SAY "Emissao   : " + DToC(aReg[8])
   @ nTop+06, nLeft+02 SAY "Vencimento: " + DToC(aReg[3])
   @ nTop+07, nLeft+02 SAY "Dias atr. : " + LTrim(Str(if(nDias > 0, nDias, 0))) + " dias"
   @ nTop+08, nLeft+02 SAY "Valor orig: " + Transform(aReg[5], "999,999.99")
   @ nTop+09, nLeft+02 SAY "Juros % am: " + Transform(aReg[9], "99.99") + "%"
   @ nTop+10, nLeft+02 SAY "Multa %   : " + Transform(aReg[10], "99.99") + "%"
   @ nTop+11, nLeft    SAY "+----------------------------------------------------------------------+"
   @ nTop+12, nLeft+02 SAY "Multa     : " + Transform(nMulta,       "999,999.99")
   @ nTop+13, nLeft+02 SAY "Juros     : " + Transform(nJuros,       "999,999.99")
   @ nTop+14, nLeft+02 SAY "Total due : " + Transform(nVlCalculado, "999,999.99")

   Aviso("Qualquer tecla para voltar")
   Inkey(0)
   Aviso("")

   RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)

RETURN NIL

//--------------------------------------------------
STATIC FUNCTION CalcTotal(nValor, dVenc, nJurosPerc, nMultaPerc)
//--------------------------------------------------
   LOCAL nDias  := Date() - dVenc
   LOCAL nMulta := 0
   LOCAL nJuros := 0
   
   if nDias > 0
      nMulta := nValor * (nMultaPerc / 100)
      nJuros := nValor * (nJurosPerc / 100 / 30) * nDias
   endif
RETURN nValor + nMulta + nJuros
