#!/bin/bash

echo "[$(date)] Iniciando extração do AdventureWorks..."

echo "Extraindo os dados do AdventureWorks..."
meltano run tap-adventureworkapi target-parquet || { echo "Erro na extração!"; exit 1; }

echo "Extração concluída com sucesso!"

