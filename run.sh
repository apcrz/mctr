#!/bin/bash

PROJETO="MCTR"

echo "--- Iniciando processo de build ---"

hbmk2 ${PROJETO}.hbp

if [ $? -eq 0 ]; then
  echo "--- Build com sucesso! Executando ... ---"
  echo ""
  ./${PROJETO}
else
  echo "--- Erro na compilação. Verifique. ---"
fi