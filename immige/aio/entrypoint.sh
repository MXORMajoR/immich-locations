#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR=/config
PGDATA="${CONFIG_DIR}/postgres"
PGBIN="/usr/lib/postgresql/${PG_MAJOR}/bin"
PG_PORT=5433
REDIS_SOCKET_PATH=/run/valkey/valkey.sock

log() { echo "[immige] $*"; }

mkdir -p "${CONFIG_DIR}/redis" "${PGDATA}" /run/postgresql /run/valkey /etc/immige
chown postgres:postgres "${PGDATA}" /run/postgresql
chown valkey:valkey "${CONFIG_DIR}/redis" /run/valkey
chmod 700 "${PGDATA}"

PASSWORD_FILE="${CONFIG_DIR}/db-password"
if [ ! -s "${PASSWORD_FILE}" ]; then
  head -c 64 /dev/urandom | tr -dc 'A-Za-z0-9' | head -c 32 > "${PASSWORD_FILE}"
  chmod 600 "${PASSWORD_FILE}"
fi
DB_PASSWORD_VALUE="$(cat "${PASSWORD_FILE}")"

if [ ! -s "${PGDATA}/PG_VERSION" ]; then
  log "Creating a new database cluster (PostgreSQL ${PG_MAJOR})"
  PWFILE="$(mktemp)"
  printf '%s' "${DB_PASSWORD_VALUE}" > "${PWFILE}"
  chown postgres:postgres "${PWFILE}"
  gosu postgres "${PGBIN}/initdb" -D "${PGDATA}" \
    --username=postgres \
    --pwfile="${PWFILE}" \
    --auth=scram-sha-256 \
    --data-checksums \
    --encoding=UTF8 \
    --locale=C.UTF-8
  rm -f "${PWFILE}"
else
  FOUND_MAJOR="$(cat "${PGDATA}/PG_VERSION")"
  if [ "${FOUND_MAJOR}" != "${PG_MAJOR}" ]; then
    log "ERROR: database in ${PGDATA} is PostgreSQL ${FOUND_MAJOR} but this image ships ${PG_MAJOR}."
    exit 1
  fi
fi

cat > "${PGDATA}/immige.conf" <<EOF
listen_addresses = '127.0.0.1'
port = ${PG_PORT}
unix_socket_directories = '/run/postgresql'
shared_preload_libraries = 'vchord.so'
search_path = '"\$user", public'
dynamic_shared_memory_type = mmap
shared_buffers = 256MB
work_mem = 16MB
max_wal_size = 5GB
wal_compression = on
autovacuum_vacuum_scale_factor = 0.1
autovacuum_analyze_scale_factor = 0.05
EOF
chown postgres:postgres "${PGDATA}/immige.conf"

for line in "include_if_exists = 'immige.conf'" "include_if_exists = 'postgresql.override.conf'"; do
  grep -qxF "${line}" "${PGDATA}/postgresql.conf" || echo "${line}" >> "${PGDATA}/postgresql.conf"
done

cat > /etc/immige/valkey.conf <<EOF
port 0
bind 127.0.0.1
unixsocket ${REDIS_SOCKET_PATH}
unixsocketperm 777
dir ${CONFIG_DIR}/redis
save 900 1
save 300 100
save 60 10000
appendonly no
daemonize no
EOF

: "${DB_HOSTNAME:=127.0.0.1}"
: "${DB_PORT:=${PG_PORT}}"
: "${DB_USERNAME:=postgres}"
: "${DB_PASSWORD:=${DB_PASSWORD_VALUE}}"
: "${DB_DATABASE_NAME:=immige}"
: "${REDIS_HOSTNAME:=127.0.0.1}"
: "${REDIS_SOCKET:=${REDIS_SOCKET_PATH}}"
export DB_HOSTNAME DB_PORT DB_USERNAME DB_PASSWORD DB_DATABASE_NAME REDIS_HOSTNAME REDIS_SOCKET PGBIN

log "Starting database, redis and the Immige server"
exec /usr/bin/supervisord -c /etc/immige/supervisord.conf
