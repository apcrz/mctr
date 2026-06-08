/***
 * Arquivos com funcoes para manipulacao de banco de dados.
 * Allan Possani da Cruz.
 * 05/06/2026
*/

//------------------------
function loadSchemas()
//------------------------
  LOCAL aStruct, aIndexes
  LOCAL aTables := {}

  aStruct := {}
  AADD(aStruct, { "CNPJ_CPF", "C", 14, 0})
  AADD(aStruct, { "NOME"    , "C", 60, 0})
  AADD(aStruct, { "ENDERECO", "C", 60, 0})
  AADD(aStruct, { "CIDADE"  , "C", 40, 0})
  AADD(aStruct, { "UF"      , "C", 02, 0})
  AADD(aStruct, { "CEP"     , "C", 08, 0})
  AADD(aStruct, { "TELEFONE", "C", 11, 0})

  aIndexes := {}
  AADD(aIndexes, { "CNPJ_CPF", "CNPJ_CPF" })
  AADD(aIndexes, { "NOME"    , "NOME"     })

  AADD (aTables, { "SACADOS", aStruct, aIndexes })

  aStruct := {}
  AADD(aStruct, { "TITULO_ID" , "C", 10, 0 })
  AADD(aStruct, { "SACADO"    , "C", 60, 0 })
  AADD(aStruct, { "CNPJ_CPF"  , "C", 14, 0 })
  AADD(aStruct, { "VALOR_ORIG", "N", 12, 2 })
  AADD(aStruct, { "EMISSAO"   , "D", 8 , 0 })
  AADD(aStruct, { "VENCIMENTO", "D", 8 , 0 })
  AADD(aStruct, { "SITUACAO"  , "C", 1 , 0 })
  AADD(aStruct, { "DT_BAIXA"  , "D", 8 , 0 })
  AADD(aStruct, { "VL_PAGO"   , "N", 12, 2 })
  AADD(aStruct, { "JUROS_PERC", "N", 5 , 2 })
  AADD(aStruct, { "MULTA_PERC", "N", 5 , 2 })
  AADD(aStruct, { "NOSSO_NUM" , "C", 10, 0 })
  AADD(aStruct, { "OBSERVACAO", "M", 10, 0 })

  aIndexes := {}

  AADD(aIndexes, { "TITULO_ID", "TITULO_ID" })
  AADD(aIndexes, { "CNPJ_CPF" , "CNPJ_CPF"  })

  AADD(aTables, { "TITULOS", aStruct, aIndexes })

RETURN aTables

//-----------------------------------
FUNCTION ValidarEMigrar(aSchemas)
//-----------------------------------
  LOCAL nX, nY
  LOCAL cTabela, aNovaEstrutura, aIndices
  LOCAL cFileDBF, cFileBAK, cFileCDX
  LOCAL aEstruturaAtual
  LOCAL lRecriarIndices
  LOCAL cPathDados := ""

  for nX := 1 to Len(aSchemas)
    cTabela        := aSchemas[nX][1]
    aNovaEstrutura := aSchemas[nX][2]
    aIndices       := aSchemas[nX][3]

    cFileDBF := cTabela + ".DBF"
    cFileBAK := cTabela + ".BAK"
    cFileCDX := cTabela + ".CDX"
    lRecriarIndices := .F.

    aviso("Verificando tabela " + cTabela)

    if .NOT. File(cFileDbf)
      dbCreate(cFileDBF, aNovaEstrutura)
      lRecriarIndices := .T.
    else
      USE (cFileDBF) NEW EXCLUSIVE
      aEstruturaAtual := dbStruct()
      USE

      if .NOT. EstruturaIgual(aEstruturaAtual, aNovaEstrutura)
        if file(cFileBAK)
          FErase(cFileBAK)
        endif

        FRename(cFileDBF, cFileBAK)

        dbCreate(cFileDBF, aNovaEstrutura)

        USE (cFileDBF) NEW EXCLUSIVE
        APPEND FROM  (cFileBAK)
        USE

        lRecriarIndices := .T.
      endif
    endif

    if lRecriarIndices
      if File(cFileCDX)
        FErase(cFileCDX)
      endif

      USE (cFileDBF) NEW EXCLUSIVE
      for nY := 1 to len(aIndices)
        INDEX ON &(aIndices[nY][1]) TAG (aIndices[nY][2])
      next
      USE
    endif

    USE (cFileDBF) ALIAS (cTabela) NEW SHARED

    aviso("")

  next
RETURN NIL

//---------------------------------------------
STATIC FUNCTION EstruturaIgual(aEst1, aEst2)
//---------------------------------------------
  LOCAL nI, nJ

  if Len(aEst1) != Len(aEst2)
    RETURN .F.
  endif

  for nI := 1 to Len(aEst1)
    for nJ := 1 to Len(aEst1[nI])
      if nJ == 1 .OR. nJ == 2
        if Upper(aEst1[nI][nJ]) != Upper(aEst2[nI][nJ])
          return .F.
        endif
      else
        if aEst1[nI][nJ] != aEst2[nI][nJ]
          return .F.
        endif
      endif
    next
  next

RETURN .T.

//---------------------
PROCEDURE Commit()
//---------------------
  dbCommit()
  dbUnlock()
Return

//------------------------
function AdiReg()
//------------------------
dbAppend()
return dbRLock()


//------------------------
function RegLock()
//------------------------
return dbRLock()

//--------------------------------------------------
FUNCTION TBSkip(nRecs, cAlias)
//--------------------------------------------------
  LOCAL nSkipped := 0
  LOCAL nDir     := iif(nRecs > 0, 1, -1)

  dbSelectArea(cAlias)

  do while nSkipped != nRecs
    SKIP nDir
    if nDir > 0 .AND. EOF()
      SKIP -1
      EXIT
    endif
    if nDir < 0 .AND. BOF()
      EXIT
    endif
    nSkipped += nDir
  enddo

RETURN nSkipped