-- 1. JOIN: each order line, with its product name
SELECT o.id, o.status, i.sku, i.qty, p.name, i.qty * i.price AS line
FROM orders o
JOIN order_items i ON i.order_id = o.id
JOIN products p    ON p.sku = i.sku
ORDER BY o.created DESC LIMIT 5;

-- 2. Aggregate: units and revenue per product, paid orders only
SELECT p.name, sum(i.qty) AS units, sum(i.qty * i.price) AS revenue
FROM order_items i
JOIN orders o   ON o.id = i.order_id
JOIN products p ON p.sku = i.sku
WHERE o.status = 'paid'
GROUP BY p.name ORDER BY revenue DESC;

-- 3. The mistake: summing an order-level column after joining to lines
--    (an order with three lines is counted three times)
SELECT sum(o.total) AS revenue
FROM orders o JOIN order_items i ON i.order_id = o.id
WHERE o.status = 'paid';

-- 3b. The fix: sum at the order level, filter with IN (or aggregate lines first)
SELECT sum(total) AS revenue
FROM orders
WHERE status = 'paid' AND id IN (SELECT order_id FROM order_items);

-- 4. LEFT JOIN: paid orders with and without lines
SELECT count(*) AS paid_orders, count(i.order_id) AS with_items,
       count(*) - count(i.order_id) AS without_items
FROM orders o
LEFT JOIN (SELECT DISTINCT order_id FROM order_items) i ON i.order_id = o.id
WHERE o.status = 'paid';

-- 5. Window functions: change from the day before, and a running total
SELECT day, revenue,
       revenue - lag(revenue) OVER (ORDER BY day) AS change,
       sum(revenue) OVER (ORDER BY day)           AS running_total
FROM (SELECT created::date AS day, sum(total) AS revenue
      FROM orders WHERE status = 'paid' AND created >= current_date - 6
      GROUP BY 1) d
ORDER BY day;

-- 6. Window per group: number the lines in each order, most expensive first
SELECT order_id, sku, price,
       row_number() OVER (PARTITION BY order_id ORDER BY price DESC) AS n
FROM order_items
WHERE order_id IN (SELECT order_id FROM order_items GROUP BY 1 HAVING count(*) > 2 LIMIT 2);

-- 7. Query plan: the latest failed payments (slow: reads every row)
EXPLAIN ANALYZE
SELECT id, total, created FROM orders
WHERE status = 'payment_failed' ORDER BY created DESC LIMIT 20;

-- 8. An index that matches the filter, then the sort
CREATE INDEX CONCURRENTLY orders_status_created ON orders (status, created);

-- 9. Same query again, then the cost: index sizes
EXPLAIN ANALYZE
SELECT id, total, created FROM orders
WHERE status = 'payment_failed' ORDER BY created DESC LIMIT 20;

SELECT indexrelname AS index, pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes WHERE relname = 'orders';
