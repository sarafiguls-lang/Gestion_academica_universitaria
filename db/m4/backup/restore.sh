#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1
: "${BACKUP_PASS:?Falta la variable BACKUP_PASS}"

# Uso: bash backup/restore.sh <FECHA_BACKUP> <BINLOG> <STOP_POSITION>
# Ej:  bash backup/restore.sh 20261228_213246 binlog.000026 839
FECHA="$1"; BINLOG="$2"; STOP="$3"
CONTENEDOR="university_database_m0-mysql-1"
ORIGEN="C:/Users/Hp/Documents/ENTI/2n_Curs_2026-27/1r_Semestre/01_Bases_de_Datos/Proyecto/backups_cifrados"
INICIO=$(date +%s)

# 1. Restaurar la copia completa (sin escribir en el binlog)
openssl enc -d -aes-256-cbc -pbkdf2 -pass env:BACKUP_PASS -in "$ORIGEN/completa_$FECHA.sql.enc" \
  | docker exec -i "$CONTENEDOR" sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot --init-command="SET sql_log_bin=0"'

# 2. Aplicar el binlog hasta justo antes del desastre (PITR)
docker run --rm -v university_database_m0_mysql_data:/data:ro mysql:8.0-debian \
  mysqlbinlog --stop-position="$STOP" "/data/$BINLOG" \
  | docker exec -i "$CONTENEDOR" sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot --init-command="SET sql_log_bin=0"'

echo "Restauracion PITR OK en $(( $(date +%s) - INICIO )) segundos"