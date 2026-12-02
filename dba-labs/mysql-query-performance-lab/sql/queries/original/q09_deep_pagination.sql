-- Admin list: page 25,001 with 20 orders per page.
-- Problem: OFFSET makes MySQL produce 500,000 rows and throw them away.
SELECT id, customer_id, status, total, created_at
FROM orders
ORDER BY created_at DESC, id DESC
LIMIT 20 OFFSET 500000;
