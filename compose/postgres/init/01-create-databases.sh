#!/bin/sh
# Runs once, when the Postgres volume is first created.
# One database and one owner role per service: no service can read another's data.
set -eu

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v pw="$SHOP_API_DB_PASSWORD" <<'SQL'
CREATE ROLE shop_api LOGIN PASSWORD :'pw';
CREATE DATABASE shop OWNER shop_api;
REVOKE ALL ON DATABASE shop FROM PUBLIC;
SQL

# Later phases add: orders (shop_orders) and insights (shop_insights).
