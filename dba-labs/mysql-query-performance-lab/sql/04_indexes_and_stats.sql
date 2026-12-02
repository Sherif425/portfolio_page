-- The fix. Each index exists for a named query.
-- To learn the most, run these statements one at a time and benchmark after each.
-- LOCK=NONE: reads and writes continue during the build, or the statement fails at once.
USE shoplab;

-- q01 (latest orders of one customer) and q06 (join from customers to orders)
ALTER TABLE orders ADD INDEX idx_orders_customer_created (customer_id, created_at), ALGORITHM=INPLACE, LOCK=NONE;

-- q02 and q04: equality column first, range column second
ALTER TABLE orders ADD INDEX idx_orders_status_created (status, created_at), ALGORITHM=INPLACE, LOCK=NONE;

-- rewritten q08 and q09. InnoDB adds the primary key (id) to the end automatically.
ALTER TABLE orders ADD INDEX idx_orders_created (created_at), ALGORITHM=INPLACE, LOCK=NONE;

-- q03 and q04: finds the lines of an order and covers the revenue calculation
ALTER TABLE order_items ADD INDEX idx_items_order_cover (order_id, product_id, quantity, unit_price), ALGORITHM=INPLACE, LOCK=NONE;

-- q05: filter columns first, then the sort column
ALTER TABLE product_reviews ADD INDEX idx_reviews_product_approved_created (product_id, is_approved, created_at), ALGORITHM=INPLACE, LOCK=NONE;

-- rewritten q07
ALTER TABLE customers ADD INDEX idx_customers_email (email), ALGORITHM=INPLACE, LOCK=NONE;

ANALYZE TABLE customers, orders, order_items, product_reviews;

-- q06: country has no index, so the optimizer guesses. A histogram gives it the real distribution.
ANALYZE TABLE customers UPDATE HISTOGRAM ON country WITH 16 BUCKETS;
