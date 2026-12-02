#!/usr/bin/env bash
# Usage: scripts/benchmark.sh <label> [query-set]
#   label     : before | after | any name -> output folder docs/evidence/<label>/
#   query-set : original (default) | rewritten
# For each query: EXPLAIN FORMAT=TREE, EXPLAIN ANALYZE, then 5 timed executions.
# Timing comes from performance_schema digest statistics (server-side, excludes client/network).
. "$(dirname "$0")/lib.sh"
LABEL="${1:?usage: benchmark.sh <label> [original|rewritten]}"; SET="${2:-original}"
OUT="$EVIDENCE_DIR/$LABEL"; mkdir -p "$OUT"
RUNS=5
mysql_q "TRUNCATE TABLE performance_schema.events_statements_summary_by_digest;" >/dev/null
for f in sql/queries/"$SET"/*.sql; do
  q="$(basename "$f" .sql)"; sql="$(grep -v '^--' "$f" | tr '\n' ' ' | sed 's/;[[:space:]]*$//')"
  echo "== $q ($SET)"
  { echo "-- $q | $SET | $(date -u +%FT%TZ)"; echo "-- $sql"; echo; } > "$OUT/$q.plan.txt"
  mysql_q "EXPLAIN FORMAT=TREE $sql" >> "$OUT/$q.plan.txt"
  mysql_q "EXPLAIN ANALYZE $sql"     >> "$OUT/$q.plan.txt"
  mysql_q "EXPLAIN $sql"             >> "$OUT/$q.plan.txt"   # tabular: type/key/rows/filtered/Extra
  for _ in $(seq 1 $RUNS); do mysql_q "$sql" > /dev/null; done
done
mysql_q "
SELECT LEFT(DIGEST_TEXT, 70)                       AS query,
       COUNT_STAR                                  AS execs,
       ROUND(AVG_TIMER_WAIT/1e9, 1)                AS avg_ms,
       ROUND(MAX_TIMER_WAIT/1e9, 1)                AS max_ms,
       ROUND(SUM_ROWS_EXAMINED/COUNT_STAR)         AS rows_examined_avg,
       ROUND(SUM_ROWS_SENT/COUNT_STAR)             AS rows_sent_avg,
       SUM_NO_INDEX_USED                           AS no_index_used,
       SUM_SORT_ROWS                               AS sort_rows,
       SUM_CREATED_TMP_DISK_TABLES                 AS tmp_disk_tables
FROM performance_schema.events_statements_summary_by_digest
WHERE SCHEMA_NAME = 'shoplab' AND DIGEST_TEXT NOT LIKE 'EXPLAIN%' AND DIGEST_TEXT NOT LIKE 'TRUNCATE%'
ORDER BY AVG_TIMER_WAIT DESC;" | tee "$OUT/summary.txt"
echo "Evidence written to docs/evidence/$LABEL/"
