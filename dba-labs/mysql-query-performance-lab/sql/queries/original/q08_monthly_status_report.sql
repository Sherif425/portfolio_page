-- Report: orders and value by status for May 2026.
-- Problem: YEAR() and MONTH() must be calculated for every row, so no range can be used.
SELECT status, COUNT(*) AS orders_count, SUM(total) AS order_value
FROM orders
WHERE YEAR(created_at) = 2026 AND MONTH(created_at) = 5
GROUP BY status
ORDER BY status;
