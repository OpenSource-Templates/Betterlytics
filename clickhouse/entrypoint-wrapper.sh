#!/bin/bash
set -e

if [ -z "$SECRET_BASE" ]; then
    echo "SECRET_BASE is required so ClickHouse can derive the same passwords as the app."
    exit 1
fi

. /derive.sh

export CLICKHOUSE_PASSWORD=$(derive_secret "clickhouse-admin" 32)
export CLICKHOUSE_BACKEND_PASSWORD=$(derive_secret "clickhouse-backend" 32)
export CLICKHOUSE_DASHBOARD_PASSWORD=$(derive_secret "clickhouse-dashboard" 32)
export CLICKHOUSE_DB="${CLICKHOUSE_DB:-analytics}"
export CLICKHOUSE_USER="${CLICKHOUSE_USER:-admin}"
export CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT="${CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT:-1}"
export CLICKHOUSE_BACKEND_USER="${CLICKHOUSE_BACKEND_USER:-backend}"
export CLICKHOUSE_DASHBOARD_USER="${CLICKHOUSE_DASHBOARD_USER:-dashboard}"

mkdir -p /var/lib/clickhouse /etc/clickhouse-server/users.d /var/log/clickhouse-server
chown -R 101:101 /var/lib/clickhouse /etc/clickhouse-server/users.d /var/log/clickhouse-server || true

exec /entrypoint.sh "$@"
