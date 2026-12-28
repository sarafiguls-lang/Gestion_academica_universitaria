#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1
: "${BACKUP_PASS:?Falta la variable BACKUP_PASS}"

CONTENEDOR="university_database_m0-mysql-1"
DESTINO="C:/Users/Hp/Documents/ENTI/2n_Curs_2026-27/1r_Semestre/01_Bases_de_Datos/Proyecto/backups_cifrados"
FECHA=$(date +%Y%m%d_%H%M%S)
mkdir -p "$DESTINO"

# 1. Copia completa (guarda la posicion del binlog)
docker exec "$CONTENEDOR" sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot --single-transaction --source-data=2 --flush-logs --routines --triggers --events --databases gestion_academica' \
  | openssl enc -aes-256-cbc -pbkdf2 -salt -pass env:BACKUP_PASS -out "$DESTINO/completa_$FECHA.sql.enc"

# 2. Copia incremental (binary logs)
docker exec "$CONTENEDOR" sh -c 'cd /var/lib/mysql && tar -czf - binlog.0*' \
  | openssl enc -aes-256-cbc -pbkdf2 -salt -pass env:BACKUP_PASS -out "$DESTINO/binlogs_$FECHA.tar.gz.enc"

# 3. Keyring
docker exec "$CONTENEDOR" cat /var/lib/mysql-keyring/keyring \
  | openssl enc -aes-256-cbc -pbkdf2 -salt -pass env:BACKUP_PASS -out "$DESTINO/keyring_$FECHA.enc"

echo "Backup cifrado OK: $DESTINO ($FECHA)"