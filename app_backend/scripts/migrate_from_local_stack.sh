#!/usr/bin/env bash
# Migracion UNICA de los datos del stack antiguo (docker-compose.yml "local" + Traefik de
# traefik_configuration/) al nuevo stack de produccion (docker-compose.production.yml).
#
#   ./scripts/migrate_from_local_stack.sh -- --ip
#   ./scripts/migrate_from_local_stack.sh -- --domain api.ejemplo.com --email ops@ejemplo.com --allow-ip-access
#
# Lo que hay a la derecha de "--" se pasa tal cual a ./deploy.sh (modo IP/dominio).
# Si ya existe .envs/.production/.stack se puede omitir.
#
# Pasos:
#   1. Prepara .envs/.production y levanta SOLO el postgres nuevo.
#   2. Detiene django/celery/flower antiguos (el postgres antiguo sigue vivo).
#   3. pg_dump (formato custom) del postgres antiguo -> backups/pre_migration_*.dump
#   4. pg_restore en el postgres nuevo y verificacion tabla por tabla (conteo de filas).
#   5. Copia los archivos media del stack antiguo (carpeta del repo) al volumen nuevo.
#   6. Detiene (sin borrar volumenes) el resto del stack antiguo y su Traefik.
#   7. Ejecuta ./deploy.sh --reset-admin-password (migraciones, superusuario, seed...).
#
# El volumen antiguo geoanemia_back_local_postgres_data_default NO se borra: sirve de
# respaldo y para volver atras (ver manual, "Rollback").
#
# Opciones propias (antes de "--"):  --skip-media  --no-deploy  --force
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

SKIP_MEDIA=0; NO_DEPLOY=0; FORCE=0; DEPLOY_ARGS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --skip-media) SKIP_MEDIA=1 ;;
    --no-deploy)  NO_DEPLOY=1 ;;
    --force)      FORCE=1 ;;
    -h|--help)    sed -n '2,24p' "$0"; exit 0 ;;
    --)           shift; DEPLOY_ARGS=("$@"); break ;;
    *) die "Opcion desconocida: $1 (los flags de deploy.sh van despues de '--')" ;;
  esac
  shift
done

MARKER="${ENV_DIR}/.migrated_from_local"
require_docker
container_exists "${OLD_PG_CONTAINER}" || die "No existe el contenedor ${OLD_PG_CONTAINER}: no hay stack antiguo que migrar."
if [[ -f "${MARKER}" && ${FORCE} -eq 0 ]]; then
  die "La migracion ya se hizo (${MARKER}). Use --force solo si sabe lo que hace."
fi

