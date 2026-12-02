-- The same month as a range: start included, end excluded.
SELECT status, COUNT(*) AS orders_count, SUM(total) AS order_value
FROM orders
WHERE created_at >= '2026-05-01' AND created_at < '2026-06-01'
GROUP BY status
ORDER BY status;
