#!/usr/bin/env bash
# Build the lab from scratch: start MySQL, create schema, load ~7M rows.
. "$(dirname "$0")/lib.sh"
docker compose up -d
wait_healthy
echo "[1/2] Creating schema (intentionally under-indexed)"; mysql_file /sql/01_schema.sql
echo "[2/2] Loading data - typically several minutes depending on disk/CPU"
time mysql_file /sql/02_load_data.sql
mysql_q "SELECT table_name, table_rows AS approx_rows, ROUND(data_length/1048576) AS data_mb, ROUND(index_length/1048576) AS index_mb FROM information_schema.tables WHERE table_schema='shoplab' ORDER BY data_length DESC;"