# 1. Configuracion y postgres nuevo -----------------------------------------------------
if [[ ${#DEPLOY_ARGS[@]} -gt 0 || ! -f "${STACK_ENV}" ]]; then
  [[ ${#DEPLOY_ARGS[@]} -gt 0 ]] || die "Falta el modo: ./scripts/migrate_from_local_stack.sh -- --ip   (o --domain ... --email ...)"
  log "Preparando configuracion de produccion"
  "${ROOT_DIR}/deploy.sh" --init-only "${DEPLOY_ARGS[@]}"
fi

# El postgres antiguo debe estar corriendo para poder volcarlo
if ! container_running "${OLD_PG_CONTAINER}"; then
  log "Iniciando ${OLD_PG_CONTAINER} (solo lectura de datos)"
  docker start "${OLD_PG_CONTAINER}" >/dev/null
fi
old_psql() { docker exec -i "${OLD_PG_CONTAINER}" sh -c 'PGPASSWORD="$POSTGRES_PASSWORD" psql -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" -tA'; }
new_psql() { dc exec -T postgres sh -c 'PGPASSWORD="$POSTGRES_PASSWORD" psql -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" -tA'; }

log "Levantando el postgres nuevo"
dc build postgres
dc up -d --wait --wait-timeout 120 postgres
wait_postgres_healthy

TABLES_SQL="select count(*) from information_schema.tables where table_schema='public';"
new_tables="$(echo "${TABLES_SQL}" | new_psql)"
if [[ "${new_tables}" != "0" && ${FORCE} -eq 0 ]]; then
  die "La base NUEVA ya tiene ${new_tables} tablas: no se sobrescribe. (--force para restaurar encima, con --clean)"
fi

ROWS_SQL="select table_name || '=' || (xpath('/row/c/text()', query_to_xml(format('select count(*) as c from public.%I', table_name), false, true, '')))[1]::text from information_schema.tables where table_schema='public' and table_type='BASE TABLE' order by 1;"

# 2. Detener la aplicacion antigua (evita escrituras durante el dump) ---------------------
log "Deteniendo django/celery/flower del stack antiguo"
old_app_src=""
for c in "${OLD_APP_CONTAINERS[@]}"; do
  if container_exists "${c}"; then
    if [[ -z "${old_app_src}" ]]; then
      old_app_src="$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/app"}}{{.Source}}{{end}}{{end}}' "${c}" 2>/dev/null || true)"
    fi
    container_running "${c}" && docker stop -t 30 "${c}" >/dev/null
  fi
done

# 3. Dump ---------------------------------------------------------------------------------
mkdir -p "${BACKUP_DIR}"; chmod 700 "${BACKUP_DIR}"
dump="${BACKUP_DIR}/pre_migration_$(date +%Y%m%dT%H%M%S).dump"
log "pg_dump del postgres antiguo -> ${dump}"
docker exec "${OLD_PG_CONTAINER}" sh -c \
  'PGPASSWORD="$POSTGRES_PASSWORD" pg_dump -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc --no-owner --no-acl' > "${dump}"
[[ -s "${dump}" ]] || die "El dump salio vacio."
dc exec -T postgres pg_restore -l < "${dump}" >/dev/null || die "El dump no es valido (pg_restore -l fallo)."
echo "    $(du -h "${dump}" | cut -f1)  ${dump}"

# 4. Restore + verificacion ---------------------------------------------------------------
log "Restaurando en el postgres nuevo"
clean_flag=""; [[ "${new_tables}" != "0" ]] && clean_flag="--clean --if-exists"
set +e
# shellcheck disable=SC2016
dc exec -T postgres sh -c \
  "PGPASSWORD=\"\$POSTGRES_PASSWORD\" pg_restore -h localhost -U \"\$POSTGRES_USER\" -d \"\$POSTGRES_DB\" --no-owner --no-acl ${clean_flag}" \
  < "${dump}"
rc=$?
set -e
[[ ${rc} -eq 0 ]] || warn "pg_restore devolvio ${rc}; se decide por la verificacion de filas."

log "Verificando conteo de filas por tabla (antiguo vs nuevo)"
old_rows="$(echo "${ROWS_SQL}" | old_psql)"
new_rows="$(echo "${ROWS_SQL}" | new_psql)"
if [[ "${old_rows}" != "${new_rows}" ]]; then
  diff <(echo "${old_rows}") <(echo "${new_rows}") || true
  die "Los datos NO coinciden. El stack antiguo sigue intacto (postgres corriendo; reiniciar con 'docker start' los demas contenedores). Revise y repita."
fi
echo "    OK: $(echo "${old_rows}" | wc -l) tablas con los mismos conteos."

# 5. Media --------------------------------------------------------------------------------
if [[ ${SKIP_MEDIA} -eq 0 ]]; then
  src_root="${old_app_src:-${ROOT_DIR}}"
  media_src="${src_root}/geoanemia_back/media"
  if [[ -d "${media_src}" && -n "$(ls -A "${media_src}" 2>/dev/null)" ]]; then
    log "Copiando media de ${media_src} al volumen nuevo"
    dc run --rm --no-deps -T --user root --entrypoint sh -v "${media_src}:/old_media:ro" django \
      -c 'cp -a /old_media/. /app/geoanemia_back/media/ && chown -R django:django /app/geoanemia_back/media'
  else
    log "No hay archivos media en ${media_src} (nada que copiar)."
  fi
fi

# 6. Detener el stack antiguo (sin borrar volumenes) --------------------------------------
log "Deteniendo el resto del stack antiguo (volumenes intactos)"
for c in "${OLD_OTHER_CONTAINERS[@]}"; do container_running "${c}" && docker stop -t 20 "${c}" >/dev/null || true; done
old_tr="$(old_traefik_running || true)"
if [[ -n "${old_tr}" ]]; then
  # shellcheck disable=SC2086
  docker stop ${old_tr} >/dev/null
  # shellcheck disable=SC2086
  docker update --restart=no ${old_tr} >/dev/null
fi
container_running "${OLD_PG_CONTAINER}" && docker stop -t 30 "${OLD_PG_CONTAINER}" >/dev/null
date -u +%FT%TZ > "${MARKER}"

log "Datos migrados. Volumen antiguo conservado: geoanemia_back_local_postgres_data_default"

# 7. Despliegue ---------------------------------------------------------------------------
if [[ ${NO_DEPLOY} -eq 1 ]]; then
  echo "Falta ejecutar:  ./deploy.sh --reset-admin-password"
  exit 0
fi
log "Ejecutando deploy.sh (migraciones, superusuario, seed)"
exec "${ROOT_DIR}/deploy.sh" --reset-admin-password
