/**
 * Modulo de Titulos a Receber
 * Allan Possani da Cruz
 * 07/06/2026
 */

//--------------------------------------------------
FUNCTION IncluirTitulo()
//--------------------------------------------------
  LOCAL nTop := 03, nLeft := 02, nBottom := 17, nRight := 77
  LOCAL cTelaSalva
  LOCAL M_TITULO_ID, M_CNPJ_CPF, M_SACADO
  LOCAL M_VALOR_ORIG, M_EMISSAO, M_VENCIMENTO
  LOCAL M_NOSSO_NUM, M_JUROS_PERC, M_MULTA_PERC
  LOCAL lReservado

  do while .T.

    lReservado  := .F.
    M_TITULO_ID := Space(10)
    M_CNPJ_CPF   := Space(14)
    M_SACADO     := Space(60)
    M_VALOR_ORIG := 0
    M_EMISSAO    := Date()
    M_VENCIMENTO := Date()
    M_NOSSO_NUM  := Space(10)
    M_JUROS_PERC := 0.00
    M_MULTA_PERC := 0.00

    cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)
    Janela(nTop, nLeft, nBottom, nRight, "Lancamento de Titulo")

    @ nTop+02, nLeft+02 SAY "Titulo____:                                                              "
    @ nTop+03, nLeft+02 SAY "Documento_:                                                              "
    @ nTop+04, nLeft+02 SAY "Sacado____:                                                              "
    @ nTop+05, nLeft+02 SAY "Emissao___:                                                              "
    @ nTop+06, nLeft+02 SAY "Vencimento:                                                              "
    @ nTop+07, nLeft+02 SAY "Valor R$__:                                                              "
    @ nTop+08, nLeft+02 SAY "Nosso Num_:                                                              "
    @ nTop+09, nLeft+02 SAY "Juros % am:                                                              "
    @ nTop+10, nLeft+02 SAY "Multa %___:                                                              "

    @ nTop+02, nLeft+14 GET M_TITULO_ID ;
      PICTURE "XXXXXXXXXX" ;
      VALID ReservarTitulo(M_TITULO_ID, @lReservado) ;
      WHEN Aviso("Informe o codigo do titulo ou tecle ESC para sair")
    READ

    if LastKey() == 27
      RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
      exit
    endif

    @ nTop+03, nLeft+14 GET M_CNPJ_CPF ;
      WHEN Aviso("Informe o CPF/CNPJ do sacado")
    READ

    if LastKey() == 27
      SELECT Titulos
      dbDelete()
      Commit()
      lReservado := .F.
      RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
      loop
    endif

    M_CNPJ_CPF := LimpaDoc(M_CNPJ_CPF)

    if Empty(M_CNPJ_CPF)
      Alert("Documento nao pode ser vazio")
      SELECT Titulos
      dbDelete()
      Commit()
      lReservado := .F.
      RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
      loop
    endif

    SELECT Sacados
    SET ORDER TO 1
    SEEK M_CNPJ_CPF

    if !Found()
      Alert("Sacado nao cadastrado. Cadastre-o primeiro (opcao 5).")
      SELECT Titulos
      dbDelete()
      Commit()
      lReservado := .F.
      RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
      loop
    endif

    M_SACADO := Sacados->NOME
    SELECT Titulos

    @ nTop+04, nLeft+14 SAY PadR(AllTrim(M_SACADO), 60)

    @ nTop+05, nLeft+14 GET M_EMISSAO ;
      WHEN Aviso("Informe a data de emissao")

    @ nTop+06, nLeft+14 GET M_VENCIMENTO ;
      VALID M_VENCIMENTO >= M_EMISSAO ;
      WHEN Aviso("Informe a data de vencimento")

    @ nTop+07, nLeft+14 GET M_VALOR_ORIG ;
      PICTURE "999,999.99" ;
      VALID M_VALOR_ORIG > 0 ;
      WHEN Aviso("Informe o valor original do titulo")

    @ nTop+08, nLeft+14 GET M_NOSSO_NUM ;
      WHEN Aviso("Nosso numero (opcional)")

    @ nTop+09, nLeft+14 GET M_JUROS_PERC ;
      PICTURE "99.99" ;
      WHEN Aviso("Juros ao mes em % (0 = sem juros)")

    @ nTop+10, nLeft+14 GET M_MULTA_PERC ;
      PICTURE "99.99" ;
      WHEN Aviso("Multa por atraso em % (0 = sem multa)")

    READ

    if LastKey() == 27
      SELECT Titulos
      dbDelete()
      Commit()
      lReservado := .F.
      RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)
      loop
    endif

    SELECT Titulos
    REPLACE ;
      CNPJ_CPF   WITH M_CNPJ_CPF,             ;
      SACADO     WITH AllTrim(M_SACADO),       ;
      VALOR_ORIG WITH M_VALOR_ORIG,            ;
      EMISSAO    WITH M_EMISSAO,               ;
      VENCIMENTO WITH M_VENCIMENTO,            ;
      SITUACAO   WITH "A",                     ;
      NOSSO_NUM  WITH AllTrim(M_NOSSO_NUM),    ;
      JUROS_PERC WITH M_JUROS_PERC,            ;
      MULTA_PERC WITH M_MULTA_PERC

    Commit()

    Alert("Titulo " + M_TITULO_ID + " lancado com sucesso!")
    RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)

  enddo

RETURN .T.


// ==================== PRIVADAS ====================


//--------------------------------------------------
STATIC FUNCTION ReservarTitulo(cId, lReservado)
//--------------------------------------------------
  cId := AllTrim(cId)

  if Empty(cId)
    Alert("Codigo do titulo nao pode ser vazio.")
    RETURN .F.
  endif

  SELECT Titulos
  SET ORDER TO 1
  SEEK cId

  if Found()
    Alert("Codigo '" + cId + "' ja existe. Informe outro.")
    RETURN .F.
  endif

  if !AdiReg()
    Alert("Nao foi possivel reservar o registro. Tente novamente.")
    RETURN .F.
  endif

  REPLACE TITULO_ID WITH cId, SITUACAO WITH "R"
  dbCommit()

  lReservado := .T.

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION LimpaDoc(cDoc)
//--------------------------------------------------
  cDoc := AllTrim(cDoc)
  cDoc := StrTran(cDoc, ".", "")
  cDoc := StrTran(cDoc, "-", "")
  cDoc := StrTran(cDoc, "/", "")
RETURN cDoc

