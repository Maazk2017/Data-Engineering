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

-- CO-RELATED SUBQUERIES
SELECT p1.product_name, p1.list_price, p1.category_id
FROM production.products p1
WHERE list_price IN (SELECT MAX(p2.list_price) FROM production.products p2 
WHERE p2.category_id = p1.category_id
GROUP BY p2.category_id)
ORDER BY category_id, product_name;


-- EXISTS
SELECT customer_id, first_name, last_name, city
FROM sales.customers c
WHERE EXISTS (SELECT 1 FROM sales.orders o 
WHERE o.customer_id = c.customer_id 
AND YEAR(o.order_date) = 2027);

-- NOT EXITS
SELECT customer_id, first_name, last_name, city
FROM sales.customers c
WHERE NOT EXISTS (SELECT 1 FROM sales.orders o 
WHERE o.customer_id = c.customer_id 
AND YEAR(o.order_date) = 2027);


-- ANY
-- ANY compares a value against a set of values returned by a subquery. Returns TRUE if the comparison is satisfied by at least one value in the set.
-- Products whose list price >= the average price of ANY brand
SELECT
    product_name,
    list_price
FROM production.products
WHERE list_price >= ANY (
    SELECT AVG(list_price)
    FROM production.products
    GROUP BY brand_id
);

-- ALL
-- ALL compares a value against every value returned by the subquery. Returns TRUE only if the comparison holds for every value in the set.
-- Products whose list price >= ALL brand averages (the highest bar)
SELECT
    product_name,
    list_price
FROM production.products
WHERE list_price >= ALL (
    SELECT AVG(list_price)
    FROM production.products
    GROUP BY brand_id
);

-- CROSS AND OUTER APPLY

/*
CROSS APPLY  ≈  INNER JOIN + correlated subquery
OUTER APPLY  ≈  LEFT JOIN  + correlated subquery
*/

-- CROSS
SELECT c.category_name,    p.product_name,
    p.list_price
FROM production.categories c
CROSS APPLY (
    SELECT
        product_name,
        list_price
        FROM production.products
        WHERE category_id = c.category_id
        ORDER BY list_price DESC
        OFFSET 0 ROWS FETCH NEXT 2 ROWS ONLY
) AS p
ORDER BY c.category_name, p.list_price DESC;

-- This is exactly what INNER JOIN cannot do here - JOIN cannot use the category row to limit which products it returns.

-- OUTER
SELECT 
    c.category_name,
    p.product_name,
    p.list_price
FROM production.categories c
OUTER APPLY (
    SELECT TOP 1
        product_name,
        list_price
        FROM production.products
    WHERE category_id = c.category_id
    ORDER BY list_price DESC
) AS p;

-- Nesting Subqueries
-- Subqueries can be nested up to 32 levels deep. SQL Server evaluates from the innermost outward.
SELECT product_name,list_price
FROM production.products
WHERE list_price > (
    SELECT AVG(list_price) FROM production.products
    WHERE brand_id IN (
        SELECT brand_id FROM production.brands WHERE brand_name IN ('Strider', 'Trek')
    )
)
ORDER BY list_price;