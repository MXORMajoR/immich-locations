#!/usr/bin/env bash
set -euo pipefail

export PGPASSWORD="${DB_PASSWORD}"

until "${PGBIN}/pg_isready" -h "${DB_HOSTNAME}" -p "${DB_PORT}" -q; do
  echo "[immige] waiting for the database"
  sleep 1
done

if ! "${PGBIN}/psql" -h "${DB_HOSTNAME}" -p "${DB_PORT}" -U "${DB_USERNAME}" -d postgres -tAc \
  "SELECT 1 FROM pg_database WHERE datname = '${DB_DATABASE_NAME}'" | grep -q 1; then
  echo "[immige] creating database ${DB_DATABASE_NAME}"
  "${PGBIN}/createdb" -h "${DB_HOSTNAME}" -p "${DB_PORT}" -U "${DB_USERNAME}" "${DB_DATABASE_NAME}"
fi

until valkey-cli -s "${REDIS_SOCKET}" ping 2>/dev/null | grep -q PONG; do
  echo "[immige] waiting for redis"
  sleep 1
done

exec start.sh
