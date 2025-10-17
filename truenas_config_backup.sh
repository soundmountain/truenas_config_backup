#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'

ENV_FILE="/your/path/.env"

if [[ -n "${ENV_FILE}" ]]; then
  if [[ -f "${ENV_FILE}" ]]; then
    echo "loading env from: ${ENV_FILE}"
    set -a
    # shellcheck disable=SC1090
    source "${ENV_FILE}"
    set +a
  else
    echo "! ENV_FILE not found: ${ENV_FILE}" >&2
    echo "Create an .env file with the following content:"
    echo 'TRUENAS_HOST=""'
    echo 'TRUENAS_API_KEY=""'
    echo 'BACKUP_FOLDER=""'
    echo 'SEED=true|false'
    echo 'AUTH_KEYS=true|false'
    echo ''
    echo 'harden it using chmod 600 /your/path/.env' 
    echo 'Populate the path to it in ENV_FILE="/your/path/.env"'
    exit 1
  fi
fi

: "${TRUENAS_HOST:?missing: TRUENAS_HOST}"
: "${TRUENAS_API_KEY:?missing: TRUENAS_API_KEY}"
: "${BACKUP_FOLDER:?missing: BACKUP_FOLDER}"

SEED="${SEED:-true}"
AUTH_KEYS="${AUTH_KEYS:-true}"

to_bool() {
  local v="${1:-}"
  case "${v,,}" in
    true|1|yes|y)  printf '%s' true  ;;
    false|0|no|n)  printf '%s' false ;;
    *)             printf '%s' "${v}" ;;
  esac
}
SEED="$(to_bool "${SEED}")"
AUTH_KEYS="$(to_bool "${AUTH_KEYS}")"

mkdir -p -- "${BACKUP_FOLDER}"

truenas_url="https://${TRUENAS_HOST}"
api_path="/api/v2.0/config/save"

parameters=$(printf '{"secretseed": %s, "pool_keys": true, "root_authorized_keys": %s}' \
  "${SEED}" "${AUTH_KEYS}")

stamp="$(date +%F)"
outfile="${BACKUP_FOLDER}/${TRUENAS_HOST}_${stamp}.tar"
tmpfile="${outfile}.partial"

echo "$(date '+%F %R') starting backup"

curl --silent --show-error --fail-with-body \
  --retry 3 --retry-delay 2 --retry-all-errors \
  --connect-timeout 10 --max-time 180 \
  -k -X POST \
  -H "Authorization: Bearer ${TRUENAS_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "${parameters}" \
  "${truenas_url}${api_path}" \
  --output "${tmpfile}"

mv -f -- "${tmpfile}" "${outfile}"
echo "Backup saved to ${outfile}"
echo "$(date '+%F %R') backup finished"
