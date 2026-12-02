-- Undo of 90_rollback_invisible.sql: the optimizer can use the indexes again.
USE shoplab;
ALTER TABLE orders
  ALTER INDEX idx_orders_customer_created VISIBLE,
  ALTER INDEX idx_orders_status_created   VISIBLE,
  ALTER INDEX idx_orders_created          VISIBLE;
ALTER TABLE order_items     ALTER INDEX idx_items_order_cover VISIBLE;
ALTER TABLE product_reviews ALTER INDEX idx_reviews_product_approved_created VISIBLE;
ALTER TABLE customers       ALTER INDEX idx_customers_email VISIBLE;
