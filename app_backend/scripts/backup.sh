#!/usr/bin/env bash
# Backup de la base de datos (pg_dump formato custom) y de los archivos subidos (media).
#
#   ./scripts/backup.sh                       # guarda en ./backups
#   BACKUP_DIR=/backups ./scripts/backup.sh   # otro directorio (debe existir y ser escribible)
#   BACKUP_KEEP_DAYS=30 ./scripts/backup.sh   # retencion (defecto 14 dias)
#
# Ejemplo de cron diario (3:15 am):
#   15 3 * * * cd /home/ubuntu/app/geoanemia-back && ./scripts/backup.sh >> backups/backup.log 2>&1
#
# Para restaurar: ./scripts/restore.sh <archivo.dump>   (ver docs/MANUAL_BACKEND.md)
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

KEEP_DAYS="${BACKUP_KEEP_DAYS:-14}"
require_docker
[[ -f "${STACK_ENV}" ]] || die "No hay despliegue (falta ${STACK_ENV})."
mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}" 2>/dev/null || true

ts="$(date +%Y%m%dT%H%M%S)"
db_file="${BACKUP_DIR}/geoanemia_db_${ts}.dump"
media_file="${BACKUP_DIR}/geoanemia_media_${ts}.tar.gz"

log "Dump de la base de datos -> ${db_file}"
dc exec -T postgres sh -c \
  'PGPASSWORD="$POSTGRES_PASSWORD" pg_dump -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc --no-owner --no-acl' \
  > "${db_file}.partial"
[[ -s "${db_file}.partial" ]] || { rm -f "${db_file}.partial"; die "El dump salio vacio."; }
mv "${db_file}.partial" "${db_file}"

log "Archivos media -> ${media_file}"
if dc exec -T django tar -C /app/geoanemia_back -czf - media > "${media_file}.partial" 2>/dev/null; then
  mv "${media_file}.partial" "${media_file}"
else
  rm -f "${media_file}.partial"
  warn "No se pudo respaldar media (si usa S3 es normal)."
fi

log "Eliminando backups con mas de ${KEEP_DAYS} dias"
find "${BACKUP_DIR}" -maxdepth 1 -type f \( -name 'geoanemia_db_*.dump' -o -name 'geoanemia_media_*.tar.gz' \) \
  -mtime +"${KEEP_DAYS}" -print -delete

log "Backup listo:"
ls -lh "${db_file}" "${media_file}" 2>/dev/null || ls -lh "${db_file}"
echo "Recuerde copiar los backups FUERA del servidor (p. ej. aws s3 cp / scp)."
