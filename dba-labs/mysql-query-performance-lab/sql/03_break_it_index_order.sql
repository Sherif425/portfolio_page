-- BREAK IT: the same two columns in two different orders.
-- Creates two temporary lab indexes, runs query q02 with each one, then removes both.
-- Predict first: how many index entries will each plan read?
USE shoplab;
ALTER TABLE orders
  ADD INDEX lab_wrong_created_status (created_at, status),
  ADD INDEX lab_right_status_created (status, created_at),
  ALGORITHM=INPLACE, LOCK=NONE;

SELECT 'WRONG ORDER (created_at, status)' AS test;
EXPLAIN ANALYZE
SELECT COUNT(*) AS pending_orders, SUM(total) AS pending_value
FROM orders FORCE INDEX (lab_wrong_created_status)
WHERE status = 'pending' AND created_at >= '2026-01-01';

SELECT 'RIGHT ORDER (status, created_at)' AS test;
EXPLAIN ANALYZE
SELECT COUNT(*) AS pending_orders, SUM(total) AS pending_value
FROM orders FORCE INDEX (lab_right_status_created)
WHERE status = 'pending' AND created_at >= '2026-01-01';

-- Handler_read_next counts the index entries each plan really walked through.
FLUSH STATUS;
SELECT SUM(total) AS wrong_order FROM orders FORCE INDEX (lab_wrong_created_status)
WHERE status = 'pending' AND created_at >= '2026-01-01';
SHOW SESSION STATUS WHERE Variable_name IN ('Handler_read_next', 'Handler_icp_attempts', 'Handler_icp_match');
FLUSH STATUS;
SELECT SUM(total) AS right_order FROM orders FORCE INDEX (lab_right_status_created)
WHERE status = 'pending' AND created_at >= '2026-01-01';
SHOW SESSION STATUS WHERE Variable_name IN ('Handler_read_next', 'Handler_icp_attempts', 'Handler_icp_match');

ALTER TABLE orders DROP INDEX lab_wrong_created_status, DROP INDEX lab_right_status_created;
