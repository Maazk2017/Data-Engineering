-- SUBQUERIES
-- Non-coorelated subquries (Inner query is independent of outer query)
-- Scalar (Query that returns single row for exmple query with aggregate functions)

SELECT 
	p.product_name,
	p.product_id,
	p.list_price

FROM production.products p
WHERE p.list_price > (
						SELECT AVG(list_price) FROM production.products	
					 );
-- Muiltiple Rows ()
SELECT c.customer_id, c.first_name, c.state
FROM sales.customers c
WHERE c.customer_id IN (SELECT customer_id FROM sales.customers WHERE state = 'NY');

SELECT
    p.*
FROM production.products p
WHERE category_id IN ( SELECT category_id FROM production.categories WHERE category_name IN ('Children Bicycles', 'Road Bikes', 'Cyclocross Bicycles')
);

-- Derived Table as a non-coorelated
SELECT AVG(staff_order_counts.order_count) AS average_order_count_per_staff
FROM (
    SELECT o.staff_id, COUNT(o.order_id) AS order_count
    FROM sales.orders o
    GROUP BY o.staff_id
) AS staff_order_counts;

--
