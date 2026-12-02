-- Admin widget: number and value of pending orders since 1 January 2026.
-- Fix: index (status, created_at), equality column first
SELECT COUNT(*) AS pending_orders, SUM(total) AS pending_value
FROM orders
WHERE status = 'pending' AND created_at >= '2026-01-01';
