-- Report: orders and revenue from Iceland, a very small group of customers.
-- Fix: index (customer_id, created_at) on orders, plus a histogram on customers.country
SELECT COUNT(*) AS orders_count, SUM(o.total) AS revenue
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
WHERE c.country = 'IS' AND o.status = 'completed';
