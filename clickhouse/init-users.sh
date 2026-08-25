#!/bin/bash
set -e

clickhouse-client --query="CREATE USER IF NOT EXISTS ${CLICKHOUSE_BACKEND_USER} IDENTIFIED BY '${CLICKHOUSE_BACKEND_PASSWORD}';"
clickhouse-client --query="CREATE USER IF NOT EXISTS ${CLICKHOUSE_DASHBOARD_USER} IDENTIFIED BY '${CLICKHOUSE_DASHBOARD_PASSWORD}';"

clickhouse-client --query="CREATE ROLE IF NOT EXISTS dashboard_role;"
clickhouse-client --query="CREATE ROLE IF NOT EXISTS backend_role;"

clickhouse-client --query="GRANT SELECT ON analytics.*, INSERT ON analytics.*, ALTER ON analytics.*, CREATE VIEW ON analytics.*, SELECT ON system.databases, SELECT ON system.tables TO backend_role;"
clickhouse-client --query="GRANT SELECT ON analytics.* TO dashboard_role;"

clickhouse-client --query="GRANT backend_role TO ${CLICKHOUSE_BACKEND_USER};"
clickhouse-client --query="GRANT dashboard_role TO ${CLICKHOUSE_DASHBOARD_USER};"
