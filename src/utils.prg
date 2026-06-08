/***
 * Arquivos com funcoes para manipulacao de banco de dados.
 * Allan Possani da Cruz.
 * 05/06/2026
*/

//------------------------------------------------
function aviso(cMensagem)
//------------------------------------------------
  @ 23, 00 say PadC(cMensagem, 80)
return .T.

//------------------------------------------------
function Janela(nTop, nLeft, nBottom, nRight, cTitulo)
//------------------------------------------------
  LOCAL cEstilo := "+-+|+-+|"
  LOCAL nLargura  := ((nRight - nLeft) + 1)
  @ nTop, nLeft CLEAR TO nBottom, nRight
  @ nTop, nLeft, nBottom, nRight BOX cEstilo

  if !Empty(cTitulo)
    cTitulo :=  " " + SubStr(cTitulo, 1, nLargura - 6) + " "
    @nTOp, nLeft + Int((nLargura - Len(cTitulo)) / 2) SAY cTitulo
  endif

Return .T.

//------------------------------------------------
function Modal(nAltura, nLargura, cTitulo)
//------------------------------------------------
  LOCAL nMaxRow := MaxRow()
  LOCAL nMaxCol := MaxCol()
  LOCAL nTop, nLeft, nBottom, nRight
  LOCAL cEstilo := "+-+|+-+|"

  nAltura  := Min(nAltura, nMaxRow + 1)
  nLargura := Min(nLargura, nMaxCol + 1)

  nTop    := Int(((nMaxRow + 1) - nAltura) / 2)
  nLeft   := Int(((nMaxCol + 1) - nLargura) / 2)
  nBottom := nTop + nAltura - 1
  nRight  := nLeft + nLargura - 1

  @ nTop, nLeft, nBottom, nRight BOX cEstilo

  if !Empty(cTitulo)
    cTitulo :=  " " + SubStr(cTitulo, 1, nLargura - 6) + " "
    @nTOp, nLeft + Int((nLargura - Len(cTitulo)) / 2) SAY cTitulo
  endif
return .T.
