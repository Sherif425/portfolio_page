#!/usr/bin/env bash
# Step 1 (safe, instant): make new indexes INVISIBLE so the optimizer ignores them but they are still maintained.
# Step 2 (optional, after observation): drop them.  Usage: rollback_fix.sh [--drop]
. "$(dirname "$0")/lib.sh"
if [ "${1:-}" = "--drop" ]; then mysql_file /sql/91_rollback_drop_indexes.sql
else mysql_file /sql/90_rollback_invisible.sql; fi
