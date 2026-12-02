#!/usr/bin/env bash
# Restaura la base de datos (y opcionalmente media) desde un backup de scripts/backup.sh.
#
#   ./scripts/restore.sh backups/geoanemia_db_YYYYmmddTHHMMSS.dump [--media backups/geoanemia_media_....tar.gz] [--yes]
#
# DESTRUCTIVO: reemplaza el contenido actual de la base de datos. Se hace antes un
# backup de seguridad automatico.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

DUMP=""; MEDIA=""; YES=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --media) MEDIA="${2:?--media requiere un archivo}"; shift ;;
    --yes|-y) YES=1 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) DUMP="$1" ;;
  esac
  shift
done
[[ -n "${DUMP}" && -f "${DUMP}" ]] || die "Indicar el archivo .dump a restaurar (ver --help)."
[[ -z "${MEDIA}" || -f "${MEDIA}" ]] || die "No existe el archivo media: ${MEDIA}"

require_docker
[[ -f "${STACK_ENV}" ]] || die "No hay despliegue (falta ${STACK_ENV})."

if [[ ${YES} -eq 0 ]]; then
  read -r -p "Esto REEMPLAZA la base de datos actual con ${DUMP}. Escriba 'si' para continuar: " ans
  [[ "${ans}" == "si" ]] || die "Cancelado."
fi

log "Backup de seguridad previo"
"${ROOT_DIR}/scripts/backup.sh"

log "Deteniendo aplicacion (django, celery)"
dc stop django celeryworker celerybeat flower 2>/dev/null || dc stop django celeryworker celerybeat
dc up -d --wait postgres

log "Restaurando ${DUMP}"
set +e
dc exec -T postgres sh -c \
  'PGPASSWORD="$POSTGRES_PASSWORD" pg_restore -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner --no-acl' \
  < "${DUMP}"
rc=$?
set -e
[[ ${rc} -eq 0 ]] || warn "pg_restore termino con codigo ${rc} (suele ser por avisos de objetos inexistentes con --clean). Verifique los datos."

if [[ -n "${MEDIA}" ]]; then
  log "Restaurando media desde ${MEDIA}"
  dc run --rm --no-deps -T --user root --entrypoint sh -v "$(cd "$(dirname "${MEDIA}")" && pwd)/$(basename "${MEDIA}"):/restore/media.tar.gz:ro" django \
    -c 'tar -C /app/geoanemia_back -xzf /restore/media.tar.gz && chown -R django:django /app/geoanemia_back/media'
fi

log "Levantando de nuevo y aplicando migraciones pendientes"
dc run --rm --no-deps -T django python manage.py migrate --noinput
dc up -d --wait
log "Restauracion terminada."
