# MySQL query performance lab

**Lab project.** A small online shop database (about 7 million rows) with nine slow queries: what is wrong, the fix, and measured results.

> **Status:** the SQL files have not been run yet. Fill in the results table with your own measurements before publishing.

## Problem

The shop's pages and reports are slow. The tables have primary keys but no other indexes, and three queries are written in a way that an index alone can't fix.

## Setup

- MySQL 8.4 in Docker, 512 MB buffer pool, data in a Docker volume
- The data is generated with `CRC32()`, so every load is identical

| Table | Rows |
|---|---|
| order_items | 4,500,000 |
| orders | 1,500,000 |
| product_reviews | 800,000 |
| customers | 200,000 |
| products | 20,000 |

## How to run it (Ubuntu with Docker Desktop)

Start Docker Desktop first. Keep the lab inside your home folder, because Docker Desktop shares that folder by default. You need about 5 GB of free disk space.

```bash
cp .env.example .env          # then change the password in .env
docker compose version        # check that Docker answers
scripts/setup.sh              # creates the schema and loads the data
scripts/benchmark.sh before   # measures the 9 original queries
scripts/break_it.sh           # wrong against right column order in an index
scripts/apply_fix.sh          # adds the indexes and a histogram
scripts/benchmark.sh after    # the same 9 queries, with indexes
scripts/benchmark.sh rewritten rewritten   # the 3 rewritten queries
scripts/verify_rewrites.sh    # rewritten queries must return the same rows
```

The lab uses port 3307, so it can run beside a MySQL server already installed on port 3306. Results are saved in `docs/evidence/`.

Undo the fix: `scripts/rollback_fix.sh` hides the indexes, and `scripts/rollback_fix.sh --drop` removes them. Run `sql/92_restore_visible.sql` to show hidden indexes again. `scripts/cleanup.sh` deletes the container and all its data.

## What I found and what I changed

| Query | Problem | Change |
|---|---|---|
| q01 Customer order history | Full scan and sort | Index `(customer_id, created_at)` |
| q02 Pending orders value | Full scan | Index `(status, created_at)` |
| q03 Order details | Full scan of 4.5M lines | Covering index starting with `order_id` |
| q04 Top products of the month | Full scan and large join | The indexes for q02 and q03 |
| q05 Product reviews | Full scan and sort | Index `(product_id, is_approved, created_at)` |
| q06 Revenue from a small country | Wrong row estimate, full scan of orders | Index for q01, plus a histogram on `country` |
| q07 Customer by email | `LOWER()` on the column | Rewrite, plus index `(email)` |
| q08 Monthly status report | `YEAR()` and `MONTH()` on the column | Rewrite as a date range, plus index `(created_at)` |
| q09 Deep pagination | `OFFSET 500000` | Rewrite as keyset pagination, plus index `(created_at)` |

## Results

Copy `avg_ms` and `rows_examined_avg` from each `summary.txt`. For q07 to q09, "after" is the original query with indexes, which shows what an index can't fix.

| Query | Before (ms) | After (ms) | Rewritten (ms) | Rows examined: before → best |
|---|---|---|---|---|
| q01 | | | – | |
| q02 | | | – | |
| q03 | | | – | |
| q04 | | | – | |
| q05 | | | – | |
| q06 | | | – | |
| q07 | | | | |
| q08 | | | | |
| q09 | | | | |

## Limits

- Generated data on one virtual machine, with one query running at a time. Production results will differ.
- Each query runs several times, so most data is already in memory. First runs are slower.
- Every index makes writes slower and uses disk space. This lab doesn't measure that cost.
- Keyset pagination supports "next page", not a jump to any page number.
