#!/usr/bin/env bash
# Despliegue de produccion de Geoanemia en un solo comando. Idempotente.
#
#   Primera vez, modo IP (HTTP sobre la IP publica del EC2):
#       ./deploy.sh --ip
#   Primera vez, modo dominio (HTTPS con Let's Encrypt):
#       ./deploy.sh --domain api.ejemplo.com --email ops@ejemplo.com
#   Siguientes veces (actualizar):
#       ./deploy.sh --pull
#
# Ver docs/MANUAL_BACKEND.md. Ayuda: ./deploy.sh --help
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/scripts/lib.sh"
cd "${ROOT_DIR}"

ORIG_ARGS=("$@")
# Valores opcionales por entorno (los flags tienen prioridad)
ENV_DOMAIN="${DOMAIN:-}"; ENV_EMAIL="${ACME_EMAIL:-}"; PUBLIC_IP_ENV="${PUBLIC_IP:-}"

usage() {
  cat <<'EOF'
Uso: ./deploy.sh [opciones]            (despliega / actualiza)
     ./deploy.sh status                (estado de los contenedores)
     ./deploy.sh logs [servicio]       (logs en vivo)
     ./deploy.sh down                  (detiene el stack; NO borra datos)
     ./deploy.sh compose <args...>     (docker compose con el archivo y variables correctas)

Modo (la primera vez es obligatorio elegir uno; luego se recuerda):
  --ip                    HTTP sobre la IP publica (puerto 80 + puerto legacy)
  --public-ip A.B.C.D     IP publica (si se omite: autodeteccion EC2 IMDSv2 / pregunta)
  --domain DOMINIO        HTTPS con Let's Encrypt (requiere DNS apuntando al servidor)
  --email CORREO          correo para Let's Encrypt (obligatorio con --domain)
  --allow-ip-access       en modo dominio, mantener ademas http://IP:PUERTO_LEGACY

Puertos:
  --http-port N           puerto HTTP publico (defecto 80; en modo dominio debe ser 80)
  --legacy-port N         puerto legacy adicional (defecto 8000)

Otras:
  --pull                  git pull --ff-only antes de desplegar
  --flower                activar Flower (solo en 127.0.0.1 del servidor)
  --skip-seed             no ejecutar seed_form
  --reset-admin-password  reemplazar la contrasena del admin por la del .django
  --init-only             solo generar .envs y configuracion, sin levantar nada
  --force-old-stack       continuar aunque el stack antiguo siga corriendo (no recomendado)
  -h, --help              esta ayuda
EOF
}

# --- Subcomandos simples ---------------------------------------------------------------
case "${1:-}" in
  status|logs|down|compose)
    sub="$1"; shift
    require_docker
    [[ -f "${STACK_ENV}" ]] || die "Aun no hay despliegue (falta ${STACK_ENV}). Ejecutar ./deploy.sh --ip o --domain."
    case "${sub}" in
      status)  exec docker compose -f "${COMPOSE_FILE}" --env-file "${STACK_ENV}" -p "${PROJECT_NAME}" ps ;;
      logs)    dc logs -f --tail=200 "$@"; exit $? ;;
      down)    dc down; exit $? ;;
      compose) dc "$@"; exit $? ;;
    esac
    ;;
esac

