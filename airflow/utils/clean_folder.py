import os
import shutil
from dotenv import load_dotenv


def clean_folder():
    folder_path = os.getenv("API_LOCAL_PATH")

    if not folder_path:
        print("Variável de ambiente API_LOCAL_PATH não está definida.")
        return

    if not os.path.exists(folder_path):
        print(f"A pasta {folder_path} não existe.")
        return

    for item in os.listdir(folder_path):
        item_path = os.path.join(folder_path, item)
        try:
            if os.path.isfile(item_path) or os.path.islink(item_path):
                os.unlink(item_path)
            elif os.path.isdir(item_path):
                shutil.rmtree(item_path)
            print(f"Removido: {item_path}")
        except Exception as e:
            print(f"Erro ao remover {item_path}: {e}")

    print(f"🧹 Pasta {folder_path} limpa com sucesso.")
