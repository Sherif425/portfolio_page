-- Page "Order details": all lines of one order.
-- Fix: index on order_items starting with order_id
SELECT oi.id, p.name, oi.quantity, oi.unit_price
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 1234567
ORDER BY oi.id;
