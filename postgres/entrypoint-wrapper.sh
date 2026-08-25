#!/bin/bash
set -e

if [ -z "$SECRET_BASE" ]; then
    echo "SECRET_BASE is required so Postgres can derive the same password as the app."
    exit 1
fi

. /derive.sh
export POSTGRES_PASSWORD=$(derive_secret "postgres" 32)
export POSTGRES_USER="${POSTGRES_USER:-user}"
export POSTGRES_DB="${POSTGRES_DB:-dashboard}"

exec docker-entrypoint.sh postgres -c listen_addresses='*'
