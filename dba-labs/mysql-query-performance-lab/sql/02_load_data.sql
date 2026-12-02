-- Loads 7,020,000 rows:
--   customers 200,000 | products 20,000 | orders 1,500,000 | order_items 4,500,000 | product_reviews 800,000
-- Values come from CRC32(), not RAND(), so every load gives exactly the same data.
-- Deliberate skew: customer 42 is a very large buyer, products 1-200 are bestsellers,
-- about 2% of orders are pending, and about 0.1% of customers are in Iceland (IS).
USE shoplab;
SET SESSION sql_log_bin = 0;              -- lab data: don't fill the binary log
SET SESSION cte_max_recursion_depth = 2000;

-- Helper table with the numbers 1 to 1,500,000. Dropped at the end.
DROP TABLE IF EXISTS seq;
CREATE TABLE seq (n INT UNSIGNED NOT NULL PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO seq (n)
WITH RECURSIVE k AS (SELECT 0 AS i UNION ALL SELECT i + 1 FROM k WHERE i < 1499)
SELECT a.i * 1000 + b.i + 1
FROM k AS a JOIN k AS b ON b.i < 1000
ORDER BY 1;

INSERT INTO customers (id, email, full_name, country, created_at)
SELECT n,
       CONCAT('user', n, '@example.com'),
       CONCAT('Customer ', n),
       CASE WHEN h < 400 THEN 'US' WHEN h < 550 THEN 'GB' WHEN h < 700 THEN 'DE'
            WHEN h < 800 THEN 'FR' WHEN h < 900 THEN 'EG' WHEN h < 999 THEN 'AE' ELSE 'IS' END,
       '2023-01-01' + INTERVAL CRC32(CONCAT('cd', n)) % 47000000 SECOND
FROM (SELECT n, CRC32(CONCAT('cc', n)) % 1000 AS h FROM seq WHERE n <= 200000) AS s
ORDER BY n;

INSERT INTO products (id, name, category_id, price)
SELECT n, CONCAT('Product ', n), 1 + n % 40, 5 + (CRC32(CONCAT('pp', n)) % 49500) / 100
FROM seq WHERE n <= 20000
ORDER BY n;

DROP PROCEDURE IF EXISTS load_orders;
DELIMITER //
CREATE PROCEDURE load_orders()
BEGIN
  -- Loads in blocks of 100,000 orders, so each transaction stays small.
  DECLARE lo INT DEFAULT 1;
  WHILE lo <= 1500000 DO
    -- 1 to 5 lines per order, at the product's price
    INSERT INTO order_items (id, order_id, product_id, quantity, unit_price)
    SELECT i.id, i.order_id, p.id, i.quantity, p.price
    FROM (
      SELECT (s.n - 1) * 5 + d.k AS id,
             s.n AS order_id,
             IF(CRC32(CONCAT('ih', s.n, '-', d.k)) % 10 < 3,
                1 + CRC32(CONCAT('ip', s.n, '-', d.k)) % 200,
                1 + CRC32(CONCAT('ip', s.n, '-', d.k)) % 20000) AS product_id,
             1 + CRC32(CONCAT('iq', s.n, '-', d.k)) % 3 AS quantity
      FROM seq AS s
      JOIN (SELECT 1 AS k UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5) AS d
        ON d.k <= 1 + s.n % 5
      WHERE s.n BETWEEN lo AND lo + 99999
    ) AS i
    JOIN products AS p ON p.id = i.product_id
    ORDER BY i.id;

    -- The order total is the real sum of its lines
    INSERT INTO orders (id, customer_id, status, total, shipping_address, created_at)
    SELECT t.order_id,
           IF(t.order_id % 500 = 0, 42, 1 + CRC32(CONCAT('oc', t.order_id)) % 200000),
           CASE WHEN t.h < 2 THEN 'pending' WHEN t.h < 5 THEN 'processing'
                WHEN t.h < 10 THEN 'cancelled' ELSE 'completed' END,
           t.total,
           CONCAT(t.order_id % 900 + 1, ' Example Street, Building ', t.order_id % 40 + 1,
                  ', Apartment ', t.order_id % 60 + 1, ', Sample City, Postal Code ', 10000 + t.order_id % 89999),
           '2024-07-01' + INTERVAL t.order_id * 42 + CRC32(CONCAT('od', t.order_id)) % 3600 SECOND
    FROM (
      SELECT order_id, SUM(quantity * unit_price) AS total, CRC32(CONCAT('os', order_id)) % 100 AS h
      FROM order_items
      WHERE id BETWEEN (lo - 1) * 5 + 1 AND (lo + 99999) * 5
      GROUP BY order_id
    ) AS t
    ORDER BY t.order_id;

    SET lo = lo + 100000;
  END WHILE;
END//
DELIMITER ;
CALL load_orders();
DROP PROCEDURE load_orders;

INSERT INTO product_reviews (id, product_id, customer_id, rating, is_approved, body, created_at)
SELECT n,
       IF(CRC32(CONCAT('rh', n)) % 10 < 3,
          1 + CRC32(CONCAT('rp', n)) % 200, 1 + CRC32(CONCAT('rp', n)) % 20000),
       1 + CRC32(CONCAT('rc', n)) % 200000,
       1 + CRC32(CONCAT('rr', n)) % 5,
       CRC32(CONCAT('ra', n)) % 100 >= 5,
       CONCAT('Review ', n, ': ', REPEAT('sample text ', 5 + n % 20)),
       '2024-07-01' + INTERVAL CRC32(CONCAT('rd', n)) % 63000000 SECOND
FROM seq WHERE n <= 800000
ORDER BY n;

DROP TABLE seq;
ANALYZE TABLE customers, products, orders, order_items, product_reviews;
