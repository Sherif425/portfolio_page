-- Product page: the 10 newest approved reviews of a bestseller.
-- Fix: index (product_id, is_approved, created_at)
SELECT id, rating, body, created_at
FROM product_reviews
WHERE product_id = 42 AND is_approved = 1
ORDER BY created_at DESC, id DESC
LIMIT 10;
