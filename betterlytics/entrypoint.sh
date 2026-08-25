#!/bin/bash
set -e

export PATH="/app/initializer/node_modules/.bin:$PATH"
export PORT="${PORT:-8080}"

if [ -z "$SECRET_BASE" ]; then
    echo "SECRET_BASE is required. Set it on the Railway service before deploying."
    exit 1
fi

if [ -z "$DOMAIN" ]; then
    echo "DOMAIN is required (no protocol), e.g. analytics.example.com or your-app.up.railway.app"
    exit 1
fi

. /derive.sh

export CLICKHOUSE_PASSWORD=$(derive_secret "clickhouse-admin" 32)
export CLICKHOUSE_BACKEND_PASSWORD=$(derive_secret "clickhouse-backend" 32)
export CLICKHOUSE_DASHBOARD_PASSWORD=$(derive_secret "clickhouse-dashboard" 32)
export POSTGRES_PASSWORD=$(derive_secret "postgres" 32)
export POSTGRES_SITECONFIG_RO_PASSWORD=$(derive_secret "postgres-siteconfig-ro" 32)
export NEXTAUTH_SECRET=$(derive_secret "nextauth" 64)
export TOTP_SECRET_ENCRYPTION_KEY=$(derive_secret "totp-encryption" 32)

PG_HOST="${POSTGRES_HOST:-postgres.railway.internal}"
CH_HOST="${CLICKHOUSE_HOST:-clickhouse.railway.internal}"
PG_PORT="${POSTGRES_PORT:-5432}"
CH_PORT="${CLICKHOUSE_PORT:-8123}"

export POSTGRES_URL="postgresql://user:${POSTGRES_PASSWORD}@${PG_HOST}:${PG_PORT}/dashboard?schema=public"
export SITE_CONFIG_DATABASE_URL="postgresql://siteconfig_ro:${POSTGRES_SITECONFIG_RO_PASSWORD}@${PG_HOST}:${PG_PORT}/dashboard"
export CLICKHOUSE_URL="http://${CH_HOST}:${CH_PORT}"
export CLICKHOUSE_DB="${CLICKHOUSE_DB:-analytics}"
export CLICKHOUSE_USER="${CLICKHOUSE_USER:-admin}"
export CLICKHOUSE_BACKEND_USER="${CLICKHOUSE_BACKEND_USER:-backend}"
export CLICKHOUSE_DASHBOARD_USER="${CLICKHOUSE_DASHBOARD_USER:-dashboard}"
export POSTGRES_DB="${POSTGRES_DB:-dashboard}"
export POSTGRES_USER="${POSTGRES_USER:-user}"

export HTTP_SCHEME="${HTTP_SCHEME:-http}"
export FORCE_HTTP_SCHEME="${FORCE_HTTP_SCHEME:-https}"
export PUBLIC_BASE_URL="${FORCE_HTTP_SCHEME}://${DOMAIN}"
export NEXTAUTH_URL="${PUBLIC_BASE_URL}"
export PUBLIC_ANALYTICS_BASE_URL="${PUBLIC_BASE_URL}"
export PUBLIC_TRACKING_SERVER_ENDPOINT="${PUBLIC_BASE_URL}"
export SSL_DOMAIN="${DOMAIN}"

wait_for() {
    host="$1"
    port="$2"
    name="$3"
    i=0
    while [ "$i" -lt 40 ]; do
        if (echo >/dev/tcp/"$host"/"$port") >/dev/null 2>&1; then
            echo "$name is reachable at $host:$port"
            return 0
        fi
        i=$((i + 1))
        echo "Waiting for $name at $host:$port ($i/40)..."
        sleep 3
    done
    echo "Timed out waiting for $name at $host:$port"
    return 1
}

wait_for "$PG_HOST" "$PG_PORT" "Postgres"
wait_for "$CH_HOST" "$CH_PORT" "ClickHouse"

run_with_retry() {
    label="$1"
    shift
    n=0
    until [ "$n" -ge 15 ]; do
        echo "$label (attempt $((n + 1))/15)..."
        if "$@"; then
            return 0
        fi
        n=$((n + 1))
        sleep 4
    done
    echo "$label failed after 15 attempts"
    return 1
}

cd /app/initializer
run_with_retry "ClickHouse migrations" env NODE_ENV=production node scripts/run-migration.js
run_with_retry "PostgreSQL migrations" prisma migrate deploy --schema /app/initializer/prisma/schema.prisma

echo "Running post-migration scripts..."
node scripts/post_migrate_siteconfig_ro.js
node scripts/post_migrate_monitoring_ro.js

echo "Configuring nginx on port ${PORT} (TLS is terminated by Railway)..."
export PORT
envsubst '${PORT}' < /etc/nginx/templates/nginx.conf > /etc/nginx/conf.d/default.conf

echo "Starting services..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/betterlytics.conf
