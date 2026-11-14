-- Exercises
-- 5.1 Write a query using a scalar subquery that returns all products with a list_price above the average price in their brand. Use a correlated subquery in WHERE.
SELECT p.*
FROM production.products p
WHERE p.list_price > (SELECT AVG(list_price) FROM production.products);

-- 5.2  Write a query using IN that returns all orders placed by customers living in New York or California.
SELECT o.*
FROM sales.orders o
WHERE o.customer_id IN (SELECT c.customer_id FROM sales.customers c WHERE c.state IN ('NY', 'CA'));

-- 5.3 The following query is meant to find customers who never ordered, but has a NULL trap. Fix it:
SELECT customer_id FROM sales.customers
WHERE customer_id NOT IN (SELECT customer_id FROM sales.orders);

SELECT c.customer_id FROM sales.customers c
WHERE NOT EXISTS (SELECT 1 FROM sales.orders o 
WHERE o.customer_id = c.customer_id);










-- 5.4 Using a derived table in FROM, write a query that finds the average number of items per order across all orders.
SELECT AVG(count_items_per_order) avg_items_per_order
FROM (SELECT oi.order_id, COUNT(oi.item_id) count_items_per_order FROM sales.order_items oi GROUP BY oi.order_id) AS total_orders_per_item

-- 5.5

-- 5.6 - Use CROSS APPLY to return the top 3 most recent orders for each customer. Show customer_id, first_name, order_id, and order_date.
SELECT c.customer_id, c.first_name, o.order_id, o.order_date
FROM sales.customers c
CROSS APPLY (
    SELECT TOP 3 order_id, order_date
    FROM sales.orders ord
    WHERE ord.customer_id = c.customer_id
    ORDER BY order_date DESC
) o;


-- 5.7 - Think About It: = ANY (subquery) is functionally identical to IN (subquery). Given that, when would you choose ANY over IN, and when would you choose ALL? What business question naturally maps to ALL that cannot be expressed cleanly with IN?
/*
IN is usually used with and works with = operator
ANY is used with operators like > < >= <=

use ANY when task need to be fulfilled on any specificed condition out of the presented one
use ALL when task need to be fulfilled on all the specificed condition

IN cannot check < > >= <= ALL can so use all in that case otherwise use IN
*/