import os
from pathlib import Path

import mysql.connector
from dotenv import load_dotenv

# Credenciales fuera del código: se leen del .env (excluido de Git)
load_dotenv(Path(__file__).resolve().parent.parent / ".env")


def conectar():
    return mysql.connector.connect(
        host=os.getenv("APP_DB_HOST", "127.0.0.1"),
        port=int(os.getenv("APP_DB_PORT", "3307")),
        user=os.getenv("APP_DB_USER"),
        password=os.getenv("APP_DB_PASSWORD"),
        database=os.getenv("MYSQL_DATABASE", "gestion_academica"),
    )
