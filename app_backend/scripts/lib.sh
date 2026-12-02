#!/usr/bin/env bash
# Funciones compartidas por deploy.sh y scripts/*.sh. Se usa con `source`.
# shellcheck shell=bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_DIR="${ROOT_DIR}/.envs/.production"
DJANGO_ENV="${ENV_DIR}/.django"
POSTGRES_ENV="${ENV_DIR}/.postgres"
STACK_ENV="${ENV_DIR}/.stack"
COMPOSE_FILE="${ROOT_DIR}/docker-compose.production.yml"
GENERATED_DIR="${ROOT_DIR}/.generated/traefik"
PROJECT_NAME="${COMPOSE_PROJECT_NAME:-geoanemia}"
BACKUP_DIR="${BACKUP_DIR:-${ROOT_DIR}/backups}"

# Contenedores / proyectos del stack antiguo (docker-compose.yml "local" + traefik_configuration)
OLD_PG_CONTAINER="geoanemia_back_local_postgres_default"
OLD_APP_CONTAINERS=(
  geoanemia_back_local_django_default
  geoanemia_back_local_celeryworker_default
  geoanemia_back_local_celerybeat_default
  geoanemia_back_local_flower_default
)
OLD_OTHER_CONTAINERS=(geoanemia_back_local_redis_default)
OLD_TRAEFIK_PROJECT="traefik_configuration"

umask 077

if [[ -t 1 ]]; then
  C_RED=$'\033[31m'; C_GRN=$'\033[32m'; C_YEL=$'\033[33m'; C_BLD=$'\033[1m'; C_OFF=$'\033[0m'
else
  C_RED=""; C_GRN=""; C_YEL=""; C_BLD=""; C_OFF=""
fi
log()  { printf '%s==>%s %s\n' "${C_GRN}" "${C_OFF}" "$*"; }
warn() { printf '%sAVISO:%s %s\n' "${C_YEL}" "${C_OFF}" "$*" >&2; }
die()  { printf '%sERROR:%s %s\n' "${C_RED}" "${C_OFF}" "$*" >&2; exit 1; }

# --- Archivos .env ------------------------------------------------------------------

# get_var FILE KEY -> imprime el valor (vacio si no existe)
get_var() {
  local file="$1" key="$2"
  [[ -f "${file}" ]] || return 0
  { grep -E "^${key}=" "${file}" || true; } | tail -n 1 | cut -d= -f2-
}

# set_var FILE KEY VALUE -> crea o reemplaza KEY=VALUE (idempotente, conserva permisos)
set_var() {
  local file="$1" key="$2" value="$3" tmp
  tmp="$(mktemp)"
  KV_VALUE="${value}" awk -v key="${key}" '
    BEGIN { found = 0 }
    index($0, key "=") == 1 { print key "=" ENVIRON["KV_VALUE"]; found = 1; next }
    { print }
    END { if (!found) print key "=" ENVIRON["KV_VALUE"] }
  ' "${file}" > "${tmp}"
  cat "${tmp}" > "${file}"
  rm -f "${tmp}"
}

# Valor vacio o marcador CHANGE_ME => hay que generarlo
needs_value() {
  local v
  v="$(get_var "$1" "$2")"
  [[ -z "${v}" || "${v}" == CHANGE_ME* ]]
}

rand_secret() { openssl rand -base64 64 | tr -dc 'A-Za-z0-9' | cut -c1-"${1:-32}"; }
rand_hex()    { openssl rand -hex "${1:-32}"; }

# --- Docker compose -----------------------------------------------------------------

