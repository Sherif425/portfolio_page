-- Page "My orders": the 20 newest orders of one customer (a very large buyer).
-- Fix: index (customer_id, created_at)
SELECT id, status, total, created_at
FROM orders
WHERE customer_id = 42
ORDER BY created_at DESC, id DESC
LIMIT 20;
