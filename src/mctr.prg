/***
 * Arquivo principal do projeto.
 * Allan Possani da Cruz.
 * 05/06/2026
*/

REQUEST DBFCDX
//-----------------------
PROCEDURE Main()
//-----------------------
  LOCAL aSchemas, cColor
  LOCAL cOpcao := Space(01)
  SET DELETED ON
  SET CENTURY ON
  SET DECIMALS TO 2
  SET EPOCH TO 2000
  SET DATE FORMAT TO "DD/MM/YYYY"
  SET SCOREBOARD OFF
  cColor := "W/N,N/W,,,W/N"
  SET COLOR TO (cColor)

  RDDSETDEFAULT("DBFCDX")

  SetMode(80,25)
  cls

  aSchemas := loadSchemas()
  ValidarEMigrar(aSchemas)

  do while .T.
    cls
    @ 00, 00 say REPLICATE("=", 80)
    @ 01, 00 say padc("MODULO DE CONTROLE DE TITULOS A RECEBER", 80)
    @ 02, 00 say REPLICATE("=", 80)

    @ 05, 10 say "1. Incluir novo titulo"
    @ 06, 10 say "2. Consultar/Listar titulos"
    @ 07, 10 say "3. Registrar baixa de titulo"
    @ 08, 10 say "4. Relatorio de inadimplencia"
    @ 09, 10 say "5. Incluir novo sacado"
    @ 09, 10 say "6. Popular tabelas para testes"
    @ 10, 10 say "0. Encerrar o sistema"

    @ 22, 00 say Replicate("=", 80)
    @ 24, 00 say Replicate("=", 80)

    cOpcao := Space(01)
    @ 13, 10 SAY "Opcao desejada: [ ]"
    @ 13, 27 GET cOpcao PICTURE "9" valid cOpcao $ "0123456" when aviso("Selecione uma opcao acima")
    Read

    if LastKey() == 27 .OR. cOpcao == "0"
      exit
    endif

    do case
      case cOpcao == "1"
        IncluirTitulo()
      case cOpcao == "2"
        ConsultaTitulo()
      case cOpcao == "3"
        ListarTitulosBaixar()
      case cOpcao == "4"
        RelatorioInadimplencia()
      case cOpcao == "5"
        IncluirSacado()
      case cOpcao == "6"
        GerarSeedDados()
    endcase

  enddo
  cls
RETURN
