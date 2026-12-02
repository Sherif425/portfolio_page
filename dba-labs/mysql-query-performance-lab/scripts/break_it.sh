#!/usr/bin/env bash
# Compares the same two index columns in the wrong and the right order. Saves the result as evidence.
. "$(dirname "$0")/lib.sh"
mkdir -p "$EVIDENCE_DIR"
mysql_file /sql/03_break_it_index_order.sql | tee "$EVIDENCE_DIR/index_order.txt"
