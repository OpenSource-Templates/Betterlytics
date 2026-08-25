FROM clickhouse/clickhouse-server:25.8

COPY config.xml /etc/clickhouse-server/config.d/config.xml
COPY entrypoint-wrapper.sh /entrypoint-wrapper.sh
COPY derive.sh /derive.sh
COPY init-users.sh /docker-entrypoint-initdb.d/init-users.sh

RUN chmod +x /entrypoint-wrapper.sh /derive.sh /docker-entrypoint-initdb.d/init-users.sh \
    && mkdir -p /var/lib/clickhouse /etc/clickhouse-server/users.d /var/log/clickhouse-server

ENV CLICKHOUSE_DB=analytics \
    CLICKHOUSE_USER=admin \
    CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT=1 \
    CLICKHOUSE_BACKEND_USER=backend \
    CLICKHOUSE_DASHBOARD_USER=dashboard

EXPOSE 8123 9000

ENTRYPOINT ["/bin/bash", "/entrypoint-wrapper.sh"]
