#!/usr/bin/env bash
# A faster query is only a fix if it returns the same rows. Compares each rewritten query with its original.
. "$(dirname "$0")/lib.sh"
fail=0
for f in sql/queries/rewritten/*.sql; do
  q="$(basename "$f")"
  a="$(mysql_q "$(grep -v '^--' "sql/queries/original/$q")")"
  b="$(mysql_q "$(grep -v '^--' "$f")")"
  if [ -n "$a" ] && [ "$a" = "$b" ]; then echo "OK    $q"; else echo "DIFF  $q"; fail=1; fi
done
exit $fail
