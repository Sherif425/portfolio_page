-- Rollback step 2: remove the indexes and the histogram completely.
-- To get them back you must run 04_indexes_and_stats.sql again.
USE shoplab;
ALTER TABLE orders
  DROP INDEX idx_orders_customer_created,
  DROP INDEX idx_orders_status_created,
  DROP INDEX idx_orders_created;
ALTER TABLE order_items     DROP INDEX idx_items_order_cover;
ALTER TABLE product_reviews DROP INDEX idx_reviews_product_approved_created;
ALTER TABLE customers       DROP INDEX idx_customers_email;
ANALYZE TABLE customers DROP HISTOGRAM ON country;