# Hash de la configuracion generada de Traefik: si cambia, se recrea el contenedor.
config_hash() {
  if [[ -d "${GENERATED_DIR}" ]]; then
    cat "${GENERATED_DIR}"/* 2>/dev/null | sha256sum | cut -c1-16
  else
    echo none
  fi
}

# dc ARGS... -> docker compose con el archivo, el proyecto y las variables correctas
dc() {
  local profile=()
  if [[ "$(get_var "${STACK_ENV}" ENABLE_FLOWER)" == "true" ]]; then
    profile=(--profile flower)
  fi
  TRAEFIK_CONFIG_HASH="$(config_hash)" docker compose \
    -f "${COMPOSE_FILE}" --env-file "${STACK_ENV}" -p "${PROJECT_NAME}" \
    ${profile[@]+"${profile[@]}"} "$@"
}

require_docker() {
  command -v docker >/dev/null 2>&1 || die "Docker no esta instalado (ver docs/MANUAL_BACKEND.md, seccion Requisitos)."
  docker compose version >/dev/null 2>&1 || die "Falta el plugin 'docker compose' (v2)."
  docker info >/dev/null 2>&1 || die "No se puede hablar con el daemon de Docker (permisos? usar 'sudo usermod -aG docker \$USER' y volver a entrar)."
}

wait_postgres_healthy() {
  local cid tries=0
  cid="$(dc ps -q postgres)"
  [[ -n "${cid}" ]] || die "El contenedor de postgres no existe."
  until [[ "$(docker inspect -f '{{.State.Health.Status}}' "${cid}")" == "healthy" ]]; do
    tries=$((tries + 1))
    [[ ${tries} -le 60 ]] || die "Postgres no llego a estado healthy (revisar: ./deploy.sh logs postgres)."
    sleep 2
  done
}

container_running() { [[ "$(docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null || true)" == "true" ]]; }
container_exists()  { docker inspect "$1" >/dev/null 2>&1; }

# Contenedores del proyecto traefik_configuration (stack antiguo) que estan corriendo
old_traefik_running() {
  docker ps -q --filter "label=com.docker.compose.project=${OLD_TRAEFIK_PROJECT}" 2>/dev/null
}

# --- Traefik ------------------------------------------------------------------------

# render_traefik: genera .generated/traefik/{traefik.yml,dynamic.yml} segun .stack
render_traefik() {
  local mode domain email https_port allow_ip
  mode="$(get_var "${STACK_ENV}" DEPLOY_MODE)"
  domain="$(get_var "${STACK_ENV}" DOMAIN)"
  email="$(get_var "${STACK_ENV}" ACME_EMAIL)"
  https_port="$(get_var "${STACK_ENV}" HTTPS_PORT)"; https_port="${https_port:-443}"
  allow_ip="$(get_var "${STACK_ENV}" ALLOW_IP_ACCESS)"
  mkdir -p "${GENERATED_DIR}"
  chmod 755 "${GENERATED_DIR}"

  {
    echo "# GENERADO por deploy.sh (no editar a mano). Modo: ${mode}"
    cat <<'EOF'
log:
  level: INFO
accessLog: {}
entryPoints:
  web:
    address: ':80'
  legacy:
    address: ':8000'
EOF
    if [[ "${mode}" == "domain" ]]; then
      cat <<EOF
  websecure:
    address: ':443'
certificatesResolvers:
  le:
    acme:
      email: '${email}'
      storage: /acme/acme.json
      httpChallenge:
        entryPoint: web
EOF
    fi
    cat <<'EOF'
providers:
  file:
    filename: /etc/traefik/conf/dynamic.yml
    watch: true
EOF
  } > "${GENERATED_DIR}/traefik.yml"

  {
    echo "# GENERADO por deploy.sh (no editar a mano). Modo: ${mode}"
    echo "http:"
    echo "  routers:"
    if [[ "${mode}" == "domain" ]]; then
      cat <<EOF
    media-https:
      rule: 'Host(\`${domain}\`) && PathPrefix(\`/media/\`)'
      entryPoints: [websecure]
      service: media
      priority: 100
      tls:
        certResolver: le
    django-https:
      rule: 'Host(\`${domain}\`)'
      entryPoints: [websecure]
      service: django
      priority: 50
      tls:
        certResolver: le
    redirect-http:
      rule: 'Host(\`${domain}\`)'
      entryPoints: [web]
      middlewares: [https-redirect]
      service: noop@internal
      priority: 1000
EOF
    fi
    if [[ "${mode}" == "ip" || "${allow_ip}" == "true" ]]; then
      cat <<'EOF'
    media-ip:
      rule: 'PathPrefix(`/media/`)'
      entryPoints: [web, legacy]
      service: media
      priority: 100
    django-ip:
      rule: 'PathPrefix(`/`)'
      entryPoints: [web, legacy]
      service: django
      priority: 1
EOF
    fi
    if [[ "${mode}" == "domain" ]]; then
      echo "  middlewares:"
      echo "    https-redirect:"
      echo "      redirectScheme:"
      echo "        scheme: https"
      echo "        permanent: true"
      if [[ "${https_port}" != "443" ]]; then
        echo "        port: '${https_port}'"
      fi
    fi
    cat <<'EOF'
  services:
    django:
      loadBalancer:
        servers:
          - url: http://django:5000
    media:
      loadBalancer:
        servers:
          - url: http://media:80
EOF
  } > "${GENERATED_DIR}/dynamic.yml"
  chmod 644 "${GENERATED_DIR}/traefik.yml" "${GENERATED_DIR}/dynamic.yml"
}
