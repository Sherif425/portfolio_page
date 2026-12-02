-- Report: top 10 products by revenue in May 2026.
-- Fix: index (status, created_at) on orders, covering index on order_items
SELECT p.id, p.name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE o.status = 'completed'
  AND o.created_at >= '2026-05-01' AND o.created_at < '2026-06-01'
GROUP BY p.id, p.name
ORDER BY revenue DESC, p.id
LIMIT 10;
