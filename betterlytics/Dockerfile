FROM ghcr.io/betterlytics/betterlytics-selfhost:latest

COPY derive.sh /derive.sh
COPY entrypoint.sh /entrypoint.sh
COPY nginx.conf /etc/nginx/templates/nginx.conf
COPY supervisord.conf /etc/supervisor/conf.d/betterlytics.conf
COPY env.base /etc/betterlytics.env.base

RUN chmod +x /derive.sh /entrypoint.sh

ENV HTTP_SCHEME=http \
    FORCE_HTTP_SCHEME=https \
    PORT=8080 \
    SERVER_HOST=0.0.0.0 \
    SERVER_PORT=3001 \
    LOG_LEVEL=info \
    DATA_RETENTION_DAYS=365 \
    CLICKHOUSE_DB=analytics \
    CLICKHOUSE_USER=admin \
    CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT=1 \
    CLICKHOUSE_BACKEND_USER=backend \
    CLICKHOUSE_DASHBOARD_USER=dashboard \
    POSTGRES_DB=dashboard \
    POSTGRES_USER=user

EXPOSE 8080

ENTRYPOINT ["/bin/bash", "/entrypoint.sh"]
