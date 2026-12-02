-- Rollback step 1: hide the new indexes. This is a fast metadata change.
-- The indexes are still maintained, so you can bring them back with 92_restore_visible.sql.
USE shoplab;
ALTER TABLE orders
  ALTER INDEX idx_orders_customer_created INVISIBLE,
  ALTER INDEX idx_orders_status_created   INVISIBLE,
  ALTER INDEX idx_orders_created          INVISIBLE;
ALTER TABLE order_items     ALTER INDEX idx_items_order_cover INVISIBLE;
ALTER TABLE product_reviews ALTER INDEX idx_reviews_product_approved_created INVISIBLE;
ALTER TABLE customers       ALTER INDEX idx_customers_email INVISIBLE;
