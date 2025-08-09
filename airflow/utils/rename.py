import os
import re

# Caminho da pasta onde estão os arquivos
base_dir = "../data/extracted_from_api"  # ajuste conforme seu projeto


def renomear_arquivos_extraidos(base_dir):
    default = re.compile(r"^(?P<nome>\w+)-\d{8}_\d{6}-0-0\.gz\.parquet$")

    for endpoint in os.listdir(base_dir):
        subpasta = os.path.join(base_dir, endpoint)

        if os.path.isdir(subpasta):
            for nome_arquivo in os.listdir(subpasta):
                match = default.match(nome_arquivo)
                if match:
                    nome_tabela = match.group("nome")
                    novo_nome = f"{nome_tabela}.gz.parquet"

                    caminho_antigo = os.path.join(subpasta, nome_arquivo)
                    caminho_novo = os.path.join(subpasta, novo_nome)

                    os.replace(caminho_antigo, caminho_novo)
                    print(f"[{endpoint}] Renomeado: {nome_arquivo} → {novo_nome}")