# --- Argumentos ------------------------------------------------------------------------
MODE_FLAG=""; DOMAIN_FLAG=""; EMAIL_FLAG=""; IP_FLAG=""
HTTP_PORT_FLAG=""; LEGACY_PORT_FLAG=""; ALLOW_IP_FLAG=""; FLOWER_FLAG=""
DO_PULL=0; SKIP_SEED=0; RESET_ADMIN=0; INIT_ONLY=0; FORCE_OLD=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ip)                 MODE_FLAG="ip" ;;
    --public-ip)          IP_FLAG="${2:?--public-ip requiere un valor}"; shift ;;
    --domain)             MODE_FLAG="domain"; DOMAIN_FLAG="${2:?--domain requiere un valor}"; shift ;;
    --email)              EMAIL_FLAG="${2:?--email requiere un valor}"; shift ;;
    --allow-ip-access)    ALLOW_IP_FLAG="true" ;;
    --http-port)          HTTP_PORT_FLAG="${2:?--http-port requiere un valor}"; shift ;;
    --legacy-port)        LEGACY_PORT_FLAG="${2:?--legacy-port requiere un valor}"; shift ;;
    --pull)               DO_PULL=1 ;;
    --flower)             FLOWER_FLAG="true" ;;
    --skip-seed)          SKIP_SEED=1 ;;
    --reset-admin-password) RESET_ADMIN=1 ;;
    --init-only)          INIT_ONLY=1 ;;
    --force-old-stack)    FORCE_OLD=1 ;;
    -h|--help)            usage; exit 0 ;;
    *) usage >&2; die "Opcion desconocida: $1" ;;
  esac
  shift
done

is_tty() { [[ -t 0 && -t 1 ]]; }
ask() { # ask "pregunta" -> lee respuesta (solo con terminal)
  local answer
  read -r -p "$1 " answer
  printf '%s' "${answer}"
}

