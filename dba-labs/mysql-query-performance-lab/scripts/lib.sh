#!/usr/bin/env bash
# Shared helpers. Source from other scripts.
set -euo pipefail
export MSYS_NO_PATHCONV=1   # stop Git Bash on Windows rewriting /container/paths
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
[ -f .env ] || { echo "ERROR: .env not found. Run: cp .env.example .env" >&2; exit 1; }
set -a; . ./.env; set +a
EVIDENCE_DIR="$ROOT_DIR/docs/evidence"

# mysql_q "SQL"            -> run inline SQL as root against shoplab
mysql_q()    { docker compose exec -T -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql mysql -uroot --table shoplab -e "$1"; }
# mysql_file /sql/x.sql    -> run a file that is mounted at /sql inside the container
mysql_file() { docker compose exec -T -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql sh -c "mysql -uroot --table < $1"; }
wait_healthy() {
  echo -n "Waiting for MySQL to become healthy"
  for _ in $(seq 1 90); do
    if [ "$(docker inspect -f '{{.State.Health.Status}}' mysql-perf 2>/dev/null)" = "healthy" ]; then echo " ok"; return 0; fi
    echo -n "."; sleep 2
  done
  echo; echo "MySQL did not become healthy; check: docker compose logs mysql" >&2; exit 1
}
