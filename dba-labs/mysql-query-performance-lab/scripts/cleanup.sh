#!/usr/bin/env bash
# Removes containers AND the data volume. Evidence files in docs/evidence are kept.
. "$(dirname "$0")/lib.sh"
docker compose down -v --remove-orphans
