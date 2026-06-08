/**
 * Seed de Dados para Testes - MCTR
 * Allan Possani da Cruz
 * 07/06/2026
 */

//----------------
FUNCTION AP_Rand(nMin, nMax)
//----------------
  LOCAL nSeed, nRand
  nSeed := ( Seconds() * 1103515245 + 12345 ) % 2147483648
  nRand := nSeed / 2147483648
  if nMin != NIL .AND. nMax != NIL
    return Int(nMin + (nRand * (nMax - nMin + 1)))
  endif
return nRand

//--------------------------------------------------
FUNCTION GerarSeedDados()
//--------------------------------------------------
   LOCAL nSacados := 50
   LOCAL nTitulosPorSacado := 12
   LOCAL dInicioAno := CTOD("01/01/2026")
   LOCAL nTotalTitulos := nSacados * nTitulosPorSacado
   LOCAL nOpcaoLimpar

   IF Alert("Isso vai gerar " + AllTrim(Str(nSacados)) + " sacados e " + ;
            AllTrim(Str(nTotalTitulos)) + " titulos. Confirma?", {"Sim", "Nao"}) != 1
      RETURN .F.
   ENDIF

   aviso("Gerando sacados...")

   GerarSacados(nSacados)

   aviso("Gerando titulos... (pode demorar um pouco)")

   GerarTitulos(nSacados, nTitulosPorSacado, dInicioAno)

   aviso("Seed concluído com sucesso!")
   Alert("Foram gerados " + AllTrim(Str(nSacados)) + " sacados e " + ;
         AllTrim(Str(nTotalTitulos)) + " titulos.")

RETURN .T.

//--------------------------------------------------
STATIC FUNCTION GerarSacados(nQtd)
//--------------------------------------------------
   LOCAL i, cDoc, cNome
   LOCAL aNomes := {"SILVA", "SANTOS", "OLIVEIRA", "SOUZA", "RODRIGUES", "FERREIRA", ;
                    "ALMEIDA", "PEREIRA", "COSTA", "GOMES", "MARTINS", "ARAujo", ;
                    "LIMA", "VIEIRA", "RIBEIRO", "CARVALHO", "MELO", "BARBOSA"}

   SELECT Sacados
   SET ORDER TO 1

   FOR i := 1 TO nQtd
      cDoc := GeraCPFCNPJ(i)

      SEEK cDoc
      IF Found()
         LOOP
      ENDIF

      IF !AdiReg()
         LOOP
      ENDIF

      cNome := "TESTE " + aNomes[ (i % Len(aNomes)) + 1 ] + " " + PadL(AllTrim(Str(i)), 4, "0")

      REPLACE ;
         CNPJ_CPF  WITH cDoc, ;
         NOME      WITH cNome, ;
         ENDERECO  WITH "RUA TESTE, " + AllTrim(Str(100 + i)), ;
         CIDADE    WITH "CIANORTE", ;
         UF        WITH "PR", ;
         CEP       WITH "87209010", ;
         TELEFONE  WITH "(44) 9" + PadL(AllTrim(Str(8000000 + i)), 8, "0")

      Commit()
   NEXT

RETURN NIL

//--------------------------------------------------
STATIC FUNCTION GerarTitulos(nSacados, nPorSacado, dInicio)
//--------------------------------------------------
   LOCAL i, j, cTituloID, cDocSacado, nValor
   LOCAL dEmissao, dVencimento
   LOCAL nJuros, nMulta, cSit, dBaixa, nPago

   SELECT Titulos
   SET ORDER TO 1

   FOR i := 1 TO nSacados
      SELECT Sacados
      GO i
      cDocSacado := Sacados->CNPJ_CPF

      SELECT Titulos

      FOR j := 1 TO nPorSacado
         cTituloID := "T" + PadL(AllTrim(Str((i-1)*nPorSacado + j)), 9, "0")

         SEEK cTituloID
         IF Found()
            LOOP
         ENDIF

         IF !AdiReg()
            LOOP
         ENDIF

         nValor     := AP_Rand(150, 2650) + (AP_Rand(0, 99) / 100)
         nJuros     := AP_Rand(50, 350) / 100
         nMulta     := AP_Rand(100, 500) / 100
         
         dBaixa     := CTOD("")
         nPago      := 0

         IF j == 1
            dEmissao    := Date() - 20
            dVencimento := Date() - 5
            cSit        := "A"
         ELSEIF j == 2
            dEmissao    := Date() - 60
            dVencimento := Date() - 30
            cSit        := "A"
         ELSEIF j == 3
            dEmissao    := Date() - 5
            dVencimento := Date() + 15
            cSit        := "A"
         ELSEIF j == 4
            dEmissao    := Date() - 30
            dVencimento := Date() - 10
            cSit        := "B"
            dBaixa      := dVencimento
            nPago       := nValor
         ELSEIF j == 5
            dEmissao    := Date() - 40
            dVencimento := Date() - 20
            cSit        := "B"
            dBaixa      := dVencimento + 15
            nPago       := nValor + (nValor * (nMulta / 100)) + (nValor * (nJuros / 100 / 30) * 15)
         ELSE
            dEmissao    := dInicio + AP_Rand(0, 150)
            dVencimento := dEmissao + AP_Rand(15, 90)
            cSit        := iif(AP_Rand() > 0.65, "A", "B")
            
            IF cSit == "B"
               dBaixa   := dVencimento + AP_Rand(0, 30)
               IF dBaixa > dVencimento
                  nPago := nValor + (nValor * (nMulta / 100)) + (nValor * (nJuros / 100 / 30) * (dBaixa - dVencimento))
               ELSE
                  nPago := nValor
               ENDIF
            ENDIF
         ENDIF

         REPLACE ;
            TITULO_ID   WITH cTituloID, ;
            SACADO      WITH Sacados->NOME, ;
            CNPJ_CPF    WITH cDocSacado, ;
            VALOR_ORIG  WITH nValor, ;
            EMISSAO     WITH dEmissao, ;
            VENCIMENTO  WITH dVencimento, ;
            SITUACAO    WITH cSit, ;
            JUROS_PERC  WITH nJuros, ;
            MULTA_PERC  WITH nMulta, ;
            NOSSO_NUM   WITH "NOSSO" + PadL(AllTrim(Str(j)), 6, "0"), ;
            DT_BAIXA    WITH dBaixa, ;
            VL_PAGO     WITH nPago

         Commit()
      NEXT
   NEXT

RETURN NIL

//--------------------------------------------------
STATIC FUNCTION GeraCPFCNPJ(nSeed)
//--------------------------------------------------
   LOCAL cBase := PadL(AllTrim(Str(100000000 + nSeed * 7)), 11, "0")
   LOCAL nDig1, nDig2

   nDig1 := (Val(SubStr(cBase,1,9)) % 9) + 1
   nDig2 := (Val(SubStr(cBase,2,9)) % 9) + 2

RETURN SubStr(cBase,1,9) + Str(nDig1,1) + Str(nDig2,1)

