/**
 * Manutenção de Sacados
 */
//------------------------------------------
FUNCTION IncluirSacado()
//------------------------------------------
   LOCAL nTop := 05, nLeft := 05, nBottom := 13, nRight := 75
   LOCAL cTelaSalva
   LOCAL lInclusao
   LOCAL M_CNPJ_CPF, M_NOME, M_ENDERECO
   LOCAL M_CIDADE, M_CEP, M_UF, M_TELEFONE

   SELECT Sacados
   SET ORDER TO 1
   GO TOP

   cTelaSalva := SaveScreen(nTop, nLeft, nBottom, nRight)
   @ nTop, nLeft CLEAR TO nBottom, nRight

   do while .T.

      M_CNPJ_CPF := Space(14)
      M_NOME     := Space(60)
      M_ENDERECO := Space(60)
      M_CIDADE   := Space(40)
      M_CEP      := Space(8)
      M_UF       := Space(2)
      M_TELEFONE := Space(11)

      Janela(nTop, nLeft, nBottom, nRight, "Manutencao de Sacados")

      @ nTop + 02, nLeft + 02 SAY "Documento:                                                          "
      @ nTop + 03, nLeft + 02 SAY "Sacado___:                                                          "
      @ nTop + 04, nLeft + 02 SAY "Endereco_:                                                          "
      @ nTop + 05, nLeft + 02 SAY "Cidade___:                                    CEP:           UF:    "
      @ nTop + 06, nLeft + 02 SAY "Telefone_:                                                          "

      @ 07,18 GET M_CNPJ_CPF ;
         VALID !Empty(M_CNPJ_CPF) ;
         WHEN Aviso("Digite o documento do sacado")

      READ

      if LastKey() == 27
         exit
      endif

      M_CNPJ_CPF := LimpaDocumento(M_CNPJ_CPF)

      SELECT Sacados
      SET ORDER TO 1
      SEEK M_CNPJ_CPF

      if Found()

         if !RegLock()
            Alert("Registro em uso por outro usuario")
            loop
         endif

         M_NOME     := Sacados->NOME
         M_ENDERECO := Sacados->ENDERECO
         M_CIDADE   := Sacados->CIDADE
         M_CEP      := Sacados->CEP
         M_UF       := Sacados->UF
         M_TELEFONE := Sacados->TELEFONE

         lInclusao := .F.

      else

         if !AdiReg()
            Alert("Nao foi possivel incluir registro")
            loop
         endif

         lInclusao := .T.

      endif

      @ 08,18 GET M_NOME ;
         PICTURE "@!S56" ;
         WHEN Aviso("Digite o nome do sacado")

      @ 09,18 GET M_ENDERECO ;
         PICTURE "@!S56" ;
         WHEN Aviso("Digite o endereco do sacado")

      @ 10,18 GET M_CIDADE ;
         PICTURE "@!S34" ;
         WHEN Aviso("Digite a cidade do sacado")

      @ 10,58 GET M_CEP ;
         PICTURE "@R 99999-999" ;
         WHEN Aviso("Digite o CEP")

      @ 10,72 GET M_UF ;
         PICTURE "@!" ;
         WHEN Aviso("Digite a UF")

      @ 11,18 GET M_TELEFONE ;
         PICTURE "@R (99) 99999-9999" ;
         WHEN Aviso("Digite o telefone")

      READ

      if LastKey() == 27
         if lInclusao
            dbDelete()
            Commit()
         else
            dbUnlock()
         endif
         loop
      endif

      Replace ;
         CNPJ_CPF  with M_CNPJ_CPF, ;
         NOME      with AllTrim(M_NOME), ;
         ENDERECO  with AllTrim(M_ENDERECO), ;
         CIDADE    with AllTrim(M_CIDADE), ;
         CEP       with M_CEP, ;
         UF        with Upper(AllTrim(M_UF)), ;
         TELEFONE  with M_TELEFONE

      Commit()

      Alert("Registro gravado com sucesso")

   ENDDO

   RestScreen(nTop, nLeft, nBottom, nRight, cTelaSalva)

RETURN .T.

//------------------------------------------
STATIC FUNCTION LimpaDocumento(cDocumento)
//------------------------------------------

   cDocumento := AllTrim(cDocumento)
   cDocumento := StrTran(cDocumento, ".", "")
   cDocumento := StrTran(cDocumento, "-", "")
   cDocumento := StrTran(cDocumento, "/", "")

RETURN cDocumento