detect_public_ip() {
  local token ip=""
  # EC2 IMDSv2
  token="$(curl -fsS -m 2 -X PUT 'http://169.254.169.254/latest/api/token' \
    -H 'X-aws-ec2-metadata-token-ttl-seconds: 60' 2>/dev/null || true)"
  if [[ -n "${token}" ]]; then
    ip="$(curl -fsS -m 2 -H "X-aws-ec2-metadata-token: ${token}" \
      'http://169.254.169.254/latest/meta-data/public-ipv4' 2>/dev/null || true)"
  fi
  # Fallback: servicio externo
  if [[ -z "${ip}" ]]; then
    ip="$(curl -fsS -m 5 https://checkip.amazonaws.com 2>/dev/null | tr -d '[:space:]' || true)"
  fi
  [[ "${ip}" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] && printf '%s' "${ip}"
  return 0
}

valid_ip()     { [[ "$1" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; }
valid_domain() { [[ "$1" =~ ^([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$ ]]; }
valid_email()  { [[ "$1" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]]; }
valid_port()   { [[ "$1" =~ ^[0-9]+$ ]] && (( $1 >= 1 && $1 <= 65535 )); }

# --- Preparacion -----------------------------------------------------------------------
require_docker
command -v openssl >/dev/null 2>&1 || die "Falta openssl."
command -v curl >/dev/null 2>&1 || die "Falta curl."

# git pull primero y se re-ejecuta la version nueva del script
if [[ ${DO_PULL} -eq 1 && -z "${DEPLOY_REEXEC:-}" ]]; then
  log "git pull --ff-only"
  git -C "${ROOT_DIR}" pull --ff-only
  filtered=()
  for a in "${ORIG_ARGS[@]}"; do [[ "$a" == "--pull" ]] || filtered+=("$a"); done
  DEPLOY_REEXEC=1 exec "${SCRIPT_DIR}/deploy.sh" ${filtered[@]+"${filtered[@]}"}
fi

# Proteccion: el stack antiguo (local) todavia corriendo => no pisar datos ni puertos
if [[ ${INIT_ONLY} -eq 0 && ${FORCE_OLD} -eq 0 ]]; then
  old_running=0
  container_running "${OLD_PG_CONTAINER}" && old_running=1
  for c in "${OLD_APP_CONTAINERS[@]}"; do container_running "${c}" && old_running=1; done
  [[ -n "$(old_traefik_running)" ]] && old_running=1
  if [[ ${old_running} -eq 1 ]]; then
    die "El stack ANTIGUO (docker-compose.yml local / traefik_configuration) sigue corriendo.
Desplegar encima crearia una base de datos vacia y chocaria con los puertos.
Primero migrar los datos:   ./scripts/migrate_from_local_stack.sh
(ver docs/MANUAL_BACKEND.md, seccion 'Migracion desde el stack antiguo')."
  fi
fi

mkdir -p "${ENV_DIR}"
chmod 700 "${ENV_DIR}"

# --- Archivos .env ---------------------------------------------------------------------
PENDING_PW_FLAG="${ENV_DIR}/.admin_password_pending"
TS="$(date +%Y%m%d%H%M%S)"

legacy_file() { # archivo existente que NO fue generado por este flujo (formato cookiecutter antiguo)
  [[ -f "$1" ]] && ! grep -q 'deploy.sh' "$1"
}

pg_volume_exists() { docker volume inspect "${PROJECT_NAME}_production_postgres_data" >/dev/null 2>&1; }

if legacy_file "${DJANGO_ENV}"; then
  mv "${DJANGO_ENV}" "${DJANGO_ENV}.legacy-${TS}"
  warn "Se encontro un ${DJANGO_ENV} antiguo (formato cookiecutter). Se movio a .django.legacy-${TS}."
  warn "Esos secretos estuvieron en el repositorio git: ROTAR cualquier clave real (AWS, SendGrid, ...)."
fi
if legacy_file "${POSTGRES_ENV}"; then
  if pg_volume_exists; then
    warn "${POSTGRES_ENV} no fue generado por deploy.sh pero ya existe el volumen de postgres: se conserva."
  else
    mv "${POSTGRES_ENV}" "${POSTGRES_ENV}.legacy-${TS}"
    warn "Se encontro un ${POSTGRES_ENV} antiguo (publicado en git). Se movio a .postgres.legacy-${TS} y se genera uno nuevo."
  fi
fi

if [[ ! -f "${POSTGRES_ENV}" ]]; then
  cp "${ENV_DIR}/.postgres.example" "${POSTGRES_ENV}"
fi
if needs_value "${POSTGRES_ENV}" POSTGRES_PASSWORD; then
  if pg_volume_exists; then
    die "Falta POSTGRES_PASSWORD en ${POSTGRES_ENV} pero el volumen de postgres ya existe: restaurar el archivo (la contrasena no se puede regenerar)."
  fi
  set_var "${POSTGRES_ENV}" POSTGRES_PASSWORD "$(rand_secret 40)"
  log "Generada POSTGRES_PASSWORD"
fi

if [[ ! -f "${DJANGO_ENV}" ]]; then
  cp "${ENV_DIR}/.django.example" "${DJANGO_ENV}"
fi
if needs_value "${DJANGO_ENV}" DJANGO_SECRET_KEY; then
  set_var "${DJANGO_ENV}" DJANGO_SECRET_KEY "$(rand_hex 40)"
  log "Generada DJANGO_SECRET_KEY"
fi
if needs_value "${DJANGO_ENV}" CELERY_FLOWER_PASSWORD; then
  set_var "${DJANGO_ENV}" CELERY_FLOWER_PASSWORD "$(rand_secret 24)"
fi
if needs_value "${DJANGO_ENV}" DJANGO_SUPERUSER_PASSWORD; then
  set_var "${DJANGO_ENV}" DJANGO_SUPERUSER_PASSWORD "$(rand_secret 20)"
  touch "${PENDING_PW_FLAG}"   # se mostrara UNA vez al final de un despliegue completo
  log "Generada DJANGO_SUPERUSER_PASSWORD"
fi
if [[ -z "$(get_var "${DJANGO_ENV}" DJANGO_SUPERUSER_EMAIL)" ]]; then
  set_var "${DJANGO_ENV}" DJANGO_SUPERUSER_EMAIL "admin@geoanemia.com"
fi

STACK_EXISTED=0
if [[ -f "${STACK_ENV}" ]]; then STACK_EXISTED=1; else cp "${ENV_DIR}/.stack.example" "${STACK_ENV}"; fi

# --- Resolver modo / dominio / IP ------------------------------------------------------
saved_mode=""
[[ ${STACK_EXISTED} -eq 1 ]] && saved_mode="$(get_var "${STACK_ENV}" DEPLOY_MODE)"
MODE="${MODE_FLAG:-${saved_mode}}"
if [[ -z "${MODE}" ]]; then
  if is_tty; then
    ans="$(ask 'Modo de despliegue: [1] IP publica (HTTP)  [2] Dominio (HTTPS) ?')"
    case "${ans}" in 2|domain|dominio) MODE=domain ;; *) MODE=ip ;; esac
  else
    die "Indicar el modo: ./deploy.sh --ip   o   ./deploy.sh --domain api.ejemplo.com --email ops@ejemplo.com"
  fi
fi

ALLOW_IP="${ALLOW_IP_FLAG:-$(get_var "${STACK_ENV}" ALLOW_IP_ACCESS)}"
ALLOW_IP="${ALLOW_IP:-false}"
HTTP_PORT="${HTTP_PORT_FLAG:-$(get_var "${STACK_ENV}" HTTP_PORT)}"; HTTP_PORT="${HTTP_PORT:-80}"
LEGACY_PORT="${LEGACY_PORT_FLAG:-$(get_var "${STACK_ENV}" LEGACY_PORT)}"; LEGACY_PORT="${LEGACY_PORT:-8000}"
HTTPS_PORT="$(get_var "${STACK_ENV}" HTTPS_PORT)"; HTTPS_PORT="${HTTPS_PORT:-443}"
FLOWER="${FLOWER_FLAG:-$(get_var "${STACK_ENV}" ENABLE_FLOWER)}"; FLOWER="${FLOWER:-false}"
valid_port "${HTTP_PORT}" || die "Puerto HTTP invalido: ${HTTP_PORT}"
valid_port "${LEGACY_PORT}" || die "Puerto legacy invalido: ${LEGACY_PORT}"

DOMAIN=""; ACME_EMAIL=""; PUBLIC_IP="$(get_var "${STACK_ENV}" PUBLIC_IP)"
if [[ "${MODE}" == "domain" ]]; then
  DOMAIN="${DOMAIN_FLAG:-${ENV_DOMAIN:-$(get_var "${STACK_ENV}" DOMAIN)}}"
  if [[ -z "${DOMAIN}" ]] && is_tty; then DOMAIN="$(ask 'Dominio (p. ej. api.ejemplo.com):')"; fi
  valid_domain "${DOMAIN}" || die "Dominio invalido o ausente: '${DOMAIN}' (usar --domain api.ejemplo.com)"
  ACME_EMAIL="${EMAIL_FLAG:-${ENV_EMAIL:-$(get_var "${STACK_ENV}" ACME_EMAIL)}}"
  if [[ -z "${ACME_EMAIL}" ]] && is_tty; then ACME_EMAIL="$(ask 'Correo para Let'"'"'s Encrypt:')"; fi
  valid_email "${ACME_EMAIL}" || die "Correo ACME invalido o ausente (usar --email ops@ejemplo.com)"
  [[ "${HTTP_PORT}" == "80" ]] || die "En modo dominio --http-port debe ser 80 (reto HTTP-01 de Let's Encrypt)."
  [[ "${LEGACY_PORT}" != "80" && "${LEGACY_PORT}" != "${HTTPS_PORT}" ]] || die "Puerto legacy en conflicto."
else
  [[ "${HTTP_PORT}" != "${LEGACY_PORT}" ]] || die "--http-port y --legacy-port no pueden ser iguales (use --http-port 80)."
fi

# IP publica: obligatoria en modo ip y con --allow-ip-access
if [[ "${MODE}" == "ip" || "${ALLOW_IP}" == "true" ]]; then
  if [[ -n "${IP_FLAG}" ]]; then
    PUBLIC_IP="${IP_FLAG}"
  elif [[ -n "${PUBLIC_IP_ENV:-}" ]]; then
    PUBLIC_IP="${PUBLIC_IP_ENV}"
  elif [[ -z "${PUBLIC_IP}" || "${MODE_FLAG}" == "ip" || -n "${ALLOW_IP_FLAG}" ]]; then
    # Primera vez, o se pidio --ip / --allow-ip-access explicitamente: (re)detectar.
    # Con una ejecucion sin flags se conserva la IP guardada en .stack.
    detected="$(detect_public_ip)"
    if [[ -n "${detected}" ]]; then
      PUBLIC_IP="${detected}"
    elif [[ -z "${PUBLIC_IP}" ]] && is_tty; then
      PUBLIC_IP="$(ask 'No se pudo detectar la IP publica. Ingresarla:')"
    fi
  fi
  valid_ip "${PUBLIC_IP}" || die "No hay IP publica valida (usar --public-ip A.B.C.D)."
fi

if [[ "${MODE}" == "domain" ]]; then
  resolved="$(getent hosts "${DOMAIN}" 2>/dev/null | awk '{print $1; exit}' || true)"
  if [[ -z "${resolved}" ]]; then
    warn "El dominio ${DOMAIN} no resuelve todavia: Let's Encrypt fallara hasta que el DNS apunte a este servidor."
  elif [[ -n "${PUBLIC_IP}" && "${resolved}" != "${PUBLIC_IP}" ]]; then
    warn "${DOMAIN} resuelve a ${resolved}, distinto de la IP publica detectada (${PUBLIC_IP})."
  fi
fi

HTTPS_HOST_IP="127.0.0.1"; [[ "${MODE}" == "domain" ]] && HTTPS_HOST_IP="0.0.0.0"
LEGACY_HOST_IP="0.0.0.0"
if [[ "${MODE}" == "domain" && "${ALLOW_IP}" != "true" ]]; then LEGACY_HOST_IP="127.0.0.1"; fi

set_var "${STACK_ENV}" DEPLOY_MODE "${MODE}"
set_var "${STACK_ENV}" PUBLIC_IP "${PUBLIC_IP}"
set_var "${STACK_ENV}" DOMAIN "${DOMAIN}"
set_var "${STACK_ENV}" ACME_EMAIL "${ACME_EMAIL}"
set_var "${STACK_ENV}" HTTP_PORT "${HTTP_PORT}"
set_var "${STACK_ENV}" LEGACY_PORT "${LEGACY_PORT}"
set_var "${STACK_ENV}" HTTPS_PORT "${HTTPS_PORT}"
set_var "${STACK_ENV}" ALLOW_IP_ACCESS "${ALLOW_IP}"
set_var "${STACK_ENV}" ENABLE_FLOWER "${FLOWER}"
set_var "${STACK_ENV}" LEGACY_HOST_IP "${LEGACY_HOST_IP}"
set_var "${STACK_ENV}" HTTPS_HOST_IP "${HTTPS_HOST_IP}"
chmod 600 "${DJANGO_ENV}" "${POSTGRES_ENV}" "${STACK_ENV}"

render_traefik
log "Modo: ${MODE}${DOMAIN:+ (${DOMAIN})}${PUBLIC_IP:+ IP ${PUBLIC_IP}}"

if [[ ${INIT_ONLY} -eq 1 ]]; then
  log "Configuracion generada en ${ENV_DIR} (--init-only: no se levanta nada)."
  if [[ -f "${PENDING_PW_FLAG}" ]]; then
    log "La contrasena inicial del admin quedo en ${DJANGO_ENV}; se mostrara al terminar el primer despliegue completo."
  fi
  exit 0
fi

# --- Despliegue ------------------------------------------------------------------------
if [[ "$(git -C "${ROOT_DIR}" rev-parse --is-inside-work-tree 2>/dev/null || true)" == "true" ]]; then
  log "Version: $(git -C "${ROOT_DIR}" log -1 --format='%h %s' 2>/dev/null || echo desconocida)"
fi

log "Construyendo imagenes"
dc build

log "Levantando postgres y redis"
dc up -d --wait --wait-timeout 120 postgres redis
wait_postgres_healthy

log "Migraciones"
dc run --rm --no-deps -T django python manage.py migrate --noinput

log "Levantando el stack"
dc up -d --remove-orphans --wait --wait-timeout 240

log "collectstatic"
dc exec -T django /entrypoint python manage.py collectstatic --noinput >/dev/null

log "Superusuario (desde DJANGO_SUPERUSER_* del entorno)"
if [[ ${RESET_ADMIN} -eq 1 ]]; then
  dc exec -T -e DJANGO_SUPERUSER_RESET_PASSWORD=true django /entrypoint /ensure-superuser
else
  dc exec -T django /entrypoint /ensure-superuser
fi

if [[ ${SKIP_SEED} -eq 0 ]]; then
  if dc exec -T django /entrypoint python manage.py help --commands 2>/dev/null | grep -qx 'seed_form'; then
    log "seed_form (formulario de encuestas, idempotente)"
    dc exec -T django /entrypoint python manage.py seed_form
  else
    warn "El comando seed_form no existe en esta version; se omite."
  fi
fi

echo
log "Estado"
dc ps

# Chequeo rapido de extremo a extremo
code="000"
if [[ "${MODE}" == "domain" ]]; then
  code="$(curl -s -o /dev/null -m 10 -w '%{http_code}' -H "Host: ${DOMAIN}" "http://127.0.0.1:${HTTP_PORT}/" || true)"
  [[ "${code}" == "301" || "${code}" == "308" ]] && smoke=ok || smoke=fail
else
  for _ in 1 2 3 4 5; do
    code="$(curl -s -o /dev/null -m 10 -w '%{http_code}' "http://127.0.0.1:${HTTP_PORT}/api/" || true)"
    [[ "${code}" != "000" ]] && break
    sleep 2
  done
  [[ "${code}" =~ ^[234] ]] && smoke=ok || smoke=fail
fi
[[ "${smoke}" == "ok" ]] || warn "Chequeo HTTP local devolvio ${code}. Revisar: ./deploy.sh logs"

echo
log "Despliegue completado."
if [[ "${MODE}" == "domain" ]]; then
  echo "    API / admin :  https://${DOMAIN}/   (admin: https://${DOMAIN}/$(get_var "${DJANGO_ENV}" DJANGO_ADMIN_URL))"
  [[ "${ALLOW_IP}" == "true" ]] && echo "    Acceso legacy: http://${PUBLIC_IP}:${LEGACY_PORT}/  (sin cifrar, solo transicion)"
else
  base="http://${PUBLIC_IP}"; [[ "${HTTP_PORT}" == "80" ]] || base="${base}:${HTTP_PORT}"
  echo "    API / admin :  ${base}/   (admin: ${base}/$(get_var "${DJANGO_ENV}" DJANGO_ADMIN_URL))"
  echo "    Puerto legacy: http://${PUBLIC_IP}:${LEGACY_PORT}/"
  echo "    (recuerde abrir esos puertos en el Security Group del EC2)"
fi

if [[ -f "${PENDING_PW_FLAG}" ]]; then
  echo
  if is_tty; then
    echo "${C_BLD}=================================================================${C_OFF}"
    echo "${C_BLD} GUARDE ESTA CONTRASENA: no se volvera a mostrar${C_OFF}"
    echo "   usuario    : $(get_var "${DJANGO_ENV}" DJANGO_SUPERUSER_EMAIL)"
    echo "   contrasena : $(get_var "${DJANGO_ENV}" DJANGO_SUPERUSER_PASSWORD)"
    echo " (queda solo en ${DJANGO_ENV}, permisos 600; cambiela desde el admin)"
    echo "${C_BLD}=================================================================${C_OFF}"
    rm -f "${PENDING_PW_FLAG}"
  else
    warn "Se genero la contrasena del admin; no se imprime en logs no interactivos."
    warn "Leerla en el servidor: grep DJANGO_SUPERUSER_PASSWORD ${DJANGO_ENV}"
  fi
fi
