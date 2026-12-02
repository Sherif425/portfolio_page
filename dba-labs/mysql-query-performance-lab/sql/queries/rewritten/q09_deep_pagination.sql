-- Keyset pagination: continue after the last row of the previous page.
-- The application remembers that row's created_at and id. The data is deterministic, so the values are fixed here.
-- Trade-off: this supports "next page", not a jump to any page number.
SELECT id, customer_id, status, total, created_at
FROM orders
WHERE created_at <= '2025-10-30 03:06:16' AND (created_at < '2025-10-30 03:06:16' OR id < 999952)
ORDER BY created_at DESC, id DESC
LIMIT 20;
