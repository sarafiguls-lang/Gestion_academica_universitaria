#!/usr/bin/env bash
set -euo pipefail
: "${BACKUP_PASS:?Debes exportar la variable BACKUP_PASS antes de ejecutar}"
FECHA=$(date +"%Y%m%d_%H%M%S")
DESTINO="${HOME}/backups_gestion_academica"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-root}"
DB_NAME="gestion_academica"
mkdir -p "$DESTINO"
MYSQL_PWD="${MYSQL_PWD:-}" mysqldump \
  -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" \
  --single-transaction --routines --triggers --events --flush-logs \
  "$DB_NAME" > "${DESTINO}/full_${DB_NAME}_${FECHA}.sql"
openssl enc -aes-256-cbc -salt -pbkdf2 \
  -in "${DESTINO}/full_${DB_NAME}_${FECHA}.sql" \
  -out "${DESTINO}/full_${DB_NAME}_${FECHA}.sql.enc" \
  -pass env:BACKUP_PASS
rm -f "${DESTINO}/full_${DB_NAME}_${FECHA}.sql"
tar -czf "${DESTINO}/binlogs_${FECHA}.tar.gz" -C /var/lib/mysql . --wildcards 'mysql-bin.*' 2>/dev/null || true
if [ -f "${DESTINO}/binlogs_${FECHA}.tar.gz" ]; then
  openssl enc -aes-256-cbc -salt -pbkdf2 \
    -in "${DESTINO}/binlogs_${FECHA}.tar.gz" \
    -out "${DESTINO}/binlogs_${FECHA}.tar.gz.enc" \
    -pass env:BACKUP_PASS
  rm -f "${DESTINO}/binlogs_${FECHA}.tar.gz"
fi
echo "Backup cifrado generado en: $DESTINO ($FECHA)"